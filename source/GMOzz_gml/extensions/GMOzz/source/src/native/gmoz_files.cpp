// Loading and saving ozz files. ozz itself trusts what it reads, so everything is checked here first: counts against the
// bytes that are there, and the key frame tables of animations, which would send its sampler out of their arrays.
#include "gmoz_common.h"

#include "ozz/base/io/archive.h"
#include "ozz/base/encode/group_varint.h"
#define OZZ_INCLUDE_PRIVATE_HEADER
#include "animation/runtime/animation_keyframe.h"

namespace gmoz
{
namespace
{

constexpr char kExtras[] = "gmozz-extras"; // after the object of ozz: what ozz files have no room for
constexpr std::uint32_t kExtrasVersion = 1;

// Reads an archive of either byte order without ever leaving it: beyond the end everything is 0 and good() is false
class Reader
{
public:
    Reader(const std::uint8_t* data, std::size_t size) : p_(data), size_(size) {}
    bool good() const { return good_; }
    void bad() { good_ = false; }
    std::size_t left() const { return size_ - at_; }
    std::size_t at() const { return at_; }
    void seek(std::size_t at) { at_ = std::min(at, size_); }
    void swap(bool on) { swap_ = on; }
    bool swapped() const { return swap_; }
    const std::uint8_t* here() const { return p_ + at_; }
    bool skip(std::uint64_t n)
    {
        if (n > left()) { good_ = false; at_ = size_; return false; }
        at_ += (std::size_t)n;
        return true;
    }
    template <typename T> T get()
    {
        T v{};
        many(&v, 1);
        return v;
    }
    template <typename T> void many(T* out, std::size_t count)
    {
        const std::size_t n = count * sizeof(T);
        if (count > left() / sizeof(T)) { good_ = false; at_ = size_; std::memset((void*)out, 0, n); return; }
        std::memcpy((void*)out, p_ + at_, n);
        at_ += n;
        if (swap_ && sizeof(T) > 1)
            for (std::size_t i = 0; i < count; ++i) std::reverse((std::uint8_t*)(out + i), (std::uint8_t*)(out + i + 1));
    }
    template <typename T> std::vector<T> list()
    {
        std::vector<T> v;
        const std::uint32_t n = get<std::uint32_t>();
        if (n > left() / sizeof(T)) { good_ = false; at_ = size_; return v; }
        v.resize(n);
        if (n > 0) many(v.data(), n);
        return v;
    }
    std::string text()
    {
        const std::vector<char> v = list<char>();
        return std::string(v.begin(), v.end());
    }
    bool tag(const char* t) // with its final 0. Moves on only when it is there
    {
        const std::size_t n = std::strlen(t) + 1;
        if (n > left() || std::memcmp(here(), t, n) != 0) return false;
        at_ += n;
        return true;
    }

private:
    const std::uint8_t* p_;
    std::size_t size_, at_ = 0;
    bool good_ = true, swap_ = false;
};

class ReadStream : public ozz::io::Stream
{
public:
    ReadStream(const std::uint8_t* data, std::size_t size) : p_(data), size_(size) {}
    bool opened() const override { return true; }
    size_t Read(void* buffer, size_t n) override
    {
        const std::size_t have = std::min(n, size_ - at_);
        if (have > 0) std::memcpy(buffer, p_ + at_, have);
        if (have < n) std::memset((std::uint8_t*)buffer + have, 0, n - have);
        at_ += have;
        return n;
    }
    size_t Write(const void*, size_t) override { return 0; }
    int Seek(int offset, Origin origin) override
    {
        const long long to = offset + (origin == kSet ? 0LL : origin == kCurrent ? (long long)at_ : (long long)size_);
        if (to < 0 || to > (long long)size_) return -1;
        at_ = (std::size_t)to;
        return 0;
    }
    int Tell() const override { return (int)at_; }
    size_t Size() const override { return size_; }

private:
    const std::uint8_t* p_;
    std::size_t size_, at_ = 0;
};

class WriteStream : public ozz::io::Stream
{
public:
    std::vector<std::uint8_t> bytes;
    bool opened() const override { return true; }
    size_t Read(void*, size_t) override { return 0; }
    size_t Write(const void* buffer, size_t n) override
    {
        const std::uint8_t* p = (const std::uint8_t*)buffer;
        if (n > 0) bytes.insert(bytes.end(), p, p + n);
        return n;
    }
    int Seek(int, Origin) override { return -1; }
    int Tell() const override { return (int)bytes.size(); }
    size_t Size() const override { return bytes.size(); }
    template <typename T> void put(const T& v) { Write(&v, sizeof(T)); }
    void text(const std::string& s)
    {
        put((std::uint32_t)s.size());
        Write(s.data(), s.size());
    }
};

// ---------------------------------------------------------------------------------------------------------------------
// Checks
// ---------------------------------------------------------------------------------------------------------------------

bool checkSkeleton(Reader r)
{
    if (r.get<std::uint32_t>() != 2) return false;
    const std::int32_t joints = r.get<std::int32_t>(), chars = r.get<std::int32_t>();
    if (!r.good() || joints < 1 || joints > oz::Skeleton::kMaxJoints || chars < joints || (std::size_t)chars > r.left()) return false;
    const std::uint8_t* names = r.here();
    if (names[chars - 1] != 0 || std::count(names, names + chars, (std::uint8_t)0) != joints) return false;
    r.skip((std::uint64_t)chars);
    for (int i = 0; i < joints; ++i)
    {
        const std::int16_t parent = r.get<std::int16_t>();
        if (parent < -1 || parent >= i) return false;
    }
    std::vector<float> pose((std::size_t)(joints + 3) / 4 * 40);
    r.many(pose.data(), pose.size());
    return r.good() && std::all_of(pose.begin(), pose.end(), [](float f) { return std::isfinite(f); });
}

bool checkAnimationSize(Reader r)
{
    if (r.get<std::uint32_t>() != 7) return false;
    const float duration = r.get<float>();
    std::uint32_t n[12];
    r.many(n, 12); // tracks, name, timepoints, T, R, S, then (entries, offsets) of T, R, S
    if (!r.good() || !(duration > 0 && duration <= kLongest)) return false;
    if (n[0] < 1 || n[0] > oz::Skeleton::kMaxJoints || n[2] < 1 || n[2] > 65535) return false;
    const std::uint64_t ratio = n[2] <= 255 ? 1 : 2, rounded = (n[0] + 3) / 4 * 4;
    std::uint64_t bytes = (std::uint64_t)n[1] + (std::uint64_t)n[2] * 4 + 12;
    for (int c = 0; c < 3; ++c)
    {
        if (n[3 + c] < rounded * 2) return false;
        bytes += (std::uint64_t)n[3 + c] * (6 + ratio + 2) + n[6 + c * 2] + (std::uint64_t)n[7 + c * 2] * 4;
    }
    return bytes <= r.left();
}

// Walks through the keys as the sampler does
bool checkKeys(const oz::Animation& a, const oz::Animation::KeyframesCtrlConst& c)
{
    const std::size_t tracks = (std::size_t)a.num_soa_tracks() * 4, keys = c.previouses.size();
    const ozz::span<const float> times = a.timepoints();
    const bool wide = times.size() > 255;
    auto timeOf = [&](std::size_t k) -> std::size_t {
        if (!wide) return (std::size_t)c.ratios[k];
        std::uint16_t v;
        std::memcpy(&v, c.ratios.data() + k * 2, 2);
        return v;
    };
    for (std::size_t k = 0; k < keys; ++k)
        if (timeOf(k) >= times.size()) return false;
    std::vector<std::int32_t> owner(keys, -1); // which track a key is the newest of
    std::vector<std::uint32_t> entries(tracks);
    for (std::size_t k = 0; k < tracks; ++k)
    {
        if (c.previouses[tracks + k] != tracks || timeOf(k) != 0) return false;
        owner[tracks + k] = (std::int32_t)k;
        entries[k] = (std::uint32_t)(tracks + k);
    }
    const std::size_t frames = c.iframe_desc.size() / 2;
    if (c.iframe_desc.size() % 2 != 0) return false;
    if (frames > 0 && (!(c.iframe_interval > 1e-4f) || (std::size_t)(.5f + 1.f / c.iframe_interval) > frames)) return false;
    std::size_t frame = 0;
    std::vector<std::uint32_t> decoded(tracks);
    for (std::size_t next = tracks * 2;; ++next)
    {
        for (; frame < frames && c.iframe_desc[frame * 2 + 1] + 1 <= next; ++frame)
        {
            if (c.iframe_desc[frame * 2 + 1] + 1 != next) return false;
            std::size_t at = c.iframe_desc[frame * 2]; // group varint: one byte with four lengths, then four numbers
            for (std::size_t g = 0; g < tracks / 4; ++g)
            {
                if (at >= c.iframe_entries.size()) return false;
                const std::uint32_t head = (std::uint32_t)c.iframe_entries[at];
                at += 1 + 4 + (head & 3) + (head >> 2 & 3) + (head >> 4 & 3) + (head >> 6 & 3);
            }
            if (at > c.iframe_entries.size()) return false;
            // the decoder reads whole words, so it gets its own copy with room behind it
            std::vector<ozz::byte> copy(c.iframe_entries.begin() + c.iframe_desc[frame * 2], c.iframe_entries.begin() + at);
            copy.resize(copy.size() + 16);
            ozz::DecodeGV4Stream(ozz::span<const ozz::byte>(copy.data(), copy.size()), ozz::make_span(decoded));
            if (decoded != entries) return false;
        }
        if (next >= keys) break;
        const std::size_t back = c.previouses[next];
        if (back == 0 || back > next || owner[next - back] < 0) return false;
        const std::int32_t track = owner[next - back];
        if (timeOf(next) <= timeOf(next - back)) return false;
        owner[next - back] = -1;
        owner[next] = track;
        entries[(std::size_t)track] = (std::uint32_t)next;
    }
    return frame == frames;
}

bool checkAnimation(const oz::Animation& a)
{
    float last = -1;
    for (float t : a.timepoints())
    {
        if (!(t > last) || t > 1.001f) return false; // the builder rounds
        last = t;
    }
    return a.timepoints()[0] == 0 && checkKeys(a, a.translations_ctrl()) && checkKeys(a, a.rotations_ctrl()) && checkKeys(a, a.scales_ctrl());
}

// ---------------------------------------------------------------------------------------------------------------------
// Extras
// ---------------------------------------------------------------------------------------------------------------------

void putMotion(WriteStream& w, const Motion& m, int up)
{
    w.put((std::int32_t)up);
    w.put((std::uint32_t)m.keys.size());
    for (const MotionKey& k : m.keys) w.put(k);
}

bool getMotion(Reader& r, Motion& m, int& up)
{
    up = r.get<std::int32_t>();
    m.keys = r.list<MotionKey>();
    double last = -1;
    for (const MotionKey& k : m.keys)
    {
        if (!allFinite(k.time, k.x, k.y, k.z, k.yaw) || !(k.time > last)) return false;
        last = k.time;
    }
    return r.good() && up >= 0 && up <= 3;
}

void putExtras(WriteStream& w, const WriteStream& body)
{
    w.Write(kExtras, sizeof(kExtras));
    w.put(kExtrasVersion);
    w.put((std::uint32_t)body.bytes.size());
    w.Write(body.bytes.data(), body.bytes.size());
}

// Finds the extras behind an object. `end` moves behind them. Extras that are not whole come back empty: reading them fails
bool findExtras(const std::uint8_t* data, std::size_t size, std::size_t& end, Reader& out)
{
    Reader r(data, size);
    r.seek(end);
    out = Reader(r.here(), 0);
    if (r.left() < sizeof(kExtras)) return r.left() > 0 && std::memcmp(r.here(), kExtras, r.left()) == 0; // cut off in the name
    if (!r.tag(kExtras)) return false;
    const std::uint32_t version = r.get<std::uint32_t>(), bytes = r.get<std::uint32_t>();
    if (!r.good() || bytes > r.left()) return true;
    out = Reader(r.here(), bytes);
    end = r.at() + bytes;
    return version == kExtrasVersion;
}

// ---------------------------------------------------------------------------------------------------------------------
// Objects
// ---------------------------------------------------------------------------------------------------------------------

template <typename T> std::size_t ozzLoad(const std::uint8_t* data, std::size_t size, T& out)
{
    ReadStream s(data, size);
    ozz::io::IArchive archive(&s);
    archive >> out;
    return (std::size_t)s.Tell();
}

double damaged(const char* what) { fail(InvalidData, "ozz_load_buffer", "this %s file is damaged, or of another version of ozz", what); return 0; }

template <typename Key> bool rawKeys(Reader& r, ozz::vector<Key>& out, float duration)
{
    constexpr int kValues = sizeof(Key) / 4;
    const std::uint32_t n = r.get<std::uint32_t>();
    if (n == 0) return r.good();
    if (r.get<std::uint32_t>() != 1 || n > r.left() / sizeof(Key)) return false;
    out.resize(n);
    float last = -1;
    for (Key& k : out)
    {
        float f[kValues];
        r.many(f, kValues);
        for (float v : f)
            if (!std::isfinite(v)) return false;
        if (!(f[0] > last) || f[0] > duration) return false;
        last = f[0];
        std::memcpy((void*)&k, f, sizeof(Key));
    }
    return r.good();
}

double loadRaw(Reader r, const std::uint8_t* data, std::size_t size, std::size_t& end)
{
    auto raw = std::make_shared<Raw>();
    if (r.get<std::uint32_t>() != 3) return damaged("raw animation");
    raw->a.duration = r.get<float>();
    const std::uint32_t tracks = r.get<std::uint32_t>();
    if (!r.good() || !(raw->a.duration > 0 && raw->a.duration <= kLongest) || tracks < 1 || tracks > oz::Skeleton::kMaxJoints || r.get<std::uint32_t>() != 1) return damaged("raw animation");
    raw->a.tracks.resize(tracks);
    for (auto& t : raw->a.tracks)
        if (!rawKeys(r, t.translations, raw->a.duration) || !rawKeys(r, t.rotations, raw->a.duration) || !rawKeys(r, t.scales, raw->a.duration)) return damaged("raw animation");
    raw->a.name = r.text().c_str();
    if (!r.good() || !raw->a.Validate()) return damaged("raw animation");
    end = r.at();
    Reader x(nullptr, 0);
    if (findExtras(data, size, end, x) && !getMotion(x, raw->motion, raw->up)) return damaged("raw animation");
    return add(KRaw, raw);
}

double loadMesh(Reader r, std::size_t& end)
{
    auto mesh = std::make_shared<Mesh>();
    if (r.get<std::uint32_t>() != 1) return damaged("mesh");
    const std::uint32_t parts = r.get<std::uint32_t>();
    if (!r.good() || parts > 4096) return damaged("mesh");
    if (parts > 0 && r.get<std::uint32_t>() != 1) return damaged("mesh");
    std::vector<Vertex> corner;
    for (std::uint32_t i = 0; i < parts; ++i)
    {
        const auto positions = r.list<float>(), normals = r.list<float>();
        r.list<float>(); // tangents
        const auto uvs = r.list<float>();
        const auto colors = r.list<std::uint8_t>();
        const auto joints = r.list<std::uint16_t>();
        const auto weights = r.list<float>();
        const std::size_t n = positions.size() / 3;
        if (!r.good() || n == 0) { if (r.good()) continue; return damaged("mesh"); }
        const std::size_t influences = joints.size() / n;
        if (joints.size() != influences * n || (influences > 0 && weights.size() != (influences - 1) * n)) return damaged("mesh");
        for (std::size_t v = 0; v < n; ++v)
        {
            Vertex c{};
            std::memcpy(&c.px, &positions[v * 3], 12);
            if (normals.size() == n * 3) std::memcpy(&c.nx, &normals[v * 3], 12);
            std::memset(c.color, 255, 4);
            if (colors.size() == n * 4) std::memcpy(c.color, &colors[v * 4], 4);
            if (uvs.size() == n * 2) std::memcpy(&c.u, &uvs[v * 2], 8);
            // the four heaviest joints. The weight of the last one is what the others leave
            std::vector<std::pair<float, int>> w;
            float rest = 1;
            for (std::size_t k = 0; k < influences; ++k)
            {
                const float f = k + 1 < influences ? weights[v * (influences - 1) + k] : std::max(rest, 0.0f);
                rest -= f;
                w.push_back({f, joints[v * influences + k]});
            }
            if (w.empty()) w.push_back({1.0f, 0});
            std::stable_sort(w.begin(), w.end(), [](const auto& a, const auto& b) { return a.first > b.first; });
            w.resize(4, {0.0f, 0});
            const float sum = w[0].first + w[1].first + w[2].first + w[3].first;
            for (int k = 0; k < 4; ++k)
            {
                if (w[(std::size_t)k].second > 255) { fail(NotSupported, "ozz_load_buffer", "a mesh can use 256 joints"); return 0; }
                c.joints[k] = (std::uint8_t)w[(std::size_t)k].second;
                c.weights[k] = sum > 0 ? w[(std::size_t)k].first / sum : k == 0 ? 1.0f : 0.0f;
            }
            corner.push_back(c);
        }
    }
    const auto triangles = r.list<std::uint16_t>(), remaps = r.list<std::uint16_t>();
    const std::uint32_t bones = r.get<std::uint32_t>();
    if (!r.good() || bones != remaps.size() || bones > 256 || triangles.size() % 3 != 0) return damaged("mesh");
    for (std::uint32_t i = 0; i < bones; ++i)
    {
        M4 m;
        float f[16];
        r.many(f, 16);
        for (int k = 0; k < 16; ++k) m.m[k] = f[k];
        mesh->bones.push_back({remaps[i], "", simdMatrix(m)});
    }
    if (bones == 0) mesh->bones.push_back({0, "", om::Float4x4::identity()});
    mesh->vertices.reserve(triangles.size());
    for (std::uint16_t t : triangles)
    {
        if (t >= corner.size()) return damaged("mesh");
        mesh->vertices.push_back(corner[t]);
        for (std::uint8_t k : corner[t].joints)
            if (k >= mesh->bones.size()) return damaged("mesh");
    }
    if (!r.good()) return damaged("mesh");
    mesh->parts.push_back({0, (int)mesh->vertices.size(), -1, ""});
    end = r.at();
    return add(KMesh, mesh);
}

int s_end = 0;

template <typename T> void ozzSave(WriteStream& w, const T& thing)
{
    ozz::io::OArchive archive(&w);
    archive << thing;
}

bool saved(double handle, WriteStream& w, const char* who)
{
    const int kind = kindOf(handle);
    WriteStream x;
    if (kind == KSkeleton)
    {
        const Skel* s = peek<Skel>(handle, KSkeleton);
        if (s == nullptr) return false;
        ozzSave(w, s->sk);
        x.put((std::int32_t)s->from);
        x.put((std::int32_t)s->to);
        x.put(s->scale);
        x.put((std::uint32_t)s->source.size());
        for (int i : s->source) x.put((std::int32_t)i);
        x.put(s->facing.x);
        x.put(s->facing.y);
        x.put(s->facing.z);
    }
    else if (kind == KRaw)
    {
        const Raw* r = peek<Raw>(handle, KRaw);
        if (r == nullptr) return false;
        ozzSave(w, r->a);
        putMotion(x, r->motion, r->up);
    }
    else
    {
        const Anim* a = peek<Anim>(handle, KAnimation);
        if (a == nullptr)
        {
            if (kind != KNone && kind != KAnimation) fail(NotSupported, who, "only skeletons, animations and raw animations can be saved");
            return false;
        }
        ozzSave(w, a->a);
        putMotion(x, a->motion, a->up);
        x.put((std::uint32_t)a->events.size());
        for (const Event& e : a->events) { x.put(e.time); x.text(e.name); x.put(e.value); }
        x.put((std::uint32_t)a->curves.size());
        for (const auto& c : a->curves)
        {
            x.text(c->name);
            x.put((std::uint8_t)c->step);
            x.put((std::uint32_t)c->keys.size());
            for (const auto& k : c->keys) { x.put(k.first); x.put(k.second); }
        }
    }
    putExtras(w, x);
    return true;
}

} // namespace
} // namespace gmoz

using namespace gmoz;

double ozz_load_buffer(GMBuffer buffer, std::int32_t offset, std::int32_t size)
{
    s_end = 0;
    if (size < 0) size = (std::int32_t)std::min<std::uint64_t>(buffer.length() > (std::uint64_t)std::max(offset, 0) ? buffer.length() - (std::uint64_t)offset : 0, INT32_MAX);
    const std::uint8_t* data = input(buffer, offset, (std::uint64_t)size, __func__);
    if (data == nullptr) return 0;
    Reader r(data, (std::size_t)size);
    const std::uint8_t order = r.get<std::uint8_t>(); // 0 = big endian, 1 = little
    if (size < 8 || order > 1) { fail(InvalidData, __func__, "not an ozz file (glTF files: ozz_gltf_load_file)"); return 0; }
    r.swap(order == 0);
    std::size_t end = 0;
    double h = 0;
    if (r.tag("ozz-skeleton"))
    {
        if (!checkSkeleton(r)) return damaged("skeleton");
        auto s = std::make_shared<Skel>();
        end = ozzLoad(data, (std::size_t)size, s->sk);
        s->finish();
        Reader x(nullptr, 0);
        if (findExtras(data, (std::size_t)size, end, x))
        {
            const int from = x.get<std::int32_t>(), to = x.get<std::int32_t>();
            const double scale = x.get<double>();
            const std::vector<std::int32_t> source = x.list<std::int32_t>();
            const double fx = x.get<double>(), fy = x.get<double>(), fz = x.get<double>();
            if (!x.good() || !allFinite(fx, fy, fz) || from < 0 || from > 3 || to < 0 || to > 3 || !(scale > 0 && std::isfinite(scale)) || (int)source.size() != s->count()) return damaged("skeleton");
            s->facing = {fx, fy, fz};
            s->setAxes(from, to, scale);
            s->source.assign(source.begin(), source.end());
        }
        h = add(KSkeleton, s);
    }
    else if (r.tag("ozz-animation"))
    {
        if (!checkAnimationSize(r)) return damaged("animation");
        auto a = std::make_shared<Anim>();
        end = ozzLoad(data, (std::size_t)size, a->a);
        if (!checkAnimation(a->a)) return damaged("animation");
        Reader x(nullptr, 0);
        if (findExtras(data, (std::size_t)size, end, x))
        {
            if (!getMotion(x, a->motion, a->up)) return damaged("animation");
            for (std::uint32_t n = x.get<std::uint32_t>(); n > 0 && x.good(); --n)
            {
                Event e;
                e.time = x.get<double>();
                e.name = x.text();
                e.value = x.get<double>();
                if (!x.good() || !allFinite(e.time, e.value) || e.time < 0 || e.time > a->a.duration() * 1.0001) return damaged("animation");
                a->events.push_back(e);
            }
            for (std::uint32_t n = x.get<std::uint32_t>(); n > 0 && x.good(); --n)
            {
                auto c = std::make_unique<Curve>();
                c->name = x.text();
                c->step = x.get<std::uint8_t>() != 0;
                for (std::uint32_t k = x.get<std::uint32_t>(); k > 0 && x.good(); --k)
                {
                    const float t = x.get<float>(), v = x.get<float>();
                    c->keys.push_back({t, v});
                }
                if (!x.good() || !buildCurve(*c, a->a.duration())) return damaged("animation");
                a->curves.push_back(std::move(c));
            }
            if (!x.good()) return damaged("animation");
        }
        h = add(KAnimation, a);
    }
    else if (r.tag("ozz-raw_animation")) h = loadRaw(r, data, (std::size_t)size, end);
    else if (r.tag("ozz-sample-Mesh")) h = loadMesh(r, end);
    else { fail(InvalidData, __func__, "not an ozz skeleton, animation, raw animation or mesh"); return 0; }
    if (h != 0) s_end = (int)end;
    return h;
}

std::int32_t ozz_load_end() { return s_end; }

std::int32_t ozz_save_size(double handle)
{
    WriteStream w;
    return saved(handle, w, __func__) ? (std::int32_t)w.bytes.size() : 0;
}

std::int32_t ozz_save(double handle, GMBuffer buffer, std::int32_t offset)
{
    WriteStream w;
    if (!saved(handle, w, __func__)) return 0;
    std::uint8_t* out = room(buffer, offset, w.bytes.size(), __func__);
    if (out == nullptr) return 0;
    std::memcpy(out, w.bytes.data(), w.bytes.size());
    written(out, w.bytes.size());
    return (std::int32_t)w.bytes.size();
}
