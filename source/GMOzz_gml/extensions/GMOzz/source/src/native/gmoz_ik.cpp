// IK, on top of the animated pose: feet (hips first), then look-at, then arms and legs with a target
#include "gmoz_character.h"

#include "ozz/animation/runtime/ik_aim_job.h"
#include "ozz/animation/runtime/ik_two_bone_job.h"

namespace gmoz
{
namespace
{

Q4 plain(const om::SimdQuaternion& q)
{
    float f[4];
    om::StorePtrU(q.xyzw, f);
    return {f[0], f[1], f[2], f[3]};
}

Q4 modelRotation(const Character& c, int joint) { return rotationOf(plainMatrix(c.models[(std::size_t)joint])); }

// The axis a knee or elbow bends around, from a pose in which it is bent
void findAxis(Ik& k, const om::Float4x4* models)
{
    if (k.axisKnown) return;
    const V3 s = positionOf(models[k.start]), m = positionOf(models[k.mid]), e = positionOf(models[k.end]);
    const V3 c = cross(normalized(s - m), normalized(e - m));
    if (length(c) < 0.02) return;
    k.axis = normalized(rotate(conj(rotationOf(plainMatrix(models[k.mid]))), normalized(c)));
    k.axisKnown = true;
}

// Two bones. target and pole in model space; a pole of no length keeps the bend where the animation has it
void bend(Character& c, Ik& k, V3 target, V3 pole, double weight)
{
    const om::Float4x4 &start = c.models[(std::size_t)k.start], &mid = c.models[(std::size_t)k.mid], &end = c.models[(std::size_t)k.end];
    findAxis(k, c.skel->rest.data());
    findAxis(k, c.models.data());
    const Q4 q = rotationOf(plainMatrix(mid));
    V3 axis = normalized(k.axis, {0, 0, 1});
    if (!k.axisKnown) // straight in every pose so far: the joint points to the front of the character
    {
        const V3 limb = normalized(positionOf(end) - positionOf(start));
        axis = normalized(rotate(conj(q), cross(c.skel->facing, limb)), {0, 0, 1});
    }
    if (length(pole) < 1e-9)
    {
        const V3 low = normalized(positionOf(end) - positionOf(mid));
        pole = cross(rotate(q, axis), low);
    }
    om::SimdQuaternion first, second;
    oz::IKTwoBoneJob job;
    job.target = simdPoint(target);
    job.mid_axis = simdDir(axis);
    job.pole_vector = simdDir(normalized(pole, {0, 1, 0}));
    job.twist_angle = (float)(k.twist * kPi / 180);
    job.soften = (float)k.soften;
    job.weight = (float)weight;
    job.start_joint = &start;
    job.mid_joint = &mid;
    job.end_joint = &end;
    job.start_joint_correction = &first;
    job.mid_joint_correction = &second;
    job.reached = &k.reached;
    if (!job.Run()) return;
    const Q4 a = plain(first), b = plain(second);
    if (!allFinite(a.x, a.y, a.z, a.w, b.x, b.y, b.z, b.w)) return; // bones of no length
    turnLocal(c.solvedLocals, k.start, a);
    turnLocal(c.solvedLocals, k.mid, b);
    modelPose(c.skel->sk, c.solvedLocals.data(), c.models.data(), k.start);
}

Q4 partly(Q4 a, Q4 b, double f) // from a to b
{
    if (a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w < 0) b = {-b.x, -b.y, -b.z, -b.w};
    return normalized(Q4{a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f, a.z + (b.z - a.z) * f, a.w + (b.w - a.w) * f});
}

struct Plan
{
    Foot* foot;
    double weight, delta, lift;
    V3 ankle; // in the room
};

double legLength(const Character& c, const Foot& f)
{
    const auto& rest = c.skel->rest;
    const V3 a = positionOf(rest[(std::size_t)f.leg.start]), b = positionOf(rest[(std::size_t)f.leg.mid]), d = positionOf(rest[(std::size_t)f.leg.end]);
    return length(b - a) + length(d - b);
}

void placeFeet(Character& c, const M4& world, const M4& inverseWorld, double seconds)
{
    const V3 up = upOf(c.skel->to), modelUp = upOf(c.skel->from);
    const double units = c.units(), base = dot(V3{c.x, c.y, c.z}, up);
    std::vector<Plan> plans;
    double lowest = 0;
    for (auto& p : c.feet)
    {
        Foot& f = *p;
        if (!f.grounded) continue;
        const double s = f.started ? follow(seconds, f.time) : 1;
        f.smooth += (f.ground - f.smooth) * s;
        f.smoothNormal = normalized(f.smoothNormal + (f.normal - f.smoothNormal) * s, up);
        f.started = true;
        Plan plan{&f, std::clamp(f.weight * c.footWeight, 0.0, 1.0), 0, 0, point(world, f.ankle)};
        const double height = f.height * units, now = dot(plan.ankle, up);
        plan.lift = now - base - height;
        plan.delta = f.smooth + height / std::max(dot(f.smoothNormal, up), 0.2) + plan.lift - now;
        lowest = plans.empty() ? plan.delta * plan.weight : std::min(lowest, plan.delta * plan.weight);
        plans.push_back(plan);
    }
    // the hips follow the foot that has to go down most
    c.pelvis += (lowest - c.pelvis) * (c.pelvisStarted ? follow(seconds, c.pelvisTime) : 1);
    c.pelvisStarted = !plans.empty();
    if (plans.empty()) return;
    if (std::fabs(c.pelvis) > 1e-9)
    {
        const V3 shift = modelUp * (c.pelvis / units);
        for (int j = 0; j < c.skel->count(); ++j)
        {
            if (c.skel->parent(j) >= 0) continue;
            om::SoaFloat3& t = c.solvedLocals[(std::size_t)j / 4].translation;
            float one[4] = {0, 0, 0, 0};
            one[j % 4] = 1;
            const om::SimdFloat4 lane = simd::LoadPtrU(one);
            t.x = t.x + lane * simd::Load1((float)shift.x);
            t.y = t.y + lane * simd::Load1((float)shift.y);
            t.z = t.z + lane * simd::Load1((float)shift.z);
        }
        modelPose(c.skel->sk, c.solvedLocals.data(), c.models.data());
    }
    for (const Plan& plan : plans)
    {
        Foot& f = *plan.foot;
        if (plan.weight <= 0) continue;
        bend(c, f.leg, point(inverseWorld, plan.ankle + up * (plan.delta * plan.weight)), {}, 1);
        // the foot lies on the slope while it is on the ground, and is as in the animation when it is up
        const double flat = f.align * (1 - smooth(plan.lift / (0.25 * legLength(c, f) * units)));
        // a normal goes through a mirrored or turned matrix like a direction, because the scale is even
        const V3 n = normalized(direction(inverseWorld, f.smoothNormal), modelUp);
        const Q4 wanted = partly(Q4{}, fromTo(modelUp, n), flat) * f.turned, now = modelRotation(c, f.leg.end);
        turnLocal(c.solvedLocals, f.leg.end, conj(now) * partly(now, wanted, plan.weight));
        modelPose(c.skel->sk, c.solvedLocals.data(), c.models.data(), f.leg.end);
    }
}

void lookAt(Character& c, Aim& a, const M4& inverseWorld, double seconds)
{
    const double s = follow(seconds, a.time);
    a.now += ((a.active ? a.weight : 0) - a.now) * s;
    const V3 ahead = normalized(a.forward, c.skel->facing), up = upOf(c.skel->from);
    if (!a.started || a.now < 1e-4) a.look = ahead;
    a.started = true;

    const int head = a.joints[0];
    const M4 rest = plainMatrix(c.skel->rest[(std::size_t)head]);
    const V3 offset = direction(inverse(rest), a.offset);
    const V3 eye = point(plainMatrix(c.models[(std::size_t)head]), offset);
    const V3 to = point(inverseWorld, a.target) - eye;
    V3 dir = normalized(to, ahead);
    const double angle = std::atan2(length(cross(ahead, dir)), dot(ahead, dir)), most = a.maxAngle * kPi / 180;
    a.angle = a.active ? angle * 180 / kPi : 0;
    if (angle > most) dir = rotate(axisAngle(normalized(cross(ahead, dir), up), most), ahead);
    if (a.now < 1e-4) return;
    a.look = normalized(a.look + (dir - a.look) * s, dir);
    const V3 target = eye + a.look * std::max(length(to), 4 * length(a.offset) + 0.01);

    om::SimdFloat4 forward = simdDir(normalized(rotate(conj(rotationOf(rest)), ahead))), shift = simdPoint(offset);
    om::SimdQuaternion correction = om::SimdQuaternion::identity();
    for (std::size_t i = 0; i < a.joints.size(); ++i)
    {
        const int j = a.joints[i];
        const om::Float4x4& model = c.models[(std::size_t)j];
        if (i > 0)
        {
            // where the joints before it look now, in this joint's space
            const om::Float4x4& previous = c.models[(std::size_t)a.joints[i - 1]];
            const om::Float4x4 inverted = om::Invert(model);
            forward = om::TransformVector(inverted, om::TransformVector(previous, om::TransformVector(correction, forward)));
            forward = om::NormalizeSafe3(forward, simd::z_axis());
            shift = om::TransformPoint(inverted, om::TransformPoint(previous, om::TransformVector(correction, shift)));
        }
        const bool last = i + 1 == a.joints.size();
        oz::IKAimJob job;
        job.target = simdPoint(target);
        job.forward = forward;
        job.offset = shift;
        job.up = simdDir(normalized(rotate(conj(rotationOf(plainMatrix(c.skel->rest[(std::size_t)j]))), up)));
        job.pole_vector = simdDir(up);
        job.weight = (float)(a.now * (last ? 1 : 1 - a.chainWeight));
        job.joint = &model;
        job.joint_correction = &correction;
        job.reached = &a.reached;
        if (!job.Run()) return;
        turnLocal(c.solvedLocals, j, plain(correction));
    }
    modelPose(c.skel->sk, c.solvedLocals.data(), c.models.data(), a.joints.back());
}

} // namespace

void solveIk(Character& c, const M4& world, double seconds)
{
    const M4 inverseWorld = inverse(world);
    if (!c.feet.empty()) placeFeet(c, world, inverseWorld, seconds);
    for (auto& a : c.aims) lookAt(c, *a, inverseWorld, seconds);
    for (auto& k : c.iks)
        if (k->active && k->weight > 0) bend(c, *k, point(inverseWorld, k->target), direction(inverseWorld, k->pole), k->weight);
}

} // namespace gmoz
