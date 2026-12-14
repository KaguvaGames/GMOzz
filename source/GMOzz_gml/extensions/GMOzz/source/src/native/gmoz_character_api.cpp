// The character functions GameMaker calls
#include "gmoz_character.h"

#include "ozz/animation/runtime/track_sampling_job.h"

using namespace gmoz;

#define GMOZ_CHAR(failed)                                                                                              \
    Character* c = peek<Character>(character, KCharacter);                                                             \
    if (c == nullptr) return failed
#define GMOZ_JOINT(j, failed)                                                                                          \
    if ((j) < 0 || (j) >= c->skel->count()) { fail(InvalidArgument, __func__, "joint %d: the skeleton has joints 0 to %d", (int)(j), c->skel->count() - 1); return failed; }
#define GMOZ_NOPARAM(name, failed) { fail(InvalidArgument, __func__, "there is no " name " %d to read or set here", (int)param); return failed; }

// ---------------------------------------------------------------------------------------------------------------------
// Characters
// ---------------------------------------------------------------------------------------------------------------------

double ozz_character_create(double skeleton, std::int32_t group)
{
    SkelP s = get<Skel>(skeleton, KSkeleton);
    if (s == nullptr) return 0;
    auto c = std::make_shared<Character>();
    c->skel = s;
    c->skelHandle = skeleton;
    c->group = group;
    c->handle = add(KCharacter, c);
    g_characters.push_back(c);
    return c->handle;
}

std::int32_t ozz_character_place(double character, double x, double y, double z, double yaw, double scale)
{
    GMOZ_CHAR(InvalidHandle);
    GMOZ_FINITE(x, y, z, yaw, scale);
    if (!(scale > 0)) return fail(InvalidArgument, __func__, "scale must be more than 0");
    c->x = x;
    c->y = y;
    c->z = z;
    c->yaw = yaw;
    c->scale = scale;
    unsolve(*c);
    return ok();
}

double ozz_character_get(double character, std::int32_t param)
{
    GMOZ_CHAR(0);
    switch (param)
    {
    case 0: return c->skelHandle;
    case 1: return c->group;
    case 2: return c->user;
    case 3: return c->visible;
    case 4: return c->speed;
    case 5: return c->x;
    case 6: return c->y;
    case 7: return c->z;
    case 8: return c->yaw;
    case 9: return c->scale;
    case 10: return c->rootMotion;
    case 11: return c->moved.x;
    case 12: return c->moved.y;
    case 13: return c->moved.z;
    case 14: return c->turnedYaw;
    case 15: return c->footWeight;
    case 16: solve(*c); return c->pelvis;
    case 17: return c->pelvisTime;
    case 18: return (double)c->layers.size();
    default: break;
    }
    GMOZ_NOPARAM("OzzCharacterParam", 0)
}

std::int32_t ozz_character_set(double character, std::int32_t param, double value)
{
    GMOZ_CHAR(InvalidHandle);
    GMOZ_FINITE(value);
    switch (param)
    {
    case 1: c->group = (int)value; break;
    case 2: c->user = value; break;
    case 3: c->visible = value > 0.5; break;
    case 4: c->speed = value; break;
    case 5: c->x = value; break;
    case 6: c->y = value; break;
    case 7: c->z = value; break;
    case 8: c->yaw = value; break;
    case 9:
        if (!(value > 0)) return fail(InvalidArgument, __func__, "scale must be more than 0");
        c->scale = value;
        break;
    case 10: c->rootMotion = value > 0.5; break;
    case 15: c->footWeight = std::clamp(value, 0.0, 1.0); break;
    case 17: c->pelvisTime = std::max(value, 0.0); break;
    default: GMOZ_NOPARAM("OzzCharacterParam", InvalidArgument)
    }
    unsolve(*c);
    return ok();
}

double ozz_character_curve(double character, std::string_view name)
{
    GMOZ_CHAR(0);
    double value = 0, above = 1;
    for (std::size_t l = c->layers.size(); l-- > 0;)
    {
        const Layer& y = c->layers[l];
        if (y.additive) continue;
        double cover = 0;
        for (const auto& p : y.playing)
            for (const Entry& e : p->entries)
            {
                const double w = p->weight * e.weight * y.weight;
                cover += w;
                const Curve* k = w > 0 ? e.anim->curve(name) : nullptr;
                if (k == nullptr) continue;
                float v = 0;
                oz::FloatTrackSamplingJob job;
                job.ratio = (float)p->phase;
                job.track = &k->track;
                job.result = &v;
                if (job.Run()) value += v * w * above;
            }
        above *= 1 - std::min(cover, 1.0);
    }
    return value;
}

std::int32_t ozz_character_turn_joint(double character, std::int32_t joint, double xrot, double yrot, double zrot)
{
    GMOZ_CHAR(InvalidHandle);
    GMOZ_JOINT(joint, InvalidArgument);
    GMOZ_FINITE(xrot, yrot, zrot);
    auto at = std::find_if(c->turns.begin(), c->turns.end(), [&](const Turn& t) { return t.joint >= joint; });
    const bool there = at != c->turns.end() && at->joint == joint;
    if (xrot == 0 && yrot == 0 && zrot == 0)
    {
        if (there) c->turns.erase(at);
    }
    else
    {
        // the same turn in model space
        const M4 turn = mul(inverse(c->skel->axes), mul(compose({{}, gmRotation(xrot, yrot, zrot), {1, 1, 1}}), c->skel->axes));
        const Turn t{joint, rotationOf(turn)};
        if (there) *at = t;
        else c->turns.insert(at, t);
    }
    c->isPosed = false;
    return ok();
}

std::int32_t ozz_on_event(const gm::wire::GMFunction& callback)
{
    g_callback = callback;
    return ok();
}

std::int32_t ozz_on_event_clear()
{
    g_callback.reset();
    return ok();
}

// ---------------------------------------------------------------------------------------------------------------------
// Playing
// ---------------------------------------------------------------------------------------------------------------------

static Layer* layerOf(Character& c, int layer, const char* who)
{
    if (layer < 0 || layer >= kLayers) { fail(InvalidArgument, who, "layer %d: layers go from 0 to %d", layer, kLayers - 1); return nullptr; }
    if (layer >= (int)c.layers.size()) c.layers.resize((std::size_t)layer + 1);
    return &c.layers[(std::size_t)layer];
}

static std::shared_ptr<Playback> start(Character& c, int layer, double fade, double speed, const char* who)
{
    if (!allFinite(fade, speed)) { fail(InvalidArgument, who, "a value is not a finite number"); return nullptr; }
    Layer* y = layerOf(c, layer, who);
    if (y == nullptr) return nullptr;
    if (y->playing.size() >= 8) // a new animation every few steps: the oldest one can hardly be seen by now
    {
        drop(y->playing.front()->handle);
        y->playing.erase(y->playing.begin());
    }
    auto p = std::make_shared<Playback>();
    p->owner = &c;
    p->layer = layer;
    p->fade = std::max(fade, 0.0);
    p->speed = speed;
    p->weight = p->fade > 0 ? 0 : 1;
    if (p->fade <= 0)
    {
        for (auto& old : y->playing) drop(old->handle);
        y->playing.clear();
    }
    y->playing.push_back(p);
    c.isPosed = false;
    return p;
}

static bool fits(const Character& c, const Anim& a, const char* who)
{
    if (a.a.num_tracks() == c.skel->count()) return true;
    fail(Mismatch, who, "the animation has %d joints and the skeleton of the character %d", a.a.num_tracks(), c.skel->count());
    return false;
}

static Entry entry(AnimP anim, double handle, double x, double y, double weight)
{
    Entry e;
    e.anim = std::move(anim);
    e.handle = handle;
    e.x = x;
    e.y = y;
    e.weight = weight;
    return e;
}

double ozz_play(double character, std::int32_t layer, double animation, double fade, bool loop, double speed)
{
    GMOZ_CHAR(0);
    AnimP a = get<Anim>(animation, KAnimation);
    if (a == nullptr || !fits(*c, *a, __func__)) return 0;
    auto p = start(*c, layer, fade, speed, __func__);
    if (p == nullptr) return 0;
    p->loop = loop;
    if (speed < 0) p->phase = 1;
    p->entries.push_back(entry(a, animation, 0, 0, 1));
    return p->handle = add(KPlayback, p);
}

double ozz_play_blend(double character, std::int32_t layer, double fade, double speed)
{
    GMOZ_CHAR(0);
    auto p = start(*c, layer, fade, speed, __func__);
    if (p == nullptr) return 0;
    p->blend = true;
    return p->handle = add(KPlayback, p);
}

#define GMOZ_PLAYBACK(failed)                                                                                          \
    Playback* p = peek<Playback>(playback, KPlayback);                                                                 \
    if (p == nullptr) return failed

std::int32_t ozz_blend_add(double playback, double animation, double x, double y)
{
    GMOZ_PLAYBACK(InvalidHandle);
    if (!p->blend) return fail(InvalidArgument, __func__, "this playback is not a blend space (ozz_play_blend)");
    GMOZ_FINITE(x, y);
    AnimP a = get<Anim>(animation, KAnimation);
    if (a == nullptr) return InvalidHandle;
    if (!fits(*p->owner, *a, __func__)) return Mismatch;
    if (p->entries.size() >= 32) return fail(InvalidArgument, __func__, "a blend space can have 32 animations");
    p->entries.push_back(entry(a, animation, x, y, 0));
    p->mix();
    p->owner->isPosed = false;
    return ok();
}

double ozz_playback_get(double playback, std::int32_t param)
{
    GMOZ_PLAYBACK(0);
    switch (param)
    {
    case 0: return p->phase * p->duration();
    case 1: return p->phase;
    case 2: return p->speed;
    case 3: return p->loop;
    case 4: return p->duration();
    case 5: return p->weight;
    case 6: return p->blendX;
    case 7: return p->blendY;
    case 8: return p->fadeOut;
    case 9: return p->ended;
    case 10: return p->main() != nullptr ? p->main()->handle : 0;
    case 11: return p->layer;
    case 12: return p->owner->handle;
    default: break;
    }
    GMOZ_NOPARAM("OzzPlaybackParam", 0)
}

std::int32_t ozz_playback_set(double playback, std::int32_t param, double value)
{
    GMOZ_PLAYBACK(InvalidHandle);
    GMOZ_FINITE(value);
    switch (param)
    {
    case 0:
    case 1:
    {
        const double d = p->duration(), f = param == 1 ? value : d > 0 ? value / d : 0;
        p->phase = p->loop && (f < 0 || f > 1) ? f - std::floor(f) : std::clamp(f, 0.0, 1.0);
        p->ended = false;
        p->fresh = true;
        break;
    }
    case 2: p->speed = value; break;
    case 3: p->loop = value > 0.5; break;
    case 6: p->blendX = value; p->mix(); break;
    case 7: p->blendY = value; p->mix(); break;
    case 8: p->fadeOut = std::max(value, 0.0); break;
    default: GMOZ_NOPARAM("OzzPlaybackParam", InvalidArgument)
    }
    p->owner->isPosed = false;
    return ok();
}

double ozz_layer_get(double character, std::int32_t layer, std::int32_t param)
{
    GMOZ_CHAR(0);
    const Layer* y = layerOf(*c, layer, __func__);
    if (y == nullptr) return 0;
    switch (param)
    {
    case 0: return y->weight;
    case 1: return y->additive;
    case 2: return y->maskHandle;
    case 3: return (double)y->playing.size();
    default: break;
    }
    GMOZ_NOPARAM("OzzLayerParam", 0)
}

std::int32_t ozz_layer_set(double character, std::int32_t layer, std::int32_t param, double value)
{
    GMOZ_CHAR(InvalidHandle);
    GMOZ_FINITE(value);
    Layer* y = layerOf(*c, layer, __func__);
    if (y == nullptr) return InvalidArgument;
    switch (param)
    {
    case 0:
        y->weight = y->target = std::clamp(value, 0.0, 1.0);
        y->rate = 0;
        break;
    case 1: y->additive = value > 0.5; break;
    case 2:
    {
        std::shared_ptr<Mask> m = value == 0 ? nullptr : get<Mask>(value, KMask);
        if (value != 0 && m == nullptr) return InvalidHandle;
        if (m != nullptr && m->skel->count() != c->skel->count()) return fail(Mismatch, __func__, "the mask was made for another skeleton");
        y->mask = m;
        y->maskHandle = value;
        break;
    }
    default: GMOZ_NOPARAM("OzzLayerParam", InvalidArgument)
    }
    c->isPosed = false;
    return ok();
}

std::int32_t ozz_layer_fade(double character, std::int32_t layer, double weight, double seconds)
{
    GMOZ_CHAR(InvalidHandle);
    GMOZ_FINITE(weight, seconds);
    Layer* y = layerOf(*c, layer, __func__);
    if (y == nullptr) return InvalidArgument;
    y->target = std::clamp(weight, 0.0, 1.0);
    y->rate = seconds > 0 ? (y->target - y->weight) / seconds : 0;
    if (seconds <= 0) y->weight = y->target;
    c->isPosed = false;
    return ok();
}

std::int32_t ozz_layer_stop(double character, std::int32_t layer, double fade)
{
    GMOZ_CHAR(InvalidHandle);
    GMOZ_FINITE(fade);
    Layer* y = layerOf(*c, layer, __func__);
    if (y == nullptr) return InvalidArgument;
    if (fade <= 0)
    {
        for (auto& p : y->playing) drop(p->handle);
        y->playing.clear();
        c->isPosed = false;
        return ok();
    }
    for (auto& p : y->playing)
        if (p->stop < 0) p->stop = fade;
    return ok();
}

std::int32_t ozz_update(std::int32_t group, double seconds)
{
    GMOZ_FINITE(seconds);
    if (seconds < 0) return fail(InvalidArgument, __func__, "seconds is less than 0");
    const double t0 = now();
    for (const auto& c : g_characters)
        if (group == -1 || c->group == group) advance(*c, seconds);
    const std::vector<Character*> v = members(group);
    parallel((int)v.size(), [&](int i) { animate(*v[(std::size_t)i]); });
    g_posed = (int)v.size();
    g_updateMs = now() - t0;
    return ok();
}

// ---------------------------------------------------------------------------------------------------------------------
// IK
// ---------------------------------------------------------------------------------------------------------------------

static bool chained(const Character& c, int start, int mid, int end, const char* who)
{
    auto above = [&](int top, int j) {
        for (j = c.skel->parent(j); j >= 0; j = c.skel->parent(j))
            if (j == top) return true;
        return false;
    };
    if (above(start, mid) && above(mid, end)) return true;
    fail(InvalidArgument, who, "%s, %s and %s are not one below the other", c.skel->name(start), c.skel->name(mid), c.skel->name(end));
    return false;
}

double ozz_ik_create(double character, std::int32_t start, std::int32_t middle, std::int32_t finish)
{
    GMOZ_CHAR(0);
    GMOZ_JOINT(start, 0);
    GMOZ_JOINT(middle, 0);
    GMOZ_JOINT(finish, 0);
    if (!chained(*c, start, middle, finish, __func__)) return 0;
    auto k = std::make_shared<Ik>();
    k->owner = c;
    k->start = start;
    k->mid = middle;
    k->end = finish;
    c->iks.push_back(k);
    c->isPosed = false;
    return k->handle = add(KIk, k);
}

#define GMOZ_IK(failed)                                                                                                \
    Ik* k = peek<Ik>(ik, KIk);                                                                                         \
    if (k == nullptr) return failed

std::int32_t ozz_ik_target(double ik, double x, double y, double z, double weight)
{
    GMOZ_IK(InvalidHandle);
    GMOZ_FINITE(x, y, z, weight);
    k->target = {x, y, z};
    k->weight = std::clamp(weight, 0.0, 1.0);
    k->active = true;
    unsolve(*k->owner);
    return ok();
}

std::int32_t ozz_ik_pole(double ik, double x, double y, double z)
{
    GMOZ_IK(InvalidHandle);
    GMOZ_FINITE(x, y, z);
    k->pole = {x, y, z};
    unsolve(*k->owner);
    return ok();
}

double ozz_ik_get(double ik, std::int32_t param)
{
    GMOZ_IK(0);
    if (param >= 3 && param <= 6) solve(*k->owner);
    switch (param)
    {
    case 0: return k->weight;
    case 1: return k->soften;
    case 2: return k->twist;
    case 3: return k->active && k->reached;
    case 4: return k->axis.x;
    case 5: return k->axis.y;
    case 6: return k->axis.z;
    default: break;
    }
    GMOZ_NOPARAM("OzzIkParam", 0)
}

std::int32_t ozz_ik_set(double ik, std::int32_t param, double value)
{
    GMOZ_IK(InvalidHandle);
    GMOZ_FINITE(value);
    switch (param)
    {
    case 0: k->weight = std::clamp(value, 0.0, 1.0); break;
    case 1: k->soften = std::clamp(value, 0.0, 1.0); break;
    case 2: k->twist = value; break;
    case 4: k->axis.x = value; break;
    case 5: k->axis.y = value; break;
    case 6: k->axis.z = value; break;
    default: GMOZ_NOPARAM("OzzIkParam", InvalidArgument)
    }
    if (param >= 4) k->axisKnown = length(k->axis) > 1e-9;
    unsolve(*k->owner);
    return ok();
}

double ozz_aim_create(double character, std::int32_t joint, std::int32_t chain)
{
    GMOZ_CHAR(0);
    GMOZ_JOINT(joint, 0);
    auto a = std::make_shared<Aim>();
    a->owner = c;
    a->forward = c->skel->facing;
    for (int j = joint, n = std::max(chain, 0); j >= 0 && n >= 0; j = c->skel->parent(j), --n) a->joints.push_back(j);
    c->aims.push_back(a);
    c->isPosed = false;
    return a->handle = add(KAim, a);
}

#define GMOZ_AIM(failed)                                                                                               \
    Aim* a = peek<Aim>(aim, KAim);                                                                                     \
    if (a == nullptr) return failed

std::int32_t ozz_aim_target(double aim, double x, double y, double z, double weight)
{
    GMOZ_AIM(InvalidHandle);
    GMOZ_FINITE(x, y, z, weight);
    a->target = {x, y, z};
    a->weight = std::clamp(weight, 0.0, 1.0);
    a->active = true;
    unsolve(*a->owner);
    return ok();
}

double ozz_aim_get(double aim, std::int32_t param)
{
    GMOZ_AIM(0);
    if (param >= 10) solve(*a->owner);
    switch (param)
    {
    case 0: return a->weight;
    case 1: return a->maxAngle;
    case 2: return a->time;
    case 3: return a->chainWeight;
    case 4: return a->forward.x;
    case 5: return a->forward.y;
    case 6: return a->forward.z;
    case 7: return a->offset.x;
    case 8: return a->offset.y;
    case 9: return a->offset.z;
    case 10: return a->active && a->reached && a->angle <= a->maxAngle;
    case 11: return a->angle;
    default: break;
    }
    GMOZ_NOPARAM("OzzAimParam", 0)
}

std::int32_t ozz_aim_set(double aim, std::int32_t param, double value)
{
    GMOZ_AIM(InvalidHandle);
    GMOZ_FINITE(value);
    switch (param)
    {
    case 0: a->weight = std::clamp(value, 0.0, 1.0); break;
    case 1: a->maxAngle = std::clamp(value, 0.0, 179.0); break;
    case 2: a->time = std::max(value, 0.0); break;
    case 3: a->chainWeight = std::clamp(value, 0.0, 1.0); break;
    case 4: a->forward.x = value; break;
    case 5: a->forward.y = value; break;
    case 6: a->forward.z = value; break;
    case 7: a->offset.x = value; break;
    case 8: a->offset.y = value; break;
    case 9: a->offset.z = value; break;
    default: GMOZ_NOPARAM("OzzAimParam", InvalidArgument)
    }
    unsolve(*a->owner);
    return ok();
}

double ozz_foot_create(double character, std::int32_t hip, std::int32_t knee, std::int32_t ankle)
{
    GMOZ_CHAR(0);
    GMOZ_JOINT(hip, 0);
    GMOZ_JOINT(knee, 0);
    GMOZ_JOINT(ankle, 0);
    if (!chained(*c, hip, knee, ankle, __func__)) return 0;
    auto f = std::make_shared<Foot>();
    f->owner = c;
    f->leg.owner = c;
    f->leg.start = hip;
    f->leg.mid = knee;
    f->leg.end = ankle;
    f->height = std::max(0.0, dot(positionOf(c->skel->rest[(std::size_t)ankle]), upOf(c->skel->from)));
    f->normal = f->smoothNormal = upOf(c->skel->to);
    c->feet.push_back(f);
    c->isPosed = false;
    return f->handle = add(KFoot, f);
}

static int ground(Foot& f, double z, V3 n, const char* who)
{
    if (!allFinite(z, n.x, n.y, n.z)) return fail(InvalidArgument, who, "a value is not a finite number");
    const V3 up = upOf(f.owner->skel->to);
    n = normalized(n, up);
    if (dot(n, up) < 0.05) n = up; // a wall or a ceiling is no ground to stand on
    f.ground = z;
    f.normal = n;
    f.grounded = true;
    unsolve(*f.owner);
    return Ok;
}

static void footPlace(Foot& f, V3& ankle, double& lift)
{
    Character& c = *f.owner;
    if (!c.isPosed) animate(c);
    const V3 up = upOf(c.skel->to);
    ankle = point(worldMatrix(c), f.ankle);
    lift = dot(ankle - V3{c.x, c.y, c.z}, up) - f.height * c.units();
}

#define GMOZ_FOOT(failed)                                                                                              \
    Foot* f = peek<Foot>(foot, KFoot);                                                                                 \
    if (f == nullptr) return failed

std::int32_t ozz_foot_ground(double foot, double z, double normal_x, double normal_y, double normal_z)
{
    GMOZ_FOOT(InvalidHandle);
    return ground(*f, z, {normal_x, normal_y, normal_z}, __func__) == Ok ? ok() : (int)InvalidArgument;
}

double ozz_foot_get(double foot, std::int32_t param)
{
    GMOZ_FOOT(0);
    V3 ankle;
    double lift = 0;
    if (param >= 4 && param <= 7) footPlace(*f, ankle, lift);
    switch (param)
    {
    case 0: return f->weight;
    case 1: return f->height * f->owner->units();
    case 2: return f->align;
    case 3: return f->time;
    case 4: return ankle.x;
    case 5: return ankle.y;
    case 6: return ankle.z;
    case 7: return lift;
    case 8: solve(*f->owner); return f->grounded && f->leg.reached;
    default: break;
    }
    GMOZ_NOPARAM("OzzFootParam", 0)
}

std::int32_t ozz_foot_set(double foot, std::int32_t param, double value)
{
    GMOZ_FOOT(InvalidHandle);
    GMOZ_FINITE(value);
    switch (param)
    {
    case 0: f->weight = std::clamp(value, 0.0, 1.0); break;
    case 1: f->height = value / f->owner->units(); break;
    case 2: f->align = std::clamp(value, 0.0, 1.0); break;
    case 3: f->time = std::max(value, 0.0); break;
    default: GMOZ_NOPARAM("OzzFootParam", InvalidArgument)
    }
    unsolve(*f->owner);
    return ok();
}

std::int32_t ozz_feet_read(std::int32_t group, GMBuffer buffer, std::int32_t offset)
{
    struct Record
    {
        double foot;
        float x, y, z, lift;
    };
    static_assert(sizeof(Record) == 24, "foot records are 24 bytes");
    ok();
    std::vector<Record> v;
    for (Character* c : members(group))
        for (auto& f : c->feet)
        {
            V3 a;
            double lift;
            footPlace(*f, a, lift);
            v.push_back({f->handle, (float)a.x, (float)a.y, (float)a.z, (float)lift});
        }
    std::uint8_t* out = room(buffer, offset, v.size() * sizeof(Record), __func__);
    if (out == nullptr) return 0;
    if (!v.empty()) std::memcpy(out, v.data(), v.size() * sizeof(Record));
    written(out, v.size() * sizeof(Record));
    return (int)v.size();
}

std::int32_t ozz_feet_ground(std::int32_t group, GMBuffer buffer, std::int32_t offset)
{
    ok();
    std::vector<Foot*> v;
    for (Character* c : members(group))
        for (auto& f : c->feet) v.push_back(f.get());
    const std::uint8_t* p = input(buffer, offset, v.size() * 16, __func__);
    if (p == nullptr) return 0;
    for (std::size_t i = 0; i < v.size(); ++i)
        if (ground(*v[i], fetch<float>(p, i * 4), {fetch<float>(p, i * 4 + 1), fetch<float>(p, i * 4 + 2), fetch<float>(p, i * 4 + 3)}, __func__) != Ok) return (int)i;
    return (int)v.size();
}

// ---------------------------------------------------------------------------------------------------------------------
// Reading
// ---------------------------------------------------------------------------------------------------------------------

gm_structs::OzzVec3 ozz_joint_position(double character, std::int32_t joint)
{
    GMOZ_CHAR({});
    GMOZ_JOINT(joint, {});
    solve(*c);
    const V3 p = point(worldMatrix(*c), positionOf(c->models[(std::size_t)joint]));
    return {p.x, p.y, p.z};
}

std::int32_t ozz_joint_write(double character, std::int32_t joint, GMBuffer buffer, std::int32_t offset)
{
    GMOZ_CHAR(0);
    GMOZ_JOINT(joint, 0);
    std::uint8_t* out = room(buffer, offset, 64, __func__);
    if (out == nullptr) return 0;
    solve(*c);
    putMatrix(out, simdMatrix(worldMatrix(*c)) * c->models[(std::size_t)joint]);
    written(out, 64);
    return 64;
}

std::int32_t ozz_joints_write(double character, std::int32_t space, GMBuffer buffer, std::int32_t offset)
{
    GMOZ_CHAR(0);
    const std::size_t n = (std::size_t)c->skel->count();
    std::uint8_t* out = room(buffer, offset, n * 64, __func__);
    if (out == nullptr) return 0;
    solve(*c);
    const om::Float4x4 w = simdMatrix(space == 1 ? c->skel->axes : worldMatrix(*c));
    for (std::size_t j = 0; j < n; ++j) putMatrix(out + j * 64, w * c->models[j]);
    written(out, n * 64);
    return (int)n;
}

std::int32_t ozz_group_joint_write(std::int32_t group, std::int32_t joint, GMBuffer buffer, std::int32_t offset)
{
    ok();
    const std::vector<Character*> v = members(group);
    for (const Character* c : v) GMOZ_JOINT(joint, 0);
    std::uint8_t* out = room(buffer, offset, v.size() * 64, __func__);
    if (out == nullptr) return 0;
    parallel((int)v.size(), [&](int i) {
        Character& c = *v[(std::size_t)i];
        solve(c);
        putMatrix(out + (std::size_t)i * 64, simdMatrix(worldMatrix(c)) * c.models[(std::size_t)joint]);
    });
    written(out, v.size() * 64);
    return (int)v.size();
}

std::int32_t ozz_pose_write(double character, GMBuffer buffer, std::int32_t offset)
{
    GMOZ_CHAR(0);
    std::vector<float> f((std::size_t)c->skel->count() * 10);
    std::uint8_t* out = room(buffer, offset, f.size() * 4, __func__);
    if (out == nullptr) return 0;
    solve(*c);
    soaWrite(c->locals().data(), c->skel->count(), f.data());
    std::memcpy(out, f.data(), f.size() * 4);
    written(out, f.size() * 4);
    return c->skel->count();
}

static void writeSkin(Character& c, const Skin& k, int layout, bool model, std::uint8_t* out)
{
    solve(c);
    const om::Float4x4 w = simdMatrix(model ? c.skel->axes : worldMatrix(c));
    const std::size_t n = k.joints.size();
    for (std::size_t i = 0; i < n; ++i)
    {
        const om::Float4x4 m = w * (c.models[(std::size_t)k.joints[i]] * k.inverseBind[i]);
        if (layout == 1) { putMatrix(out + i * 64, m); continue; }
        om::SimdFloat4 rows[4];
        om::Transpose4x4(m.cols, rows);
        for (std::size_t r = 0; r < 3; ++r) om::StorePtrU(rows[r], (float*)(out + i * 48 + r * 16));
    }
}

std::int32_t ozz_character_write_skin(double character, double skin, std::int32_t layout, std::int32_t space, GMBuffer buffer, std::int32_t offset)
{
    GMOZ_CHAR(0);
    Skin* k = peek<Skin>(skin, KSkin);
    if (k == nullptr) return 0;
    if (k->skel != c->skel) { fail(Mismatch, __func__, "the character has another skeleton than the skin"); return 0; }
    if (layout < 0 || layout > 1) { fail(InvalidArgument, __func__, "layout is an OzzLayout"); return 0; }
    const std::size_t bytes = k->joints.size() * (layout == 1 ? 64 : 48);
    std::uint8_t* out = room(buffer, offset, bytes, __func__);
    if (out == nullptr) return 0;
    writeSkin(*c, *k, layout, space == 1, out);
    written(out, bytes);
    return (int)bytes;
}

std::int32_t ozz_write_skins(std::int32_t group, double skin, std::int32_t layout, GMBuffer buffer, std::int32_t offset)
{
    Skin* k = peek<Skin>(skin, KSkin);
    if (k == nullptr) return 0;
    if (layout < 0 || layout > 1) { fail(InvalidArgument, __func__, "layout is an OzzLayout"); return 0; }
    const double t0 = now();
    const std::vector<Character*> v = members(group, k->skel.get());
    const std::size_t bytes = k->joints.size() * (layout == 1 ? 64 : 48);
    std::uint8_t* out = room(buffer, offset, bytes * v.size(), __func__);
    if (out == nullptr) return 0;
    parallel((int)v.size(), [&](int i) { writeSkin(*v[(std::size_t)i], *k, layout, false, out + (std::size_t)i * bytes); });
    written(out, bytes * v.size());
    g_writeMs = now() - t0;
    return (int)v.size();
}

std::int32_t ozz_group_count(std::int32_t group)
{
    ok();
    return (int)members(group).size();
}

gm_structs::OzzBox ozz_character_bounds(double character)
{
    GMOZ_CHAR({});
    solve(*c);
    const M4 w = worldMatrix(*c);
    V3 a{1e300, 1e300, 1e300}, b{-1e300, -1e300, -1e300};
    for (const om::Float4x4& m : c->models)
    {
        const V3 p = point(w, positionOf(m));
        a = {std::min(a.x, p.x), std::min(a.y, p.y), std::min(a.z, p.z)};
        b = {std::max(b.x, p.x), std::max(b.y, p.y), std::max(b.z, p.z)};
    }
    return {a.x, a.y, a.z, b.x, b.y, b.z};
}
