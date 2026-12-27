/* AUTO-GENERATED ABI probe. Do not edit. */
#include <stddef.h>
#include <stdint.h>
#include <box3d/box3d.h>
#if defined(_WIN32)
#define SELENE_FFI_EXPORT __declspec(dllexport)
#else
#define SELENE_FFI_EXPORT __attribute__((visibility("default")))
#endif

#if defined(_MSC_VER)
#define SELENE_ABI_ALIGNOF(T) __alignof(T)
#else
#define SELENE_ABI_ALIGNOF(T) offsetof(struct { char c; T value; }, value)
#endif

typedef struct SeleneBox3DFFIAbiRecord {
    const char *type_name;
    const char *field_name;
    size_t size;
    size_t alignment;
    size_t offset;
} SeleneBox3DFFIAbiRecord;

static const SeleneBox3DFFIAbiRecord selene_ffi_abi_records[] = {
    { "b3Version", NULL, sizeof(b3Version), SELENE_ABI_ALIGNOF(b3Version), 0 },
    { "b3Version", "major", 0, 0, offsetof(b3Version, major) },
    { "b3Version", "minor", 0, 0, offsetof(b3Version, minor) },
    { "b3Version", "revision", 0, 0, offsetof(b3Version, revision) },
    { "b3Vec2", NULL, sizeof(b3Vec2), SELENE_ABI_ALIGNOF(b3Vec2), 0 },
    { "b3Vec2", "x", 0, 0, offsetof(b3Vec2, x) },
    { "b3Vec2", "y", 0, 0, offsetof(b3Vec2, y) },
    { "b3Vec3", NULL, sizeof(b3Vec3), SELENE_ABI_ALIGNOF(b3Vec3), 0 },
    { "b3Vec3", "x", 0, 0, offsetof(b3Vec3, x) },
    { "b3Vec3", "y", 0, 0, offsetof(b3Vec3, y) },
    { "b3Vec3", "z", 0, 0, offsetof(b3Vec3, z) },
    { "b3CosSin", NULL, sizeof(b3CosSin), SELENE_ABI_ALIGNOF(b3CosSin), 0 },
    { "b3CosSin", "cosine", 0, 0, offsetof(b3CosSin, cosine) },
    { "b3CosSin", "sine", 0, 0, offsetof(b3CosSin, sine) },
    { "b3Quat", NULL, sizeof(b3Quat), SELENE_ABI_ALIGNOF(b3Quat), 0 },
    { "b3Quat", "v", 0, 0, offsetof(b3Quat, v) },
    { "b3Quat", "s", 0, 0, offsetof(b3Quat, s) },
    { "b3Transform", NULL, sizeof(b3Transform), SELENE_ABI_ALIGNOF(b3Transform), 0 },
    { "b3Transform", "p", 0, 0, offsetof(b3Transform, p) },
    { "b3Transform", "q", 0, 0, offsetof(b3Transform, q) },
    { "b3Matrix3", NULL, sizeof(b3Matrix3), SELENE_ABI_ALIGNOF(b3Matrix3), 0 },
    { "b3AABB", NULL, sizeof(b3AABB), SELENE_ABI_ALIGNOF(b3AABB), 0 },
    { "b3AABB", "lowerBound", 0, 0, offsetof(b3AABB, lowerBound) },
    { "b3AABB", "upperBound", 0, 0, offsetof(b3AABB, upperBound) },
    { "b3Plane", NULL, sizeof(b3Plane), SELENE_ABI_ALIGNOF(b3Plane), 0 },
    { "b3Plane", "normal", 0, 0, offsetof(b3Plane, normal) },
    { "b3Plane", "offset", 0, 0, offsetof(b3Plane, offset) },
    { "b3SegmentDistanceResult", NULL, sizeof(b3SegmentDistanceResult), SELENE_ABI_ALIGNOF(b3SegmentDistanceResult), 0 },
    { "b3SegmentDistanceResult", "point1", 0, 0, offsetof(b3SegmentDistanceResult, point1) },
    { "b3SegmentDistanceResult", "fraction1", 0, 0, offsetof(b3SegmentDistanceResult, fraction1) },
    { "b3SegmentDistanceResult", "point2", 0, 0, offsetof(b3SegmentDistanceResult, point2) },
    { "b3SegmentDistanceResult", "fraction2", 0, 0, offsetof(b3SegmentDistanceResult, fraction2) },
    { "b3WorldId", NULL, sizeof(b3WorldId), SELENE_ABI_ALIGNOF(b3WorldId), 0 },
    { "b3WorldId", "index1", 0, 0, offsetof(b3WorldId, index1) },
    { "b3WorldId", "generation", 0, 0, offsetof(b3WorldId, generation) },
    { "b3BodyId", NULL, sizeof(b3BodyId), SELENE_ABI_ALIGNOF(b3BodyId), 0 },
    { "b3BodyId", "index1", 0, 0, offsetof(b3BodyId, index1) },
    { "b3BodyId", "world0", 0, 0, offsetof(b3BodyId, world0) },
    { "b3BodyId", "generation", 0, 0, offsetof(b3BodyId, generation) },
    { "b3ShapeId", NULL, sizeof(b3ShapeId), SELENE_ABI_ALIGNOF(b3ShapeId), 0 },
    { "b3ShapeId", "index1", 0, 0, offsetof(b3ShapeId, index1) },
    { "b3ShapeId", "world0", 0, 0, offsetof(b3ShapeId, world0) },
    { "b3ShapeId", "generation", 0, 0, offsetof(b3ShapeId, generation) },
    { "b3JointId", NULL, sizeof(b3JointId), SELENE_ABI_ALIGNOF(b3JointId), 0 },
    { "b3JointId", "index1", 0, 0, offsetof(b3JointId, index1) },
    { "b3JointId", "world0", 0, 0, offsetof(b3JointId, world0) },
    { "b3JointId", "generation", 0, 0, offsetof(b3JointId, generation) },
    { "b3ContactId", NULL, sizeof(b3ContactId), SELENE_ABI_ALIGNOF(b3ContactId), 0 },
    { "b3ContactId", "index1", 0, 0, offsetof(b3ContactId, index1) },
    { "b3ContactId", "world0", 0, 0, offsetof(b3ContactId, world0) },
    { "b3ContactId", "padding", 0, 0, offsetof(b3ContactId, padding) },
    { "b3ContactId", "generation", 0, 0, offsetof(b3ContactId, generation) },
    { "b3Capacity", NULL, sizeof(b3Capacity), SELENE_ABI_ALIGNOF(b3Capacity), 0 },
    { "b3Capacity", "staticShapeCount", 0, 0, offsetof(b3Capacity, staticShapeCount) },
    { "b3Capacity", "dynamicShapeCount", 0, 0, offsetof(b3Capacity, dynamicShapeCount) },
    { "b3Capacity", "staticBodyCount", 0, 0, offsetof(b3Capacity, staticBodyCount) },
    { "b3Capacity", "dynamicBodyCount", 0, 0, offsetof(b3Capacity, dynamicBodyCount) },
    { "b3Capacity", "contactCount", 0, 0, offsetof(b3Capacity, contactCount) },
    { "b3WorldDef", NULL, sizeof(b3WorldDef), SELENE_ABI_ALIGNOF(b3WorldDef), 0 },
    { "b3WorldDef", "gravity", 0, 0, offsetof(b3WorldDef, gravity) },
    { "b3WorldDef", "restitutionThreshold", 0, 0, offsetof(b3WorldDef, restitutionThreshold) },
    { "b3WorldDef", "restitutionIterations", 0, 0, offsetof(b3WorldDef, restitutionIterations) },
    { "b3WorldDef", "enableRestitutionPropagation", 0, 0, offsetof(b3WorldDef, enableRestitutionPropagation) },
    { "b3WorldDef", "hitEventThreshold", 0, 0, offsetof(b3WorldDef, hitEventThreshold) },
    { "b3WorldDef", "contactHertz", 0, 0, offsetof(b3WorldDef, contactHertz) },
    { "b3WorldDef", "contactDampingRatio", 0, 0, offsetof(b3WorldDef, contactDampingRatio) },
    { "b3WorldDef", "contactSpeed", 0, 0, offsetof(b3WorldDef, contactSpeed) },
    { "b3WorldDef", "maximumLinearSpeed", 0, 0, offsetof(b3WorldDef, maximumLinearSpeed) },
    { "b3WorldDef", "isotropicInertiaTolerance", 0, 0, offsetof(b3WorldDef, isotropicInertiaTolerance) },
    { "b3WorldDef", "frictionCallback", 0, 0, offsetof(b3WorldDef, frictionCallback) },
    { "b3WorldDef", "restitutionCallback", 0, 0, offsetof(b3WorldDef, restitutionCallback) },
    { "b3WorldDef", "enableSleep", 0, 0, offsetof(b3WorldDef, enableSleep) },
    { "b3WorldDef", "enableContinuous", 0, 0, offsetof(b3WorldDef, enableContinuous) },
    { "b3WorldDef", "workerCount", 0, 0, offsetof(b3WorldDef, workerCount) },
    { "b3WorldDef", "enqueueTask", 0, 0, offsetof(b3WorldDef, enqueueTask) },
    { "b3WorldDef", "finishTask", 0, 0, offsetof(b3WorldDef, finishTask) },
    { "b3WorldDef", "userTaskContext", 0, 0, offsetof(b3WorldDef, userTaskContext) },
    { "b3WorldDef", "userData", 0, 0, offsetof(b3WorldDef, userData) },
    { "b3WorldDef", "createDebugShape", 0, 0, offsetof(b3WorldDef, createDebugShape) },
    { "b3WorldDef", "destroyDebugShape", 0, 0, offsetof(b3WorldDef, destroyDebugShape) },
    { "b3WorldDef", "userDebugShapeContext", 0, 0, offsetof(b3WorldDef, userDebugShapeContext) },
    { "b3WorldDef", "capacity", 0, 0, offsetof(b3WorldDef, capacity) },
    { "b3WorldDef", "internalValue", 0, 0, offsetof(b3WorldDef, internalValue) },
    { "b3MotionLocks", NULL, sizeof(b3MotionLocks), SELENE_ABI_ALIGNOF(b3MotionLocks), 0 },
    { "b3MotionLocks", "linearX", 0, 0, offsetof(b3MotionLocks, linearX) },
    { "b3MotionLocks", "linearY", 0, 0, offsetof(b3MotionLocks, linearY) },
    { "b3MotionLocks", "linearZ", 0, 0, offsetof(b3MotionLocks, linearZ) },
    { "b3MotionLocks", "angularX", 0, 0, offsetof(b3MotionLocks, angularX) },
    { "b3MotionLocks", "angularY", 0, 0, offsetof(b3MotionLocks, angularY) },
    { "b3MotionLocks", "angularZ", 0, 0, offsetof(b3MotionLocks, angularZ) },
    { "b3BodyDef", NULL, sizeof(b3BodyDef), SELENE_ABI_ALIGNOF(b3BodyDef), 0 },
    { "b3BodyDef", "type", 0, 0, offsetof(b3BodyDef, type) },
    { "b3BodyDef", "position", 0, 0, offsetof(b3BodyDef, position) },
    { "b3BodyDef", "rotation", 0, 0, offsetof(b3BodyDef, rotation) },
    { "b3BodyDef", "linearVelocity", 0, 0, offsetof(b3BodyDef, linearVelocity) },
    { "b3BodyDef", "angularVelocity", 0, 0, offsetof(b3BodyDef, angularVelocity) },
    { "b3BodyDef", "linearDamping", 0, 0, offsetof(b3BodyDef, linearDamping) },
    { "b3BodyDef", "angularDamping", 0, 0, offsetof(b3BodyDef, angularDamping) },
    { "b3BodyDef", "gravityScale", 0, 0, offsetof(b3BodyDef, gravityScale) },
    { "b3BodyDef", "sleepThreshold", 0, 0, offsetof(b3BodyDef, sleepThreshold) },
    { "b3BodyDef", "safetyFactor", 0, 0, offsetof(b3BodyDef, safetyFactor) },
    { "b3BodyDef", "name", 0, 0, offsetof(b3BodyDef, name) },
    { "b3BodyDef", "userData", 0, 0, offsetof(b3BodyDef, userData) },
    { "b3BodyDef", "motionLocks", 0, 0, offsetof(b3BodyDef, motionLocks) },
    { "b3BodyDef", "enableSleep", 0, 0, offsetof(b3BodyDef, enableSleep) },
    { "b3BodyDef", "isAwake", 0, 0, offsetof(b3BodyDef, isAwake) },
    { "b3BodyDef", "isBullet", 0, 0, offsetof(b3BodyDef, isBullet) },
    { "b3BodyDef", "isEnabled", 0, 0, offsetof(b3BodyDef, isEnabled) },
    { "b3BodyDef", "allowFastRotation", 0, 0, offsetof(b3BodyDef, allowFastRotation) },
    { "b3BodyDef", "enableContactRecycling", 0, 0, offsetof(b3BodyDef, enableContactRecycling) },
    { "b3BodyDef", "internalValue", 0, 0, offsetof(b3BodyDef, internalValue) },
    { "b3Filter", NULL, sizeof(b3Filter), SELENE_ABI_ALIGNOF(b3Filter), 0 },
    { "b3Filter", "categoryBits", 0, 0, offsetof(b3Filter, categoryBits) },
    { "b3Filter", "maskBits", 0, 0, offsetof(b3Filter, maskBits) },
    { "b3Filter", "groupIndex", 0, 0, offsetof(b3Filter, groupIndex) },
    { "b3SurfaceMaterial", NULL, sizeof(b3SurfaceMaterial), SELENE_ABI_ALIGNOF(b3SurfaceMaterial), 0 },
    { "b3SurfaceMaterial", "friction", 0, 0, offsetof(b3SurfaceMaterial, friction) },
    { "b3SurfaceMaterial", "restitution", 0, 0, offsetof(b3SurfaceMaterial, restitution) },
    { "b3SurfaceMaterial", "rollingResistance", 0, 0, offsetof(b3SurfaceMaterial, rollingResistance) },
    { "b3SurfaceMaterial", "tangentVelocity", 0, 0, offsetof(b3SurfaceMaterial, tangentVelocity) },
    { "b3SurfaceMaterial", "userMaterialId", 0, 0, offsetof(b3SurfaceMaterial, userMaterialId) },
    { "b3SurfaceMaterial", "customColor", 0, 0, offsetof(b3SurfaceMaterial, customColor) },
    { "b3SurfaceMaterial", "padding", 0, 0, offsetof(b3SurfaceMaterial, padding) },
    { "b3ShapeDef", NULL, sizeof(b3ShapeDef), SELENE_ABI_ALIGNOF(b3ShapeDef), 0 },
    { "b3ShapeDef", "name", 0, 0, offsetof(b3ShapeDef, name) },
    { "b3ShapeDef", "userData", 0, 0, offsetof(b3ShapeDef, userData) },
    { "b3ShapeDef", "materials", 0, 0, offsetof(b3ShapeDef, materials) },
    { "b3ShapeDef", "materialCount", 0, 0, offsetof(b3ShapeDef, materialCount) },
    { "b3ShapeDef", "baseMaterial", 0, 0, offsetof(b3ShapeDef, baseMaterial) },
    { "b3ShapeDef", "density", 0, 0, offsetof(b3ShapeDef, density) },
    { "b3ShapeDef", "explosionScale", 0, 0, offsetof(b3ShapeDef, explosionScale) },
    { "b3ShapeDef", "filter", 0, 0, offsetof(b3ShapeDef, filter) },
    { "b3ShapeDef", "enableCustomFiltering", 0, 0, offsetof(b3ShapeDef, enableCustomFiltering) },
    { "b3ShapeDef", "isSensor", 0, 0, offsetof(b3ShapeDef, isSensor) },
    { "b3ShapeDef", "enableSensorEvents", 0, 0, offsetof(b3ShapeDef, enableSensorEvents) },
    { "b3ShapeDef", "enableContactEvents", 0, 0, offsetof(b3ShapeDef, enableContactEvents) },
    { "b3ShapeDef", "enableHitEvents", 0, 0, offsetof(b3ShapeDef, enableHitEvents) },
    { "b3ShapeDef", "enablePreSolveEvents", 0, 0, offsetof(b3ShapeDef, enablePreSolveEvents) },
    { "b3ShapeDef", "invokeContactCreation", 0, 0, offsetof(b3ShapeDef, invokeContactCreation) },
    { "b3ShapeDef", "updateBodyMass", 0, 0, offsetof(b3ShapeDef, updateBodyMass) },
    { "b3ShapeDef", "enableSpeculativeContact", 0, 0, offsetof(b3ShapeDef, enableSpeculativeContact) },
    { "b3ShapeDef", "internalValue", 0, 0, offsetof(b3ShapeDef, internalValue) },
    { "b3Profile", NULL, sizeof(b3Profile), SELENE_ABI_ALIGNOF(b3Profile), 0 },
    { "b3Profile", "step", 0, 0, offsetof(b3Profile, step) },
    { "b3Profile", "pairs", 0, 0, offsetof(b3Profile, pairs) },
    { "b3Profile", "collide", 0, 0, offsetof(b3Profile, collide) },
    { "b3Profile", "solve", 0, 0, offsetof(b3Profile, solve) },
    { "b3Profile", "solverSetup", 0, 0, offsetof(b3Profile, solverSetup) },
    { "b3Profile", "constraints", 0, 0, offsetof(b3Profile, constraints) },
    { "b3Profile", "prepareConstraints", 0, 0, offsetof(b3Profile, prepareConstraints) },
    { "b3Profile", "integrateVelocities", 0, 0, offsetof(b3Profile, integrateVelocities) },
    { "b3Profile", "warmStart", 0, 0, offsetof(b3Profile, warmStart) },
    { "b3Profile", "solveImpulses", 0, 0, offsetof(b3Profile, solveImpulses) },
    { "b3Profile", "integratePositions", 0, 0, offsetof(b3Profile, integratePositions) },
    { "b3Profile", "relaxImpulses", 0, 0, offsetof(b3Profile, relaxImpulses) },
    { "b3Profile", "restitution", 0, 0, offsetof(b3Profile, restitution) },
    { "b3Profile", "storeImpulses", 0, 0, offsetof(b3Profile, storeImpulses) },
    { "b3Profile", "splitIslands", 0, 0, offsetof(b3Profile, splitIslands) },
    { "b3Profile", "transforms", 0, 0, offsetof(b3Profile, transforms) },
    { "b3Profile", "sensorHits", 0, 0, offsetof(b3Profile, sensorHits) },
    { "b3Profile", "jointEvents", 0, 0, offsetof(b3Profile, jointEvents) },
    { "b3Profile", "hitEvents", 0, 0, offsetof(b3Profile, hitEvents) },
    { "b3Profile", "refit", 0, 0, offsetof(b3Profile, refit) },
    { "b3Profile", "bullets", 0, 0, offsetof(b3Profile, bullets) },
    { "b3Profile", "sleepIslands", 0, 0, offsetof(b3Profile, sleepIslands) },
    { "b3Profile", "sensors", 0, 0, offsetof(b3Profile, sensors) },
    { "b3Counters", NULL, sizeof(b3Counters), SELENE_ABI_ALIGNOF(b3Counters), 0 },
    { "b3Counters", "byteCount", 0, 0, offsetof(b3Counters, byteCount) },
    { "b3Counters", "bodyCount", 0, 0, offsetof(b3Counters, bodyCount) },
    { "b3Counters", "shapeCount", 0, 0, offsetof(b3Counters, shapeCount) },
    { "b3Counters", "contactCount", 0, 0, offsetof(b3Counters, contactCount) },
    { "b3Counters", "jointCount", 0, 0, offsetof(b3Counters, jointCount) },
    { "b3Counters", "islandCount", 0, 0, offsetof(b3Counters, islandCount) },
    { "b3Counters", "stackUsed", 0, 0, offsetof(b3Counters, stackUsed) },
    { "b3Counters", "arenaCapacity", 0, 0, offsetof(b3Counters, arenaCapacity) },
    { "b3Counters", "staticTreeHeight", 0, 0, offsetof(b3Counters, staticTreeHeight) },
    { "b3Counters", "treeHeight", 0, 0, offsetof(b3Counters, treeHeight) },
    { "b3Counters", "satCallCount", 0, 0, offsetof(b3Counters, satCallCount) },
    { "b3Counters", "satCacheHitCount", 0, 0, offsetof(b3Counters, satCacheHitCount) },
    { "b3Counters", "taskCount", 0, 0, offsetof(b3Counters, taskCount) },
    { "b3Counters", "colorCounts", 0, 0, offsetof(b3Counters, colorCounts) },
    { "b3Counters", "manifoldCounts", 0, 0, offsetof(b3Counters, manifoldCounts) },
    { "b3Counters", "awakeContactCount", 0, 0, offsetof(b3Counters, awakeContactCount) },
    { "b3Counters", "recycledContactCount", 0, 0, offsetof(b3Counters, recycledContactCount) },
    { "b3Counters", "distanceIterations", 0, 0, offsetof(b3Counters, distanceIterations) },
    { "b3Counters", "pushBackIterations", 0, 0, offsetof(b3Counters, pushBackIterations) },
    { "b3Counters", "rootIterations", 0, 0, offsetof(b3Counters, rootIterations) },
    { "b3JointDef", NULL, sizeof(b3JointDef), SELENE_ABI_ALIGNOF(b3JointDef), 0 },
    { "b3JointDef", "userData", 0, 0, offsetof(b3JointDef, userData) },
    { "b3JointDef", "bodyIdA", 0, 0, offsetof(b3JointDef, bodyIdA) },
    { "b3JointDef", "bodyIdB", 0, 0, offsetof(b3JointDef, bodyIdB) },
    { "b3JointDef", "localFrameA", 0, 0, offsetof(b3JointDef, localFrameA) },
    { "b3JointDef", "localFrameB", 0, 0, offsetof(b3JointDef, localFrameB) },
    { "b3JointDef", "forceThreshold", 0, 0, offsetof(b3JointDef, forceThreshold) },
    { "b3JointDef", "torqueThreshold", 0, 0, offsetof(b3JointDef, torqueThreshold) },
    { "b3JointDef", "constraintHertz", 0, 0, offsetof(b3JointDef, constraintHertz) },
    { "b3JointDef", "constraintDampingRatio", 0, 0, offsetof(b3JointDef, constraintDampingRatio) },
    { "b3JointDef", "drawScale", 0, 0, offsetof(b3JointDef, drawScale) },
    { "b3JointDef", "collideConnected", 0, 0, offsetof(b3JointDef, collideConnected) },
    { "b3JointDef", "internalValue", 0, 0, offsetof(b3JointDef, internalValue) },
    { "b3DistanceJointDef", NULL, sizeof(b3DistanceJointDef), SELENE_ABI_ALIGNOF(b3DistanceJointDef), 0 },
    { "b3DistanceJointDef", "base", 0, 0, offsetof(b3DistanceJointDef, base) },
    { "b3DistanceJointDef", "length", 0, 0, offsetof(b3DistanceJointDef, length) },
    { "b3DistanceJointDef", "enableSpring", 0, 0, offsetof(b3DistanceJointDef, enableSpring) },
    { "b3DistanceJointDef", "lowerSpringForce", 0, 0, offsetof(b3DistanceJointDef, lowerSpringForce) },
    { "b3DistanceJointDef", "upperSpringForce", 0, 0, offsetof(b3DistanceJointDef, upperSpringForce) },
    { "b3DistanceJointDef", "hertz", 0, 0, offsetof(b3DistanceJointDef, hertz) },
    { "b3DistanceJointDef", "dampingRatio", 0, 0, offsetof(b3DistanceJointDef, dampingRatio) },
    { "b3DistanceJointDef", "enableLimit", 0, 0, offsetof(b3DistanceJointDef, enableLimit) },
    { "b3DistanceJointDef", "minLength", 0, 0, offsetof(b3DistanceJointDef, minLength) },
    { "b3DistanceJointDef", "maxLength", 0, 0, offsetof(b3DistanceJointDef, maxLength) },
    { "b3DistanceJointDef", "enableMotor", 0, 0, offsetof(b3DistanceJointDef, enableMotor) },
    { "b3DistanceJointDef", "maxMotorForce", 0, 0, offsetof(b3DistanceJointDef, maxMotorForce) },
    { "b3DistanceJointDef", "motorSpeed", 0, 0, offsetof(b3DistanceJointDef, motorSpeed) },
    { "b3MotorJointDef", NULL, sizeof(b3MotorJointDef), SELENE_ABI_ALIGNOF(b3MotorJointDef), 0 },
    { "b3MotorJointDef", "base", 0, 0, offsetof(b3MotorJointDef, base) },
    { "b3MotorJointDef", "linearVelocity", 0, 0, offsetof(b3MotorJointDef, linearVelocity) },
    { "b3MotorJointDef", "maxVelocityForce", 0, 0, offsetof(b3MotorJointDef, maxVelocityForce) },
    { "b3MotorJointDef", "angularVelocity", 0, 0, offsetof(b3MotorJointDef, angularVelocity) },
    { "b3MotorJointDef", "maxVelocityTorque", 0, 0, offsetof(b3MotorJointDef, maxVelocityTorque) },
    { "b3MotorJointDef", "linearHertz", 0, 0, offsetof(b3MotorJointDef, linearHertz) },
    { "b3MotorJointDef", "linearDampingRatio", 0, 0, offsetof(b3MotorJointDef, linearDampingRatio) },
    { "b3MotorJointDef", "maxSpringForce", 0, 0, offsetof(b3MotorJointDef, maxSpringForce) },
    { "b3MotorJointDef", "angularHertz", 0, 0, offsetof(b3MotorJointDef, angularHertz) },
    { "b3MotorJointDef", "angularDampingRatio", 0, 0, offsetof(b3MotorJointDef, angularDampingRatio) },
    { "b3MotorJointDef", "maxSpringTorque", 0, 0, offsetof(b3MotorJointDef, maxSpringTorque) },
    { "b3MoverJointDef", NULL, sizeof(b3MoverJointDef), SELENE_ABI_ALIGNOF(b3MoverJointDef), 0 },
    { "b3MoverJointDef", "base", 0, 0, offsetof(b3MoverJointDef, base) },
    { "b3MoverJointDef", "linearVelocity", 0, 0, offsetof(b3MoverJointDef, linearVelocity) },
    { "b3MoverJointDef", "maxForce", 0, 0, offsetof(b3MoverJointDef, maxForce) },
    { "b3PogoJointDef", NULL, sizeof(b3PogoJointDef), SELENE_ABI_ALIGNOF(b3PogoJointDef), 0 },
    { "b3PogoJointDef", "base", 0, 0, offsetof(b3PogoJointDef, base) },
    { "b3PogoJointDef", "normal", 0, 0, offsetof(b3PogoJointDef, normal) },
    { "b3PogoJointDef", "hertz", 0, 0, offsetof(b3PogoJointDef, hertz) },
    { "b3PogoJointDef", "dampingRatio", 0, 0, offsetof(b3PogoJointDef, dampingRatio) },
    { "b3PogoJointDef", "restLength", 0, 0, offsetof(b3PogoJointDef, restLength) },
    { "b3PogoJointDef", "maxTensionForce", 0, 0, offsetof(b3PogoJointDef, maxTensionForce) },
    { "b3PogoJointDef", "maxCompressionForce", 0, 0, offsetof(b3PogoJointDef, maxCompressionForce) },
    { "b3PogoJointDef", "impulse", 0, 0, offsetof(b3PogoJointDef, impulse) },
    { "b3PogoJointDef", "velocity", 0, 0, offsetof(b3PogoJointDef, velocity) },
    { "b3FilterJointDef", NULL, sizeof(b3FilterJointDef), SELENE_ABI_ALIGNOF(b3FilterJointDef), 0 },
    { "b3FilterJointDef", "base", 0, 0, offsetof(b3FilterJointDef, base) },
    { "b3ParallelJointDef", NULL, sizeof(b3ParallelJointDef), SELENE_ABI_ALIGNOF(b3ParallelJointDef), 0 },
    { "b3ParallelJointDef", "base", 0, 0, offsetof(b3ParallelJointDef, base) },
    { "b3ParallelJointDef", "hertz", 0, 0, offsetof(b3ParallelJointDef, hertz) },
    { "b3ParallelJointDef", "dampingRatio", 0, 0, offsetof(b3ParallelJointDef, dampingRatio) },
    { "b3ParallelJointDef", "maxTorque", 0, 0, offsetof(b3ParallelJointDef, maxTorque) },
    { "b3PrismaticJointDef", NULL, sizeof(b3PrismaticJointDef), SELENE_ABI_ALIGNOF(b3PrismaticJointDef), 0 },
    { "b3PrismaticJointDef", "base", 0, 0, offsetof(b3PrismaticJointDef, base) },
    { "b3PrismaticJointDef", "enableSpring", 0, 0, offsetof(b3PrismaticJointDef, enableSpring) },
    { "b3PrismaticJointDef", "hertz", 0, 0, offsetof(b3PrismaticJointDef, hertz) },
    { "b3PrismaticJointDef", "dampingRatio", 0, 0, offsetof(b3PrismaticJointDef, dampingRatio) },
    { "b3PrismaticJointDef", "targetTranslation", 0, 0, offsetof(b3PrismaticJointDef, targetTranslation) },
    { "b3PrismaticJointDef", "enableLimit", 0, 0, offsetof(b3PrismaticJointDef, enableLimit) },
    { "b3PrismaticJointDef", "lowerTranslation", 0, 0, offsetof(b3PrismaticJointDef, lowerTranslation) },
    { "b3PrismaticJointDef", "upperTranslation", 0, 0, offsetof(b3PrismaticJointDef, upperTranslation) },
    { "b3PrismaticJointDef", "enableMotor", 0, 0, offsetof(b3PrismaticJointDef, enableMotor) },
    { "b3PrismaticJointDef", "maxMotorForce", 0, 0, offsetof(b3PrismaticJointDef, maxMotorForce) },
    { "b3PrismaticJointDef", "motorSpeed", 0, 0, offsetof(b3PrismaticJointDef, motorSpeed) },
    { "b3RevoluteJointDef", NULL, sizeof(b3RevoluteJointDef), SELENE_ABI_ALIGNOF(b3RevoluteJointDef), 0 },
    { "b3RevoluteJointDef", "base", 0, 0, offsetof(b3RevoluteJointDef, base) },
    { "b3RevoluteJointDef", "targetAngle", 0, 0, offsetof(b3RevoluteJointDef, targetAngle) },
    { "b3RevoluteJointDef", "enableSpring", 0, 0, offsetof(b3RevoluteJointDef, enableSpring) },
    { "b3RevoluteJointDef", "hertz", 0, 0, offsetof(b3RevoluteJointDef, hertz) },
    { "b3RevoluteJointDef", "dampingRatio", 0, 0, offsetof(b3RevoluteJointDef, dampingRatio) },
    { "b3RevoluteJointDef", "enableLimit", 0, 0, offsetof(b3RevoluteJointDef, enableLimit) },
    { "b3RevoluteJointDef", "lowerAngle", 0, 0, offsetof(b3RevoluteJointDef, lowerAngle) },
    { "b3RevoluteJointDef", "upperAngle", 0, 0, offsetof(b3RevoluteJointDef, upperAngle) },
    { "b3RevoluteJointDef", "enableMotor", 0, 0, offsetof(b3RevoluteJointDef, enableMotor) },
    { "b3RevoluteJointDef", "maxMotorTorque", 0, 0, offsetof(b3RevoluteJointDef, maxMotorTorque) },
    { "b3RevoluteJointDef", "motorSpeed", 0, 0, offsetof(b3RevoluteJointDef, motorSpeed) },
    { "b3SphericalJointDef", NULL, sizeof(b3SphericalJointDef), SELENE_ABI_ALIGNOF(b3SphericalJointDef), 0 },
    { "b3SphericalJointDef", "base", 0, 0, offsetof(b3SphericalJointDef, base) },
    { "b3SphericalJointDef", "enableSpring", 0, 0, offsetof(b3SphericalJointDef, enableSpring) },
    { "b3SphericalJointDef", "hertz", 0, 0, offsetof(b3SphericalJointDef, hertz) },
    { "b3SphericalJointDef", "dampingRatio", 0, 0, offsetof(b3SphericalJointDef, dampingRatio) },
    { "b3SphericalJointDef", "targetRotation", 0, 0, offsetof(b3SphericalJointDef, targetRotation) },
    { "b3SphericalJointDef", "enableConeLimit", 0, 0, offsetof(b3SphericalJointDef, enableConeLimit) },
    { "b3SphericalJointDef", "coneAngle", 0, 0, offsetof(b3SphericalJointDef, coneAngle) },
    { "b3SphericalJointDef", "enableTwistLimit", 0, 0, offsetof(b3SphericalJointDef, enableTwistLimit) },
    { "b3SphericalJointDef", "lowerTwistAngle", 0, 0, offsetof(b3SphericalJointDef, lowerTwistAngle) },
    { "b3SphericalJointDef", "upperTwistAngle", 0, 0, offsetof(b3SphericalJointDef, upperTwistAngle) },
    { "b3SphericalJointDef", "enableMotor", 0, 0, offsetof(b3SphericalJointDef, enableMotor) },
    { "b3SphericalJointDef", "maxMotorTorque", 0, 0, offsetof(b3SphericalJointDef, maxMotorTorque) },
    { "b3SphericalJointDef", "motorVelocity", 0, 0, offsetof(b3SphericalJointDef, motorVelocity) },
    { "b3WeldJointDef", NULL, sizeof(b3WeldJointDef), SELENE_ABI_ALIGNOF(b3WeldJointDef), 0 },
    { "b3WeldJointDef", "base", 0, 0, offsetof(b3WeldJointDef, base) },
    { "b3WeldJointDef", "linearHertz", 0, 0, offsetof(b3WeldJointDef, linearHertz) },
    { "b3WeldJointDef", "angularHertz", 0, 0, offsetof(b3WeldJointDef, angularHertz) },
    { "b3WeldJointDef", "linearDampingRatio", 0, 0, offsetof(b3WeldJointDef, linearDampingRatio) },
    { "b3WeldJointDef", "angularDampingRatio", 0, 0, offsetof(b3WeldJointDef, angularDampingRatio) },
    { "b3WheelJointDef", NULL, sizeof(b3WheelJointDef), SELENE_ABI_ALIGNOF(b3WheelJointDef), 0 },
    { "b3WheelJointDef", "base", 0, 0, offsetof(b3WheelJointDef, base) },
    { "b3WheelJointDef", "enableSuspensionSpring", 0, 0, offsetof(b3WheelJointDef, enableSuspensionSpring) },
    { "b3WheelJointDef", "suspensionHertz", 0, 0, offsetof(b3WheelJointDef, suspensionHertz) },
    { "b3WheelJointDef", "suspensionDampingRatio", 0, 0, offsetof(b3WheelJointDef, suspensionDampingRatio) },
    { "b3WheelJointDef", "enableSuspensionLimit", 0, 0, offsetof(b3WheelJointDef, enableSuspensionLimit) },
    { "b3WheelJointDef", "lowerSuspensionLimit", 0, 0, offsetof(b3WheelJointDef, lowerSuspensionLimit) },
    { "b3WheelJointDef", "upperSuspensionLimit", 0, 0, offsetof(b3WheelJointDef, upperSuspensionLimit) },
    { "b3WheelJointDef", "enableSpinMotor", 0, 0, offsetof(b3WheelJointDef, enableSpinMotor) },
    { "b3WheelJointDef", "maxSpinTorque", 0, 0, offsetof(b3WheelJointDef, maxSpinTorque) },
    { "b3WheelJointDef", "spinSpeed", 0, 0, offsetof(b3WheelJointDef, spinSpeed) },
    { "b3WheelJointDef", "enableSteering", 0, 0, offsetof(b3WheelJointDef, enableSteering) },
    { "b3WheelJointDef", "steeringHertz", 0, 0, offsetof(b3WheelJointDef, steeringHertz) },
    { "b3WheelJointDef", "steeringDampingRatio", 0, 0, offsetof(b3WheelJointDef, steeringDampingRatio) },
    { "b3WheelJointDef", "targetSteeringAngle", 0, 0, offsetof(b3WheelJointDef, targetSteeringAngle) },
    { "b3WheelJointDef", "maxSteeringTorque", 0, 0, offsetof(b3WheelJointDef, maxSteeringTorque) },
    { "b3WheelJointDef", "enableSteeringLimit", 0, 0, offsetof(b3WheelJointDef, enableSteeringLimit) },
    { "b3WheelJointDef", "lowerSteeringLimit", 0, 0, offsetof(b3WheelJointDef, lowerSteeringLimit) },
    { "b3WheelJointDef", "upperSteeringLimit", 0, 0, offsetof(b3WheelJointDef, upperSteeringLimit) },
    { "b3ExplosionDef", NULL, sizeof(b3ExplosionDef), SELENE_ABI_ALIGNOF(b3ExplosionDef), 0 },
    { "b3ExplosionDef", "maskBits", 0, 0, offsetof(b3ExplosionDef, maskBits) },
    { "b3ExplosionDef", "position", 0, 0, offsetof(b3ExplosionDef, position) },
    { "b3ExplosionDef", "radius", 0, 0, offsetof(b3ExplosionDef, radius) },
    { "b3ExplosionDef", "falloff", 0, 0, offsetof(b3ExplosionDef, falloff) },
    { "b3ExplosionDef", "impulsePerArea", 0, 0, offsetof(b3ExplosionDef, impulsePerArea) },
    { "b3SensorBeginTouchEvent", NULL, sizeof(b3SensorBeginTouchEvent), SELENE_ABI_ALIGNOF(b3SensorBeginTouchEvent), 0 },
    { "b3SensorBeginTouchEvent", "sensorShapeId", 0, 0, offsetof(b3SensorBeginTouchEvent, sensorShapeId) },
    { "b3SensorBeginTouchEvent", "visitorShapeId", 0, 0, offsetof(b3SensorBeginTouchEvent, visitorShapeId) },
    { "b3SensorEndTouchEvent", NULL, sizeof(b3SensorEndTouchEvent), SELENE_ABI_ALIGNOF(b3SensorEndTouchEvent), 0 },
    { "b3SensorEndTouchEvent", "sensorShapeId", 0, 0, offsetof(b3SensorEndTouchEvent, sensorShapeId) },
    { "b3SensorEndTouchEvent", "visitorShapeId", 0, 0, offsetof(b3SensorEndTouchEvent, visitorShapeId) },
    { "b3SensorEvents", NULL, sizeof(b3SensorEvents), SELENE_ABI_ALIGNOF(b3SensorEvents), 0 },
    { "b3SensorEvents", "beginEvents", 0, 0, offsetof(b3SensorEvents, beginEvents) },
    { "b3SensorEvents", "endEvents", 0, 0, offsetof(b3SensorEvents, endEvents) },
    { "b3SensorEvents", "beginCount", 0, 0, offsetof(b3SensorEvents, beginCount) },
    { "b3SensorEvents", "endCount", 0, 0, offsetof(b3SensorEvents, endCount) },
    { "b3ContactBeginTouchEvent", NULL, sizeof(b3ContactBeginTouchEvent), SELENE_ABI_ALIGNOF(b3ContactBeginTouchEvent), 0 },
    { "b3ContactBeginTouchEvent", "shapeIdA", 0, 0, offsetof(b3ContactBeginTouchEvent, shapeIdA) },
    { "b3ContactBeginTouchEvent", "shapeIdB", 0, 0, offsetof(b3ContactBeginTouchEvent, shapeIdB) },
    { "b3ContactBeginTouchEvent", "contactId", 0, 0, offsetof(b3ContactBeginTouchEvent, contactId) },
    { "b3ContactEndTouchEvent", NULL, sizeof(b3ContactEndTouchEvent), SELENE_ABI_ALIGNOF(b3ContactEndTouchEvent), 0 },
    { "b3ContactEndTouchEvent", "shapeIdA", 0, 0, offsetof(b3ContactEndTouchEvent, shapeIdA) },
    { "b3ContactEndTouchEvent", "shapeIdB", 0, 0, offsetof(b3ContactEndTouchEvent, shapeIdB) },
    { "b3ContactEndTouchEvent", "contactId", 0, 0, offsetof(b3ContactEndTouchEvent, contactId) },
    { "b3ContactHitEvent", NULL, sizeof(b3ContactHitEvent), SELENE_ABI_ALIGNOF(b3ContactHitEvent), 0 },
    { "b3ContactHitEvent", "shapeIdA", 0, 0, offsetof(b3ContactHitEvent, shapeIdA) },
    { "b3ContactHitEvent", "shapeIdB", 0, 0, offsetof(b3ContactHitEvent, shapeIdB) },
    { "b3ContactHitEvent", "contactId", 0, 0, offsetof(b3ContactHitEvent, contactId) },
    { "b3ContactHitEvent", "point", 0, 0, offsetof(b3ContactHitEvent, point) },
    { "b3ContactHitEvent", "normal", 0, 0, offsetof(b3ContactHitEvent, normal) },
    { "b3ContactHitEvent", "approachSpeed", 0, 0, offsetof(b3ContactHitEvent, approachSpeed) },
    { "b3ContactHitEvent", "userMaterialIdA", 0, 0, offsetof(b3ContactHitEvent, userMaterialIdA) },
    { "b3ContactHitEvent", "userMaterialIdB", 0, 0, offsetof(b3ContactHitEvent, userMaterialIdB) },
    { "b3ContactEvents", NULL, sizeof(b3ContactEvents), SELENE_ABI_ALIGNOF(b3ContactEvents), 0 },
    { "b3ContactEvents", "beginEvents", 0, 0, offsetof(b3ContactEvents, beginEvents) },
    { "b3ContactEvents", "endEvents", 0, 0, offsetof(b3ContactEvents, endEvents) },
    { "b3ContactEvents", "hitEvents", 0, 0, offsetof(b3ContactEvents, hitEvents) },
    { "b3ContactEvents", "beginCount", 0, 0, offsetof(b3ContactEvents, beginCount) },
    { "b3ContactEvents", "endCount", 0, 0, offsetof(b3ContactEvents, endCount) },
    { "b3ContactEvents", "hitCount", 0, 0, offsetof(b3ContactEvents, hitCount) },
    { "b3BodyMoveEvent", NULL, sizeof(b3BodyMoveEvent), SELENE_ABI_ALIGNOF(b3BodyMoveEvent), 0 },
    { "b3BodyMoveEvent", "userData", 0, 0, offsetof(b3BodyMoveEvent, userData) },
    { "b3BodyMoveEvent", "transform", 0, 0, offsetof(b3BodyMoveEvent, transform) },
    { "b3BodyMoveEvent", "bodyId", 0, 0, offsetof(b3BodyMoveEvent, bodyId) },
    { "b3BodyMoveEvent", "fellAsleep", 0, 0, offsetof(b3BodyMoveEvent, fellAsleep) },
    { "b3BodyEvents", NULL, sizeof(b3BodyEvents), SELENE_ABI_ALIGNOF(b3BodyEvents), 0 },
    { "b3BodyEvents", "moveEvents", 0, 0, offsetof(b3BodyEvents, moveEvents) },
    { "b3BodyEvents", "moveCount", 0, 0, offsetof(b3BodyEvents, moveCount) },
    { "b3JointEvent", NULL, sizeof(b3JointEvent), SELENE_ABI_ALIGNOF(b3JointEvent), 0 },
    { "b3JointEvent", "jointId", 0, 0, offsetof(b3JointEvent, jointId) },
    { "b3JointEvent", "userData", 0, 0, offsetof(b3JointEvent, userData) },
    { "b3JointEvents", NULL, sizeof(b3JointEvents), SELENE_ABI_ALIGNOF(b3JointEvents), 0 },
    { "b3JointEvents", "jointEvents", 0, 0, offsetof(b3JointEvents, jointEvents) },
    { "b3JointEvents", "count", 0, 0, offsetof(b3JointEvents, count) },
    { "b3ContactData", NULL, sizeof(b3ContactData), SELENE_ABI_ALIGNOF(b3ContactData), 0 },
    { "b3ContactData", "contactId", 0, 0, offsetof(b3ContactData, contactId) },
    { "b3ContactData", "shapeIdA", 0, 0, offsetof(b3ContactData, shapeIdA) },
    { "b3ContactData", "shapeIdB", 0, 0, offsetof(b3ContactData, shapeIdB) },
    { "b3ContactData", "manifolds", 0, 0, offsetof(b3ContactData, manifolds) },
    { "b3ContactData", "manifoldCount", 0, 0, offsetof(b3ContactData, manifoldCount) },
    { "b3QueryFilter", NULL, sizeof(b3QueryFilter), SELENE_ABI_ALIGNOF(b3QueryFilter), 0 },
    { "b3QueryFilter", "categoryBits", 0, 0, offsetof(b3QueryFilter, categoryBits) },
    { "b3QueryFilter", "maskBits", 0, 0, offsetof(b3QueryFilter, maskBits) },
    { "b3QueryFilter", "id", 0, 0, offsetof(b3QueryFilter, id) },
    { "b3QueryFilter", "name", 0, 0, offsetof(b3QueryFilter, name) },
    { "b3RayCastInput", NULL, sizeof(b3RayCastInput), SELENE_ABI_ALIGNOF(b3RayCastInput), 0 },
    { "b3RayCastInput", "origin", 0, 0, offsetof(b3RayCastInput, origin) },
    { "b3RayCastInput", "translation", 0, 0, offsetof(b3RayCastInput, translation) },
    { "b3RayCastInput", "maxFraction", 0, 0, offsetof(b3RayCastInput, maxFraction) },
    { "b3RayResult", NULL, sizeof(b3RayResult), SELENE_ABI_ALIGNOF(b3RayResult), 0 },
    { "b3RayResult", "shapeId", 0, 0, offsetof(b3RayResult, shapeId) },
    { "b3RayResult", "point", 0, 0, offsetof(b3RayResult, point) },
    { "b3RayResult", "normal", 0, 0, offsetof(b3RayResult, normal) },
    { "b3RayResult", "userMaterialId", 0, 0, offsetof(b3RayResult, userMaterialId) },
    { "b3RayResult", "fraction", 0, 0, offsetof(b3RayResult, fraction) },
    { "b3RayResult", "triangleIndex", 0, 0, offsetof(b3RayResult, triangleIndex) },
    { "b3RayResult", "childIndex", 0, 0, offsetof(b3RayResult, childIndex) },
    { "b3RayResult", "nodeVisits", 0, 0, offsetof(b3RayResult, nodeVisits) },
    { "b3RayResult", "leafVisits", 0, 0, offsetof(b3RayResult, leafVisits) },
    { "b3RayResult", "hit", 0, 0, offsetof(b3RayResult, hit) },
    { "b3ShapeProxy", NULL, sizeof(b3ShapeProxy), SELENE_ABI_ALIGNOF(b3ShapeProxy), 0 },
    { "b3ShapeProxy", "points", 0, 0, offsetof(b3ShapeProxy, points) },
    { "b3ShapeProxy", "count", 0, 0, offsetof(b3ShapeProxy, count) },
    { "b3ShapeProxy", "radius", 0, 0, offsetof(b3ShapeProxy, radius) },
    { "b3ShapeCastInput", NULL, sizeof(b3ShapeCastInput), SELENE_ABI_ALIGNOF(b3ShapeCastInput), 0 },
    { "b3ShapeCastInput", "proxy", 0, 0, offsetof(b3ShapeCastInput, proxy) },
    { "b3ShapeCastInput", "translation", 0, 0, offsetof(b3ShapeCastInput, translation) },
    { "b3ShapeCastInput", "maxFraction", 0, 0, offsetof(b3ShapeCastInput, maxFraction) },
    { "b3ShapeCastInput", "canEncroach", 0, 0, offsetof(b3ShapeCastInput, canEncroach) },
    { "b3BoxCastInput", NULL, sizeof(b3BoxCastInput), SELENE_ABI_ALIGNOF(b3BoxCastInput), 0 },
    { "b3BoxCastInput", "box", 0, 0, offsetof(b3BoxCastInput, box) },
    { "b3BoxCastInput", "translation", 0, 0, offsetof(b3BoxCastInput, translation) },
    { "b3BoxCastInput", "maxFraction", 0, 0, offsetof(b3BoxCastInput, maxFraction) },
    { "b3CastOutput", NULL, sizeof(b3CastOutput), SELENE_ABI_ALIGNOF(b3CastOutput), 0 },
    { "b3CastOutput", "normal", 0, 0, offsetof(b3CastOutput, normal) },
    { "b3CastOutput", "point", 0, 0, offsetof(b3CastOutput, point) },
    { "b3CastOutput", "fraction", 0, 0, offsetof(b3CastOutput, fraction) },
    { "b3CastOutput", "iterations", 0, 0, offsetof(b3CastOutput, iterations) },
    { "b3CastOutput", "triangleIndex", 0, 0, offsetof(b3CastOutput, triangleIndex) },
    { "b3CastOutput", "childIndex", 0, 0, offsetof(b3CastOutput, childIndex) },
    { "b3CastOutput", "materialIndex", 0, 0, offsetof(b3CastOutput, materialIndex) },
    { "b3CastOutput", "hit", 0, 0, offsetof(b3CastOutput, hit) },
    { "b3BodyCastResult", NULL, sizeof(b3BodyCastResult), SELENE_ABI_ALIGNOF(b3BodyCastResult), 0 },
    { "b3BodyCastResult", "shapeId", 0, 0, offsetof(b3BodyCastResult, shapeId) },
    { "b3BodyCastResult", "point", 0, 0, offsetof(b3BodyCastResult, point) },
    { "b3BodyCastResult", "normal", 0, 0, offsetof(b3BodyCastResult, normal) },
    { "b3BodyCastResult", "fraction", 0, 0, offsetof(b3BodyCastResult, fraction) },
    { "b3BodyCastResult", "triangleIndex", 0, 0, offsetof(b3BodyCastResult, triangleIndex) },
    { "b3BodyCastResult", "userMaterialId", 0, 0, offsetof(b3BodyCastResult, userMaterialId) },
    { "b3BodyCastResult", "iterations", 0, 0, offsetof(b3BodyCastResult, iterations) },
    { "b3BodyCastResult", "hit", 0, 0, offsetof(b3BodyCastResult, hit) },
    { "b3SimplexCache", NULL, sizeof(b3SimplexCache), SELENE_ABI_ALIGNOF(b3SimplexCache), 0 },
    { "b3SimplexCache", "metric", 0, 0, offsetof(b3SimplexCache, metric) },
    { "b3SimplexCache", "count", 0, 0, offsetof(b3SimplexCache, count) },
    { "b3SimplexCache", "indexA", 0, 0, offsetof(b3SimplexCache, indexA) },
    { "b3SimplexCache", "indexB", 0, 0, offsetof(b3SimplexCache, indexB) },
    { "b3ShapeCastPairInput", NULL, sizeof(b3ShapeCastPairInput), SELENE_ABI_ALIGNOF(b3ShapeCastPairInput), 0 },
    { "b3ShapeCastPairInput", "proxyA", 0, 0, offsetof(b3ShapeCastPairInput, proxyA) },
    { "b3ShapeCastPairInput", "proxyB", 0, 0, offsetof(b3ShapeCastPairInput, proxyB) },
    { "b3ShapeCastPairInput", "transform", 0, 0, offsetof(b3ShapeCastPairInput, transform) },
    { "b3ShapeCastPairInput", "translationB", 0, 0, offsetof(b3ShapeCastPairInput, translationB) },
    { "b3ShapeCastPairInput", "maxFraction", 0, 0, offsetof(b3ShapeCastPairInput, maxFraction) },
    { "b3ShapeCastPairInput", "canEncroach", 0, 0, offsetof(b3ShapeCastPairInput, canEncroach) },
    { "b3DistanceInput", NULL, sizeof(b3DistanceInput), SELENE_ABI_ALIGNOF(b3DistanceInput), 0 },
    { "b3DistanceInput", "proxyA", 0, 0, offsetof(b3DistanceInput, proxyA) },
    { "b3DistanceInput", "proxyB", 0, 0, offsetof(b3DistanceInput, proxyB) },
    { "b3DistanceInput", "transform", 0, 0, offsetof(b3DistanceInput, transform) },
    { "b3DistanceInput", "useRadii", 0, 0, offsetof(b3DistanceInput, useRadii) },
    { "b3DistanceOutput", NULL, sizeof(b3DistanceOutput), SELENE_ABI_ALIGNOF(b3DistanceOutput), 0 },
    { "b3DistanceOutput", "pointA", 0, 0, offsetof(b3DistanceOutput, pointA) },
    { "b3DistanceOutput", "pointB", 0, 0, offsetof(b3DistanceOutput, pointB) },
    { "b3DistanceOutput", "normal", 0, 0, offsetof(b3DistanceOutput, normal) },
    { "b3DistanceOutput", "distance", 0, 0, offsetof(b3DistanceOutput, distance) },
    { "b3DistanceOutput", "iterations", 0, 0, offsetof(b3DistanceOutput, iterations) },
    { "b3DistanceOutput", "simplexCount", 0, 0, offsetof(b3DistanceOutput, simplexCount) },
    { "b3SimplexVertex", NULL, sizeof(b3SimplexVertex), SELENE_ABI_ALIGNOF(b3SimplexVertex), 0 },
    { "b3SimplexVertex", "wA", 0, 0, offsetof(b3SimplexVertex, wA) },
    { "b3SimplexVertex", "wB", 0, 0, offsetof(b3SimplexVertex, wB) },
    { "b3SimplexVertex", "w", 0, 0, offsetof(b3SimplexVertex, w) },
    { "b3SimplexVertex", "a", 0, 0, offsetof(b3SimplexVertex, a) },
    { "b3SimplexVertex", "indexA", 0, 0, offsetof(b3SimplexVertex, indexA) },
    { "b3SimplexVertex", "indexB", 0, 0, offsetof(b3SimplexVertex, indexB) },
    { "b3Simplex", NULL, sizeof(b3Simplex), SELENE_ABI_ALIGNOF(b3Simplex), 0 },
    { "b3Simplex", "vertices", 0, 0, offsetof(b3Simplex, vertices) },
    { "b3Simplex", "count", 0, 0, offsetof(b3Simplex, count) },
    { "b3Sweep", NULL, sizeof(b3Sweep), SELENE_ABI_ALIGNOF(b3Sweep), 0 },
    { "b3Sweep", "localCenter", 0, 0, offsetof(b3Sweep, localCenter) },
    { "b3Sweep", "c1", 0, 0, offsetof(b3Sweep, c1) },
    { "b3Sweep", "c2", 0, 0, offsetof(b3Sweep, c2) },
    { "b3Sweep", "q1", 0, 0, offsetof(b3Sweep, q1) },
    { "b3Sweep", "q2", 0, 0, offsetof(b3Sweep, q2) },
    { "b3TOIInput", NULL, sizeof(b3TOIInput), SELENE_ABI_ALIGNOF(b3TOIInput), 0 },
    { "b3TOIInput", "proxyA", 0, 0, offsetof(b3TOIInput, proxyA) },
    { "b3TOIInput", "proxyB", 0, 0, offsetof(b3TOIInput, proxyB) },
    { "b3TOIInput", "sweepA", 0, 0, offsetof(b3TOIInput, sweepA) },
    { "b3TOIInput", "sweepB", 0, 0, offsetof(b3TOIInput, sweepB) },
    { "b3TOIInput", "maxFraction", 0, 0, offsetof(b3TOIInput, maxFraction) },
    { "b3TOIOutput", NULL, sizeof(b3TOIOutput), SELENE_ABI_ALIGNOF(b3TOIOutput), 0 },
    { "b3TOIOutput", "state", 0, 0, offsetof(b3TOIOutput, state) },
    { "b3TOIOutput", "point", 0, 0, offsetof(b3TOIOutput, point) },
    { "b3TOIOutput", "normal", 0, 0, offsetof(b3TOIOutput, normal) },
    { "b3TOIOutput", "fraction", 0, 0, offsetof(b3TOIOutput, fraction) },
    { "b3TOIOutput", "distance", 0, 0, offsetof(b3TOIOutput, distance) },
    { "b3TOIOutput", "distanceIterations", 0, 0, offsetof(b3TOIOutput, distanceIterations) },
    { "b3TOIOutput", "pushBackIterations", 0, 0, offsetof(b3TOIOutput, pushBackIterations) },
    { "b3TOIOutput", "rootIterations", 0, 0, offsetof(b3TOIOutput, rootIterations) },
    { "b3TOIOutput", "usedFallback", 0, 0, offsetof(b3TOIOutput, usedFallback) },
    { "b3TreeNode", NULL, sizeof(b3TreeNode), SELENE_ABI_ALIGNOF(b3TreeNode), 0 },
    { "b3TreeNode", "aabb", 0, 0, offsetof(b3TreeNode, aabb) },
    { "b3TreeNode", "flagIndex", 0, 0, offsetof(b3TreeNode, flagIndex) },
    { "b3TreeProxy", NULL, sizeof(b3TreeProxy), SELENE_ABI_ALIGNOF(b3TreeProxy), 0 },
    { "b3TreeProxy", "userData", 0, 0, offsetof(b3TreeProxy, userData) },
    { "b3TreeProxy", "categoryBits", 0, 0, offsetof(b3TreeProxy, categoryBits) },
    { "b3TreeProxy", "node", 0, 0, offsetof(b3TreeProxy, node) },
    { "b3TreeProxy", "next", 0, 0, offsetof(b3TreeProxy, next) },
    { "b3DynamicTree", NULL, sizeof(b3DynamicTree), SELENE_ABI_ALIGNOF(b3DynamicTree), 0 },
    { "b3DynamicTree", "version", 0, 0, offsetof(b3DynamicTree, version) },
    { "b3DynamicTree", "nodes", 0, 0, offsetof(b3DynamicTree, nodes) },
    { "b3DynamicTree", "parents", 0, 0, offsetof(b3DynamicTree, parents) },
    { "b3DynamicTree", "proxies", 0, 0, offsetof(b3DynamicTree, proxies) },
    { "b3DynamicTree", "nodeEnd", 0, 0, offsetof(b3DynamicTree, nodeEnd) },
    { "b3DynamicTree", "nodeCapacity", 0, 0, offsetof(b3DynamicTree, nodeCapacity) },
    { "b3DynamicTree", "pairFreeList", 0, 0, offsetof(b3DynamicTree, pairFreeList) },
    { "b3DynamicTree", "proxyCount", 0, 0, offsetof(b3DynamicTree, proxyCount) },
    { "b3DynamicTree", "proxyCapacity", 0, 0, offsetof(b3DynamicTree, proxyCapacity) },
    { "b3DynamicTree", "proxyFreeList", 0, 0, offsetof(b3DynamicTree, proxyFreeList) },
    { "b3DynamicTree", "swapNodes", 0, 0, offsetof(b3DynamicTree, swapNodes) },
    { "b3DynamicTree", "leafIndices", 0, 0, offsetof(b3DynamicTree, leafIndices) },
    { "b3DynamicTree", "leafNodes", 0, 0, offsetof(b3DynamicTree, leafNodes) },
    { "b3DynamicTree", "leafBoxes", 0, 0, offsetof(b3DynamicTree, leafBoxes) },
    { "b3DynamicTree", "leafCenters", 0, 0, offsetof(b3DynamicTree, leafCenters) },
    { "b3DynamicTree", "binIndices", 0, 0, offsetof(b3DynamicTree, binIndices) },
    { "b3DynamicTree", "rebuildCapacity", 0, 0, offsetof(b3DynamicTree, rebuildCapacity) },
    { "b3DynamicTree", "dfsOrdered", 0, 0, offsetof(b3DynamicTree, dfsOrdered) },
    { "b3TreeStats", NULL, sizeof(b3TreeStats), SELENE_ABI_ALIGNOF(b3TreeStats), 0 },
    { "b3TreeStats", "nodeVisits", 0, 0, offsetof(b3TreeStats, nodeVisits) },
    { "b3TreeStats", "leafVisits", 0, 0, offsetof(b3TreeStats, leafVisits) },
    { "b3PlaneResult", NULL, sizeof(b3PlaneResult), SELENE_ABI_ALIGNOF(b3PlaneResult), 0 },
    { "b3PlaneResult", "plane", 0, 0, offsetof(b3PlaneResult, plane) },
    { "b3PlaneResult", "point", 0, 0, offsetof(b3PlaneResult, point) },
    { "b3PlaneResult", "triangleIndex", 0, 0, offsetof(b3PlaneResult, triangleIndex) },
    { "b3PlaneResult", "childIndex", 0, 0, offsetof(b3PlaneResult, childIndex) },
    { "b3PlaneResult", "materialIndex", 0, 0, offsetof(b3PlaneResult, materialIndex) },
    { "b3CollisionPlane", NULL, sizeof(b3CollisionPlane), SELENE_ABI_ALIGNOF(b3CollisionPlane), 0 },
    { "b3CollisionPlane", "plane", 0, 0, offsetof(b3CollisionPlane, plane) },
    { "b3CollisionPlane", "pushLimit", 0, 0, offsetof(b3CollisionPlane, pushLimit) },
    { "b3CollisionPlane", "push", 0, 0, offsetof(b3CollisionPlane, push) },
    { "b3CollisionPlane", "clipVelocity", 0, 0, offsetof(b3CollisionPlane, clipVelocity) },
    { "b3PlaneSolverResult", NULL, sizeof(b3PlaneSolverResult), SELENE_ABI_ALIGNOF(b3PlaneSolverResult), 0 },
    { "b3PlaneSolverResult", "delta", 0, 0, offsetof(b3PlaneSolverResult, delta) },
    { "b3PlaneSolverResult", "iterationCount", 0, 0, offsetof(b3PlaneSolverResult, iterationCount) },
    { "b3BodyPlaneResult", NULL, sizeof(b3BodyPlaneResult), SELENE_ABI_ALIGNOF(b3BodyPlaneResult), 0 },
    { "b3BodyPlaneResult", "shapeId", 0, 0, offsetof(b3BodyPlaneResult, shapeId) },
    { "b3BodyPlaneResult", "result", 0, 0, offsetof(b3BodyPlaneResult, result) },
    { "b3BodyTOIResult", NULL, sizeof(b3BodyTOIResult), SELENE_ABI_ALIGNOF(b3BodyTOIResult), 0 },
    { "b3BodyTOIResult", "point", 0, 0, offsetof(b3BodyTOIResult, point) },
    { "b3BodyTOIResult", "normal", 0, 0, offsetof(b3BodyTOIResult, normal) },
    { "b3BodyTOIResult", "fraction", 0, 0, offsetof(b3BodyTOIResult, fraction) },
    { "b3BodyTOIResult", "shapeId", 0, 0, offsetof(b3BodyTOIResult, shapeId) },
    { "b3MassData", NULL, sizeof(b3MassData), SELENE_ABI_ALIGNOF(b3MassData), 0 },
    { "b3MassData", "mass", 0, 0, offsetof(b3MassData, mass) },
    { "b3MassData", "center", 0, 0, offsetof(b3MassData, center) },
    { "b3MassData", "inertia", 0, 0, offsetof(b3MassData, inertia) },
    { "b3Sphere", NULL, sizeof(b3Sphere), SELENE_ABI_ALIGNOF(b3Sphere), 0 },
    { "b3Sphere", "center", 0, 0, offsetof(b3Sphere, center) },
    { "b3Sphere", "radius", 0, 0, offsetof(b3Sphere, radius) },
    { "b3Capsule", NULL, sizeof(b3Capsule), SELENE_ABI_ALIGNOF(b3Capsule), 0 },
    { "b3Capsule", "center1", 0, 0, offsetof(b3Capsule, center1) },
    { "b3Capsule", "center2", 0, 0, offsetof(b3Capsule, center2) },
    { "b3Capsule", "radius", 0, 0, offsetof(b3Capsule, radius) },
    { "b3HullVertex", NULL, sizeof(b3HullVertex), SELENE_ABI_ALIGNOF(b3HullVertex), 0 },
    { "b3HullVertex", "edge", 0, 0, offsetof(b3HullVertex, edge) },
    { "b3HullHalfEdge", NULL, sizeof(b3HullHalfEdge), SELENE_ABI_ALIGNOF(b3HullHalfEdge), 0 },
    { "b3HullHalfEdge", "next", 0, 0, offsetof(b3HullHalfEdge, next) },
    { "b3HullHalfEdge", "twin", 0, 0, offsetof(b3HullHalfEdge, twin) },
    { "b3HullHalfEdge", "origin", 0, 0, offsetof(b3HullHalfEdge, origin) },
    { "b3HullHalfEdge", "face", 0, 0, offsetof(b3HullHalfEdge, face) },
    { "b3HullFace", NULL, sizeof(b3HullFace), SELENE_ABI_ALIGNOF(b3HullFace), 0 },
    { "b3HullFace", "edge", 0, 0, offsetof(b3HullFace, edge) },
    { "b3HullData", NULL, sizeof(b3HullData), SELENE_ABI_ALIGNOF(b3HullData), 0 },
    { "b3HullData", "version", 0, 0, offsetof(b3HullData, version) },
    { "b3HullData", "hash", 0, 0, offsetof(b3HullData, hash) },
    { "b3HullData", "aabb", 0, 0, offsetof(b3HullData, aabb) },
    { "b3HullData", "surfaceArea", 0, 0, offsetof(b3HullData, surfaceArea) },
    { "b3HullData", "volume", 0, 0, offsetof(b3HullData, volume) },
    { "b3HullData", "innerRadius", 0, 0, offsetof(b3HullData, innerRadius) },
    { "b3HullData", "center", 0, 0, offsetof(b3HullData, center) },
    { "b3HullData", "centralInertia", 0, 0, offsetof(b3HullData, centralInertia) },
    { "b3HullData", "vertexCount", 0, 0, offsetof(b3HullData, vertexCount) },
    { "b3HullData", "vertexOffset", 0, 0, offsetof(b3HullData, vertexOffset) },
    { "b3HullData", "pointOffset", 0, 0, offsetof(b3HullData, pointOffset) },
    { "b3HullData", "edgeCount", 0, 0, offsetof(b3HullData, edgeCount) },
    { "b3HullData", "edgeOffset", 0, 0, offsetof(b3HullData, edgeOffset) },
    { "b3HullData", "faceCount", 0, 0, offsetof(b3HullData, faceCount) },
    { "b3HullData", "planeOffset", 0, 0, offsetof(b3HullData, planeOffset) },
    { "b3HullData", "faceOffset", 0, 0, offsetof(b3HullData, faceOffset) },
    { "b3HullData", "soaVertexOffset", 0, 0, offsetof(b3HullData, soaVertexOffset) },
    { "b3HullData", "soaNormalOffset", 0, 0, offsetof(b3HullData, soaNormalOffset) },
    { "b3HullData", "edgeCosineOffset", 0, 0, offsetof(b3HullData, edgeCosineOffset) },
    { "b3HullData", "byteCount", 0, 0, offsetof(b3HullData, byteCount) },
    { "b3HullData", "padding", 0, 0, offsetof(b3HullData, padding) },
    { "b3BoxHull", NULL, sizeof(b3BoxHull), SELENE_ABI_ALIGNOF(b3BoxHull), 0 },
    { "b3BoxHull", "base", 0, 0, offsetof(b3BoxHull, base) },
    { "b3BoxHull", "boxVertices", 0, 0, offsetof(b3BoxHull, boxVertices) },
    { "b3BoxHull", "boxPoints", 0, 0, offsetof(b3BoxHull, boxPoints) },
    { "b3BoxHull", "boxEdges", 0, 0, offsetof(b3BoxHull, boxEdges) },
    { "b3BoxHull", "boxPlanes", 0, 0, offsetof(b3BoxHull, boxPlanes) },
    { "b3BoxHull", "boxFaces", 0, 0, offsetof(b3BoxHull, boxFaces) },
    { "b3BoxHull", "padding", 0, 0, offsetof(b3BoxHull, padding) },
    { "b3BoxHull", "vx", 0, 0, offsetof(b3BoxHull, vx) },
    { "b3BoxHull", "vy", 0, 0, offsetof(b3BoxHull, vy) },
    { "b3BoxHull", "vz", 0, 0, offsetof(b3BoxHull, vz) },
    { "b3BoxHull", "nx", 0, 0, offsetof(b3BoxHull, nx) },
    { "b3BoxHull", "ny", 0, 0, offsetof(b3BoxHull, ny) },
    { "b3BoxHull", "nz", 0, 0, offsetof(b3BoxHull, nz) },
    { "b3BoxHull", "edgeCosines", 0, 0, offsetof(b3BoxHull, edgeCosines) },
    { "b3MeshDef", NULL, sizeof(b3MeshDef), SELENE_ABI_ALIGNOF(b3MeshDef), 0 },
    { "b3MeshDef", "vertices", 0, 0, offsetof(b3MeshDef, vertices) },
    { "b3MeshDef", "stride", 0, 0, offsetof(b3MeshDef, stride) },
    { "b3MeshDef", "indices", 0, 0, offsetof(b3MeshDef, indices) },
    { "b3MeshDef", "materialIndices", 0, 0, offsetof(b3MeshDef, materialIndices) },
    { "b3MeshDef", "weldTolerance", 0, 0, offsetof(b3MeshDef, weldTolerance) },
    { "b3MeshDef", "vertexCount", 0, 0, offsetof(b3MeshDef, vertexCount) },
    { "b3MeshDef", "triangleCount", 0, 0, offsetof(b3MeshDef, triangleCount) },
    { "b3MeshDef", "weldVertices", 0, 0, offsetof(b3MeshDef, weldVertices) },
    { "b3MeshDef", "useMedianSplit", 0, 0, offsetof(b3MeshDef, useMedianSplit) },
    { "b3MeshDef", "identifyEdges", 0, 0, offsetof(b3MeshDef, identifyEdges) },
    { "b3MeshDef", "clockWiseWinding", 0, 0, offsetof(b3MeshDef, clockWiseWinding) },
    { "b3MeshTriangle", NULL, sizeof(b3MeshTriangle), SELENE_ABI_ALIGNOF(b3MeshTriangle), 0 },
    { "b3MeshTriangle", "index1", 0, 0, offsetof(b3MeshTriangle, index1) },
    { "b3MeshTriangle", "index2", 0, 0, offsetof(b3MeshTriangle, index2) },
    { "b3MeshTriangle", "index3", 0, 0, offsetof(b3MeshTriangle, index3) },
    { "b3MeshNode", NULL, sizeof(b3MeshNode), SELENE_ABI_ALIGNOF(b3MeshNode), 0 },
    { "b3MeshNode", "lowerBound", 0, 0, offsetof(b3MeshNode, lowerBound) },
    { "b3MeshNode", "upperBound", 0, 0, offsetof(b3MeshNode, upperBound) },
    { "b3MeshNode", "triangleOffset", 0, 0, offsetof(b3MeshNode, triangleOffset) },
    { "b3MeshData", NULL, sizeof(b3MeshData), SELENE_ABI_ALIGNOF(b3MeshData), 0 },
    { "b3MeshData", "version", 0, 0, offsetof(b3MeshData, version) },
    { "b3MeshData", "hash", 0, 0, offsetof(b3MeshData, hash) },
    { "b3MeshData", "byteCount", 0, 0, offsetof(b3MeshData, byteCount) },
    { "b3MeshData", "bounds", 0, 0, offsetof(b3MeshData, bounds) },
    { "b3MeshData", "surfaceArea", 0, 0, offsetof(b3MeshData, surfaceArea) },
    { "b3MeshData", "treeHeight", 0, 0, offsetof(b3MeshData, treeHeight) },
    { "b3MeshData", "degenerateCount", 0, 0, offsetof(b3MeshData, degenerateCount) },
    { "b3MeshData", "nodeOffset", 0, 0, offsetof(b3MeshData, nodeOffset) },
    { "b3MeshData", "nodeCount", 0, 0, offsetof(b3MeshData, nodeCount) },
    { "b3MeshData", "vertexOffset", 0, 0, offsetof(b3MeshData, vertexOffset) },
    { "b3MeshData", "vertexCount", 0, 0, offsetof(b3MeshData, vertexCount) },
    { "b3MeshData", "triangleOffset", 0, 0, offsetof(b3MeshData, triangleOffset) },
    { "b3MeshData", "triangleCount", 0, 0, offsetof(b3MeshData, triangleCount) },
    { "b3MeshData", "materialOffset", 0, 0, offsetof(b3MeshData, materialOffset) },
    { "b3MeshData", "materialCount", 0, 0, offsetof(b3MeshData, materialCount) },
    { "b3MeshData", "flagsOffset", 0, 0, offsetof(b3MeshData, flagsOffset) },
    { "b3MeshData", "edgeAngleOffset", 0, 0, offsetof(b3MeshData, edgeAngleOffset) },
    { "b3MeshData", "vertexFlagOffset", 0, 0, offsetof(b3MeshData, vertexFlagOffset) },
    { "b3MeshData", "vertexRingOffset", 0, 0, offsetof(b3MeshData, vertexRingOffset) },
    { "b3Mesh", NULL, sizeof(b3Mesh), SELENE_ABI_ALIGNOF(b3Mesh), 0 },
    { "b3Mesh", "data", 0, 0, offsetof(b3Mesh, data) },
    { "b3Mesh", "scale", 0, 0, offsetof(b3Mesh, scale) },
    { "b3HeightFieldDef", NULL, sizeof(b3HeightFieldDef), SELENE_ABI_ALIGNOF(b3HeightFieldDef), 0 },
    { "b3HeightFieldDef", "heights", 0, 0, offsetof(b3HeightFieldDef, heights) },
    { "b3HeightFieldDef", "materialIndices", 0, 0, offsetof(b3HeightFieldDef, materialIndices) },
    { "b3HeightFieldDef", "scale", 0, 0, offsetof(b3HeightFieldDef, scale) },
    { "b3HeightFieldDef", "countX", 0, 0, offsetof(b3HeightFieldDef, countX) },
    { "b3HeightFieldDef", "countZ", 0, 0, offsetof(b3HeightFieldDef, countZ) },
    { "b3HeightFieldDef", "globalMinimumHeight", 0, 0, offsetof(b3HeightFieldDef, globalMinimumHeight) },
    { "b3HeightFieldDef", "globalMaximumHeight", 0, 0, offsetof(b3HeightFieldDef, globalMaximumHeight) },
    { "b3HeightFieldDef", "clockwiseWinding", 0, 0, offsetof(b3HeightFieldDef, clockwiseWinding) },
    { "b3HeightFieldData", NULL, sizeof(b3HeightFieldData), SELENE_ABI_ALIGNOF(b3HeightFieldData), 0 },
    { "b3HeightFieldData", "version", 0, 0, offsetof(b3HeightFieldData, version) },
    { "b3HeightFieldData", "hash", 0, 0, offsetof(b3HeightFieldData, hash) },
    { "b3HeightFieldData", "byteCount", 0, 0, offsetof(b3HeightFieldData, byteCount) },
    { "b3HeightFieldData", "aabb", 0, 0, offsetof(b3HeightFieldData, aabb) },
    { "b3HeightFieldData", "minHeight", 0, 0, offsetof(b3HeightFieldData, minHeight) },
    { "b3HeightFieldData", "maxHeight", 0, 0, offsetof(b3HeightFieldData, maxHeight) },
    { "b3HeightFieldData", "heightScale", 0, 0, offsetof(b3HeightFieldData, heightScale) },
    { "b3HeightFieldData", "scale", 0, 0, offsetof(b3HeightFieldData, scale) },
    { "b3HeightFieldData", "columnCount", 0, 0, offsetof(b3HeightFieldData, columnCount) },
    { "b3HeightFieldData", "rowCount", 0, 0, offsetof(b3HeightFieldData, rowCount) },
    { "b3HeightFieldData", "heightsOffset", 0, 0, offsetof(b3HeightFieldData, heightsOffset) },
    { "b3HeightFieldData", "materialOffset", 0, 0, offsetof(b3HeightFieldData, materialOffset) },
    { "b3HeightFieldData", "flagsOffset", 0, 0, offsetof(b3HeightFieldData, flagsOffset) },
    { "b3HeightFieldData", "vertexFlagOffset", 0, 0, offsetof(b3HeightFieldData, vertexFlagOffset) },
    { "b3HeightFieldData", "clockwise", 0, 0, offsetof(b3HeightFieldData, clockwise) },
    { "b3HeightFieldData", "padding", 0, 0, offsetof(b3HeightFieldData, padding) },
    { "b3CompoundCapsuleDef", NULL, sizeof(b3CompoundCapsuleDef), SELENE_ABI_ALIGNOF(b3CompoundCapsuleDef), 0 },
    { "b3CompoundCapsuleDef", "capsule", 0, 0, offsetof(b3CompoundCapsuleDef, capsule) },
    { "b3CompoundCapsuleDef", "material", 0, 0, offsetof(b3CompoundCapsuleDef, material) },
    { "b3CompoundHullDef", NULL, sizeof(b3CompoundHullDef), SELENE_ABI_ALIGNOF(b3CompoundHullDef), 0 },
    { "b3CompoundHullDef", "hull", 0, 0, offsetof(b3CompoundHullDef, hull) },
    { "b3CompoundHullDef", "transform", 0, 0, offsetof(b3CompoundHullDef, transform) },
    { "b3CompoundHullDef", "material", 0, 0, offsetof(b3CompoundHullDef, material) },
    { "b3CompoundMeshDef", NULL, sizeof(b3CompoundMeshDef), SELENE_ABI_ALIGNOF(b3CompoundMeshDef), 0 },
    { "b3CompoundMeshDef", "meshData", 0, 0, offsetof(b3CompoundMeshDef, meshData) },
    { "b3CompoundMeshDef", "transform", 0, 0, offsetof(b3CompoundMeshDef, transform) },
    { "b3CompoundMeshDef", "scale", 0, 0, offsetof(b3CompoundMeshDef, scale) },
    { "b3CompoundMeshDef", "materials", 0, 0, offsetof(b3CompoundMeshDef, materials) },
    { "b3CompoundMeshDef", "materialCount", 0, 0, offsetof(b3CompoundMeshDef, materialCount) },
    { "b3CompoundSphereDef", NULL, sizeof(b3CompoundSphereDef), SELENE_ABI_ALIGNOF(b3CompoundSphereDef), 0 },
    { "b3CompoundSphereDef", "sphere", 0, 0, offsetof(b3CompoundSphereDef, sphere) },
    { "b3CompoundSphereDef", "material", 0, 0, offsetof(b3CompoundSphereDef, material) },
    { "b3CompoundDef", NULL, sizeof(b3CompoundDef), SELENE_ABI_ALIGNOF(b3CompoundDef), 0 },
    { "b3CompoundDef", "capsules", 0, 0, offsetof(b3CompoundDef, capsules) },
    { "b3CompoundDef", "capsuleCount", 0, 0, offsetof(b3CompoundDef, capsuleCount) },
    { "b3CompoundDef", "hulls", 0, 0, offsetof(b3CompoundDef, hulls) },
    { "b3CompoundDef", "hullCount", 0, 0, offsetof(b3CompoundDef, hullCount) },
    { "b3CompoundDef", "meshes", 0, 0, offsetof(b3CompoundDef, meshes) },
    { "b3CompoundDef", "meshCount", 0, 0, offsetof(b3CompoundDef, meshCount) },
    { "b3CompoundDef", "spheres", 0, 0, offsetof(b3CompoundDef, spheres) },
    { "b3CompoundDef", "sphereCount", 0, 0, offsetof(b3CompoundDef, sphereCount) },
    { "b3CompoundData", NULL, sizeof(b3CompoundData), SELENE_ABI_ALIGNOF(b3CompoundData), 0 },
    { "b3CompoundData", "version", 0, 0, offsetof(b3CompoundData, version) },
    { "b3CompoundData", "byteCount", 0, 0, offsetof(b3CompoundData, byteCount) },
    { "b3CompoundData", "bounds", 0, 0, offsetof(b3CompoundData, bounds) },
    { "b3CompoundData", "treeHeight", 0, 0, offsetof(b3CompoundData, treeHeight) },
    { "b3CompoundData", "nodeOffset", 0, 0, offsetof(b3CompoundData, nodeOffset) },
    { "b3CompoundData", "nodeCount", 0, 0, offsetof(b3CompoundData, nodeCount) },
    { "b3CompoundData", "materialOffset", 0, 0, offsetof(b3CompoundData, materialOffset) },
    { "b3CompoundData", "materialCount", 0, 0, offsetof(b3CompoundData, materialCount) },
    { "b3CompoundData", "capsuleOffset", 0, 0, offsetof(b3CompoundData, capsuleOffset) },
    { "b3CompoundData", "capsuleCount", 0, 0, offsetof(b3CompoundData, capsuleCount) },
    { "b3CompoundData", "hullOffset", 0, 0, offsetof(b3CompoundData, hullOffset) },
    { "b3CompoundData", "hullCount", 0, 0, offsetof(b3CompoundData, hullCount) },
    { "b3CompoundData", "sharedHullCount", 0, 0, offsetof(b3CompoundData, sharedHullCount) },
    { "b3CompoundData", "meshOffset", 0, 0, offsetof(b3CompoundData, meshOffset) },
    { "b3CompoundData", "meshCount", 0, 0, offsetof(b3CompoundData, meshCount) },
    { "b3CompoundData", "sharedMeshCount", 0, 0, offsetof(b3CompoundData, sharedMeshCount) },
    { "b3CompoundData", "sphereOffset", 0, 0, offsetof(b3CompoundData, sphereOffset) },
    { "b3CompoundData", "sphereCount", 0, 0, offsetof(b3CompoundData, sphereCount) },
    { "b3CompoundCapsule", NULL, sizeof(b3CompoundCapsule), SELENE_ABI_ALIGNOF(b3CompoundCapsule), 0 },
    { "b3CompoundCapsule", "capsule", 0, 0, offsetof(b3CompoundCapsule, capsule) },
    { "b3CompoundCapsule", "materialIndex", 0, 0, offsetof(b3CompoundCapsule, materialIndex) },
    { "b3CompoundCapsule", "padding", 0, 0, offsetof(b3CompoundCapsule, padding) },
    { "b3CompoundHull", NULL, sizeof(b3CompoundHull), SELENE_ABI_ALIGNOF(b3CompoundHull), 0 },
    { "b3CompoundHull", "hull", 0, 0, offsetof(b3CompoundHull, hull) },
    { "b3CompoundHull", "transform", 0, 0, offsetof(b3CompoundHull, transform) },
    { "b3CompoundHull", "materialIndex", 0, 0, offsetof(b3CompoundHull, materialIndex) },
    { "b3CompoundHull", "padding", 0, 0, offsetof(b3CompoundHull, padding) },
    { "b3CompoundMesh", NULL, sizeof(b3CompoundMesh), SELENE_ABI_ALIGNOF(b3CompoundMesh), 0 },
    { "b3CompoundMesh", "meshData", 0, 0, offsetof(b3CompoundMesh, meshData) },
    { "b3CompoundMesh", "transform", 0, 0, offsetof(b3CompoundMesh, transform) },
    { "b3CompoundMesh", "scale", 0, 0, offsetof(b3CompoundMesh, scale) },
    { "b3CompoundMesh", "materialIndices", 0, 0, offsetof(b3CompoundMesh, materialIndices) },
    { "b3CompoundMesh", "materialCount", 0, 0, offsetof(b3CompoundMesh, materialCount) },
    { "b3CompoundSphere", NULL, sizeof(b3CompoundSphere), SELENE_ABI_ALIGNOF(b3CompoundSphere), 0 },
    { "b3CompoundSphere", "sphere", 0, 0, offsetof(b3CompoundSphere, sphere) },
    { "b3CompoundSphere", "materialIndex", 0, 0, offsetof(b3CompoundSphere, materialIndex) },
    { "b3CompoundSphere", "padding", 0, 0, offsetof(b3CompoundSphere, padding) },
    { "b3ChildShape", NULL, sizeof(b3ChildShape), SELENE_ABI_ALIGNOF(b3ChildShape), 0 },
    { "b3ChildShape", "transform", 0, 0, offsetof(b3ChildShape, transform) },
    { "b3ChildShape", "materialIndices", 0, 0, offsetof(b3ChildShape, materialIndices) },
    { "b3ChildShape", "materialCount", 0, 0, offsetof(b3ChildShape, materialCount) },
    { "b3ChildShape", "type", 0, 0, offsetof(b3ChildShape, type) },
    { "b3ManifoldPoint", NULL, sizeof(b3ManifoldPoint), SELENE_ABI_ALIGNOF(b3ManifoldPoint), 0 },
    { "b3ManifoldPoint", "anchorA", 0, 0, offsetof(b3ManifoldPoint, anchorA) },
    { "b3ManifoldPoint", "anchorB", 0, 0, offsetof(b3ManifoldPoint, anchorB) },
    { "b3ManifoldPoint", "separation", 0, 0, offsetof(b3ManifoldPoint, separation) },
    { "b3ManifoldPoint", "normalImpulse", 0, 0, offsetof(b3ManifoldPoint, normalImpulse) },
    { "b3ManifoldPoint", "totalNormalImpulse", 0, 0, offsetof(b3ManifoldPoint, totalNormalImpulse) },
    { "b3ManifoldPoint", "normalVelocity", 0, 0, offsetof(b3ManifoldPoint, normalVelocity) },
    { "b3ManifoldPoint", "baseSeparation", 0, 0, offsetof(b3ManifoldPoint, baseSeparation) },
    { "b3ManifoldPoint", "featureId", 0, 0, offsetof(b3ManifoldPoint, featureId) },
    { "b3ManifoldPoint", "triangleIndex", 0, 0, offsetof(b3ManifoldPoint, triangleIndex) },
    { "b3ManifoldPoint", "persisted", 0, 0, offsetof(b3ManifoldPoint, persisted) },
    { "b3ManifoldPoint", "triangleFeature", 0, 0, offsetof(b3ManifoldPoint, triangleFeature) },
    { "b3ManifoldPoint", "meshFlags", 0, 0, offsetof(b3ManifoldPoint, meshFlags) },
    { "b3Manifold", NULL, sizeof(b3Manifold), SELENE_ABI_ALIGNOF(b3Manifold), 0 },
    { "b3Manifold", "points", 0, 0, offsetof(b3Manifold, points) },
    { "b3Manifold", "normal", 0, 0, offsetof(b3Manifold, normal) },
    { "b3Manifold", "twistImpulse", 0, 0, offsetof(b3Manifold, twistImpulse) },
    { "b3Manifold", "frictionImpulse", 0, 0, offsetof(b3Manifold, frictionImpulse) },
    { "b3Manifold", "rollingImpulse", 0, 0, offsetof(b3Manifold, rollingImpulse) },
    { "b3Manifold", "pointCount", 0, 0, offsetof(b3Manifold, pointCount) },
    { "b3SATCache", NULL, sizeof(b3SATCache), SELENE_ABI_ALIGNOF(b3SATCache), 0 },
    { "b3SATCache", "separation", 0, 0, offsetof(b3SATCache, separation) },
    { "b3SATCache", "type", 0, 0, offsetof(b3SATCache, type) },
    { "b3SATCache", "indexA", 0, 0, offsetof(b3SATCache, indexA) },
    { "b3SATCache", "indexB", 0, 0, offsetof(b3SATCache, indexB) },
    { "b3SATCache", "hit", 0, 0, offsetof(b3SATCache, hit) },
    { "b3FeaturePair", NULL, sizeof(b3FeaturePair), SELENE_ABI_ALIGNOF(b3FeaturePair), 0 },
    { "b3FeaturePair", "owner1", 0, 0, offsetof(b3FeaturePair, owner1) },
    { "b3FeaturePair", "index1", 0, 0, offsetof(b3FeaturePair, index1) },
    { "b3FeaturePair", "owner2", 0, 0, offsetof(b3FeaturePair, owner2) },
    { "b3FeaturePair", "index2", 0, 0, offsetof(b3FeaturePair, index2) },
    { "b3LocalManifoldPoint", NULL, sizeof(b3LocalManifoldPoint), SELENE_ABI_ALIGNOF(b3LocalManifoldPoint), 0 },
    { "b3LocalManifoldPoint", "point", 0, 0, offsetof(b3LocalManifoldPoint, point) },
    { "b3LocalManifoldPoint", "separation", 0, 0, offsetof(b3LocalManifoldPoint, separation) },
    { "b3LocalManifoldPoint", "pair", 0, 0, offsetof(b3LocalManifoldPoint, pair) },
    { "b3LocalManifoldPoint", "triangleIndex", 0, 0, offsetof(b3LocalManifoldPoint, triangleIndex) },
    { "b3LocalManifoldPoint", "triangleFeature", 0, 0, offsetof(b3LocalManifoldPoint, triangleFeature) },
    { "b3LocalManifoldPoint", "meshFlags", 0, 0, offsetof(b3LocalManifoldPoint, meshFlags) },
    { "b3LocalManifold", NULL, sizeof(b3LocalManifold), SELENE_ABI_ALIGNOF(b3LocalManifold), 0 },
    { "b3LocalManifold", "normal", 0, 0, offsetof(b3LocalManifold, normal) },
    { "b3LocalManifold", "triangleNormal", 0, 0, offsetof(b3LocalManifold, triangleNormal) },
    { "b3LocalManifold", "points", 0, 0, offsetof(b3LocalManifold, points) },
    { "b3LocalManifold", "pointCount", 0, 0, offsetof(b3LocalManifold, pointCount) },
    { "b3LocalManifold", "triangleIndex", 0, 0, offsetof(b3LocalManifold, triangleIndex) },
    { "b3LocalManifold", "feature", 0, 0, offsetof(b3LocalManifold, feature) },
    { "b3DebugShape", NULL, sizeof(b3DebugShape), SELENE_ABI_ALIGNOF(b3DebugShape), 0 },
    { "b3DebugShape", "shapeId", 0, 0, offsetof(b3DebugShape, shapeId) },
    { "b3DebugShape", "type", 0, 0, offsetof(b3DebugShape, type) },
    { "b3DebugDraw", NULL, sizeof(b3DebugDraw), SELENE_ABI_ALIGNOF(b3DebugDraw), 0 },
    { "b3DebugDraw", "drawingBounds", 0, 0, offsetof(b3DebugDraw, drawingBounds) },
    { "b3DebugDraw", "forceScale", 0, 0, offsetof(b3DebugDraw, forceScale) },
    { "b3DebugDraw", "jointScale", 0, 0, offsetof(b3DebugDraw, jointScale) },
    { "b3DebugDraw", "drawShapes", 0, 0, offsetof(b3DebugDraw, drawShapes) },
    { "b3DebugDraw", "drawJoints", 0, 0, offsetof(b3DebugDraw, drawJoints) },
    { "b3DebugDraw", "drawJointExtras", 0, 0, offsetof(b3DebugDraw, drawJointExtras) },
    { "b3DebugDraw", "drawBounds", 0, 0, offsetof(b3DebugDraw, drawBounds) },
    { "b3DebugDraw", "drawMass", 0, 0, offsetof(b3DebugDraw, drawMass) },
    { "b3DebugDraw", "drawSleep", 0, 0, offsetof(b3DebugDraw, drawSleep) },
    { "b3DebugDraw", "drawBodyNames", 0, 0, offsetof(b3DebugDraw, drawBodyNames) },
    { "b3DebugDraw", "drawContacts", 0, 0, offsetof(b3DebugDraw, drawContacts) },
    { "b3DebugDraw", "drawAnchorA", 0, 0, offsetof(b3DebugDraw, drawAnchorA) },
    { "b3DebugDraw", "drawGraphColors", 0, 0, offsetof(b3DebugDraw, drawGraphColors) },
    { "b3DebugDraw", "drawContactFeatures", 0, 0, offsetof(b3DebugDraw, drawContactFeatures) },
    { "b3DebugDraw", "drawContactNormals", 0, 0, offsetof(b3DebugDraw, drawContactNormals) },
    { "b3DebugDraw", "drawContactForces", 0, 0, offsetof(b3DebugDraw, drawContactForces) },
    { "b3DebugDraw", "drawIslands", 0, 0, offsetof(b3DebugDraw, drawIslands) },
    { "b3DebugDraw", "context", 0, 0, offsetof(b3DebugDraw, context) },
    { "b3Point2D", NULL, sizeof(b3Point2D), SELENE_ABI_ALIGNOF(b3Point2D), 0 },
    { "b3Point2D", "p", 0, 0, offsetof(b3Point2D, p) },
    { "b3Point2D", "separation", 0, 0, offsetof(b3Point2D, separation) },
    { "b3Point2D", "originalIndex", 0, 0, offsetof(b3Point2D, originalIndex) },
    { "b3RecPlayerInfo", NULL, sizeof(b3RecPlayerInfo), SELENE_ABI_ALIGNOF(b3RecPlayerInfo), 0 },
    { "b3RecPlayerInfo", "frameCount", 0, 0, offsetof(b3RecPlayerInfo, frameCount) },
    { "b3RecPlayerInfo", "workerCount", 0, 0, offsetof(b3RecPlayerInfo, workerCount) },
    { "b3RecPlayerInfo", "timeStep", 0, 0, offsetof(b3RecPlayerInfo, timeStep) },
    { "b3RecPlayerInfo", "subStepCount", 0, 0, offsetof(b3RecPlayerInfo, subStepCount) },
    { "b3RecPlayerInfo", "lengthScale", 0, 0, offsetof(b3RecPlayerInfo, lengthScale) },
    { "b3RecPlayerInfo", "bounds", 0, 0, offsetof(b3RecPlayerInfo, bounds) },
    { "b3RecQueryInfo", NULL, sizeof(b3RecQueryInfo), SELENE_ABI_ALIGNOF(b3RecQueryInfo), 0 },
    { "b3RecQueryInfo", "type", 0, 0, offsetof(b3RecQueryInfo, type) },
    { "b3RecQueryInfo", "filter", 0, 0, offsetof(b3RecQueryInfo, filter) },
    { "b3RecQueryInfo", "aabb", 0, 0, offsetof(b3RecQueryInfo, aabb) },
    { "b3RecQueryInfo", "origin", 0, 0, offsetof(b3RecQueryInfo, origin) },
    { "b3RecQueryInfo", "translation", 0, 0, offsetof(b3RecQueryInfo, translation) },
    { "b3RecQueryInfo", "hitCount", 0, 0, offsetof(b3RecQueryInfo, hitCount) },
    { "b3RecQueryInfo", "key", 0, 0, offsetof(b3RecQueryInfo, key) },
    { "b3RecQueryInfo", "id", 0, 0, offsetof(b3RecQueryInfo, id) },
    { "b3RecQueryInfo", "name", 0, 0, offsetof(b3RecQueryInfo, name) },
    { "b3RecQueryHit", NULL, sizeof(b3RecQueryHit), SELENE_ABI_ALIGNOF(b3RecQueryHit), 0 },
    { "b3RecQueryHit", "shape", 0, 0, offsetof(b3RecQueryHit, shape) },
    { "b3RecQueryHit", "point", 0, 0, offsetof(b3RecQueryHit, point) },
    { "b3RecQueryHit", "normal", 0, 0, offsetof(b3RecQueryHit, normal) },
    { "b3RecQueryHit", "fraction", 0, 0, offsetof(b3RecQueryHit, fraction) },
    { "b3BodyType", NULL, sizeof(b3BodyType), SELENE_ABI_ALIGNOF(b3BodyType), 0 },
    { "b3ShapeType", NULL, sizeof(b3ShapeType), SELENE_ABI_ALIGNOF(b3ShapeType), 0 },
    { "b3JointType", NULL, sizeof(b3JointType), SELENE_ABI_ALIGNOF(b3JointType), 0 },
    { "b3TOIState", NULL, sizeof(b3TOIState), SELENE_ABI_ALIGNOF(b3TOIState), 0 },
    { "b3MeshEdgeFlags", NULL, sizeof(b3MeshEdgeFlags), SELENE_ABI_ALIGNOF(b3MeshEdgeFlags), 0 },
    { "b3MeshVertexFlags", NULL, sizeof(b3MeshVertexFlags), SELENE_ABI_ALIGNOF(b3MeshVertexFlags), 0 },
    { "b3SeparatingFeature", NULL, sizeof(b3SeparatingFeature), SELENE_ABI_ALIGNOF(b3SeparatingFeature), 0 },
    { "b3TriangleFeature", NULL, sizeof(b3TriangleFeature), SELENE_ABI_ALIGNOF(b3TriangleFeature), 0 },
    { "b3MeshContactFlags", NULL, sizeof(b3MeshContactFlags), SELENE_ABI_ALIGNOF(b3MeshContactFlags), 0 },
    { "b3HexColor", NULL, sizeof(b3HexColor), SELENE_ABI_ALIGNOF(b3HexColor), 0 },
    { "b3DebugMaterial", NULL, sizeof(b3DebugMaterial), SELENE_ABI_ALIGNOF(b3DebugMaterial), 0 },
    { "b3Hull2DFlags", NULL, sizeof(b3Hull2DFlags), SELENE_ABI_ALIGNOF(b3Hull2DFlags), 0 },
    { "b3RecQueryType", NULL, sizeof(b3RecQueryType), SELENE_ABI_ALIGNOF(b3RecQueryType), 0 },
};

SELENE_FFI_EXPORT const SeleneBox3DFFIAbiRecord *SeleneBox3DGetAbiRecords(size_t *count)
{
    if (count != NULL) *count = sizeof(selene_ffi_abi_records) / sizeof(selene_ffi_abi_records[0]);
    return selene_ffi_abi_records;
}


typedef struct SeleneBox3DConstantRecord {
    const char *name;
    int kind;
    union { int64_t signed_value; uint64_t unsigned_value; double float_value; const char *string_value; } value;
} SeleneBox3DConstantRecord;

#define SELENE_CONSTANT_KIND(V) _Generic((V), float: 2, double: 2, long double: 2, unsigned char: 1, unsigned short: 1, unsigned int: 1, unsigned long: 1, unsigned long long: 1, default: 0)

SELENE_FFI_EXPORT const SeleneBox3DConstantRecord *SeleneBox3DGetConstants(size_t *count)
{
    static SeleneBox3DConstantRecord records[44];
    records[0].name = "B3_AABB_MARGIN_FRACTION";
    records[0].kind = SELENE_CONSTANT_KIND((B3_AABB_MARGIN_FRACTION));
    if (records[0].kind == 2) records[0].value.float_value = (double)(B3_AABB_MARGIN_FRACTION);
    else if (records[0].kind == 1) records[0].value.unsigned_value = (uint64_t)(B3_AABB_MARGIN_FRACTION);
    else records[0].value.signed_value = (int64_t)(B3_AABB_MARGIN_FRACTION);
    records[1].name = "B3_BOUNDARY_EDGE_ANGLE";
    records[1].kind = SELENE_CONSTANT_KIND((B3_BOUNDARY_EDGE_ANGLE));
    if (records[1].kind == 2) records[1].value.float_value = (double)(B3_BOUNDARY_EDGE_ANGLE);
    else if (records[1].kind == 1) records[1].value.unsigned_value = (uint64_t)(B3_BOUNDARY_EDGE_ANGLE);
    else records[1].value.signed_value = (int64_t)(B3_BOUNDARY_EDGE_ANGLE);
    records[2].name = "B3_CHILD_POWER";
    records[2].kind = SELENE_CONSTANT_KIND((B3_CHILD_POWER));
    if (records[2].kind == 2) records[2].value.float_value = (double)(B3_CHILD_POWER);
    else if (records[2].kind == 1) records[2].value.unsigned_value = (uint64_t)(B3_CHILD_POWER);
    else records[2].value.signed_value = (int64_t)(B3_CHILD_POWER);
    records[3].name = "B3_COMPOUND_VERSION";
    records[3].kind = SELENE_CONSTANT_KIND((B3_COMPOUND_VERSION));
    if (records[3].kind == 2) records[3].value.float_value = (double)(B3_COMPOUND_VERSION);
    else if (records[3].kind == 1) records[3].value.unsigned_value = (uint64_t)(B3_COMPOUND_VERSION);
    else records[3].value.signed_value = (int64_t)(B3_COMPOUND_VERSION);
    records[4].name = "B3_CONTACT_MANIFOLD_COUNT_BUCKETS";
    records[4].kind = SELENE_CONSTANT_KIND((B3_CONTACT_MANIFOLD_COUNT_BUCKETS));
    if (records[4].kind == 2) records[4].value.float_value = (double)(B3_CONTACT_MANIFOLD_COUNT_BUCKETS);
    else if (records[4].kind == 1) records[4].value.unsigned_value = (uint64_t)(B3_CONTACT_MANIFOLD_COUNT_BUCKETS);
    else records[4].value.signed_value = (int64_t)(B3_CONTACT_MANIFOLD_COUNT_BUCKETS);
    records[5].name = "B3_CONTACT_RECYCLE_ANGULAR_DISTANCE";
    records[5].kind = SELENE_CONSTANT_KIND((B3_CONTACT_RECYCLE_ANGULAR_DISTANCE));
    if (records[5].kind == 2) records[5].value.float_value = (double)(B3_CONTACT_RECYCLE_ANGULAR_DISTANCE);
    else if (records[5].kind == 1) records[5].value.unsigned_value = (uint64_t)(B3_CONTACT_RECYCLE_ANGULAR_DISTANCE);
    else records[5].value.signed_value = (int64_t)(B3_CONTACT_RECYCLE_ANGULAR_DISTANCE);
    records[6].name = "B3_CONTACT_RECYCLE_DISTANCE";
    records[6].kind = SELENE_CONSTANT_KIND((B3_CONTACT_RECYCLE_DISTANCE));
    if (records[6].kind == 2) records[6].value.float_value = (double)(B3_CONTACT_RECYCLE_DISTANCE);
    else if (records[6].kind == 1) records[6].value.unsigned_value = (uint64_t)(B3_CONTACT_RECYCLE_DISTANCE);
    else records[6].value.signed_value = (int64_t)(B3_CONTACT_RECYCLE_DISTANCE);
    records[7].name = "B3_DEFAULT_CATEGORY_BITS";
    records[7].kind = SELENE_CONSTANT_KIND((B3_DEFAULT_CATEGORY_BITS));
    if (records[7].kind == 2) records[7].value.float_value = (double)(B3_DEFAULT_CATEGORY_BITS);
    else if (records[7].kind == 1) records[7].value.unsigned_value = (uint64_t)(B3_DEFAULT_CATEGORY_BITS);
    else records[7].value.signed_value = (int64_t)(B3_DEFAULT_CATEGORY_BITS);
    records[8].name = "B3_DEFAULT_MASK_BITS";
    records[8].kind = SELENE_CONSTANT_KIND((B3_DEFAULT_MASK_BITS));
    if (records[8].kind == 2) records[8].value.float_value = (double)(B3_DEFAULT_MASK_BITS);
    else if (records[8].kind == 1) records[8].value.unsigned_value = (uint64_t)(B3_DEFAULT_MASK_BITS);
    else records[8].value.signed_value = (int64_t)(B3_DEFAULT_MASK_BITS);
    records[9].name = "B3_DEG_TO_RAD";
    records[9].kind = SELENE_CONSTANT_KIND((B3_DEG_TO_RAD));
    if (records[9].kind == 2) records[9].value.float_value = (double)(B3_DEG_TO_RAD);
    else if (records[9].kind == 1) records[9].value.unsigned_value = (uint64_t)(B3_DEG_TO_RAD);
    else records[9].value.signed_value = (int64_t)(B3_DEG_TO_RAD);
    records[10].name = "B3_DYNAMIC_TREE_VERSION";
    records[10].kind = SELENE_CONSTANT_KIND((B3_DYNAMIC_TREE_VERSION));
    if (records[10].kind == 2) records[10].value.float_value = (double)(B3_DYNAMIC_TREE_VERSION);
    else if (records[10].kind == 1) records[10].value.unsigned_value = (uint64_t)(B3_DYNAMIC_TREE_VERSION);
    else records[10].value.signed_value = (int64_t)(B3_DYNAMIC_TREE_VERSION);
    records[11].name = "B3_GRAPH_COLOR_COUNT";
    records[11].kind = SELENE_CONSTANT_KIND((B3_GRAPH_COLOR_COUNT));
    if (records[11].kind == 2) records[11].value.float_value = (double)(B3_GRAPH_COLOR_COUNT);
    else if (records[11].kind == 1) records[11].value.unsigned_value = (uint64_t)(B3_GRAPH_COLOR_COUNT);
    else records[11].value.signed_value = (int64_t)(B3_GRAPH_COLOR_COUNT);
    records[12].name = "B3_GYROSCOPIC_ITERATIONS";
    records[12].kind = SELENE_CONSTANT_KIND((B3_GYROSCOPIC_ITERATIONS));
    if (records[12].kind == 2) records[12].value.float_value = (double)(B3_GYROSCOPIC_ITERATIONS);
    else if (records[12].kind == 1) records[12].value.unsigned_value = (uint64_t)(B3_GYROSCOPIC_ITERATIONS);
    else records[12].value.signed_value = (int64_t)(B3_GYROSCOPIC_ITERATIONS);
    records[13].name = "B3_HEIGHT_FIELD_HOLE";
    records[13].kind = SELENE_CONSTANT_KIND((B3_HEIGHT_FIELD_HOLE));
    if (records[13].kind == 2) records[13].value.float_value = (double)(B3_HEIGHT_FIELD_HOLE);
    else if (records[13].kind == 1) records[13].value.unsigned_value = (uint64_t)(B3_HEIGHT_FIELD_HOLE);
    else records[13].value.signed_value = (int64_t)(B3_HEIGHT_FIELD_HOLE);
    records[14].name = "B3_HEIGHT_FIELD_VERSION";
    records[14].kind = SELENE_CONSTANT_KIND((B3_HEIGHT_FIELD_VERSION));
    if (records[14].kind == 2) records[14].value.float_value = (double)(B3_HEIGHT_FIELD_VERSION);
    else if (records[14].kind == 1) records[14].value.unsigned_value = (uint64_t)(B3_HEIGHT_FIELD_VERSION);
    else records[14].value.signed_value = (int64_t)(B3_HEIGHT_FIELD_VERSION);
    records[15].name = "B3_HUGE";
    records[15].kind = SELENE_CONSTANT_KIND((B3_HUGE));
    if (records[15].kind == 2) records[15].value.float_value = (double)(B3_HUGE);
    else if (records[15].kind == 1) records[15].value.unsigned_value = (uint64_t)(B3_HUGE);
    else records[15].value.signed_value = (int64_t)(B3_HUGE);
    records[16].name = "B3_HULL_VERSION";
    records[16].kind = SELENE_CONSTANT_KIND((B3_HULL_VERSION));
    if (records[16].kind == 2) records[16].value.float_value = (double)(B3_HULL_VERSION);
    else if (records[16].kind == 1) records[16].value.unsigned_value = (uint64_t)(B3_HULL_VERSION);
    else records[16].value.signed_value = (int64_t)(B3_HULL_VERSION);
    records[17].name = "B3_LINEAR_SLOP";
    records[17].kind = SELENE_CONSTANT_KIND((B3_LINEAR_SLOP));
    if (records[17].kind == 2) records[17].value.float_value = (double)(B3_LINEAR_SLOP);
    else if (records[17].kind == 1) records[17].value.unsigned_value = (uint64_t)(B3_LINEAR_SLOP);
    else records[17].value.signed_value = (int64_t)(B3_LINEAR_SLOP);
    records[18].name = "B3_MAX_AABB_MARGIN";
    records[18].kind = SELENE_CONSTANT_KIND((B3_MAX_AABB_MARGIN));
    if (records[18].kind == 2) records[18].value.float_value = (double)(B3_MAX_AABB_MARGIN);
    else if (records[18].kind == 1) records[18].value.unsigned_value = (uint64_t)(B3_MAX_AABB_MARGIN);
    else records[18].value.signed_value = (int64_t)(B3_MAX_AABB_MARGIN);
    records[19].name = "B3_MAX_CHILD_SHAPES";
    records[19].kind = SELENE_CONSTANT_KIND((B3_MAX_CHILD_SHAPES));
    if (records[19].kind == 2) records[19].value.float_value = (double)(B3_MAX_CHILD_SHAPES);
    else if (records[19].kind == 1) records[19].value.unsigned_value = (uint64_t)(B3_MAX_CHILD_SHAPES);
    else records[19].value.signed_value = (int64_t)(B3_MAX_CHILD_SHAPES);
    records[20].name = "B3_MAX_HULL_EDGES";
    records[20].kind = SELENE_CONSTANT_KIND((B3_MAX_HULL_EDGES));
    if (records[20].kind == 2) records[20].value.float_value = (double)(B3_MAX_HULL_EDGES);
    else if (records[20].kind == 1) records[20].value.unsigned_value = (uint64_t)(B3_MAX_HULL_EDGES);
    else records[20].value.signed_value = (int64_t)(B3_MAX_HULL_EDGES);
    records[21].name = "B3_MAX_HULL_FACES";
    records[21].kind = SELENE_CONSTANT_KIND((B3_MAX_HULL_FACES));
    if (records[21].kind == 2) records[21].value.float_value = (double)(B3_MAX_HULL_FACES);
    else if (records[21].kind == 1) records[21].value.unsigned_value = (uint64_t)(B3_MAX_HULL_FACES);
    else records[21].value.signed_value = (int64_t)(B3_MAX_HULL_FACES);
    records[22].name = "B3_MAX_HULL_VERTICES";
    records[22].kind = SELENE_CONSTANT_KIND((B3_MAX_HULL_VERTICES));
    if (records[22].kind == 2) records[22].value.float_value = (double)(B3_MAX_HULL_VERTICES);
    else if (records[22].kind == 1) records[22].value.unsigned_value = (uint64_t)(B3_MAX_HULL_VERTICES);
    else records[22].value.signed_value = (int64_t)(B3_MAX_HULL_VERTICES);
    records[23].name = "B3_MAX_MANIFOLD_POINTS";
    records[23].kind = SELENE_CONSTANT_KIND((B3_MAX_MANIFOLD_POINTS));
    if (records[23].kind == 2) records[23].value.float_value = (double)(B3_MAX_MANIFOLD_POINTS);
    else if (records[23].kind == 1) records[23].value.unsigned_value = (uint64_t)(B3_MAX_MANIFOLD_POINTS);
    else records[23].value.signed_value = (int64_t)(B3_MAX_MANIFOLD_POINTS);
    records[24].name = "B3_MAX_RESTITUTION_ITERATIONS";
    records[24].kind = SELENE_CONSTANT_KIND((B3_MAX_RESTITUTION_ITERATIONS));
    if (records[24].kind == 2) records[24].value.float_value = (double)(B3_MAX_RESTITUTION_ITERATIONS);
    else if (records[24].kind == 1) records[24].value.unsigned_value = (uint64_t)(B3_MAX_RESTITUTION_ITERATIONS);
    else records[24].value.signed_value = (int64_t)(B3_MAX_RESTITUTION_ITERATIONS);
    records[25].name = "B3_MAX_ROTATION";
    records[25].kind = SELENE_CONSTANT_KIND((B3_MAX_ROTATION));
    if (records[25].kind == 2) records[25].value.float_value = (double)(B3_MAX_ROTATION);
    else if (records[25].kind == 1) records[25].value.unsigned_value = (uint64_t)(B3_MAX_ROTATION);
    else records[25].value.signed_value = (int64_t)(B3_MAX_ROTATION);
    records[26].name = "B3_MAX_SHAPES";
    records[26].kind = SELENE_CONSTANT_KIND((B3_MAX_SHAPES));
    if (records[26].kind == 2) records[26].value.float_value = (double)(B3_MAX_SHAPES);
    else if (records[26].kind == 1) records[26].value.unsigned_value = (uint64_t)(B3_MAX_SHAPES);
    else records[26].value.signed_value = (int64_t)(B3_MAX_SHAPES);
    records[27].name = "B3_MAX_SHAPE_CAST_POINTS";
    records[27].kind = SELENE_CONSTANT_KIND((B3_MAX_SHAPE_CAST_POINTS));
    if (records[27].kind == 2) records[27].value.float_value = (double)(B3_MAX_SHAPE_CAST_POINTS);
    else if (records[27].kind == 1) records[27].value.unsigned_value = (uint64_t)(B3_MAX_SHAPE_CAST_POINTS);
    else records[27].value.signed_value = (int64_t)(B3_MAX_SHAPE_CAST_POINTS);
    records[28].name = "B3_MAX_TASKS";
    records[28].kind = SELENE_CONSTANT_KIND((B3_MAX_TASKS));
    if (records[28].kind == 2) records[28].value.float_value = (double)(B3_MAX_TASKS);
    else if (records[28].kind == 1) records[28].value.unsigned_value = (uint64_t)(B3_MAX_TASKS);
    else records[28].value.signed_value = (int64_t)(B3_MAX_TASKS);
    records[29].name = "B3_MAX_WORKERS";
    records[29].kind = SELENE_CONSTANT_KIND((B3_MAX_WORKERS));
    if (records[29].kind == 2) records[29].value.float_value = (double)(B3_MAX_WORKERS);
    else if (records[29].kind == 1) records[29].value.unsigned_value = (uint64_t)(B3_MAX_WORKERS);
    else records[29].value.signed_value = (int64_t)(B3_MAX_WORKERS);
    records[30].name = "B3_MAX_WORLDS";
    records[30].kind = SELENE_CONSTANT_KIND((B3_MAX_WORLDS));
    if (records[30].kind == 2) records[30].value.float_value = (double)(B3_MAX_WORLDS);
    else if (records[30].kind == 1) records[30].value.unsigned_value = (uint64_t)(B3_MAX_WORLDS);
    else records[30].value.signed_value = (int64_t)(B3_MAX_WORLDS);
    records[31].name = "B3_MESH_REST_OFFSET";
    records[31].kind = SELENE_CONSTANT_KIND((B3_MESH_REST_OFFSET));
    if (records[31].kind == 2) records[31].value.float_value = (double)(B3_MESH_REST_OFFSET);
    else if (records[31].kind == 1) records[31].value.unsigned_value = (uint64_t)(B3_MESH_REST_OFFSET);
    else records[31].value.signed_value = (int64_t)(B3_MESH_REST_OFFSET);
    records[32].name = "B3_MESH_VERSION";
    records[32].kind = SELENE_CONSTANT_KIND((B3_MESH_VERSION));
    if (records[32].kind == 2) records[32].value.float_value = (double)(B3_MESH_VERSION);
    else if (records[32].kind == 1) records[32].value.unsigned_value = (uint64_t)(B3_MESH_VERSION);
    else records[32].value.signed_value = (int64_t)(B3_MESH_VERSION);
    records[33].name = "B3_MIN_CAPSULE_LENGTH";
    records[33].kind = SELENE_CONSTANT_KIND((B3_MIN_CAPSULE_LENGTH));
    if (records[33].kind == 2) records[33].value.float_value = (double)(B3_MIN_CAPSULE_LENGTH);
    else if (records[33].kind == 1) records[33].value.unsigned_value = (uint64_t)(B3_MIN_CAPSULE_LENGTH);
    else records[33].value.signed_value = (int64_t)(B3_MIN_CAPSULE_LENGTH);
    records[34].name = "B3_MIN_FRICTION_WEIGHT";
    records[34].kind = SELENE_CONSTANT_KIND((B3_MIN_FRICTION_WEIGHT));
    if (records[34].kind == 2) records[34].value.float_value = (double)(B3_MIN_FRICTION_WEIGHT);
    else if (records[34].kind == 1) records[34].value.unsigned_value = (uint64_t)(B3_MIN_FRICTION_WEIGHT);
    else records[34].value.signed_value = (int64_t)(B3_MIN_FRICTION_WEIGHT);
    records[35].name = "B3_MIN_SCALE";
    records[35].kind = SELENE_CONSTANT_KIND((B3_MIN_SCALE));
    if (records[35].kind == 2) records[35].value.float_value = (double)(B3_MIN_SCALE);
    else if (records[35].kind == 1) records[35].value.unsigned_value = (uint64_t)(B3_MIN_SCALE);
    else records[35].value.signed_value = (int64_t)(B3_MIN_SCALE);
    records[36].name = "B3_NULL_INDEX";
    records[36].kind = SELENE_CONSTANT_KIND((B3_NULL_INDEX));
    if (records[36].kind == 2) records[36].value.float_value = (double)(B3_NULL_INDEX);
    else if (records[36].kind == 1) records[36].value.unsigned_value = (uint64_t)(B3_NULL_INDEX);
    else records[36].value.signed_value = (int64_t)(B3_NULL_INDEX);
    records[37].name = "B3_OVERLAP_SLOP";
    records[37].kind = SELENE_CONSTANT_KIND((B3_OVERLAP_SLOP));
    if (records[37].kind == 2) records[37].value.float_value = (double)(B3_OVERLAP_SLOP);
    else if (records[37].kind == 1) records[37].value.unsigned_value = (uint64_t)(B3_OVERLAP_SLOP);
    else records[37].value.signed_value = (int64_t)(B3_OVERLAP_SLOP);
    records[38].name = "B3_PARALLEL_EDGE_TOL";
    records[38].kind = SELENE_CONSTANT_KIND((B3_PARALLEL_EDGE_TOL));
    if (records[38].kind == 2) records[38].value.float_value = (double)(B3_PARALLEL_EDGE_TOL);
    else if (records[38].kind == 1) records[38].value.unsigned_value = (uint64_t)(B3_PARALLEL_EDGE_TOL);
    else records[38].value.signed_value = (int64_t)(B3_PARALLEL_EDGE_TOL);
    records[39].name = "B3_PI";
    records[39].kind = SELENE_CONSTANT_KIND((B3_PI));
    if (records[39].kind == 2) records[39].value.float_value = (double)(B3_PI);
    else if (records[39].kind == 1) records[39].value.unsigned_value = (uint64_t)(B3_PI);
    else records[39].value.signed_value = (int64_t)(B3_PI);
    records[40].name = "B3_RAD_TO_DEG";
    records[40].kind = SELENE_CONSTANT_KIND((B3_RAD_TO_DEG));
    if (records[40].kind == 2) records[40].value.float_value = (double)(B3_RAD_TO_DEG);
    else if (records[40].kind == 1) records[40].value.unsigned_value = (uint64_t)(B3_RAD_TO_DEG);
    else records[40].value.signed_value = (int64_t)(B3_RAD_TO_DEG);
    records[41].name = "B3_SHAPE_POWER";
    records[41].kind = SELENE_CONSTANT_KIND((B3_SHAPE_POWER));
    if (records[41].kind == 2) records[41].value.float_value = (double)(B3_SHAPE_POWER);
    else if (records[41].kind == 1) records[41].value.unsigned_value = (uint64_t)(B3_SHAPE_POWER);
    else records[41].value.signed_value = (int64_t)(B3_SHAPE_POWER);
    records[42].name = "B3_SPECULATIVE_DISTANCE";
    records[42].kind = SELENE_CONSTANT_KIND((B3_SPECULATIVE_DISTANCE));
    if (records[42].kind == 2) records[42].value.float_value = (double)(B3_SPECULATIVE_DISTANCE);
    else if (records[42].kind == 1) records[42].value.unsigned_value = (uint64_t)(B3_SPECULATIVE_DISTANCE);
    else records[42].value.signed_value = (int64_t)(B3_SPECULATIVE_DISTANCE);
    records[43].name = "B3_TIME_TO_SLEEP";
    records[43].kind = SELENE_CONSTANT_KIND((B3_TIME_TO_SLEEP));
    if (records[43].kind == 2) records[43].value.float_value = (double)(B3_TIME_TO_SLEEP);
    else if (records[43].kind == 1) records[43].value.unsigned_value = (uint64_t)(B3_TIME_TO_SLEEP);
    else records[43].value.signed_value = (int64_t)(B3_TIME_TO_SLEEP);
    if (count != NULL) *count = 44;
    return records;
}
