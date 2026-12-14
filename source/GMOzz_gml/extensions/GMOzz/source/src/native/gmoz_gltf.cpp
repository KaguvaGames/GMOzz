// glTF 2.0 and GLB files, read with cgltf: skeletons, animations and skinned meshes. Nothing is converted here: model
// space stays the space of the file (right-handed, y up), and Skel::axes takes it to the room.
#include "gmoz_common.h"

#include <map>

#define CGLTF_IMPLEMENTATION
#if defined(_MSC_VER)
#pragma warning(push, 0)
#pragma warning(disable : 4996)
#elif defined(__clang__)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Weverything"
#elif defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wall"
#pragma GCC diagnostic ignored "-Wextra"
#endif
#include "cgltf.h"
#if defined(_MSC_VER)
#pragma warning(pop)
#elif defined(__clang__)
#pragma clang diagnostic pop
#elif defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

namespace gmoz
{

struct Gltf
{
    std::vector<std::uint8_t> file; // cgltf points into it
    cgltf_data* d = nullptr;
    std::map<std::string, std::vector<std::uint8_t>> files; // .bin and image files it names
    std::map<int, std::vector<std::uint8_t>> decoded;       // images written inside the JSON
    bool loaded = false;
    ~Gltf() { if (d != nullptr) cgltf_free(d); }
};

namespace
{

const char* why(cgltf_result r)
{
    switch (r)
    {
    case cgltf_result_data_too_short: return "the file is too short";
    case cgltf_result_unknown_format: return "not a glTF or GLB file";
    case cgltf_result_invalid_json: return "invalid JSON";
    case cgltf_result_invalid_gltf: return "invalid glTF";
    case cgltf_result_legacy_gltf: return "glTF 1 is not supported, only glTF 2";
    case cgltf_result_out_of_memory: return "out of memory";
    default: return "the file is damaged";
    }
}

bool inside(const char* uri) { return uri != nullptr && std::strncmp(uri, "data:", 5) == 0; }

std::string plainName(const char* uri) // without %20 and the like
{
    std::string s = uri;
    s.resize(cgltf_decode_uri(&s[0]));
    return s;
}

std::string missing(const Gltf& g)
{
    for (std::size_t i = 0; i < g.d->buffers_count; ++i)
    {
        const char* uri = g.d->buffers[i].uri;
        if (uri != nullptr && !inside(uri) && g.files.count(plainName(uri)) == 0) return plainName(uri);
    }
    for (std::size_t i = 0; i < g.d->images_count; ++i)
    {
        const char* uri = g.d->images[i].uri;
        if (uri != nullptr && !inside(uri) && g.files.count(plainName(uri)) == 0) return plainName(uri);
    }
    return "";
}

// Puts the bytes behind every buffer, once. Missing image files do not matter here
bool load(Gltf& g, const char* who)
{
    if (g.loaded) return true;
    for (std::size_t i = 0; i < g.d->buffers_count; ++i)
    {
        cgltf_buffer& b = g.d->buffers[i];
        if (b.uri == nullptr || inside(b.uri) || b.data != nullptr) continue;
        const auto f = g.files.find(plainName(b.uri));
        if (f == g.files.end()) { fail(NotFound, who, "the file needs \"%s\" (ozz_gltf_add_file)", plainName(b.uri).c_str()); return false; }
        if (f->second.size() < b.size) { fail(InvalidData, who, "\"%s\" is shorter than the glTF file says", f->first.c_str()); return false; }
        b.data = f->second.data();
        b.data_free_method = cgltf_data_free_method_none;
    }
    cgltf_options options{};
    cgltf_result r = cgltf_load_buffers(&options, g.d, "");
    if (r == cgltf_result_success) r = cgltf_validate(g.d);
    if (r != cgltf_result_success) { fail(InvalidData, who, "%s", why(r)); return false; }
    g.loaded = true;
    return true;
}

std::string nodeName(const Gltf& g, const cgltf_node* n)
{
    if (n->name != nullptr && n->name[0] != 0) return n->name;
    return "node_" + std::to_string(n - g.d->nodes);
}

Trs restOf(const cgltf_node& n)
{
    if (n.has_matrix)
    {
        M4 m;
        for (int i = 0; i < 16; ++i) m.m[i] = n.matrix[i];
        Trs t;
        decompose(m, t);
        return t;
    }
    Trs t;
    if (n.has_translation) t.t = {n.translation[0], n.translation[1], n.translation[2]};
    if (n.has_rotation) t.r = normalized(Q4{n.rotation[0], n.rotation[1], n.rotation[2], n.rotation[3]});
    if (n.has_scale) t.s = {n.scale[0], n.scale[1], n.scale[2]};
    return t;
}

// The joint of each node, -1 = none. By number when the skeleton came from this file, else by name
std::vector<int> jointsOf(const Gltf& g, const Skel& s)
{
    std::vector<int> joint(g.d->nodes_count, -1);
    bool same = true;
    for (int j = 0; j < s.count() && same; ++j)
    {
        const int n = s.source[(std::size_t)j];
        same = n >= 0 && n < (int)g.d->nodes_count && nodeName(g, &g.d->nodes[n]) == s.name(j);
    }
    if (same)
        for (int j = 0; j < s.count(); ++j) joint[(std::size_t)s.source[(std::size_t)j]] = j;
    else
        for (std::size_t n = 0; n < joint.size(); ++n)
        {
            const std::string name = nodeName(g, &g.d->nodes[n]);
            for (int j = 0; j < s.count() && joint[n] < 0; ++j)
                if (name == s.name(j)) joint[n] = j;
        }
    return joint;
}

std::vector<float> floats(const cgltf_accessor* a, std::size_t comps)
{
    std::vector<float> v;
    if (a == nullptr || cgltf_num_components(a->type) != comps) return v;
    v.resize(a->count * comps);
    if (!v.empty() && cgltf_accessor_unpack_floats(a, v.data(), v.size()) == 0) v.clear();
    for (float& f : v)
        if (!std::isfinite(f)) f = 0;
    return v;
}

Q4 slerp(Q4 a, Q4 b, double f)
{
    double d = a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w;
    if (d < 0) { b = {-b.x, -b.y, -b.z, -b.w}; d = -d; }
    if (d > 0.9999) return normalized(Q4{a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f, a.z + (b.z - a.z) * f, a.w + (b.w - a.w) * f});
    const double angle = std::acos(d), s = std::sin(angle), u = std::sin((1 - f) * angle) / s, v = std::sin(f * angle) / s;
    return {a.x * u + b.x * v, a.y * u + b.y * v, a.z * u + b.z * v, a.w * u + b.w * v};
}

// One channel as straight keys: cubic curves and wide turns get more of them, because ozz mixes neighbours in a straight line
struct Keys
{
    std::vector<float> times;
    std::vector<std::array<float, 4>> values;
    void put(float t, const double (&v)[4])
    {
        if (!times.empty() && !(t > times.back())) return;
        times.push_back(t);
        values.push_back({(float)v[0], (float)v[1], (float)v[2], (float)v[3]});
    }
};

Keys straight(const cgltf_animation_sampler& s, std::size_t comps, double start, double duration)
{
    Keys out;
    const std::vector<float> times = floats(s.input, 1), values = floats(s.output, comps);
    const bool cubic = s.interpolation == cgltf_interpolation_type_cubic_spline;
    const std::size_t stride = comps * (cubic ? 3 : 1);
    if (times.empty() || values.size() < times.size() * stride) return out;
    auto clock = [&](double t) { return (float)std::clamp(t - start, 0.0, duration); };
    auto at = [&](std::size_t k, std::size_t part, double (&v)[4]) {
        for (std::size_t c = 0; c < 4; ++c) v[c] = c < comps ? values[k * stride + part * comps + c] : 0;
    };
    const std::size_t mid = cubic ? 1 : 0;
    for (std::size_t k = 0; k < times.size(); ++k)
    {
        double a[4], b[4], v[4];
        at(k, mid, a);
        out.put(clock(times[k]), a);
        if (k + 1 == times.size() || !(times[k + 1] > times[k])) continue;
        at(k + 1, mid, b);
        const double t0 = times[k], dt = (double)times[k + 1] - t0;
        if (s.interpolation == cgltf_interpolation_type_step)
            out.put(clock(t0 + dt - std::min(dt * 0.5, 0.0005)), a);
        else if (cubic)
        {
            double m0[4], m1[4];
            at(k, 2, m0);
            at(k + 1, 0, m1);
            const int n = std::max(1, (int)std::ceil(dt * 30));
            for (int i = 1; i < n; ++i)
            {
                const double f = (double)i / n, f2 = f * f, f3 = f2 * f;
                for (int c = 0; c < 4; ++c) v[c] = (2 * f3 - 3 * f2 + 1) * a[c] + dt * (f3 - 2 * f2 + f) * m0[c] + (3 * f2 - 2 * f3) * b[c] + dt * (f3 - f2) * m1[c];
                out.put(clock(t0 + dt * f), v);
            }
        }
        else if (comps == 4)
        {
            const Q4 p = normalized(Q4{a[0], a[1], a[2], a[3]}), q = normalized(Q4{b[0], b[1], b[2], b[3]});
            const double angle = 2 * std::acos(std::min(1.0, std::fabs(p.x * q.x + p.y * q.y + p.z * q.z + p.w * q.w))) * 180 / kPi;
            const int n = std::max(1, (int)std::ceil(angle / 20));
            for (int i = 1; i < n; ++i)
            {
                const Q4 x = slerp(p, q, (double)i / n);
                const double w[4] = {x.x, x.y, x.z, x.w};
                out.put(clock(t0 + dt * i / n), w);
            }
        }
    }
    return out;
}

// Triangle list for every triangle mode. Empty when it is something else or damaged
std::vector<std::uint32_t> triangles(const cgltf_primitive& p, std::size_t vertices)
{
    std::vector<std::uint32_t> in, out;
    const std::size_t n = p.indices != nullptr ? p.indices->count : vertices;
    in.resize(n);
    for (std::size_t i = 0; i < n; ++i)
    {
        in[i] = p.indices != nullptr ? (std::uint32_t)cgltf_accessor_read_index(p.indices, i) : (std::uint32_t)i;
        if (in[i] >= vertices) return {};
    }
    if (p.type == cgltf_primitive_type_triangles) { in.resize(n / 3 * 3); return in; }
    if (p.type == cgltf_primitive_type_triangle_strip)
        for (std::size_t i = 0; i + 2 < n; ++i) { out.push_back(in[i]); out.push_back(in[i + 1 + i % 2]); out.push_back(in[i + 2 - i % 2]); }
    else if (p.type == cgltf_primitive_type_triangle_fan)
        for (std::size_t i = 1; i + 1 < n; ++i) { out.push_back(in[i]); out.push_back(in[i + 1]); out.push_back(in[0]); }
    return out;
}

std::uint8_t srgb(double linear)
{
    const double v = std::clamp(linear, 0.0, 1.0);
    return (std::uint8_t)std::lround(255 * (v <= 0.0031308 ? v * 12.92 : 1.055 * std::pow(v, 1 / 2.4) - 0.055));
}

struct Shape // one primitive, ready for the mesh
{
    int material;
    std::vector<Vertex> vertices;
};

bool primitive(const Gltf& g, const cgltf_primitive& p, const std::vector<int>& bones, int rigid, Shape& out)
{
    const cgltf_accessor *ap = nullptr, *an = nullptr, *ac = nullptr, *aj = nullptr, *aw = nullptr;
    std::map<int, const cgltf_accessor*> uvs;
    for (std::size_t i = 0; i < p.attributes_count; ++i)
    {
        const cgltf_attribute& a = p.attributes[i];
        if (a.type == cgltf_attribute_type_position) ap = a.data;
        else if (a.type == cgltf_attribute_type_normal) an = a.data;
        else if (a.type == cgltf_attribute_type_color && a.index == 0) ac = a.data;
        else if (a.type == cgltf_attribute_type_joints && a.index == 0) aj = a.data;
        else if (a.type == cgltf_attribute_type_weights && a.index == 0) aw = a.data;
        else if (a.type == cgltf_attribute_type_texcoord) uvs[a.index] = a.data;
    }
    const std::vector<float> pos = floats(ap, 3), nor = floats(an, 3), weights = floats(aw, 4);
    const std::size_t n = pos.size() / 3, colorComps = ac != nullptr ? cgltf_num_components(ac->type) : 0;
    const std::vector<float> color = floats(ac, colorComps);
    const std::vector<std::uint32_t> index = triangles(p, n);
    if (n == 0 || index.empty()) return true;
    if (rigid < 0 && (aj == nullptr || aj->count < n || weights.size() < n * 4)) return true; // nothing moves it

    double base[4] = {1, 1, 1, 1};
    std::vector<float> uv;
    cgltf_texture_transform tt{};
    tt.scale[0] = tt.scale[1] = 1;
    out.material = p.material != nullptr ? (int)(p.material - g.d->materials) : -1;
    if (p.material != nullptr && p.material->has_pbr_metallic_roughness)
    {
        const cgltf_pbr_metallic_roughness& m = p.material->pbr_metallic_roughness;
        for (int i = 0; i < 4; ++i) base[i] = m.base_color_factor[i];
        int set = m.base_color_texture.texcoord;
        if (m.base_color_texture.has_transform)
        {
            tt = m.base_color_texture.transform;
            if (tt.has_texcoord) set = tt.texcoord;
        }
        if (uvs.count(set)) uv = floats(uvs[set], 2);
    }
    else if (uvs.count(0)) uv = floats(uvs[0], 2);

    const double turn = tt.rotation, cs = std::cos(turn), sn = std::sin(turn);
    std::vector<Vertex> corner(n);
    for (std::size_t i = 0; i < n; ++i)
    {
        Vertex& v = corner[i];
        v = Vertex{};
        std::memcpy(&v.px, &pos[i * 3], 12);
        if (nor.size() >= n * 3) std::memcpy(&v.nx, &nor[i * 3], 12);
        double c[4] = {base[0], base[1], base[2], base[3]};
        if (color.size() >= n * colorComps && colorComps >= 3)
            for (std::size_t k = 0; k < colorComps; ++k) c[k] *= color[i * colorComps + k];
        for (int k = 0; k < 3; ++k) v.color[k] = srgb(c[k]);
        v.color[3] = (std::uint8_t)std::lround(std::clamp(c[3], 0.0, 1.0) * 255);
        if (uv.size() >= n * 2)
        {
            const double x = uv[i * 2] * tt.scale[0], y = uv[i * 2 + 1] * tt.scale[1];
            v.u = (float)(x * cs + y * sn + tt.offset[0]);
            v.v = (float)(-x * sn + y * cs + tt.offset[1]);
        }
        v.weights[0] = 1;
        v.joints[0] = (std::uint8_t)std::max(rigid, 0);
        if (rigid < 0)
        {
            cgltf_uint j[4] = {0, 0, 0, 0};
            cgltf_accessor_read_uint(aj, i, j, 4);
            float sum = 0;
            for (std::size_t k = 0; k < 4; ++k) sum += std::max(weights[i * 4 + k], 0.0f);
            for (std::size_t k = 0; k < 4; ++k)
            {
                if (j[k] >= bones.size()) { fail(InvalidData, "ozz_gltf_mesh", "a vertex uses joint %u of a skin with %d", (unsigned)j[k], (int)bones.size()); return false; }
                v.joints[k] = (std::uint8_t)bones[j[k]];
                v.weights[k] = sum > 0 ? std::max(weights[i * 4 + k], 0.0f) / sum : k == 0 ? 1.0f : 0.0f;
                if (v.weights[k] == 0) v.joints[k] = v.joints[0];
            }
        }
    }
    out.vertices.reserve(index.size());
    for (std::uint32_t i : index) out.vertices.push_back(corner[i]);
    if (nor.size() < n * 3)
        for (std::size_t i = 0; i + 2 < out.vertices.size(); i += 3)
        {
            Vertex* t = &out.vertices[i];
            const V3 a{t[0].px, t[0].py, t[0].pz}, b{t[1].px, t[1].py, t[1].pz}, c{t[2].px, t[2].py, t[2].pz};
            const V3 f = normalized(cross(b - a, c - a));
            for (int k = 0; k < 3; ++k) { t[k].nx = (float)f.x; t[k].ny = (float)f.y; t[k].nz = (float)f.z; }
        }
    return true;
}

// Bytes of an image file: in a buffer, in the JSON, or a file of its own
bool image(Gltf& g, int index, const std::uint8_t*& data, std::size_t& size, const char* who)
{
    if (index < 0 || index >= (int)g.d->images_count) { fail(InvalidArgument, who, "image %d: the file has %d", index, (int)g.d->images_count); return false; }
    const cgltf_image& i = g.d->images[index];
    if (i.buffer_view != nullptr)
    {
        if (!load(g, who)) return false;
        data = cgltf_buffer_view_data(i.buffer_view);
        size = i.buffer_view->size;
        if (data == nullptr) { fail(InvalidData, who, "the image has no data"); return false; }
        return true;
    }
    if (i.uri == nullptr) { fail(InvalidData, who, "the image has no data"); return false; }
    if (!inside(i.uri))
    {
        const auto f = g.files.find(plainName(i.uri));
        if (f == g.files.end()) { fail(NotFound, who, "the file needs \"%s\" (ozz_gltf_add_file)", plainName(i.uri).c_str()); return false; }
        data = f->second.data();
        size = f->second.size();
        return true;
    }
    auto& d = g.decoded[index];
    if (d.empty())
    {
        const char* text = std::strstr(i.uri, ";base64,");
        std::uint32_t bits = 0;
        int have = 0;
        for (text = text != nullptr ? text + 8 : ""; *text != 0 && *text != '='; ++text)
        {
            const char c = *text;
            const int v = c >= 'A' && c <= 'Z' ? c - 'A' : c >= 'a' && c <= 'z' ? c - 'a' + 26 : c >= '0' && c <= '9' ? c - '0' + 52 : c == '+' ? 62 : c == '/' ? 63 : -1;
            if (v < 0) break;
            bits = bits << 6 | (std::uint32_t)v;
            have += 6;
            if (have >= 8) { have -= 8; d.push_back((std::uint8_t)(bits >> have)); }
        }
    }
    data = d.data();
    size = d.size();
    if (size == 0) { fail(InvalidData, who, "the image has no data"); return false; }
    return true;
}

} // namespace
} // namespace gmoz

using namespace gmoz;

#define GMOZ_GLTF(failed)                                                                                              \
    Gltf* g = peek<Gltf>(gltf, KGltf);                                                                                 \
    if (g == nullptr) return failed

double ozz_gltf_load_buffer(GMBuffer buffer, std::int32_t offset, std::int32_t size)
{
    if (size < 0) size = (std::int32_t)std::min<std::uint64_t>(buffer.length() > (std::uint64_t)std::max(offset, 0) ? buffer.length() - (std::uint64_t)offset : 0, INT32_MAX);
    const std::uint8_t* p = input(buffer, offset, (std::uint64_t)size, __func__);
    if (p == nullptr) return 0;
    auto g = std::make_shared<Gltf>();
    g->file.assign(p, p + size);
    cgltf_options options{};
    const cgltf_result r = cgltf_parse(&options, g->file.data(), g->file.size(), &g->d);
    if (r != cgltf_result_success) { g->d = nullptr; fail(InvalidData, __func__, "%s", why(r)); return 0; }
    for (std::size_t i = 0; i < g->d->extensions_required_count; ++i)
    {
        const std::string x = g->d->extensions_required[i];
        if (x == "KHR_draco_mesh_compression" || x == "EXT_meshopt_compression" || x == "KHR_meshopt_compression")
        {
            fail(NotSupported, __func__, "the file uses %s: export it without mesh compression", x.c_str());
            return 0;
        }
    }
    return add(KGltf, g);
}

std::string ozz_gltf_missing(double gltf) { GMOZ_GLTF(""); return missing(*g); }

std::int32_t ozz_gltf_add_file(double gltf, std::string_view name, GMBuffer buffer, std::int32_t offset, std::int32_t size)
{
    GMOZ_GLTF(InvalidHandle);
    if (g->loaded && g->files.count(std::string(name))) return fail(InvalidArgument, __func__, "this file is in use already");
    if (size < 0) size = (std::int32_t)std::min<std::uint64_t>(buffer.length() > (std::uint64_t)std::max(offset, 0) ? buffer.length() - (std::uint64_t)offset : 0, INT32_MAX);
    const std::uint8_t* p = input(buffer, offset, (std::uint64_t)size, __func__);
    if (p == nullptr) return ozz_last_error_code();
    g->files[std::string(name)].assign(p, p + size);
    return ok();
}

std::int32_t ozz_gltf_skin_count(double gltf) { GMOZ_GLTF(0); return (int)g->d->skins_count; }

double ozz_gltf_skeleton(double gltf, std::int32_t skin)
{
    GMOZ_GLTF(0);
    if (skin < -1 || skin >= (int)g->d->skins_count) { fail(InvalidArgument, __func__, "skin %d: the file has %d", skin, (int)g->d->skins_count); return 0; }
    const cgltf_data* d = g->d;
    std::vector<char> in(d->nodes_count, skin < 0);
    // parents that loop would hang the walks below (a file that breaks the rules)
    for (std::size_t i = 0; i < d->nodes_count; ++i)
    {
        std::size_t depth = 0;
        for (const cgltf_node* n = &d->nodes[i]; n != nullptr; n = n->parent)
            if (++depth > d->nodes_count) { fail(InvalidData, __func__, "the nodes of the file form a loop"); return 0; }
    }
    if (skin >= 0)
    {
        const cgltf_skin& s = d->skins[skin];
        for (std::size_t i = 0; i < s.joints_count; ++i) in[(std::size_t)(s.joints[i] - d->nodes)] = 1;
        for (std::size_t i = 0; i < d->nodes_count; ++i) // below a joint
        {
            for (const cgltf_node* n = &d->nodes[i]; n != nullptr && !in[i]; n = n->parent)
                for (std::size_t k = 0; k < s.joints_count && !in[i]; ++k)
                    if (s.joints[k] == n) in[i] = 1;
        }
        for (std::size_t i = 0; i < s.joints_count; ++i) // above
            for (const cgltf_node* n = s.joints[i]; n != nullptr; n = n->parent) in[(std::size_t)(n - d->nodes)] = 1;
    }
    std::vector<Builder::Node> nodes;
    std::vector<int> number(d->nodes_count, -1), node;
    // parents first
    std::vector<const cgltf_node*> open;
    for (std::size_t i = 0; i < d->nodes_count; ++i)
        if (d->nodes[i].parent == nullptr) open.push_back(&d->nodes[i]);
    for (std::size_t k = 0; k < open.size(); ++k)
    {
        const cgltf_node* n = open[k];
        const std::size_t i = (std::size_t)(n - d->nodes);
        for (std::size_t c = 0; c < n->children_count; ++c) open.push_back(n->children[c]);
        if (!in[i]) continue;
        number[i] = (int)nodes.size();
        node.push_back((int)i);
        nodes.push_back({n->parent != nullptr ? number[(std::size_t)(n->parent - d->nodes)] : -1, nodeName(*g, n), restOf(*n)});
    }
    SkelP s = makeSkeleton(nodes, __func__);
    if (s == nullptr) return 0;
    for (int& x : s->source) x = node[(std::size_t)x];
    return add(KSkeleton, s);
}

std::int32_t ozz_gltf_animation_count(double gltf) { GMOZ_GLTF(0); return (int)g->d->animations_count; }

std::string ozz_gltf_animation_name(double gltf, std::int32_t index)
{
    GMOZ_GLTF("");
    if (index < 0 || index >= (int)g->d->animations_count) { fail(InvalidArgument, __func__, "animation %d: the file has %d", index, (int)g->d->animations_count); return ""; }
    const char* n = g->d->animations[index].name;
    return n != nullptr && n[0] != 0 ? n : "animation_" + std::to_string(index);
}

double ozz_gltf_animation(double gltf, std::int32_t index, double skeleton)
{
    GMOZ_GLTF(0);
    const std::string name = ozz_gltf_animation_name(gltf, index);
    if (name.empty()) return 0;
    SkelP s = get<Skel>(skeleton, KSkeleton);
    if (s == nullptr || !load(*g, __func__)) return 0;
    const cgltf_animation& a = g->d->animations[index];
    const std::vector<int> joints = jointsOf(*g, *s);
    double start = 1e30, end = -1e30;
    for (std::size_t i = 0; i < a.channels_count; ++i)
    {
        const std::vector<float> t = floats(a.channels[i].sampler->input, 1);
        if (t.empty() || a.channels[i].target_path == cgltf_animation_path_type_weights) continue;
        start = std::min(start, (double)t.front());
        end = std::max(end, (double)t.back());
    }
    if (!(end - start <= kLongest)) { fail(InvalidData, __func__, "animation %d is %g seconds long", (int)index, end - start); return 0; }
    auto r = std::make_shared<Raw>();
    r->skel = s;
    r->up = s->from;
    r->a.duration = (float)std::max(end - start, 1.0 / 30);
    r->a.name = name.c_str();
    restKeys(*r, *s);
    int used = 0;
    for (std::size_t i = 0; i < a.channels_count; ++i)
    {
        const cgltf_animation_channel& c = a.channels[i];
        if (c.target_node == nullptr) continue;
        const int j = joints[(std::size_t)(c.target_node - g->d->nodes)];
        if (j < 0) continue;
        auto& t = r->a.tracks[(std::size_t)j];
        const bool turns = c.target_path == cgltf_animation_path_type_rotation;
        if (!turns && c.target_path != cgltf_animation_path_type_translation && c.target_path != cgltf_animation_path_type_scale) continue;
        const Keys k = straight(*c.sampler, turns ? 4 : 3, start, r->a.duration);
        if (k.times.empty()) continue;
        ++used;
        if (turns) t.rotations.clear();
        else if (c.target_path == cgltf_animation_path_type_translation) t.translations.clear();
        else t.scales.clear();
        for (std::size_t n = 0; n < k.times.size(); ++n)
        {
            const auto& v = k.values[n];
            if (turns) t.rotations.push_back({k.times[n], fq(normalized(Q4{v[0], v[1], v[2], v[3]}))});
            else if (c.target_path == cgltf_animation_path_type_translation) t.translations.push_back({k.times[n], {v[0], v[1], v[2]}});
            else t.scales.push_back({k.times[n], {v[0], v[1], v[2]}});
        }
    }
    if (used == 0) { fail(Mismatch, __func__, "\"%s\" moves no joint of this skeleton", name.c_str()); return 0; }
    return add(KRaw, r);
}

double ozz_gltf_mesh(double gltf, double skeleton)
{
    GMOZ_GLTF(0);
    SkelP s = get<Skel>(skeleton, KSkeleton);
    if (s == nullptr || !load(*g, __func__)) return 0;
    const cgltf_data* d = g->d;
    const std::vector<int> joints = jointsOf(*g, *s);
    auto mesh = std::make_shared<Mesh>();
    std::vector<M4> bind;
    auto bone = [&](int joint, const M4& inverseBind) -> int {
        for (std::size_t b = 0; b < bind.size(); ++b)
        {
            if (mesh->bones[b].joint != joint) continue;
            double most = 0;
            for (int i = 0; i < 16; ++i) most = std::max(most, std::fabs(bind[b].m[i] - inverseBind.m[i]));
            if (most < 1e-5) return (int)b;
        }
        bind.push_back(inverseBind);
        mesh->bones.push_back({joint, s->name(joint), simdMatrix(inverseBind)});
        return (int)bind.size() - 1;
    };
    std::vector<Shape> shapes;
    for (std::size_t i = 0; i < d->nodes_count; ++i)
    {
        const cgltf_node& n = d->nodes[i];
        if (n.mesh == nullptr) continue;
        std::vector<int> bones;
        int rigid = -1;
        if (n.skin != nullptr)
        {
            const std::vector<float> m = floats(n.skin->inverse_bind_matrices, 16);
            bool all = true;
            for (std::size_t k = 0; k < n.skin->joints_count && all; ++k)
            {
                const int j = joints[(std::size_t)(n.skin->joints[k] - d->nodes)];
                if (j < 0) { all = false; break; } // another character of the same file
                M4 b;
                if (m.size() >= (k + 1) * 16)
                    for (std::size_t f = 0; f < 16; ++f) b.m[f] = m[k * 16 + f];
                bones.push_back(bone(j, b));
            }
            if (!all) continue;
        }
        else if (joints[i] >= 0) rigid = bone(joints[i], M4());
        else continue;
        if (mesh->bones.size() > 256) { fail(NotSupported, __func__, "the meshes use more than 256 joints"); return 0; }
        for (std::size_t p = 0; p < n.mesh->primitives_count; ++p)
        {
            Shape shape;
            if (!primitive(*g, n.mesh->primitives[p], bones, rigid, shape)) return 0;
            if (!shape.vertices.empty()) shapes.push_back(std::move(shape));
        }
    }
    if (shapes.empty()) { fail(NotFound, __func__, "the skeleton moves no mesh of this file"); return 0; }
    std::stable_sort(shapes.begin(), shapes.end(), [](const Shape& a, const Shape& b) { return a.material < b.material; });
    for (std::size_t i = 0; i < shapes.size(); ++i)
    {
        const Shape& x = shapes[i];
        if (i == 0 || shapes[i - 1].material != x.material)
        {
            Part part{(int)mesh->vertices.size(), 0, -1, ""};
            if (x.material >= 0)
            {
                const cgltf_material& m = d->materials[x.material];
                if (m.name != nullptr) part.name = m.name;
                const cgltf_texture* t = m.has_pbr_metallic_roughness ? m.pbr_metallic_roughness.base_color_texture.texture : nullptr;
                if (t != nullptr && t->image != nullptr) part.image = (int)(t->image - d->images);
            }
            mesh->parts.push_back(part);
        }
        mesh->vertices.insert(mesh->vertices.end(), x.vertices.begin(), x.vertices.end());
        mesh->parts.back().count += (int)x.vertices.size();
    }
    return add(KMesh, mesh);
}

std::int32_t ozz_gltf_image_count(double gltf) { GMOZ_GLTF(0); return (int)g->d->images_count; }

std::int32_t ozz_gltf_image_size(double gltf, std::int32_t index)
{
    GMOZ_GLTF(0);
    const std::uint8_t* data;
    std::size_t size;
    return image(*g, index, data, size, __func__) ? (int)size : 0;
}

std::int32_t ozz_gltf_image_write(double gltf, std::int32_t index, GMBuffer buffer, std::int32_t offset)
{
    GMOZ_GLTF(0);
    const std::uint8_t* data;
    std::size_t size;
    if (!image(*g, index, data, size, __func__)) return 0;
    std::uint8_t* out = room(buffer, offset, size, __func__);
    if (out == nullptr) return 0;
    std::memcpy(out, data, size);
    written(out, size);
    return (int)size;
}
