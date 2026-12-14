// Errors, handles, maths, threads
#include "gmoz_common.h"

#include <atomic>
#include <chrono>
#include <cstdarg>
#include <cstdio>
#ifndef __EMSCRIPTEN__
#include <condition_variable>
#include <mutex>
#include <thread>
#endif

namespace gmoz
{

// ---------------------------------------------------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------------------------------------------------

static int s_code = Ok;
static std::string s_text;

int ok()
{
    s_code = Ok;
    return Ok;
}

int fail(int code, const char* who, const char* format, ...)
{
    char text[512];
    va_list args;
    va_start(args, format);
    std::vsnprintf(text, sizeof(text), format, args);
    va_end(args);
    s_code = code;
    s_text = who != nullptr ? std::string(who) + ": " + text : std::string(text);
    return code;
}

// ---------------------------------------------------------------------------------------------------------------------
// Handles
// ---------------------------------------------------------------------------------------------------------------------

struct Slot
{
    std::shared_ptr<void> thing;
    std::uint32_t gen = 0;
    int kind = KNone;
};
static std::vector<Slot> s_slots;
static std::vector<std::uint32_t> s_free;
static int s_alive = 0;
constexpr std::uint32_t kGenMask = (1u << 21) - 1;

static bool unpack(double handle, std::uint64_t& bits)
{
    if (!(handle >= 1.0 && handle < 9007199254740992.0)) return false;
    bits = (std::uint64_t)handle;
    return (double)bits == handle;
}

double add(Kind kind, std::shared_ptr<void> thing)
{
    std::uint32_t i;
    if (!s_free.empty()) { i = s_free.back(); s_free.pop_back(); }
    else { i = (std::uint32_t)s_slots.size(); s_slots.emplace_back(); }
    Slot& s = s_slots[i];
    s.thing = std::move(thing);
    s.kind = kind;
    ++s_alive;
    ok();
    return (double)((std::uint64_t)kind | (std::uint64_t)(s.gen & kGenMask) << 4 | (std::uint64_t)i << 25);
}

static Slot* slotOf(double handle)
{
    std::uint64_t bits;
    if (!unpack(handle, bits)) return nullptr;
    const std::uint64_t i = bits >> 25;
    if (i >= s_slots.size()) return nullptr;
    Slot& s = s_slots[(std::size_t)i];
    return s.thing != nullptr && s.kind == (int)(bits & 15) && (s.gen & kGenMask) == (std::uint32_t)(bits >> 4 & kGenMask) ? &s : nullptr;
}

void drop(double handle)
{
    Slot* s = slotOf(handle);
    if (s == nullptr) return;
    std::shared_ptr<void> last = std::move(s->thing); // its destructor may drop more handles
    s->thing = nullptr;
    s->kind = KNone;
    ++s->gen;
    --s_alive;
    s_free.push_back((std::uint32_t)(s - s_slots.data()));
}

int kindOf(double handle)
{
    std::uint64_t bits;
    return unpack(handle, bits) && (bits & 15) <= KFoot ? (int)(bits & 15) : (int)KNone;
}

std::shared_ptr<void>* find(double handle, Kind wanted)
{
    Slot* s = slotOf(handle);
    if (s != nullptr && s->kind == wanted) { s_code = Ok; return &s->thing; }
    static const char* const names[] = {"nothing", "skeleton", "animation", "raw animation", "mesh", "skin", "mask", "glTF file", "skeleton builder",
                                        "character", "playback", "two-bone IK", "aim IK", "foot"};
    const int kind = kindOf(handle);
    if (handle == 0.0) fail(InvalidHandle, nullptr, "0 is not a %s: making it failed, or the variable was never set", names[wanted]);
    else if (kind == wanted) fail(InvalidHandle, nullptr, "this %s does not exist any more", names[wanted]);
    else if (kind != KNone) fail(InvalidHandle, nullptr, "this is the handle of a %s, not of a %s", names[kind], names[wanted]);
    else fail(InvalidHandle, nullptr, "%g is not the handle of a %s", handle, names[wanted]);
    return nullptr;
}

int alive() { return s_alive; }

void dropAll()
{
    for (std::size_t i = 0; i < s_slots.size(); ++i)
    {
        Slot& s = s_slots[i];
        if (s.thing == nullptr) continue;
        std::shared_ptr<void> last = std::move(s.thing);
        s.thing = nullptr;
        s.kind = KNone;
        ++s.gen;
        --s_alive;
        s_free.push_back((std::uint32_t)i);
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Buffers
// ---------------------------------------------------------------------------------------------------------------------

std::uint8_t* room(const GMBuffer& b, int offset, std::uint64_t bytes, const char* who)
{
    if (b.data() == nullptr || offset < 0 || (std::uint64_t)offset > b.length())
    {
        fail(InvalidArgument, who, "offset %d is outside the buffer (%llu bytes)", offset, (unsigned long long)b.length());
        return nullptr;
    }
    if (bytes > b.length() - (std::uint64_t)offset)
    {
        fail(BufferTooSmall, who, "the buffer needs %llu bytes after the offset and has %llu", (unsigned long long)bytes, (unsigned long long)(b.length() - (std::uint64_t)offset));
        return nullptr;
    }
    return (std::uint8_t*)b.data() + offset;
}

const std::uint8_t* input(const GMBuffer& b, int offset, std::uint64_t bytes, const char* who)
{
    const std::uint8_t* p = room(b, offset, bytes, who);
    if (p != nullptr) reading(p, (std::size_t)bytes);
    return p;
}

// ---------------------------------------------------------------------------------------------------------------------
// Maths
// ---------------------------------------------------------------------------------------------------------------------

Q4 axisAngle(V3 axis, double radians)
{
    const double s = std::sin(radians / 2);
    return {axis.x * s, axis.y * s, axis.z * s, std::cos(radians / 2)};
}

Q4 fromTo(V3 a, V3 b)
{
    const double d = dot(a, b);
    if (d < -0.999999)
    {
        const V3 other = std::fabs(a.x) < 0.9 ? V3{1, 0, 0} : V3{0, 1, 0};
        return axisAngle(normalized(cross(a, other)), kPi);
    }
    const V3 c = cross(a, b);
    return normalized(Q4{c.x, c.y, c.z, 1 + d});
}

Q4 gmRotation(double xrot, double yrot, double zrot)
{
    // matrix_build turns around y first, then x, then z. Its positive angles are those of image_angle
    const double r = -kPi / 180;
    const Q4 y = axisAngle({0, 1, 0}, yrot * r), x = axisAngle({1, 0, 0}, xrot * r), z = axisAngle({0, 0, 1}, zrot * r);
    return z * x * y;
}

M4 mul(const M4& a, const M4& b)
{
    M4 o;
    for (int c = 0; c < 4; ++c)
        for (int r = 0; r < 4; ++r)
            o.m[c * 4 + r] = a.m[r] * b.m[c * 4] + a.m[4 + r] * b.m[c * 4 + 1] + a.m[8 + r] * b.m[c * 4 + 2] + a.m[12 + r] * b.m[c * 4 + 3];
    return o;
}

double det3(const M4& a)
{
    return dot({a.m[0], a.m[1], a.m[2]}, cross({a.m[4], a.m[5], a.m[6]}, {a.m[8], a.m[9], a.m[10]}));
}

M4 inverse(const M4& a)
{
    const V3 x{a.m[0], a.m[1], a.m[2]}, y{a.m[4], a.m[5], a.m[6]}, z{a.m[8], a.m[9], a.m[10]}, t{a.m[12], a.m[13], a.m[14]};
    const double d = det3(a), k = std::fabs(d) > 1e-300 ? 1 / d : 0;
    const V3 r0 = cross(y, z) * k, r1 = cross(z, x) * k, r2 = cross(x, y) * k; // rows
    M4 o;
    o.m[0] = r0.x; o.m[4] = r0.y; o.m[8] = r0.z; o.m[12] = -dot(r0, t);
    o.m[1] = r1.x; o.m[5] = r1.y; o.m[9] = r1.z; o.m[13] = -dot(r1, t);
    o.m[2] = r2.x; o.m[6] = r2.y; o.m[10] = r2.z; o.m[14] = -dot(r2, t);
    return o;
}

M4 compose(const Trs& t)
{
    const V3 x = rotate(t.r, {1, 0, 0}) * t.s.x, y = rotate(t.r, {0, 1, 0}) * t.s.y, z = rotate(t.r, {0, 0, 1}) * t.s.z;
    M4 o;
    o.m[0] = x.x; o.m[1] = x.y; o.m[2] = x.z;
    o.m[4] = y.x; o.m[5] = y.y; o.m[6] = y.z;
    o.m[8] = z.x; o.m[9] = z.y; o.m[10] = z.z;
    o.m[12] = t.t.x; o.m[13] = t.t.y; o.m[14] = t.t.z;
    return o;
}

static Q4 quaternionOf(V3 x, V3 y, V3 z) // the columns of a rotation
{
    const double tr = x.x + y.y + z.z;
    Q4 q;
    if (tr > 0) { const double s = std::sqrt(tr + 1) * 2; q = {(y.z - z.y) / s, (z.x - x.z) / s, (x.y - y.x) / s, s / 4}; }
    else if (x.x > y.y && x.x > z.z) { const double s = std::sqrt(1 + x.x - y.y - z.z) * 2; q = {s / 4, (y.x + x.y) / s, (z.x + x.z) / s, (y.z - z.y) / s}; }
    else if (y.y > z.z) { const double s = std::sqrt(1 + y.y - x.x - z.z) * 2; q = {(y.x + x.y) / s, s / 4, (z.y + y.z) / s, (z.x - x.z) / s}; }
    else { const double s = std::sqrt(1 + z.z - x.x - y.y) * 2; q = {(z.x + x.z) / s, (z.y + y.z) / s, s / 4, (x.y - y.x) / s}; }
    return normalized(q);
}

bool decompose(const M4& a, Trs& out)
{
    V3 x{a.m[0], a.m[1], a.m[2]}, y{a.m[4], a.m[5], a.m[6]}, z{a.m[8], a.m[9], a.m[10]};
    out.t = {a.m[12], a.m[13], a.m[14]};
    out.s = {length(x), length(y), length(z)};
    if (det3(a) < 0) { out.s.x = -out.s.x; x = x * -1; }
    const bool whole = std::fabs(out.s.x) > 1e-12 && out.s.y > 1e-12 && out.s.z > 1e-12;
    // the nearest simple rotation: x as it is, y made square to it
    x = normalized(x, {1, 0, 0});
    y = normalized(y - x * dot(x, y), std::fabs(x.y) < 0.9 ? normalized(V3{0, 1, 0} - x * x.y) : normalized(V3{0, 0, 1} - x * x.z));
    out.r = quaternionOf(x, y, cross(x, y));
    return whole;
}

Q4 rotationOf(const M4& a)
{
    Trs t;
    decompose(a, t);
    return t.r;
}

om::Float4x4 simdMatrix(const M4& a)
{
    om::Float4x4 o;
    for (int c = 0; c < 4; ++c) o.cols[c] = simd::Load((float)a.m[c * 4], (float)a.m[c * 4 + 1], (float)a.m[c * 4 + 2], (float)a.m[c * 4 + 3]);
    return o;
}

M4 plainMatrix(const om::Float4x4& a)
{
    float f[16];
    for (int c = 0; c < 4; ++c) om::StorePtrU(a.cols[c], f + c * 4);
    M4 o;
    for (int i = 0; i < 16; ++i) o.m[i] = f[i];
    return o;
}

static void lanes(const om::SoaTransform& t, float (&f)[10][4])
{
    const om::SimdFloat4 v[10] = {t.translation.x, t.translation.y, t.translation.z, t.rotation.x, t.rotation.y, t.rotation.z, t.rotation.w, t.scale.x, t.scale.y, t.scale.z};
    for (int i = 0; i < 10; ++i) om::StorePtrU(v[i], f[i]);
}

om::Transform soaGet(const om::SoaTransform& t, int lane)
{
    float f[10][4];
    lanes(t, f);
    return {{f[0][lane], f[1][lane], f[2][lane]}, {f[3][lane], f[4][lane], f[5][lane], f[6][lane]}, {f[7][lane], f[8][lane], f[9][lane]}};
}

void soaWrite(const om::SoaTransform* pose, int joints, float* out)
{
    for (int j = 0; j < joints; j += 4)
    {
        float f[10][4];
        lanes(pose[j / 4], f);
        for (int lane = 0; lane < 4 && j + lane < joints; ++lane)
            for (int i = 0; i < 10; ++i) *out++ = f[i][lane];
    }
}

M4 axesToGltf(int axes)
{
    // the inverse of each conversion: glTF (x, y, z) is (x, y, -z), (x, z, y) or (x, -z, y) in the other three
    M4 o;
    if (axes == 1) o.m[10] = -1;
    else if (axes == 2) { o.m[5] = 0; o.m[6] = 1; o.m[9] = 1; o.m[10] = 0; }
    else if (axes == 3) { o.m[5] = 0; o.m[6] = -1; o.m[9] = 1; o.m[10] = 0; }
    return o;
}
V3 upOf(int axes) { return axes >= 2 ? V3{0, 0, 1} : V3{0, 1, 0}; }
V3 forwardOf(int axes)
{
    switch (axes)
    {
    case 0: return {0, 0, 1};
    case 1: return {0, 0, -1};
    case 2: return {0, 1, 0};
    default: return {0, -1, 0};
    }
}

double now() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

// ---------------------------------------------------------------------------------------------------------------------
// Threads: the game thread takes part, the others wait for work
// ---------------------------------------------------------------------------------------------------------------------

#ifdef __EMSCRIPTEN__
int threads() { return 1; }
void setThreads(int) {}
void parallel(int count, const std::function<void(int)>& work) { for (int i = 0; i < count; ++i) work(i); }
#else
namespace
{
struct Pool
{
    std::vector<std::thread> workers;
    std::mutex lock;
    std::condition_variable wake, done;
    const std::function<void(int)>* work = nullptr;
    std::atomic<int> next{0};
    int count = 0, running = 0;
    std::uint64_t round = 0;
    bool quit = false;

    void take()
    {
        constexpr int kBlock = 8; // characters at a time
        for (int i; (i = next.fetch_add(kBlock)) < count;)
            for (int k = i; k < std::min(i + kBlock, count); ++k) (*work)(k);
    }
    void run()
    {
        std::uint64_t seen = 0;
        std::unique_lock<std::mutex> l(lock);
        for (;;)
        {
            wake.wait(l, [&] { return quit || round != seen; });
            if (quit) return;
            seen = round;
            l.unlock();
            take();
            l.lock();
            if (--running == 0) done.notify_one();
        }
    }
    void resize(int n)
    {
        if ((int)workers.size() == n) return;
        {
            std::lock_guard<std::mutex> l(lock);
            quit = true;
        }
        wake.notify_all();
        for (std::thread& t : workers) t.join();
        workers.clear();
        quit = false;
        round = 0;
        for (int i = 0; i < n; ++i) workers.emplace_back([this] { run(); });
    }
};
Pool* s_pool = nullptr;
} // namespace

int threads() { return s_pool == nullptr ? 1 : (int)s_pool->workers.size() + 1; }

void setThreads(int count)
{
    if (count <= 1)
    {
        if (s_pool != nullptr) { s_pool->resize(0); delete s_pool; s_pool = nullptr; }
        return;
    }
    if (s_pool == nullptr) s_pool = new Pool;
    s_pool->resize(count - 1);
}

void parallel(int count, const std::function<void(int)>& work)
{
    if (s_pool == nullptr || count < 16)
    {
        for (int i = 0; i < count; ++i) work(i);
        return;
    }
    {
        std::lock_guard<std::mutex> l(s_pool->lock);
        s_pool->work = &work;
        s_pool->count = count;
        s_pool->next = 0;
        s_pool->running = (int)s_pool->workers.size();
        ++s_pool->round;
    }
    s_pool->wake.notify_all();
    s_pool->take();
    std::unique_lock<std::mutex> l(s_pool->lock);
    s_pool->done.wait(l, [] { return s_pool->running == 0; });
}
#endif

} // namespace gmoz

using namespace gmoz;

std::string ozz_get_version() { return "GMOzz 1.0.0 (ozz-animation 0.17.0)"; }
std::int32_t ozz_last_error_code() { return s_code; }
std::string ozz_last_error() { return s_code == Ok ? std::string() : s_text; }
bool ozz_is_valid(double handle) { return slotOf(handle) != nullptr; }
std::int32_t ozz_handle_kind(double handle) { return kindOf(handle); }

std::int32_t ozz_destroy(double handle)
{
    Slot* s = slotOf(handle);
    if (s == nullptr)
    {
        const int kind = kindOf(handle);
        find(handle, kind == KNone ? KSkeleton : (Kind)kind);
        return s_code;
    }
    if (s->kind == KCharacter) destroyCharacter(*static_cast<Character*>(s->thing.get()));
    else if (s->kind >= KPlayback) detach(s->kind, s->thing.get());
    drop(handle);
    return ok();
}

void ozz_destroy_all()
{
    clearCharacters();
    dropAll();
    setThreads(1);
    ok();
}

std::int32_t ozz_set_threads(std::int32_t count)
{
    setThreads(std::clamp(count, 1, 16));
    ok();
    return threads();
}

double ozz_stat(std::int32_t which)
{
    ok();
    switch (which)
    {
    case 0: return threads();
    case 1:
#if defined(OZZ_SIMD_SSEx)
        return 4;
#else
        return 1;
#endif
    case 2: return characterCount();
    case 3: return posedCount();
    case 4: return updateMs();
    case 5: return writeMs();
    case 6: return alive();
    }
    fail(InvalidArgument, __func__, "there is no OzzStat %d", which);
    return 0;
}
