// Skeletons, their builder, masks, and skins
#include "gmoz_common.h"

#include "ozz/animation/offline/skeleton_builder.h"
#include "ozz/animation/runtime/local_to_model_job.h"

namespace gmoz
{

bool modelPose(const oz::Skeleton& sk, const om::SoaTransform* locals, om::Float4x4* models, int from)
{
    oz::LocalToModelJob job;
    job.skeleton = &sk;
    job.from = from;
    job.input = ozz::span<const om::SoaTransform>(locals, (std::size_t)sk.num_soa_joints());
    job.output = ozz::span<om::Float4x4>(models, (std::size_t)sk.num_joints());
    return job.Run();
}

void Skel::setAxes(int f, int t, double s)
{
    from = f;
    to = t;
    scale = s;
    // a character that faces another way than its axes say is turned first, around the up axis
    const V3 up = upOf(f), ahead = forwardOf(f);
    facing = normalized(facing - up * dot(facing, up), ahead);
    const M4 turn = compose({{}, axisAngle(up, std::atan2(dot(cross(facing, ahead), up), dot(facing, ahead))), {1, 1, 1}});
    axes = mul(mul(inverse(axesToGltf(t)), axesToGltf(f)), turn);
    for (int i = 0; i < 12; ++i) axes.m[i] *= s;
    mirrored = det3(axes) < 0;
}

void Skel::finish()
{
    rest.resize((std::size_t)count());
    modelPose(sk, sk.joint_rest_poses().data(), rest.data());
    if (source.empty()) source.assign((std::size_t)count(), -1);
    setAxes(from, to, scale);
}

SkelP makeSkeleton(const std::vector<Builder::Node>& nodes, const char* who)
{
    if (nodes.empty()) { fail(InvalidArgument, who, "a skeleton needs a joint"); return nullptr; }
    if (nodes.size() > (std::size_t)oz::Skeleton::kMaxJoints) { fail(InvalidArgument, who, "%d joints, and ozz allows 1024", (int)nodes.size()); return nullptr; }
    std::vector<std::vector<int>> children(nodes.size());
    std::vector<int> roots;
    for (std::size_t i = 0; i < nodes.size(); ++i)
        if (nodes[i].parent < 0) roots.push_back((int)i);
        else children[(std::size_t)nodes[i].parent].push_back((int)i);

    off::RawSkeleton raw;
    auto s = std::make_shared<Skel>();
    // depth first, the order of ozz's builder
    std::function<void(int, off::RawSkeleton::Joint&)> fill = [&](int i, off::RawSkeleton::Joint& j) {
        const Builder::Node& n = nodes[(std::size_t)i];
        j.name = n.name.c_str();
        j.transform = transform(n.rest);
        s->source.push_back(i);
        const std::vector<int>& kids = children[(std::size_t)i];
        j.children.resize(kids.size());
        for (std::size_t k = 0; k < kids.size(); ++k) fill(kids[k], j.children[k]);
    };
    raw.roots.resize(roots.size());
    for (std::size_t k = 0; k < roots.size(); ++k) fill(roots[k], raw.roots[k]);
    ozz::unique_ptr<oz::Skeleton> built = off::SkeletonBuilder()(raw);
    if (!built) { fail(InvalidArgument, who, "ozz refused this skeleton"); return nullptr; }
    s->sk = std::move(*built);
    s->finish();
    return s;
}

int findJoint(const Skel& s, std::string_view name)
{
    for (int j = 0; j < s.count(); ++j)
        if (name == s.name(j)) return j;
    for (int j = 0; j < s.count() && !name.empty(); ++j)
    {
        const std::string_view n = s.name(j);
        if (n.size() > name.size() && n.substr(n.size() - name.size()) == name)
        {
            const char before = n[n.size() - name.size() - 1];
            if (before == ':' || before == '_' || before == '.' || before == '|' || before == '-' || before == ' ') return j;
        }
    }
    return -1;
}

} // namespace gmoz

using namespace gmoz;

#define GMOZ_SKEL(failed)                                                                                              \
    Skel* s = peek<Skel>(skeleton, KSkeleton);                                                                         \
    if (s == nullptr) return failed
#define GMOZ_JOINT(failed)                                                                                             \
    if (joint < 0 || joint >= s->count()) { fail(InvalidArgument, __func__, "joint %d: the skeleton has joints 0 to %d", joint, s->count() - 1); return failed; }

std::int32_t ozz_skeleton_set_axes(double skeleton, std::int32_t from, std::int32_t to, double scale)
{
    GMOZ_SKEL(InvalidHandle);
    if (from < 0 || from > 3 || to < 0 || to > 3) return fail(InvalidArgument, __func__, "axes are an OzzAxes");
    if (!(scale > 0) || !allFinite(scale)) return fail(InvalidArgument, __func__, "scale must be more than 0");
    if (from != s->from) s->facing = forwardOf(from);
    s->setAxes(from, to, scale);
    return ok();
}

std::int32_t ozz_skeleton_set_facing(double skeleton, double x, double y, double z)
{
    GMOZ_SKEL(InvalidHandle);
    GMOZ_FINITE(x, y, z);
    const V3 up = upOf(s->from), f{x, y, z};
    if (length(f - up * dot(f, up)) < 1e-6) return fail(InvalidArgument, __func__, "a character cannot face straight up or down");
    s->facing = f;
    s->setAxes(s->from, s->to, s->scale);
    return ok();
}

std::int32_t ozz_skeleton_joint_count(double skeleton) { GMOZ_SKEL(0); return s->count(); }
std::string ozz_skeleton_joint_name(double skeleton, std::int32_t joint) { GMOZ_SKEL(""); GMOZ_JOINT(""); return s->name(joint); }

std::int32_t ozz_skeleton_find_joint(double skeleton, std::string_view name)
{
    GMOZ_SKEL(-1);
    const int j = findJoint(*s, name);
    if (j < 0) fail(NotFound, __func__, "there is no joint \"%.*s\"", (int)name.size(), name.data());
    return j;
}

std::int32_t ozz_skeleton_joint_parent(double skeleton, std::int32_t joint) { GMOZ_SKEL(-1); GMOZ_JOINT(-1); return s->parent(joint); }
std::int32_t ozz_skeleton_joint_source(double skeleton, std::int32_t joint) { GMOZ_SKEL(-1); GMOZ_JOINT(-1); return s->source[(std::size_t)joint]; }

std::int32_t ozz_skeleton_read_rest(double skeleton, GMBuffer buffer, std::int32_t offset)
{
    GMOZ_SKEL(0);
    std::vector<float> v((std::size_t)s->count() * 10);
    std::uint8_t* out = room(buffer, offset, v.size() * 4, __func__);
    if (out == nullptr) return 0;
    soaWrite(s->sk.joint_rest_poses().data(), s->count(), v.data());
    std::memcpy(out, v.data(), v.size() * 4);
    written(out, v.size() * 4);
    return s->count();
}

double ozz_skeleton_builder_create(std::int32_t axes)
{
    if (axes < 0 || axes > 3) { fail(InvalidArgument, __func__, "axes is an OzzAxes"); return 0; }
    auto b = std::make_shared<Builder>();
    b->axes = axes;
    return add(KBuilder, b);
}

std::int32_t ozz_skeleton_builder_add(double builder, std::int32_t parent, std::string_view name, double tx, double ty, double tz, double qx, double qy, double qz,
                                      double qw, double sx, double sy, double sz)
{
    Builder* b = peek<Builder>(builder, KBuilder);
    if (b == nullptr) return -1;
    if (!allFinite(tx, ty, tz, qx, qy, qz, qw, sx, sy, sz)) { fail(InvalidArgument, __func__, "a value is not a finite number"); return -1; }
    if (parent < -1 || parent >= (int)b->nodes.size()) { fail(InvalidArgument, __func__, "parent %d was not added yet", parent); return -1; }
    if (b->nodes.size() >= (std::size_t)oz::Skeleton::kMaxJoints) { fail(InvalidArgument, __func__, "a skeleton can have 1024 joints"); return -1; }
    b->nodes.push_back({parent, std::string(name), {{tx, ty, tz}, normalized(Q4{qx, qy, qz, qw}), {sx, sy, sz}}});
    return (int)b->nodes.size() - 1;
}

double ozz_skeleton_builder_finish(double builder)
{
    Builder* b = peek<Builder>(builder, KBuilder);
    if (b == nullptr) return 0;
    SkelP s = makeSkeleton(b->nodes, __func__);
    if (s == nullptr) return 0;
    s->setAxes(b->axes, 2, 1);
    drop(builder);
    return add(KSkeleton, s);
}

// ---------------------------------------------------------------------------------------------------------------------
// Masks
// ---------------------------------------------------------------------------------------------------------------------

double ozz_mask_create(double skeleton, double weight)
{
    SkelP s = get<Skel>(skeleton, KSkeleton);
    if (s == nullptr) return 0;
    if (!allFinite(weight)) { fail(InvalidArgument, __func__, "weight is not a number"); return 0; }
    auto m = std::make_shared<Mask>();
    m->skel = s;
    m->weights.assign((std::size_t)(s->count() + 3) / 4 * 4, (float)std::clamp(weight, 0.0, 1.0));
    return add(KMask, m);
}

static int maskJoint(Mask* m, int joint, const char* who)
{
    if (joint >= 0 && joint < m->skel->count()) return Ok;
    return fail(InvalidArgument, who, "joint %d: the skeleton has joints 0 to %d", joint, m->skel->count() - 1);
}

std::int32_t ozz_mask_set(double mask, std::int32_t joint, double weight)
{
    Mask* m = peek<Mask>(mask, KMask);
    if (m == nullptr) return InvalidHandle;
    GMOZ_FINITE(weight);
    if (const int e = maskJoint(m, joint, __func__)) return e;
    m->weights[(std::size_t)joint] = (float)std::clamp(weight, 0.0, 1.0);
    return ok();
}

std::int32_t ozz_mask_set_branch(double mask, std::int32_t joint, double weight)
{
    Mask* m = peek<Mask>(mask, KMask);
    if (m == nullptr) return InvalidHandle;
    GMOZ_FINITE(weight);
    if (const int e = maskJoint(m, joint, __func__)) return e;
    std::vector<char> in((std::size_t)m->skel->count(), 0);
    in[(std::size_t)joint] = 1;
    for (int j = joint; j < m->skel->count(); ++j)
    {
        const int p = m->skel->parent(j);
        if (p >= 0 && in[(std::size_t)p]) in[(std::size_t)j] = 1;
        if (in[(std::size_t)j]) m->weights[(std::size_t)j] = (float)std::clamp(weight, 0.0, 1.0);
    }
    return ok();
}

double ozz_mask_get(double mask, std::int32_t joint)
{
    Mask* m = peek<Mask>(mask, KMask);
    if (m == nullptr || maskJoint(m, joint, __func__) != Ok) return 0;
    return m->weights[(std::size_t)joint];
}

// ---------------------------------------------------------------------------------------------------------------------
// Meshes and skins
// ---------------------------------------------------------------------------------------------------------------------

#define GMOZ_MESH(failed)                                                                                              \
    Mesh* m = peek<Mesh>(mesh, KMesh);                                                                                 \
    if (m == nullptr) return failed
#define GMOZ_PART(failed)                                                                                              \
    GMOZ_MESH(failed);                                                                                                 \
    if (part < 0 || part >= (int)m->parts.size()) { fail(InvalidArgument, __func__, "part %d: the mesh has %d", part, (int)m->parts.size()); return failed; }

std::int32_t ozz_mesh_vertex_count(double mesh) { GMOZ_MESH(0); return (int)m->vertices.size(); }
std::int32_t ozz_mesh_part_count(double mesh) { GMOZ_MESH(0); return (int)m->parts.size(); }
std::int32_t ozz_mesh_part_start(double mesh, std::int32_t part) { GMOZ_PART(0); return m->parts[(std::size_t)part].start; }
std::int32_t ozz_mesh_part_vertices(double mesh, std::int32_t part) { GMOZ_PART(0); return m->parts[(std::size_t)part].count; }
std::int32_t ozz_mesh_part_image(double mesh, std::int32_t part) { GMOZ_PART(-1); return m->parts[(std::size_t)part].image; }
std::string ozz_mesh_part_name(double mesh, std::int32_t part) { GMOZ_PART(""); return m->parts[(std::size_t)part].name; }

double ozz_mesh_skin(double mesh, double skeleton)
{
    MeshP m = get<Mesh>(mesh, KMesh);
    if (m == nullptr) return 0;
    SkelP s = get<Skel>(skeleton, KSkeleton);
    if (s == nullptr) return 0;
    auto k = std::make_shared<Skin>();
    k->skel = s;
    k->mesh = m;
    for (const Bone& b : m->bones)
    {
        int j = b.joint;
        if (!b.name.empty() && (j < 0 || j >= s->count() || b.name != s->name(j)))
        {
            j = findJoint(*s, b.name);
            if (j < 0) { fail(Mismatch, __func__, "the skeleton has no joint \"%s\", which the mesh uses", b.name.c_str()); return 0; }
        }
        if (j < 0 || j >= s->count()) { fail(Mismatch, __func__, "the mesh uses joint %d and the skeleton has %d", j, s->count()); return 0; }
        k->joints.push_back(j);
        k->inverseBind.push_back(b.inverseBind);
    }
    return add(KSkin, k);
}

double ozz_skin_create(double skeleton, GMBuffer buffer, std::int32_t offset, std::int32_t count)
{
    SkelP s = get<Skel>(skeleton, KSkeleton);
    if (s == nullptr) return 0;
    if (count < 1 || count > 1024) { fail(InvalidArgument, __func__, "count must be 1 - 1024"); return 0; }
    const std::uint8_t* p = input(buffer, offset, (std::uint64_t)count * 68, __func__);
    if (p == nullptr) return 0;
    auto k = std::make_shared<Skin>();
    k->skel = s;
    for (int i = 0; i < count; ++i, p += 68)
    {
        const int j = fetch<std::int32_t>(p, 0);
        if (j < 0 || j >= s->count()) { fail(Mismatch, __func__, "record %d has joint %d and the skeleton has %d", i, j, s->count()); return 0; }
        M4 m;
        for (std::size_t f = 0; f < 16; ++f)
        {
            m.m[f] = fetch<float>(p, 1 + f);
            if (!allFinite(m.m[f])) { fail(InvalidArgument, __func__, "record %d has a value that is not a finite number", i); return 0; }
        }
        k->joints.push_back(j);
        k->inverseBind.push_back(simdMatrix(m));
    }
    return add(KSkin, k);
}

std::int32_t ozz_skin_joint_count(double skin)
{
    Skin* k = peek<Skin>(skin, KSkin);
    return k == nullptr ? 0 : (int)k->joints.size();
}

// Range of vertices of a part, or everything
static bool range(const Skin& k, int part, int& start, int& count, const char* who)
{
    if (k.mesh == nullptr) { fail(NotSupported, who, "this skin has no mesh (ozz_skin_create): its vertices are yours"); return false; }
    start = 0;
    count = (int)k.mesh->vertices.size();
    if (part == -1) return true;
    if (part < 0 || part >= (int)k.mesh->parts.size()) { fail(InvalidArgument, who, "part %d: the mesh has %d", part, (int)k.mesh->parts.size()); return false; }
    start = k.mesh->parts[(std::size_t)part].start;
    count = k.mesh->parts[(std::size_t)part].count;
    return true;
}

std::int32_t ozz_skin_vertex_count(double skin, std::int32_t part)
{
    Skin* k = peek<Skin>(skin, KSkin);
    int start, count;
    return k != nullptr && range(*k, part, start, count, __func__) ? count : 0;
}

std::int32_t ozz_skin_write_vertices(double skin, std::int32_t part, std::int32_t copies, GMBuffer buffer, std::int32_t offset)
{
    Skin* k = peek<Skin>(skin, KSkin);
    int start, count;
    if (k == nullptr || !range(*k, part, start, count, __func__)) return 0;
    const int bones = (int)k->joints.size();
    if (copies < 1 || copies * bones > 256) { fail(InvalidArgument, __func__, "%d copies of %d joints: together at most 256", copies, bones); return 0; }
    const std::uint64_t bytes = (std::uint64_t)count * (std::uint64_t)copies * sizeof(Vertex);
    std::uint8_t* out = room(buffer, offset, bytes, __func__);
    if (out == nullptr) return 0;
    std::uint8_t* p = out;
    for (int c = 0; c < copies; ++c)
        for (int i = 0; i < count; ++i, p += sizeof(Vertex))
        {
            // mirrored rooms turn triangles inside out: the winding goes the other way
            const int corner = k->skel->mirrored ? i / 3 * 3 + (3 - i % 3) % 3 : i;
            Vertex v = k->mesh->vertices[(std::size_t)(start + corner)];
            for (std::uint8_t& j : v.joints) j = (std::uint8_t)(j + c * bones);
            std::memcpy(p, &v, sizeof(v));
        }
    written(out, (std::size_t)bytes);
    return count * copies;
}

std::int32_t ozz_skin_write_posed(double skin, double character, GMBuffer buffer, std::int32_t offset)
{
    Skin* k = peek<Skin>(skin, KSkin);
    int start, count;
    if (k == nullptr || !range(*k, -1, start, count, __func__)) return 0;
    Posed pose;
    if (!posed(character, pose)) return 0;
    if (pose.skel != k->skel.get()) { fail(Mismatch, __func__, "the character has another skeleton than the skin"); return 0; }
    std::uint8_t* out = room(buffer, offset, (std::uint64_t)count * 36, __func__);
    if (out == nullptr) return 0;
    std::vector<om::Float4x4> palette(k->joints.size());
    for (std::size_t i = 0; i < palette.size(); ++i) palette[i] = pose.world * pose.models[k->joints[i]] * k->inverseBind[i];
    std::uint8_t* p = out;
    for (int i = 0; i < count; ++i, p += 36)
    {
        const Vertex& v = k->mesh->vertices[(std::size_t)(k->skel->mirrored ? i / 3 * 3 + (3 - i % 3) % 3 : i)];
        const om::SimdFloat4 w = simd::LoadPtrU(v.weights);
        om::Float4x4 m;
        const om::SimdFloat4 ws[4] = {om::SplatX(w), om::SplatY(w), om::SplatZ(w), om::SplatW(w)};
        for (int c = 0; c < 4; ++c)
            m.cols[c] = palette[v.joints[0]].cols[c] * ws[0] + palette[v.joints[1]].cols[c] * ws[1] + palette[v.joints[2]].cols[c] * ws[2] + palette[v.joints[3]].cols[c] * ws[3];
        float pos[4], nor[4];
        om::StorePtrU(om::TransformPoint(m, simd::Load3PtrU(&v.px)), pos);
        om::StorePtrU(om::NormalizeSafe3(om::TransformVector(m, simd::Load3PtrU(&v.nx)), simd::zero()), nor);
        std::memcpy(p, pos, 12);
        std::memcpy(p + 12, nor, 12);
        std::memcpy(p + 24, v.color, 4);
        std::memcpy(p + 28, &v.u, 8);
    }
    written(out, (std::size_t)count * 36);
    return count;
}
