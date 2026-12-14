// GMOzz: shared types and helpers.
//
// MODEL space is the space of the skeleton's file. `Skel::axes` turns it into the room (axes and scale), and the place
// of a character (position, yaw, scale) comes on top. Everything GameMaker sees goes through these two matrices.
#pragma once

#include "GMOzz_native.h"

#include "ozz/animation/offline/raw_animation.h"
#include "ozz/animation/offline/raw_skeleton.h"
#include "ozz/animation/runtime/animation.h"
#include "ozz/animation/runtime/sampling_job.h"
#include "ozz/animation/runtime/skeleton.h"
#include "ozz/animation/runtime/track.h"
#include "ozz/base/maths/simd_math.h"
#include "ozz/base/maths/simd_quaternion.h"
#include "ozz/base/maths/soa_transform.h"
#include "ozz/base/maths/transform.h"
#include "ozz/base/memory/unique_ptr.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <functional>
#include <memory>
#include <string>
#include <vector>

namespace gmoz
{

constexpr double kLongest = 86400; // seconds: ozz's builder works in steps of the time, so a damaged length would never end

using gm::wire::GMBuffer;
namespace oz = ozz::animation;
namespace off = ozz::animation::offline;
namespace om = ozz::math;
namespace simd = ozz::math::simd_float4;

constexpr int kNoone = -4; // GameMaker's noone: the default user value
constexpr double kPi = 3.14159265358979323846;
constexpr float kRad = (float)(kPi / 180.0), kDeg = (float)(180.0 / kPi);

enum Err { Ok = 0, InvalidHandle = -1, InvalidArgument = -2, BufferTooSmall = -3, InvalidData = -4, NotSupported = -5, Mismatch = -6, NotFound = -7 };
enum Kind { KNone = 0, KSkeleton, KAnimation, KRaw, KMesh, KSkin, KMask, KGltf, KBuilder, KCharacter, KPlayback, KIk, KAim, KFoot };

// ---------------------------------------------------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------------------------------------------------

int ok();
int fail(int code, const char* who, const char* format, ...);
template <typename... T> inline bool allFinite(T... v) { return (std::isfinite((double)v) && ...); }

#define GMOZ_FINITE(...)                                                                                               \
    if (!gmoz::allFinite(__VA_ARGS__)) return gmoz::fail(InvalidArgument, __func__, "a value is not a finite number")

// ---------------------------------------------------------------------------------------------------------------------
// Small double precision maths, for everything that is not per joint and frame. Matrices are column-major, as in
// GameMaker and ozz: the translation is in 12, 13, 14
// ---------------------------------------------------------------------------------------------------------------------

struct V3
{
    double x = 0, y = 0, z = 0;
};
inline V3 operator+(V3 a, V3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
inline V3 operator-(V3 a, V3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
inline V3 operator*(V3 a, double s) { return {a.x * s, a.y * s, a.z * s}; }
inline double dot(V3 a, V3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
inline V3 cross(V3 a, V3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
inline double length(V3 a) { return std::sqrt(dot(a, a)); }
inline V3 normalized(V3 a, V3 otherwise = {0, 0, 0})
{
    const double l = length(a);
    return l > 1e-12 ? a * (1.0 / l) : otherwise;
}

struct Q4
{
    double x = 0, y = 0, z = 0, w = 1;
};
inline Q4 operator*(Q4 a, Q4 b)
{
    return {a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y, a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
            a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w, a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z};
}
inline Q4 conj(Q4 q) { return {-q.x, -q.y, -q.z, q.w}; }
inline Q4 normalized(Q4 q)
{
    const double l = std::sqrt(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w);
    return l > 1e-12 ? Q4{q.x / l, q.y / l, q.z / l, q.w / l} : Q4{};
}
inline V3 rotate(Q4 q, V3 v)
{
    const V3 u{q.x, q.y, q.z};
    const V3 t = cross(u, v) * 2.0;
    return v + t * q.w + cross(u, t);
}
Q4 axisAngle(V3 axis, double radians); // axis of length 1
Q4 fromTo(V3 a, V3 b);                 // both of length 1

struct M4
{
    double m[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
};
M4 mul(const M4& a, const M4& b); // b first, then a
M4 inverse(const M4& a);          // affine
double det3(const M4& a);
inline V3 point(const M4& a, V3 p)
{
    return {a.m[0] * p.x + a.m[4] * p.y + a.m[8] * p.z + a.m[12], a.m[1] * p.x + a.m[5] * p.y + a.m[9] * p.z + a.m[13],
            a.m[2] * p.x + a.m[6] * p.y + a.m[10] * p.z + a.m[14]};
}
inline V3 direction(const M4& a, V3 p)
{
    return {a.m[0] * p.x + a.m[4] * p.y + a.m[8] * p.z, a.m[1] * p.x + a.m[5] * p.y + a.m[9] * p.z, a.m[2] * p.x + a.m[6] * p.y + a.m[10] * p.z};
}
struct Trs
{
    V3 t;
    Q4 r;
    V3 s{1, 1, 1};
};
M4 compose(const Trs& t);
bool decompose(const M4& a, Trs& out); // false when it has no size in some direction. Shear is dropped
Q4 gmRotation(double xrot, double yrot, double zrot); // matrix_build's, in degrees
Q4 rotationOf(const M4& a);            // of a matrix without mirroring, any scale
inline Trs trs(const om::Transform& t)
{
    return {{t.translation.x, t.translation.y, t.translation.z}, {t.rotation.x, t.rotation.y, t.rotation.z, t.rotation.w}, {t.scale.x, t.scale.y, t.scale.z}};
}
inline om::Float3 f3(V3 v) { return {(float)v.x, (float)v.y, (float)v.z}; }
inline V3 v3(const om::Float3& v) { return {v.x, v.y, v.z}; }
inline om::Quaternion fq(Q4 q) { return {(float)q.x, (float)q.y, (float)q.z, (float)q.w}; }
inline om::Transform transform(const Trs& t) { return {f3(t.t), fq(t.r), f3(t.s)}; }

om::Float4x4 simdMatrix(const M4& a);
M4 plainMatrix(const om::Float4x4& a);
inline om::SimdFloat4 simdPoint(V3 v) { return simd::Load((float)v.x, (float)v.y, (float)v.z, 1.0f); }
inline om::SimdFloat4 simdDir(V3 v) { return simd::Load((float)v.x, (float)v.y, (float)v.z, 0.0f); }
inline V3 lane3(om::SimdFloat4 v)
{
    float f[4];
    om::StorePtrU(v, f);
    return {f[0], f[1], f[2]};
}
om::Transform soaGet(const om::SoaTransform& t, int lane);
// Joints of a structure-of-arrays pose as 10 floats each
void soaWrite(const om::SoaTransform* pose, int joints, float* out);

// The rows of OzzAxes
M4 axesToGltf(int axes);
V3 upOf(int axes);
V3 forwardOf(int axes);

// ---------------------------------------------------------------------------------------------------------------------
// Things
// ---------------------------------------------------------------------------------------------------------------------

struct Skel
{
    oz::Skeleton sk;
    std::vector<int> source;         // node or builder number, -1 = unknown
    std::vector<om::Float4x4> rest;  // model space
    int from = 0, to = 2;            // OzzAxes
    double scale = 1;
    V3 facing{0, 0, 1};              // the character, in model space
    M4 axes;                         // model -> room
    bool mirrored = false;
    int count() const { return sk.num_joints(); }
    int parent(int j) const { return sk.joint_parents()[(std::size_t)j]; }
    const char* name(int j) const { return sk.joint_names()[(std::size_t)j]; }
    void setAxes(int f, int t, double s);
    void finish(); // after sk is there
};
using SkelP = std::shared_ptr<Skel>;

struct Event
{
    double time;
    std::string name;
    double value;
};
struct Curve
{
    std::string name;
    bool step;
    std::vector<std::pair<float, float>> keys; // time, value
    oz::FloatTrack track;
};
// Root motion: where the animation has gone at a time, from its start
struct MotionKey
{
    double time, x, y, z, yaw; // model space; radians around its up axis
};
struct Motion
{
    std::vector<MotionKey> keys;
    MotionKey at(double time) const;
};
struct Anim
{
    oz::Animation a;
    std::vector<Event> events; // by time
    std::vector<std::unique_ptr<Curve>> curves;
    Motion motion;
    int up = 0; // OzzAxes of the motion
    const Curve* curve(std::string_view name) const;
};
using AnimP = std::shared_ptr<Anim>;

struct Raw
{
    off::RawAnimation a;
    SkelP skel;   // null for one loaded from a file, until ozz_raw_set_skeleton
    Motion motion;
    int up = 0;   // OzzAxes of the motion
    double lastFrame = -1;
};

struct Vertex // ozz_skin_write_vertices
{
    float px, py, pz, nx, ny, nz;
    std::uint8_t color[4];
    float u, v;
    std::uint8_t joints[4];
    float weights[4];
};
static_assert(sizeof(Vertex) == 56, "vertices are 56 bytes");
struct Bone
{
    int joint;          // of the skeleton it was made for
    std::string name;   // glTF meshes: looked up when the skeleton is another one
    om::Float4x4 inverseBind;
};
struct Part
{
    int start, count, image;
    std::string name;
};
struct Mesh
{
    std::vector<Vertex> vertices; // triangle list
    std::vector<Part> parts;
    std::vector<Bone> bones;
};
using MeshP = std::shared_ptr<Mesh>;
struct Skin
{
    SkelP skel;
    MeshP mesh; // null for ozz_skin_create
    std::vector<int> joints;
    std::vector<om::Float4x4> inverseBind;
};
struct Mask
{
    SkelP skel;
    std::vector<float> weights; // rounded up to a multiple of 4
};
struct Builder
{
    struct Node
    {
        int parent;
        std::string name;
        Trs rest;
    };
    int axes;
    std::vector<Node> nodes;
};
struct Gltf;
struct Character;
struct Playback;
struct Ik;
struct Aim;
struct Foot;

// ---------------------------------------------------------------------------------------------------------------------
// Handles: kind (4 bits), generation (21), index (27) in the 53 bits of a double
// ---------------------------------------------------------------------------------------------------------------------

double add(Kind kind, std::shared_ptr<void> thing);
void drop(double handle); // no error when it is gone already
std::shared_ptr<void>* find(double handle, Kind kind); // sets or clears the last error
int kindOf(double handle);
int alive();
void dropAll();

template <typename T> inline std::shared_ptr<T> get(double handle, Kind kind)
{
    std::shared_ptr<void>* p = find(handle, kind);
    return p == nullptr ? nullptr : std::static_pointer_cast<T>(*p);
}
// Without a shared_ptr copy, for calls made once per thing and frame
template <typename T> inline T* peek(double handle, Kind kind)
{
    std::shared_ptr<void>* p = find(handle, kind);
    return p == nullptr ? nullptr : static_cast<T*>(p->get());
}

// ---------------------------------------------------------------------------------------------------------------------
// Buffers
// ---------------------------------------------------------------------------------------------------------------------

// HTML5: GameMaker's buffers live outside WebAssembly's memory, so the glue (tools/web/bridge.js) copies only what these
// calls name: reading() before the first look at a buffer, written() after the last write. Nothing on other platforms
#ifdef __EMSCRIPTEN__
extern "C" void gmoz_reading(const void* p, int bytes);
extern "C" void gmoz_written(const void* p, int bytes);
inline void reading(const void* p, std::size_t bytes) { if (bytes) gmoz_reading(p, (int)bytes); }
inline void written(const void* p, std::size_t bytes) { if (bytes) gmoz_written(p, (int)bytes); }
#else
inline void reading(const void*, std::size_t) {}
inline void written(const void*, std::size_t) {}
#endif

// The bytes at an offset of a buffer, or null and the last error when `bytes` do not fit. Not aligned: use memcpy
std::uint8_t* room(const GMBuffer& b, int offset, std::uint64_t bytes, const char* who);
const std::uint8_t* input(const GMBuffer& b, int offset, std::uint64_t bytes, const char* who); // also calls reading()
template <typename T> inline T fetch(const std::uint8_t* p, std::size_t index)
{
    T v;
    std::memcpy(&v, p + index * sizeof(T), sizeof(T));
    return v;
}
inline void putMatrix(std::uint8_t* out, const om::Float4x4& a)
{
    for (int c = 0; c < 4; ++c) om::StorePtrU(a.cols[c], (float*)(out + c * 16));
}

// ---------------------------------------------------------------------------------------------------------------------
// Shared work
// ---------------------------------------------------------------------------------------------------------------------

bool buildCurve(Curve& c, double duration); // makes the track from the keys
double now(); // milliseconds
int threads();
void setThreads(int count);
void parallel(int count, const std::function<void(int)>& work); // runs on the game thread and the pool

bool modelPose(const oz::Skeleton& sk, const om::SoaTransform* locals, om::Float4x4* models, int from = -1);
SkelP makeSkeleton(const std::vector<Builder::Node>& nodes, const char* who); // null and the last error when it fails
bool restKeys(Raw& raw, const Skel& skel);                                    // one key per joint and channel: the rest pose
int findJoint(const Skel& s, std::string_view name);
void destroyCharacter(Character& c);
void detach(int kind, void* part); // before the handle of a playback, IK, aim or foot goes
void clearCharacters();
int characterCount();
int posedCount();
double updateMs();
double writeMs();
struct Posed // the final pose of a character
{
    const Skel* skel;
    const om::Float4x4* models; // model space, pelvis offset included
    om::Float4x4 world;         // model -> room
};
bool posed(double character, Posed& out); // solves the IK when it has to

} // namespace gmoz
