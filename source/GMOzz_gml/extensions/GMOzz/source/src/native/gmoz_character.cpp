// Characters: time, layers and the animated pose
#include "gmoz_character.h"

#include "ozz/animation/runtime/blending_job.h"

namespace gmoz
{

std::vector<std::shared_ptr<Character>> g_characters;
std::optional<gm::wire::GMFunction> g_callback;
int g_posed = 0;
double g_updateMs = 0, g_writeMs = 0;

int characterCount() { return (int)g_characters.size(); }
int posedCount() { return g_posed; }
double updateMs() { return g_updateMs; }
double writeMs() { return g_writeMs; }

double smooth(double t)
{
    t = std::clamp(t, 0.0, 1.0);
    return t * t * (3 - 2 * t);
}
double follow(double seconds, double time) { return time <= 1e-6 ? 1.0 : 1 - std::exp(-3 * seconds / time); }

double Playback::duration() const
{
    double d = 0;
    for (const Entry& e : entries) d += e.weight * e.anim->a.duration();
    return d;
}

const Entry* Playback::main() const
{
    const Entry* m = nullptr;
    for (const Entry& e : entries)
        if (m == nullptr || e.weight > m->weight) m = &e;
    return m;
}

// Gradient bands: each animation counts 1 at its own point, 0 at every other one, and changes evenly in between
void Playback::mix()
{
    if (entries.empty()) return;
    if (!blend) { entries[0].weight = 1; return; }
    double sum = 0;
    for (Entry& a : entries)
    {
        a.weight = 1;
        for (const Entry& b : entries)
        {
            if (&a == &b) continue;
            const double dx = b.x - a.x, dy = b.y - a.y, d = dx * dx + dy * dy;
            if (d < 1e-12) continue;
            a.weight = std::min(a.weight, std::clamp(1 - ((blendX - a.x) * dx + (blendY - a.y) * dy) / d, 0.0, 1.0));
        }
        sum += a.weight;
    }
    if (sum <= 0) { entries[0].weight = 1; return; }
    for (Entry& a : entries) a.weight /= sum;
}

M4 worldMatrix(const Character& c)
{
    const bool zUp = c.skel->to >= 2;
    return mul(compose({{c.x, c.y, c.z}, zUp ? gmRotation(0, 0, c.yaw) : gmRotation(0, c.yaw, 0), {c.scale, c.scale, c.scale}}), c.skel->axes);
}

std::vector<Character*> members(int group, const Skel* skel)
{
    std::vector<Character*> v;
    for (const auto& c : g_characters)
        if (c->visible && (group == -1 || c->group == group) && (skel == nullptr || c->skel.get() == skel)) v.push_back(c.get());
    return v;
}

// ---------------------------------------------------------------------------------------------------------------------
// Destroying
// ---------------------------------------------------------------------------------------------------------------------

void destroyCharacter(Character& c)
{
    for (Layer& l : c.layers)
        for (auto& p : l.playing) drop(p->handle);
    for (auto& i : c.iks) drop(i->handle);
    for (auto& i : c.aims) drop(i->handle);
    for (auto& i : c.feet) drop(i->handle);
    for (std::size_t i = 0; i < g_characters.size(); ++i)
        if (g_characters[i].get() == &c) { g_characters.erase(g_characters.begin() + (std::ptrdiff_t)i); break; }
}

template <typename T> static void removePart(std::vector<std::shared_ptr<T>>& v, void* part)
{
    for (std::size_t i = 0; i < v.size(); ++i)
        if (v[i].get() == part) { v.erase(v.begin() + (std::ptrdiff_t)i); return; }
}

void detach(int kind, void* part)
{
    Character* c = nullptr;
    if (kind == KPlayback)
    {
        Playback* p = static_cast<Playback*>(part);
        c = p->owner;
        removePart(c->layers[(std::size_t)p->layer].playing, part);
    }
    else if (kind == KIk) { c = static_cast<Ik*>(part)->owner; removePart(c->iks, part); }
    else if (kind == KAim) { c = static_cast<Aim*>(part)->owner; removePart(c->aims, part); }
    else if (kind == KFoot) { c = static_cast<Foot*>(part)->owner; removePart(c->feet, part); }
    if (c != nullptr) c->isPosed = false; // the pose without it
}

void clearCharacters()
{
    g_characters.clear();
    g_callback.reset();
    g_posed = 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Time
// ---------------------------------------------------------------------------------------------------------------------

struct Step // movement in model space
{
    V3 p;
    double yaw = 0;
};
static Step then(const Step& a, const Step& b, V3 up) { return {a.p + rotate(axisAngle(up, a.yaw), b.p), a.yaw + b.yaw}; }
static Step undo(const Step& a, V3 up) { return {rotate(axisAngle(up, -a.yaw), a.p * -1), -a.yaw}; }

static Step motionBetween(const Anim& a, double from, double to, int wraps)
{
    const V3 up = upOf(a.up);
    const double d = a.a.duration();
    auto at = [&](double phase) { const MotionKey k = a.motion.at(phase * d); return Step{{k.x, k.y, k.z}, k.yaw}; };
    auto between = [&](double p, double q) { return then(undo(at(p), up), at(q), up); };
    if (wraps == 0) return between(from, to);
    const double last = wraps > 0 ? 1 : 0, first = 1 - last;
    Step s = between(from, last);
    for (int i = 1; i < std::min(std::abs(wraps), 64); ++i) s = then(s, between(first, last), up);
    return then(s, between(first, to), up);
}

static void report(int kind, const Character& c, const Playback& p, const std::string& name, double value)
{
    if (g_callback && *g_callback) g_callback->call((double)kind, c.handle, p.handle, name, value);
}

// Markers between two moments, both in 0 - 1. The first moment itself counts only right after a start
static void markers(const Character& c, const Playback& p, const Anim& a, double from, double to, bool first, bool backwards)
{
    const double d = a.a.duration();
    const std::size_t n = a.events.size();
    for (std::size_t i = 0; i < n; ++i)
    {
        const Event& e = a.events[backwards ? n - 1 - i : i];
        const double t = std::min(e.time / d, 1.0);
        const bool passed = backwards ? (t < from || (first && t == from)) && t >= to : (t > from || (first && t == from)) && t <= to;
        if (passed) report(0, c, p, e.name, e.value);
    }
}

void advance(Character& c, double seconds)
{
    const double time = seconds * c.speed;
    Step moved;
    double above = 1; // what the layers above let through at the root
    for (std::size_t l = c.layers.size(); l-- > 0;)
    {
        Layer& y = c.layers[l];
        if (y.rate != 0)
        {
            y.weight += y.rate * seconds;
            if (y.rate > 0 ? y.weight >= y.target : y.weight <= y.target) { y.weight = y.target; y.rate = 0; }
        }
        double rest = 1, cover = 0;
        const double rootMask = (y.mask != nullptr ? (double)y.mask->weights[0] : 1) * y.weight;
        for (std::size_t i = y.playing.size(); i-- > 0;)
        {
            const std::shared_ptr<Playback> p = y.playing[i];
            p->mix();
            if (p->entries.empty()) continue;
            const double duration = p->duration(), pace = p->speed * c.speed, from = p->phase;
            double to = from + (duration > 0 ? time * p->speed / duration : 0);
            int wraps = 0;
            bool finished = false;
            if (p->loop)
            {
                const double turns = std::clamp(std::floor(to), -1e6, 1e6);
                if (turns > 0 && to == turns) { wraps = (int)turns - 1; to = 1; } // the last frame, until time passes it
                else { wraps = (int)turns; to = std::clamp(to - std::floor(to), 0.0, 1.0); }
            }
            else
            {
                finished = !p->ended && seconds > 0 && (pace >= 0 ? to >= 1 : to <= 0);
                to = std::clamp(to, 0.0, 1.0);
            }
            p->age += seconds;
            if (p->stop >= 0) p->stopAge += seconds;

            const double f = p->fade <= 0 ? 1 : smooth(p->age / p->fade);
            double out = p->stop < 0 ? 1 : p->stop == 0 ? 0 : 1 - smooth(p->stopAge / p->stop);
            if (!p->loop && p->fadeOut > 0 && pace != 0) out *= smooth((pace > 0 ? 1 - to : to) * duration / std::fabs(pace) / p->fadeOut);
            p->weight = rest * f * out;
            rest *= 1 - f;
            cover += p->weight;

            const Entry* main = p->main();
            const bool newest = i + 1 == y.playing.size(), back = pace < 0;
            if (newest && g_callback && !main->anim->events.empty())
            {
                const double last = back ? 0 : 1, first = back ? 1 : 0;
                if (wraps == 0) markers(c, *p, *main->anim, from, to, p->fresh, back);
                else
                {
                    markers(c, *p, *main->anim, from, last, p->fresh, back);
                    for (int k = 1; k < std::min(std::abs(wraps), 8); ++k) markers(c, *p, *main->anim, first, last, true, back);
                    markers(c, *p, *main->anim, first, to, true, back);
                }
            }
            if (!y.additive && rootMask > 0 && p->weight > 0)
                for (const Entry& e : p->entries)
                    if (e.weight > 0 && !e.anim->motion.keys.empty())
                    {
                        const Step s = motionBetween(*e.anim, from, to, wraps);
                        const double w = above * rootMask * p->weight * e.weight;
                        moved.p = moved.p + s.p * w;
                        moved.yaw += s.yaw * w;
                    }
            p->phase = to;
            p->fresh = false;
            if (finished)
            {
                p->ended = true;
                if (newest) report(1, c, *p, "", 0);
            }
            const bool gone = (p->stop >= 0 && p->stopAge >= p->stop) || (p->ended && p->fadeOut > 0);
            if (f >= 1) // nothing of the older ones is left
                for (; i > 0; --i)
                {
                    drop(y.playing.front()->handle);
                    y.playing.erase(y.playing.begin());
                }
            if (gone)
            {
                drop(p->handle);
                y.playing.erase(y.playing.begin() + (std::ptrdiff_t)i);
            }
        }
        if (!y.additive) above *= 1 - std::clamp(cover * rootMask, 0.0, 1.0);
    }
    c.moved = direction(worldMatrix(c), moved.p);
    c.turnedYaw = (c.skel->mirrored ? 1 : -1) * moved.yaw * 180 / kPi; // GameMaker's angles go the other way round
    if (c.rootMotion)
    {
        c.x += c.moved.x;
        c.y += c.moved.y;
        c.z += c.moved.z;
        c.yaw += c.turnedYaw;
        if (std::fabs(c.yaw) > 360) c.yaw = std::fmod(c.yaw, 360.0);
    }
    c.pending += seconds;
    c.isPosed = false;
}

// ---------------------------------------------------------------------------------------------------------------------
// The pose
// ---------------------------------------------------------------------------------------------------------------------

void turnLocal(std::vector<om::SoaTransform>& locals, int joint, Q4 q)
{
    om::SoaQuaternion& r = locals[(std::size_t)joint / 4].rotation;
    const int lane = joint % 4;
    float f[4][4];
    om::SimdFloat4* parts[4] = {&r.x, &r.y, &r.z, &r.w};
    for (int i = 0; i < 4; ++i) om::StorePtrU(*parts[i], f[i]);
    const Q4 now = normalized(Q4{f[0][lane], f[1][lane], f[2][lane], f[3][lane]} * q);
    const double v[4] = {now.x, now.y, now.z, now.w};
    for (int i = 0; i < 4; ++i)
    {
        f[i][lane] = (float)v[i];
        *parts[i] = simd::LoadPtrU(f[i]);
    }
}

namespace
{
struct Scratch
{
    std::vector<om::SoaTransform> poses;
    std::vector<om::SoaFloat3> weights; // only for its alignment: used as rows of SimdFloat4
    std::vector<oz::BlendingJob::Layer> over, added;
};
} // namespace

void animate(Character& c)
{
    static thread_local Scratch s;
    const Skel& k = *c.skel;
    const std::size_t soa = (std::size_t)k.sk.num_soa_joints();
    c.animated.resize(soa);
    c.models.resize((std::size_t)k.count());

    std::size_t entries = 0, masks = 0;
    for (const Layer& y : c.layers)
    {
        for (const auto& p : y.playing) entries += p->entries.size();
        if (y.mask != nullptr) ++masks;
    }
    if (s.poses.size() < entries * soa) s.poses.resize(entries * soa);
    const std::size_t rows = masks > 0 ? (c.layers.size() + 1) * soa : 0;
    if (s.weights.size() * 3 < rows) s.weights.resize(rows / 3 + 1);
    om::SimdFloat4* weights = s.weights.empty() ? nullptr : &s.weights[0].x;
    s.over.clear();
    s.added.clear();

    std::size_t used = 0;
    double above = 1;                  // share the layers above leave, while no mask is involved
    om::SimdFloat4* through = nullptr; // the same for each joint, once one is
    for (std::size_t l = c.layers.size(); l-- > 0;)
    {
        const Layer& y = c.layers[l];
        if (y.weight <= 0 || y.playing.empty()) continue;
        const float* mask = y.mask != nullptr ? y.mask->weights.data() : nullptr;
        auto maskAt = [&](std::size_t i) { return mask != nullptr ? simd::LoadPtrU(mask + i * 4) : simd::one(); };
        om::SimdFloat4* mine = nullptr;
        if (mask != nullptr || (through != nullptr && !y.additive))
        {
            mine = weights + l * soa;
            for (std::size_t i = 0; i < soa; ++i)
                mine[i] = y.additive ? maskAt(i) : maskAt(i) * (through != nullptr ? through[i] : simd::Load1((float)above));
        }
        double cover = 0;
        for (const auto& p : y.playing)
        {
            if (p->weight <= 0) continue;
            for (Entry& e : p->entries)
            {
                const double w = p->weight * e.weight * y.weight;
                if (w <= 0) continue;
                om::SoaTransform* pose = &s.poses[used++ * soa];
                if (e.context == nullptr) e.context = std::make_unique<oz::SamplingJob::Context>(k.count());
                oz::SamplingJob job;
                job.animation = &e.anim->a;
                job.context = e.context.get();
                job.ratio = (float)p->phase;
                job.output = ozz::span<om::SoaTransform>(pose, soa);
                if (!job.Run()) continue;
                oz::BlendingJob::Layer b;
                b.weight = (float)(mine != nullptr || y.additive ? w : w * above);
                b.transform = ozz::span<const om::SoaTransform>(pose, soa);
                if (mine != nullptr) b.joint_weights = ozz::span<const om::SimdFloat4>(mine, soa);
                (y.additive ? s.added : s.over).push_back(b);
                cover += w;
            }
        }
        if (y.additive || cover <= 0) continue;
        if (mine == nullptr) above *= 1 - std::min(cover, 1.0);
        else
        {
            om::SimdFloat4* next = weights + c.layers.size() * soa;
            const om::SimdFloat4 share = simd::Load1((float)std::min(cover, 1.0));
            for (std::size_t i = 0; i < soa; ++i)
                next[i] = (through != nullptr ? through[i] : simd::Load1((float)above)) * (simd::one() - maskAt(i) * share);
            through = next;
        }
    }

    const ozz::span<const om::SoaTransform> rest = k.sk.joint_rest_poses();
    if (s.added.empty() && s.over.empty()) std::copy(rest.begin(), rest.end(), c.animated.begin());
    else if (s.added.empty() && s.over.size() == 1 && s.over[0].joint_weights.empty() && s.over[0].weight > 0.9999f)
        std::copy(s.over[0].transform.begin(), s.over[0].transform.end(), c.animated.begin());
    else
    {
        oz::BlendingJob job;
        job.threshold = 1; // what the layers do not cover is the rest pose
        job.layers = ozz::make_span(s.over);
        job.additive_layers = ozz::make_span(s.added);
        job.rest_pose = rest;
        job.output = ozz::make_span(c.animated);
        if (!job.Run()) std::copy(rest.begin(), rest.end(), c.animated.begin());
    }
    modelPose(k.sk, c.animated.data(), c.models.data());

    for (const Turn& t : c.turns)
    {
        const Q4 q = rotationOf(plainMatrix(c.models[(std::size_t)t.joint]));
        turnLocal(c.animated, t.joint, conj(q) * t.q * q);
        modelPose(k.sk, c.animated.data(), c.models.data(), t.joint);
    }
    for (auto& f : c.feet)
    {
        const M4 m = plainMatrix(c.models[(std::size_t)f->leg.end]);
        f->ankle = {m.m[12], m.m[13], m.m[14]};
        f->turned = rotationOf(m);
    }
    c.isPosed = true;
    c.isSolved = !c.hasIk();
    c.modelsTouched = false;
}

void solve(Character& c)
{
    if (!c.isPosed) animate(c);
    if (c.isSolved) return;
    c.solvedLocals = c.animated;
    if (c.modelsTouched) modelPose(c.skel->sk, c.animated.data(), c.models.data());
    c.modelsTouched = true;
    const double seconds = c.pending;
    c.pending = 0;
    solveIk(c, worldMatrix(c), seconds);
    c.isSolved = true;
}

bool posed(double character, Posed& out)
{
    Character* c = peek<Character>(character, KCharacter);
    if (c == nullptr) return false;
    solve(*c);
    out.skel = c->skel.get();
    out.models = c->models.data();
    out.world = simdMatrix(worldMatrix(*c));
    return true;
}

} // namespace gmoz
