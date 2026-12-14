// Animations, their events, curves and root motion, and the raw ones that can still be edited
#include "gmoz_common.h"

#include "ozz/animation/offline/additive_animation_builder.h"
#include "ozz/animation/offline/animation_builder.h"
#include "ozz/animation/offline/animation_optimizer.h"
#include "ozz/animation/offline/raw_animation_utils.h"
#include "ozz/animation/offline/raw_track.h"
#include "ozz/animation/offline/track_builder.h"
#include "ozz/animation/runtime/track_sampling_job.h"
#include "ozz/animation/runtime/track_triggering_job.h"

namespace gmoz
{

MotionKey Motion::at(double time) const
{
    if (keys.empty()) return {time, 0, 0, 0, 0};
    if (time <= keys.front().time) return keys.front();
    if (time >= keys.back().time) return keys.back();
    const auto next = std::upper_bound(keys.begin(), keys.end(), time, [](double t, const MotionKey& k) { return t < k.time; });
    const MotionKey &a = *(next - 1), &b = *next;
    const double f = (time - a.time) / (b.time - a.time);
    return {time, a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f, a.z + (b.z - a.z) * f, a.yaw + (b.yaw - a.yaw) * f};
}

const Curve* Anim::curve(std::string_view name) const
{
    for (const auto& c : curves)
        if (c->name == name) return c.get();
    return nullptr;
}

bool buildCurve(Curve& c, double duration)
{
    off::RawFloatTrack raw;
    float last = -1;
    for (const auto& k : c.keys)
    {
        if (!allFinite(k.first, k.second) || k.first < 0 || k.first > duration * 1.0001 || !(k.first > last)) return false;
        last = k.first;
        raw.keyframes.push_back({c.step ? off::RawTrackInterpolation::kStep : off::RawTrackInterpolation::kLinear, (float)std::min(k.first / duration, 1.0), k.second});
    }
    ozz::unique_ptr<oz::FloatTrack> t = off::TrackBuilder()(raw);
    if (!t) return false;
    c.track = std::move(*t);
    return true;
}

static float curveAt(const Curve& c, double ratio)
{
    float v = 0;
    oz::FloatTrackSamplingJob job;
    job.ratio = (float)ratio;
    job.track = &c.track;
    job.result = &v;
    return job.Run() ? v : 0.0f;
}

bool restKeys(Raw& raw, const Skel& skel)
{
    raw.a.tracks.resize((std::size_t)skel.count());
    for (int j = 0; j < skel.count(); ++j)
    {
        const om::Transform t = soaGet(skel.sk.joint_rest_poses()[(std::size_t)j / 4], j % 4);
        auto& k = raw.a.tracks[(std::size_t)j];
        k.translations.assign(1, {0.0f, t.translation});
        k.rotations.assign(1, {0.0f, t.rotation});
        k.scales.assign(1, {0.0f, t.scale});
    }
    return true;
}

} // namespace gmoz

using namespace gmoz;

#define GMOZ_ANIM(failed)                                                                                              \
    Anim* a = peek<Anim>(animation, KAnimation);                                                                       \
    if (a == nullptr) return failed
#define GMOZ_RAW(failed)                                                                                               \
    Raw* r = peek<Raw>(raw, KRaw);                                                                                     \
    if (r == nullptr) return failed

double ozz_animation_duration(double animation) { GMOZ_ANIM(0); return a->a.duration(); }
std::string ozz_animation_name(double animation) { GMOZ_ANIM(""); return a->a.name(); }
std::int32_t ozz_animation_joint_count(double animation) { GMOZ_ANIM(0); return a->a.num_tracks(); }
std::int32_t ozz_animation_size(double animation) { GMOZ_ANIM(0); return (int)a->a.size(); }

static bool writePose(const std::vector<float>& v, const GMBuffer& buffer, int offset, const char* who)
{
    std::uint8_t* out = room(buffer, offset, v.size() * 4, who);
    if (out == nullptr) return false;
    std::memcpy(out, v.data(), v.size() * 4);
    written(out, v.size() * 4);
    return true;
}

std::int32_t ozz_animation_sample(double animation, double time, GMBuffer buffer, std::int32_t offset)
{
    GMOZ_ANIM(0);
    if (!allFinite(time)) { fail(InvalidArgument, __func__, "time is not a number"); return 0; }
    oz::SamplingJob::Context context(a->a.num_tracks());
    std::vector<om::SoaTransform> pose((std::size_t)a->a.num_soa_tracks());
    oz::SamplingJob job;
    job.animation = &a->a;
    job.context = &context;
    job.ratio = (float)std::clamp(time / a->a.duration(), 0.0, 1.0);
    job.output = ozz::span<om::SoaTransform>(pose.data(), pose.size());
    if (!job.Run()) { fail(InvalidData, __func__, "ozz could not sample this animation"); return 0; }
    std::vector<float> v((std::size_t)a->a.num_tracks() * 10);
    soaWrite(pose.data(), a->a.num_tracks(), v.data());
    return writePose(v, buffer, offset, __func__) ? a->a.num_tracks() : 0;
}

static void addEvent(Anim& a, Event e)
{
    const auto at = std::upper_bound(a.events.begin(), a.events.end(), e, [](const Event& x, const Event& y) { return x.time < y.time; });
    a.events.insert(at, std::move(e));
}

std::int32_t ozz_animation_add_event(double animation, double time, std::string_view name, double value)
{
    GMOZ_ANIM(InvalidHandle);
    GMOZ_FINITE(time, value);
    if (time < 0 || time > a->a.duration() * 1.0001) return fail(InvalidArgument, __func__, "time %g is outside the animation (%g seconds)", time, a->a.duration());
    addEvent(*a, {time, std::string(name), value});
    return ok();
}

std::int32_t ozz_animation_event_count(double animation) { GMOZ_ANIM(0); return (int)a->events.size(); }
std::int32_t ozz_animation_clear_events(double animation) { GMOZ_ANIM(InvalidHandle); a->events.clear(); return ok(); }

std::int32_t ozz_animation_add_curve(double animation, std::string_view name, GMBuffer buffer, std::int32_t offset, std::int32_t count, bool step)
{
    GMOZ_ANIM(InvalidHandle);
    if (count < 1) return fail(InvalidArgument, __func__, "a curve needs a key");
    const std::uint8_t* p = input(buffer, offset, (std::uint64_t)count * 8, __func__);
    if (p == nullptr) return ozz_last_error_code();
    auto c = std::make_unique<Curve>();
    c->name = std::string(name);
    c->step = step;
    for (std::size_t i = 0; i < (std::size_t)count; ++i) c->keys.push_back({fetch<float>(p, i * 2), fetch<float>(p, i * 2 + 1)});
    if (!buildCurve(*c, a->a.duration())) return fail(InvalidArgument, __func__, "the times of the keys must go up, from 0 to %g at most", a->a.duration());
    for (auto& old : a->curves)
        if (old->name == c->name) { old = std::move(c); return ok(); }
    a->curves.push_back(std::move(c));
    return ok();
}

double ozz_animation_curve(double animation, std::string_view name, double time)
{
    GMOZ_ANIM(0);
    const Curve* c = a->curve(name);
    if (c == nullptr || !allFinite(time)) { fail(NotFound, __func__, "there is no curve \"%.*s\"", (int)name.size(), name.data()); return 0; }
    return curveAt(*c, std::clamp(time / a->a.duration(), 0.0, 1.0));
}

std::int32_t ozz_animation_add_curve_events(double animation, std::string_view curve, double threshold, std::string_view name)
{
    GMOZ_ANIM(0);
    const Curve* c = a->curve(curve);
    if (c == nullptr || !allFinite(threshold)) { fail(NotFound, __func__, "there is no curve \"%.*s\"", (int)curve.size(), curve.data()); return 0; }
    oz::TrackTriggeringJob::Iterator it;
    oz::TrackTriggeringJob job;
    job.track = &c->track;
    job.from = 0;
    job.to = 1;
    job.threshold = (float)threshold;
    job.iterator = &it;
    if (!job.Run()) { fail(InvalidData, __func__, "ozz could not read this curve"); return 0; }
    int n = 0;
    for (; it != job.end(); ++it, ++n) addEvent(*a, {it->ratio * a->a.duration(), std::string(name), it->rising ? 1.0 : 0.0});
    return n;
}

std::int32_t ozz_animation_set_motion(double animation, GMBuffer buffer, std::int32_t offset, std::int32_t count)
{
    GMOZ_ANIM(InvalidHandle);
    if (count < 0) return fail(InvalidArgument, __func__, "count is less than 0");
    Motion m;
    if (count > 0)
    {
        const std::uint8_t* p = input(buffer, offset, (std::uint64_t)count * 20, __func__);
        if (p == nullptr) return ozz_last_error_code();
        double last = -1;
        for (std::size_t i = 0; i < (std::size_t)count; ++i)
        {
            const MotionKey k{fetch<float>(p, i * 5), fetch<float>(p, i * 5 + 1), fetch<float>(p, i * 5 + 2), fetch<float>(p, i * 5 + 3), fetch<float>(p, i * 5 + 4) * kPi / 180};
            if (!allFinite(k.time, k.x, k.y, k.z, k.yaw) || !(k.time > last) || k.time < 0) return fail(InvalidArgument, __func__, "key %d: times must go up from 0", (int)i);
            last = k.time;
            m.keys.push_back(k);
        }
    }
    a->motion = std::move(m);
    return ok();
}

bool ozz_animation_has_motion(double animation) { GMOZ_ANIM(false); return !a->motion.keys.empty(); }

gm_structs::OzzMove ozz_animation_motion(double animation, double time)
{
    GMOZ_ANIM({});
    if (!allFinite(time)) { fail(InvalidArgument, __func__, "time is not a number"); return {}; }
    const MotionKey k = a->motion.at(time);
    return {k.x, k.y, k.z, k.yaw * 180 / kPi};
}

// ---------------------------------------------------------------------------------------------------------------------
// Raw animations
// ---------------------------------------------------------------------------------------------------------------------

double ozz_raw_create(double skeleton, double duration, std::string_view name)
{
    SkelP s = get<Skel>(skeleton, KSkeleton);
    if (s == nullptr) return 0;
    if (!(duration > 0 && duration <= kLongest)) { fail(InvalidArgument, __func__, "duration must be more than 0, and a day at most"); return 0; }
    auto r = std::make_shared<Raw>();
    r->skel = s;
    r->up = s->from;
    r->a.duration = (float)duration;
    r->a.name = std::string(name).c_str();
    restKeys(*r, *s);
    return add(KRaw, r);
}

std::int32_t ozz_raw_set_skeleton(double raw, double skeleton)
{
    GMOZ_RAW(InvalidHandle);
    SkelP s = get<Skel>(skeleton, KSkeleton);
    if (s == nullptr) return InvalidHandle;
    if (s->count() != r->a.num_tracks()) return fail(Mismatch, __func__, "the animation has %d joints and the skeleton %d", r->a.num_tracks(), s->count());
    r->skel = s;
    if (r->motion.keys.empty()) r->up = s->from;
    return ok();
}

std::int32_t ozz_raw_set_keys(double raw, std::int32_t joint, std::int32_t channel, GMBuffer buffer, std::int32_t offset, std::int32_t count)
{
    GMOZ_RAW(InvalidHandle);
    if (joint < 0 || joint >= r->a.num_tracks()) return fail(InvalidArgument, __func__, "joint %d: the animation has joints 0 to %d", joint, r->a.num_tracks() - 1);
    if (channel < 0 || channel > 2) return fail(InvalidArgument, __func__, "channel is an OzzChannel");
    if (count < 1) return fail(InvalidArgument, __func__, "a joint needs a key");
    const std::size_t n = channel == 1 ? 5 : 4;
    const std::uint8_t* p = input(buffer, offset, (std::uint64_t)count * n * 4, __func__);
    if (p == nullptr) return ozz_last_error_code();
    std::vector<float> v((std::size_t)count * n);
    std::memcpy(v.data(), p, v.size() * 4);
    float last = -1;
    for (std::size_t i = 0; i < v.size(); i += n)
    {
        if (v[i] > r->a.duration && v[i] < r->a.duration * 1.0001f) v[i] = r->a.duration;
        if (!(v[i] > last) || v[i] < 0 || v[i] > r->a.duration) return fail(InvalidArgument, __func__, "key %d: times must go up, from 0 to %g", (int)(i / n), r->a.duration);
        last = v[i];
        for (std::size_t k = 1; k < n; ++k)
            if (!allFinite(v[i + k])) return fail(InvalidArgument, __func__, "key %d has a value that is not a finite number", (int)(i / n));
    }
    auto& t = r->a.tracks[(std::size_t)joint];
    if (channel == 0) t.translations.clear();
    else if (channel == 1) t.rotations.clear();
    else t.scales.clear();
    for (std::size_t i = 0; i < v.size(); i += n)
    {
        if (channel == 0) t.translations.push_back({v[i], {v[i + 1], v[i + 2], v[i + 3]}});
        else if (channel == 1) t.rotations.push_back({v[i], fq(normalized(Q4{v[i + 1], v[i + 2], v[i + 3], v[i + 4]}))});
        else t.scales.push_back({v[i], {v[i + 1], v[i + 2], v[i + 3]}});
    }
    return ok();
}

std::int32_t ozz_raw_add_frame(double raw, double time, std::int32_t format, GMBuffer buffer, std::int32_t offset)
{
    GMOZ_RAW(InvalidHandle);
    const int joints = r->a.num_tracks();
    if (format < 0 || format > 1) return fail(InvalidArgument, __func__, "format is an OzzFrame");
    if (!(time > r->lastFrame) || time < 0 || time > r->a.duration * 1.0001) return fail(InvalidArgument, __func__, "time %g: frames go up in time, from 0 to %g", time, r->a.duration);
    if (format == 1 && r->skel == nullptr) return fail(Mismatch, __func__, "this raw animation has no skeleton (ozz_raw_set_skeleton)");
    std::vector<Trs> pose((std::size_t)joints);
    if (format == 0)
    {
        const std::uint8_t* p = input(buffer, offset, (std::uint64_t)joints * 40, __func__);
        if (p == nullptr) return ozz_last_error_code();
        for (std::size_t j = 0; j < pose.size(); ++j)
        {
            double f[10];
            for (std::size_t k = 0; k < 10; ++k) f[k] = fetch<float>(p, j * 10 + k);
            pose[j] = {{f[0], f[1], f[2]}, normalized(Q4{f[3], f[4], f[5], f[6]}), {f[7], f[8], f[9]}};
        }
    }
    else
    {
        const std::vector<int>& source = r->skel->source;
        const int nodes = *std::max_element(source.begin(), source.end()) + 1;
        const std::uint8_t* p = input(buffer, offset, (std::uint64_t)nodes * 64, __func__);
        if (p == nullptr) return ozz_last_error_code();
        std::vector<M4> model((std::size_t)joints);
        for (std::size_t j = 0; j < pose.size(); ++j)
        {
            const int parent = r->skel->parent((int)j);
            if (source[j] < 0) model[j] = compose(trs(soaGet(r->skel->sk.joint_rest_poses()[j / 4], (int)(j % 4))));
            else
                for (std::size_t k = 0; k < 16; ++k) model[j].m[k] = fetch<float>(p, (std::size_t)source[j] * 16 + k);
            if (source[j] < 0) { if (parent >= 0) model[j] = mul(model[(std::size_t)parent], model[j]); }
            decompose(parent >= 0 ? mul(inverse(model[(std::size_t)parent]), model[j]) : model[j], pose[j]);
        }
    }
    for (const Trs& t : pose)
        if (!allFinite(t.t.x, t.t.y, t.t.z, t.r.x, t.r.y, t.r.z, t.r.w, t.s.x, t.s.y, t.s.z)) return fail(InvalidArgument, __func__, "the frame has a value that is not a finite number");
    const float at = (float)std::min(time, (double)r->a.duration);
    for (std::size_t j = 0; j < pose.size(); ++j)
    {
        auto& t = r->a.tracks[j];
        if (r->lastFrame < 0) { t.translations.clear(); t.rotations.clear(); t.scales.clear(); }
        t.translations.push_back({at, f3(pose[j].t)});
        t.rotations.push_back({at, fq(pose[j].r)});
        t.scales.push_back({at, f3(pose[j].s)});
    }
    r->lastFrame = at;
    return ok();
}

double ozz_raw_from_animation(double animation, double skeleton, double frames_per_second)
{
    Anim* a = peek<Anim>(animation, KAnimation);
    if (a == nullptr) return 0;
    SkelP s = get<Skel>(skeleton, KSkeleton);
    if (s == nullptr) return 0;
    const int joints = a->a.num_tracks();
    if (joints != s->count()) { fail(Mismatch, __func__, "the animation has %d joints and the skeleton %d", joints, s->count()); return 0; }
    if (!(frames_per_second >= 1 && frames_per_second <= 1000)) { fail(InvalidArgument, __func__, "frames_per_second must be 1 - 1000"); return 0; }
    auto r = std::make_shared<Raw>();
    r->skel = s;
    r->a.duration = a->a.duration();
    r->a.name = a->a.name();
    r->a.tracks.resize((std::size_t)joints);
    r->motion = a->motion;
    r->up = a->motion.keys.empty() ? s->from : a->up;
    if (!(a->a.duration() * frames_per_second * joints < 5e7)) { fail(InvalidArgument, __func__, "%g frames of %d joints are too many", a->a.duration() * frames_per_second, joints); return 0; }
    const int frames = std::max(1, (int)std::ceil(a->a.duration() * frames_per_second - 1e-4));
    oz::SamplingJob::Context context(joints);
    std::vector<om::SoaTransform> pose((std::size_t)a->a.num_soa_tracks());
    oz::SamplingJob job;
    job.animation = &a->a;
    job.context = &context;
    job.output = ozz::span<om::SoaTransform>(pose.data(), pose.size());
    for (int f = 0; f <= frames; ++f)
    {
        const float t = f == frames ? r->a.duration : (float)(r->a.duration * (double)f / frames);
        job.ratio = f == frames ? 1.0f : (float)f / (float)frames;
        if (!job.Run()) { fail(InvalidData, __func__, "ozz could not sample this animation"); return 0; }
        for (int j = 0; j < joints; ++j)
        {
            const om::Transform x = soaGet(pose[(std::size_t)j / 4], j % 4);
            auto& k = r->a.tracks[(std::size_t)j];
            k.translations.push_back({t, x.translation});
            k.rotations.push_back({t, fq(normalized(Q4{x.rotation.x, x.rotation.y, x.rotation.z, x.rotation.w}))});
            k.scales.push_back({t, x.scale});
        }
    }
    return add(KRaw, r);
}

double ozz_raw_duration(double raw) { GMOZ_RAW(0); return r->a.duration; }

std::int32_t ozz_raw_key_count(double raw)
{
    GMOZ_RAW(0);
    std::size_t n = 0;
    for (const auto& t : r->a.tracks) n += t.translations.size() + t.rotations.size() + t.scales.size();
    return (int)n;
}

std::int32_t ozz_raw_sample(double raw, double time, GMBuffer buffer, std::int32_t offset)
{
    GMOZ_RAW(0);
    if (!allFinite(time)) { fail(InvalidArgument, __func__, "time is not a number"); return 0; }
    std::vector<float> v;
    const float at = (float)std::clamp(time, 0.0, (double)r->a.duration);
    for (const auto& track : r->a.tracks)
    {
        om::Transform t;
        off::SampleTrack(track, at, &t);
        const float f[10] = {t.translation.x, t.translation.y, t.translation.z, t.rotation.x, t.rotation.y, t.rotation.z, t.rotation.w, t.scale.x, t.scale.y, t.scale.z};
        v.insert(v.end(), f, f + 10);
    }
    return writePose(v, buffer, offset, __func__) ? r->a.num_tracks() : 0;
}

template <typename Keys, typename Sample> static void cropKeys(Keys& keys, float from, float to, const Sample& sample)
{
    Keys out;
    typename Keys::value_type first{0.0f, sample(from)}, last{to - from, sample(to)};
    out.push_back(first);
    for (const auto& k : keys)
        if (k.time > from && k.time < to) out.push_back({k.time - from, k.value});
    if (keys.size() > 1) out.push_back(last);
    keys = std::move(out);
}

std::int32_t ozz_raw_crop(double raw, double start, double finish)
{
    GMOZ_RAW(InvalidHandle);
    GMOZ_FINITE(start, finish);
    const float from = (float)std::max(start, 0.0), to = (float)std::min(finish, (double)r->a.duration);
    if (!(to - from > 1e-4f)) return fail(InvalidArgument, __func__, "nothing is left between %g and %g", start, finish);
    for (auto& t : r->a.tracks)
    {
        const auto copy = t;
        auto at = [&](float time) { om::Transform x; off::SampleTrack(copy, time, &x); return x; };
        cropKeys(t.translations, from, to, [&](float x) { return at(x).translation; });
        cropKeys(t.rotations, from, to, [&](float x) { return at(x).rotation; });
        cropKeys(t.scales, from, to, [&](float x) { return at(x).scale; });
    }
    if (!r->motion.keys.empty())
    {
        // measured from the new first frame
        Motion m;
        const MotionKey a = r->motion.at(from);
        const V3 up = upOf(r->up);
        auto put = [&](double time) {
            const MotionKey k = r->motion.at(time);
            const V3 d = rotate(axisAngle(up, -a.yaw), V3{k.x - a.x, k.y - a.y, k.z - a.z});
            m.keys.push_back({time - from, d.x, d.y, d.z, k.yaw - a.yaw});
        };
        put(from);
        for (const MotionKey& k : r->motion.keys)
            if (k.time > from + 1e-5 && k.time < to - 1e-5) put(k.time);
        put(to);
        r->motion = std::move(m);
    }
    r->a.duration = to - from;
    r->lastFrame = -1;
    return ok();
}

std::int32_t ozz_raw_extract_motion(double raw, std::int32_t joint, std::int32_t flags)
{
    GMOZ_RAW(InvalidHandle);
    if (r->skel == nullptr) return fail(Mismatch, __func__, "this raw animation has no skeleton (ozz_raw_set_skeleton)");
    const Skel& s = *r->skel;
    if (joint < -1 || joint >= s.count()) return fail(InvalidArgument, __func__, "joint %d: the skeleton has joints 0 to %d", joint, s.count() - 1);
    if ((flags & 7) == 0) return fail(InvalidArgument, __func__, "flags is a sum of OzzMotion");
    if (!r->motion.keys.empty()) return fail(InvalidArgument, __func__, "the root motion of this animation was taken out already");
    if (joint < 0)
    {
        // the first joint that travels, else the first that turns
        for (int pass = 0; pass < 2 && joint < 0; ++pass)
            for (int j = 0; j < s.count() && joint < 0; ++j)
            {
                const auto& t = r->a.tracks[(std::size_t)j];
                if (pass == 0)
                    for (const auto& k : t.translations) { if (length(v3(k.value) - v3(t.translations[0].value)) > 1e-4) joint = j; }
                else if (t.rotations.size() > 1) joint = j;
            }
        if (joint < 0) return fail(NotFound, __func__, "nothing moves in this animation");
    }
    // everything above the joint stands still, as it is in the first frame
    auto local = [&](int j, float time) { om::Transform t; off::SampleTrack(r->a.tracks[(std::size_t)j], time, &t); return compose(trs(t)); };
    M4 above;
    for (int p = s.parent(joint); p >= 0; p = s.parent(p)) above = mul(local(p, 0), above);
    const M4 back = inverse(above);

    auto& track = r->a.tracks[(std::size_t)joint];
    std::vector<float> times{0.0f, r->a.duration};
    for (const auto& k : track.translations) times.push_back(k.time);
    for (const auto& k : track.rotations) times.push_back(k.time);
    const int steps = (int)std::ceil(r->a.duration * 30);
    for (int i = 1; i < steps; ++i) times.push_back(r->a.duration * (float)i / (float)steps);
    std::sort(times.begin(), times.end());
    std::vector<float> clean;
    for (float t : times)
        if (clean.empty() || t - clean.back() > 1e-4f) clean.push_back(t);
    clean.back() = r->a.duration;

    const V3 up = upOf(s.from);
    const M4 start = mul(above, local(joint, 0));
    const V3 p0{start.m[12], start.m[13], start.m[14]};
    const Q4 q0 = rotationOf(start);
    auto flat = [&](V3 v) { return v - up * dot(v, up); };
    std::vector<M4> models;
    Motion m;
    double yaw = 0;
    for (float t : clean)
    {
        const M4 x = mul(above, local(joint, t));
        models.push_back(x);
        const V3 p{x.m[12], x.m[13], x.m[14]};
        if (flags & 4)
        {
            const Q4 q = normalized(rotationOf(x) * conj(q0));
            double turn = 2 * std::atan2(dot(V3{q.x, q.y, q.z}, up), q.w);
            while (turn - yaw > kPi) turn -= 2 * kPi;
            while (turn - yaw < -kPi) turn += 2 * kPi;
            yaw = turn;
        }
        V3 d;
        if (flags & 1) d = flat(p) - rotate(axisAngle(up, yaw), flat(p0));
        if (flags & 2) d = d + up * (dot(p, up) - dot(p0, up));
        m.keys.push_back({t, d.x, d.y, d.z, yaw});
    }
    track.translations.clear();
    track.rotations.clear();
    for (std::size_t i = 0; i < clean.size(); ++i)
    {
        const MotionKey& k = m.keys[i];
        Trs place{{k.x, k.y, k.z}, axisAngle(up, k.yaw), {1, 1, 1}}, out;
        M4 left = mul(inverse(compose(place)), models[i]);
        if (flags & 8)
        {
            // the pose must end where it began: the difference is spread over the whole animation
            const double f = clean[i] / r->a.duration;
            const MotionKey& e = m.keys.back();
            const M4 last = mul(inverse(compose({{e.x, e.y, e.z}, axisAngle(up, e.yaw), {1, 1, 1}})), models.back());
            const V3 gap = p0 - V3{last.m[12], last.m[13], last.m[14]};
            left.m[12] += gap.x * f; left.m[13] += gap.y * f; left.m[14] += gap.z * f;
        }
        decompose(mul(back, left), out);
        track.translations.push_back({clean[i], f3(out.t)});
        track.rotations.push_back({clean[i], fq(out.r)});
    }
    r->motion = std::move(m);
    r->up = s.from;
    return ok();
}

std::int32_t ozz_raw_make_additive(double raw, double reference)
{
    GMOZ_RAW(InvalidHandle);
    off::RawAnimation out;
    bool done;
    if (reference == 0) done = off::AdditiveAnimationBuilder()(r->a, &out);
    else
    {
        Raw* p = peek<Raw>(reference, KRaw);
        if (p == nullptr) return InvalidHandle;
        if (p->a.num_tracks() != r->a.num_tracks()) return fail(Mismatch, __func__, "the pose has %d joints and the animation %d", p->a.num_tracks(), r->a.num_tracks());
        std::vector<om::Transform> pose((std::size_t)p->a.num_tracks());
        for (std::size_t j = 0; j < pose.size(); ++j) off::SampleTrack(p->a.tracks[j], 0, &pose[j]);
        done = off::AdditiveAnimationBuilder()(r->a, ozz::span<const om::Transform>(pose.data(), pose.size()), &out);
    }
    if (!done) return fail(InvalidArgument, __func__, "ozz could not make it additive");
    out.name = r->a.name;
    r->a = std::move(out);
    return ok();
}

double ozz_raw_build(double raw, double tolerance)
{
    GMOZ_RAW(0);
    if (!allFinite(tolerance) || tolerance < 0) { fail(InvalidArgument, __func__, "tolerance must be 0 or more"); return 0; }
    if (tolerance > 0 && r->skel == nullptr) { fail(Mismatch, __func__, "this raw animation has no skeleton (ozz_raw_set_skeleton)"); return 0; }
    const off::RawAnimation* from = &r->a;
    off::RawAnimation smaller;
    if (tolerance > 0)
    {
        off::AnimationOptimizer o;
        o.setting = {(float)tolerance, (float)tolerance * 100}; // ozz's own proportion: 1 mm, 10 cm from the joint
        if (!o(r->a, r->skel->sk, &smaller)) { fail(InvalidArgument, __func__, "the keys are not in order"); return 0; }
        from = &smaller;
    }
    off::AnimationBuilder builder;
    builder.iframe_interval = from->duration > 15 ? 10.0f : 0.0f; // long ones get points to jump to
    ozz::unique_ptr<oz::Animation> built = builder(*from);
    if (!built) { fail(InvalidArgument, __func__, "the keys are not in order"); return 0; }
    auto a = std::make_shared<Anim>();
    a->a = std::move(*built);
    a->motion = r->motion;
    a->up = r->up;
    return add(KAnimation, a);
}
