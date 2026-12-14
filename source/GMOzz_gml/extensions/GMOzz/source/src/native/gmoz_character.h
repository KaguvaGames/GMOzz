// GMOzz: a character and what belongs to it. Used by gmoz_character.cpp (time and pose), gmoz_ik.cpp (IK) and
// gmoz_character_api.cpp (the functions GameMaker calls).
//
// ozz_update moves time on (one character after the other: it makes events and drops playbacks) and then poses everyone,
// which the threads share. IK waits until something reads the pose, because its targets are usually set in between.
#pragma once

#include "gmoz_common.h"

#include <optional>

namespace gmoz
{

constexpr int kLayers = 16;

struct Entry
{
    AnimP anim;
    double handle = 0; // of the animation
    double x = 0, y = 0, weight = 0;
    std::unique_ptr<oz::SamplingJob::Context> context;
};

struct Playback
{
    Character* owner = nullptr;
    double handle = 0;
    int layer = 0;
    std::vector<Entry> entries;
    bool blend = false, loop = true, ended = false, fresh = true;
    double phase = 0, speed = 1, fade = 0, age = 0, fadeOut = 0;
    double stop = -1, stopAge = 0; // fading out because of ozz_layer_stop
    double blendX = 0, blendY = 0;
    double weight = 0; // its share of the layer, as of the last update

    double duration() const;
    const Entry* main() const; // the one with the largest weight
    void mix();                // the weights of a blend space
};

struct Layer
{
    double weight = 1, target = 1, rate = 0; // rate: weight per second
    bool additive = false;
    std::shared_ptr<Mask> mask;
    double maskHandle = 0;
    std::vector<std::shared_ptr<Playback>> playing; // oldest first
};

struct Ik
{
    Character* owner = nullptr;
    double handle = 0;
    int start = 0, mid = 0, end = 0;
    bool active = false, axisKnown = false, reached = false;
    V3 target, pole, axis;
    double weight = 1, soften = 1, twist = 0;
};

struct Aim
{
    Character* owner = nullptr;
    double handle = 0;
    std::vector<int> joints; // the joint itself first, then up the tree
    bool active = false, started = false, reached = false;
    V3 target, forward, offset;
    double weight = 1, maxAngle = 80, time = 0.1, chainWeight = 0.5;
    double now = 0, angle = 0; // weight in use; degrees
    V3 look;                   // smoothed direction, model space
};

struct Foot
{
    Character* owner = nullptr;
    double handle = 0;
    Ik leg;
    double height = 0; // model units
    double weight = 1, align = 1, time = 0.08;
    bool grounded = false, started = false;
    double ground = 0, smooth = 0;
    V3 normal, smoothNormal;
    V3 ankle;  // where the animation puts it, model space
    Q4 turned; // and its rotation
};

struct Turn
{
    int joint;
    Q4 q; // model space
};

struct Character
{
    double handle = 0, skelHandle = 0;
    SkelP skel;
    int group = 0;
    double user = kNoone;
    bool visible = true, rootMotion = false;
    double speed = 1, x = 0, y = 0, z = 0, yaw = 0, scale = 1;
    V3 moved;
    double turnedYaw = 0;
    double footWeight = 1, pelvisTime = 0.1, pelvis = 0; // pelvis: room units
    bool pelvisStarted = false;
    std::vector<Layer> layers{1};
    std::vector<std::shared_ptr<Ik>> iks;
    std::vector<std::shared_ptr<Aim>> aims;
    std::vector<std::shared_ptr<Foot>> feet;
    std::vector<Turn> turns;

    std::vector<om::SoaTransform> animated, solvedLocals;
    std::vector<om::Float4x4> models;
    bool isPosed = false, isSolved = false, modelsTouched = false;
    double pending = 0; // seconds the IK has not seen yet

    bool hasIk() const { return !iks.empty() || !aims.empty() || !feet.empty(); }
    const std::vector<om::SoaTransform>& locals() const { return hasIk() ? solvedLocals : animated; }
    double units() const { return skel->scale * scale; } // room units per model unit
};

extern std::vector<std::shared_ptr<Character>> g_characters; // in the order they were made
extern std::optional<gm::wire::GMFunction> g_callback;
extern int g_posed;
extern double g_updateMs, g_writeMs;

double smooth(double t);                    // 0 - 1, soft at both ends
double follow(double seconds, double time); // share of the way to go; 95 % is done after `time`
M4 worldMatrix(const Character& c);
void advance(Character& c, double seconds);
void animate(Character& c);
void solve(Character& c);                              // animates too when it has to
inline void unsolve(Character& c) { if (c.hasIk()) c.isSolved = false; } // something the IK depends on changed
void solveIk(Character& c, const M4& world, double seconds);
void turnLocal(std::vector<om::SoaTransform>& locals, int joint, Q4 q); // by a rotation in the joint's own space, after its animation
inline V3 positionOf(const om::Float4x4& m) { return lane3(m.cols[3]); }
std::vector<Character*> members(int group, const Skel* skel = nullptr); // the visible ones

} // namespace gmoz
