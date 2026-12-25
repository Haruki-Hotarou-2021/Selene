/* AUTO-GENERATED ABI probe. Do not edit. */
#include <stddef.h>
#include <stdint.h>
#include <box2d/box2d.h>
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

typedef struct SeleneBox2DFFIAbiRecord {
    const char *type_name;
    const char *field_name;
    size_t size;
    size_t alignment;
    size_t offset;
} SeleneBox2DFFIAbiRecord;

static const SeleneBox2DFFIAbiRecord selene_ffi_abi_records[] = {
    { "b2Version", NULL, sizeof(b2Version), SELENE_ABI_ALIGNOF(b2Version), 0 },
    { "b2Version", "major", 0, 0, offsetof(b2Version, major) },
    { "b2Version", "minor", 0, 0, offsetof(b2Version, minor) },
    { "b2Version", "revision", 0, 0, offsetof(b2Version, revision) },
    { "b2Vec2", NULL, sizeof(b2Vec2), SELENE_ABI_ALIGNOF(b2Vec2), 0 },
    { "b2CosSin", NULL, sizeof(b2CosSin), SELENE_ABI_ALIGNOF(b2CosSin), 0 },
    { "b2CosSin", "cosine", 0, 0, offsetof(b2CosSin, cosine) },
    { "b2CosSin", "sine", 0, 0, offsetof(b2CosSin, sine) },
    { "b2Rot", NULL, sizeof(b2Rot), SELENE_ABI_ALIGNOF(b2Rot), 0 },
    { "b2Transform", NULL, sizeof(b2Transform), SELENE_ABI_ALIGNOF(b2Transform), 0 },
    { "b2Transform", "p", 0, 0, offsetof(b2Transform, p) },
    { "b2Transform", "q", 0, 0, offsetof(b2Transform, q) },
    { "b2Mat22", NULL, sizeof(b2Mat22), SELENE_ABI_ALIGNOF(b2Mat22), 0 },
    { "b2AABB", NULL, sizeof(b2AABB), SELENE_ABI_ALIGNOF(b2AABB), 0 },
    { "b2AABB", "lowerBound", 0, 0, offsetof(b2AABB, lowerBound) },
    { "b2AABB", "upperBound", 0, 0, offsetof(b2AABB, upperBound) },
    { "b2Plane", NULL, sizeof(b2Plane), SELENE_ABI_ALIGNOF(b2Plane), 0 },
    { "b2Plane", "normal", 0, 0, offsetof(b2Plane, normal) },
    { "b2Plane", "offset", 0, 0, offsetof(b2Plane, offset) },
    { "b2RayCastInput", NULL, sizeof(b2RayCastInput), SELENE_ABI_ALIGNOF(b2RayCastInput), 0 },
    { "b2RayCastInput", "origin", 0, 0, offsetof(b2RayCastInput, origin) },
    { "b2RayCastInput", "translation", 0, 0, offsetof(b2RayCastInput, translation) },
    { "b2RayCastInput", "maxFraction", 0, 0, offsetof(b2RayCastInput, maxFraction) },
    { "b2ShapeProxy", NULL, sizeof(b2ShapeProxy), SELENE_ABI_ALIGNOF(b2ShapeProxy), 0 },
    { "b2ShapeProxy", "points", 0, 0, offsetof(b2ShapeProxy, points) },
    { "b2ShapeProxy", "count", 0, 0, offsetof(b2ShapeProxy, count) },
    { "b2ShapeProxy", "radius", 0, 0, offsetof(b2ShapeProxy, radius) },
    { "b2ShapeCastInput", NULL, sizeof(b2ShapeCastInput), SELENE_ABI_ALIGNOF(b2ShapeCastInput), 0 },
    { "b2ShapeCastInput", "proxy", 0, 0, offsetof(b2ShapeCastInput, proxy) },
    { "b2ShapeCastInput", "translation", 0, 0, offsetof(b2ShapeCastInput, translation) },
    { "b2ShapeCastInput", "maxFraction", 0, 0, offsetof(b2ShapeCastInput, maxFraction) },
    { "b2ShapeCastInput", "canEncroach", 0, 0, offsetof(b2ShapeCastInput, canEncroach) },
    { "b2CastOutput", NULL, sizeof(b2CastOutput), SELENE_ABI_ALIGNOF(b2CastOutput), 0 },
    { "b2CastOutput", "normal", 0, 0, offsetof(b2CastOutput, normal) },
    { "b2CastOutput", "point", 0, 0, offsetof(b2CastOutput, point) },
    { "b2CastOutput", "fraction", 0, 0, offsetof(b2CastOutput, fraction) },
    { "b2CastOutput", "iterations", 0, 0, offsetof(b2CastOutput, iterations) },
    { "b2CastOutput", "hit", 0, 0, offsetof(b2CastOutput, hit) },
    { "b2MassData", NULL, sizeof(b2MassData), SELENE_ABI_ALIGNOF(b2MassData), 0 },
    { "b2MassData", "mass", 0, 0, offsetof(b2MassData, mass) },
    { "b2MassData", "center", 0, 0, offsetof(b2MassData, center) },
    { "b2MassData", "rotationalInertia", 0, 0, offsetof(b2MassData, rotationalInertia) },
    { "b2Circle", NULL, sizeof(b2Circle), SELENE_ABI_ALIGNOF(b2Circle), 0 },
    { "b2Circle", "center", 0, 0, offsetof(b2Circle, center) },
    { "b2Circle", "radius", 0, 0, offsetof(b2Circle, radius) },
    { "b2Capsule", NULL, sizeof(b2Capsule), SELENE_ABI_ALIGNOF(b2Capsule), 0 },
    { "b2Capsule", "center1", 0, 0, offsetof(b2Capsule, center1) },
    { "b2Capsule", "center2", 0, 0, offsetof(b2Capsule, center2) },
    { "b2Capsule", "radius", 0, 0, offsetof(b2Capsule, radius) },
    { "b2Polygon", NULL, sizeof(b2Polygon), SELENE_ABI_ALIGNOF(b2Polygon), 0 },
    { "b2Polygon", "vertices", 0, 0, offsetof(b2Polygon, vertices) },
    { "b2Polygon", "normals", 0, 0, offsetof(b2Polygon, normals) },
    { "b2Polygon", "centroid", 0, 0, offsetof(b2Polygon, centroid) },
    { "b2Polygon", "radius", 0, 0, offsetof(b2Polygon, radius) },
    { "b2Polygon", "count", 0, 0, offsetof(b2Polygon, count) },
    { "b2Segment", NULL, sizeof(b2Segment), SELENE_ABI_ALIGNOF(b2Segment), 0 },
    { "b2Segment", "point1", 0, 0, offsetof(b2Segment, point1) },
    { "b2Segment", "point2", 0, 0, offsetof(b2Segment, point2) },
    { "b2ChainSegment", NULL, sizeof(b2ChainSegment), SELENE_ABI_ALIGNOF(b2ChainSegment), 0 },
    { "b2ChainSegment", "ghost1", 0, 0, offsetof(b2ChainSegment, ghost1) },
    { "b2ChainSegment", "segment", 0, 0, offsetof(b2ChainSegment, segment) },
    { "b2ChainSegment", "ghost2", 0, 0, offsetof(b2ChainSegment, ghost2) },
    { "b2ChainSegment", "chainId", 0, 0, offsetof(b2ChainSegment, chainId) },
    { "b2Hull", NULL, sizeof(b2Hull), SELENE_ABI_ALIGNOF(b2Hull), 0 },
    { "b2Hull", "points", 0, 0, offsetof(b2Hull, points) },
    { "b2Hull", "count", 0, 0, offsetof(b2Hull, count) },
    { "b2ChainData", NULL, sizeof(b2ChainData), SELENE_ABI_ALIGNOF(b2ChainData), 0 },
    { "b2ChainData", "points", 0, 0, offsetof(b2ChainData, points) },
    { "b2ChainData", "count", 0, 0, offsetof(b2ChainData, count) },
    { "b2ChainResult", NULL, sizeof(b2ChainResult), SELENE_ABI_ALIGNOF(b2ChainResult), 0 },
    { "b2ChainResult", "chains", 0, 0, offsetof(b2ChainResult, chains) },
    { "b2ChainResult", "chainCount", 0, 0, offsetof(b2ChainResult, chainCount) },
    { "b2ChainResult", "status", 0, 0, offsetof(b2ChainResult, status) },
    { "b2SegmentDistanceResult", NULL, sizeof(b2SegmentDistanceResult), SELENE_ABI_ALIGNOF(b2SegmentDistanceResult), 0 },
    { "b2SegmentDistanceResult", "closest1", 0, 0, offsetof(b2SegmentDistanceResult, closest1) },
    { "b2SegmentDistanceResult", "closest2", 0, 0, offsetof(b2SegmentDistanceResult, closest2) },
    { "b2SegmentDistanceResult", "fraction1", 0, 0, offsetof(b2SegmentDistanceResult, fraction1) },
    { "b2SegmentDistanceResult", "fraction2", 0, 0, offsetof(b2SegmentDistanceResult, fraction2) },
    { "b2SegmentDistanceResult", "distanceSquared", 0, 0, offsetof(b2SegmentDistanceResult, distanceSquared) },
    { "b2SimplexCache", NULL, sizeof(b2SimplexCache), SELENE_ABI_ALIGNOF(b2SimplexCache), 0 },
    { "b2SimplexCache", "count", 0, 0, offsetof(b2SimplexCache, count) },
    { "b2SimplexCache", "indexA", 0, 0, offsetof(b2SimplexCache, indexA) },
    { "b2SimplexCache", "indexB", 0, 0, offsetof(b2SimplexCache, indexB) },
    { "b2DistanceInput", NULL, sizeof(b2DistanceInput), SELENE_ABI_ALIGNOF(b2DistanceInput), 0 },
    { "b2DistanceInput", "proxyA", 0, 0, offsetof(b2DistanceInput, proxyA) },
    { "b2DistanceInput", "proxyB", 0, 0, offsetof(b2DistanceInput, proxyB) },
    { "b2DistanceInput", "transform", 0, 0, offsetof(b2DistanceInput, transform) },
    { "b2DistanceInput", "useRadii", 0, 0, offsetof(b2DistanceInput, useRadii) },
    { "b2DistanceOutput", NULL, sizeof(b2DistanceOutput), SELENE_ABI_ALIGNOF(b2DistanceOutput), 0 },
    { "b2DistanceOutput", "pointA", 0, 0, offsetof(b2DistanceOutput, pointA) },
    { "b2DistanceOutput", "pointB", 0, 0, offsetof(b2DistanceOutput, pointB) },
    { "b2DistanceOutput", "normal", 0, 0, offsetof(b2DistanceOutput, normal) },
    { "b2DistanceOutput", "distance", 0, 0, offsetof(b2DistanceOutput, distance) },
    { "b2DistanceOutput", "iterations", 0, 0, offsetof(b2DistanceOutput, iterations) },
    { "b2DistanceOutput", "simplexCount", 0, 0, offsetof(b2DistanceOutput, simplexCount) },
    { "b2SimplexVertex", NULL, sizeof(b2SimplexVertex), SELENE_ABI_ALIGNOF(b2SimplexVertex), 0 },
    { "b2SimplexVertex", "wA", 0, 0, offsetof(b2SimplexVertex, wA) },
    { "b2SimplexVertex", "wB", 0, 0, offsetof(b2SimplexVertex, wB) },
    { "b2SimplexVertex", "w", 0, 0, offsetof(b2SimplexVertex, w) },
    { "b2SimplexVertex", "a", 0, 0, offsetof(b2SimplexVertex, a) },
    { "b2SimplexVertex", "indexA", 0, 0, offsetof(b2SimplexVertex, indexA) },
    { "b2SimplexVertex", "indexB", 0, 0, offsetof(b2SimplexVertex, indexB) },
    { "b2Simplex", NULL, sizeof(b2Simplex), SELENE_ABI_ALIGNOF(b2Simplex), 0 },
    { "b2Simplex", "count", 0, 0, offsetof(b2Simplex, count) },
    { "b2ShapeCastPairInput", NULL, sizeof(b2ShapeCastPairInput), SELENE_ABI_ALIGNOF(b2ShapeCastPairInput), 0 },
    { "b2ShapeCastPairInput", "proxyA", 0, 0, offsetof(b2ShapeCastPairInput, proxyA) },
    { "b2ShapeCastPairInput", "proxyB", 0, 0, offsetof(b2ShapeCastPairInput, proxyB) },
    { "b2ShapeCastPairInput", "transform", 0, 0, offsetof(b2ShapeCastPairInput, transform) },
    { "b2ShapeCastPairInput", "translationB", 0, 0, offsetof(b2ShapeCastPairInput, translationB) },
    { "b2ShapeCastPairInput", "maxFraction", 0, 0, offsetof(b2ShapeCastPairInput, maxFraction) },
    { "b2ShapeCastPairInput", "canEncroach", 0, 0, offsetof(b2ShapeCastPairInput, canEncroach) },
    { "b2Sweep", NULL, sizeof(b2Sweep), SELENE_ABI_ALIGNOF(b2Sweep), 0 },
    { "b2Sweep", "localCenter", 0, 0, offsetof(b2Sweep, localCenter) },
    { "b2Sweep", "c1", 0, 0, offsetof(b2Sweep, c1) },
    { "b2Sweep", "c2", 0, 0, offsetof(b2Sweep, c2) },
    { "b2Sweep", "q1", 0, 0, offsetof(b2Sweep, q1) },
    { "b2Sweep", "q2", 0, 0, offsetof(b2Sweep, q2) },
    { "b2TOIInput", NULL, sizeof(b2TOIInput), SELENE_ABI_ALIGNOF(b2TOIInput), 0 },
    { "b2TOIInput", "proxyA", 0, 0, offsetof(b2TOIInput, proxyA) },
    { "b2TOIInput", "proxyB", 0, 0, offsetof(b2TOIInput, proxyB) },
    { "b2TOIInput", "sweepA", 0, 0, offsetof(b2TOIInput, sweepA) },
    { "b2TOIInput", "sweepB", 0, 0, offsetof(b2TOIInput, sweepB) },
    { "b2TOIInput", "maxFraction", 0, 0, offsetof(b2TOIInput, maxFraction) },
    { "b2TOIOutput", NULL, sizeof(b2TOIOutput), SELENE_ABI_ALIGNOF(b2TOIOutput), 0 },
    { "b2TOIOutput", "state", 0, 0, offsetof(b2TOIOutput, state) },
    { "b2TOIOutput", "point", 0, 0, offsetof(b2TOIOutput, point) },
    { "b2TOIOutput", "normal", 0, 0, offsetof(b2TOIOutput, normal) },
    { "b2TOIOutput", "fraction", 0, 0, offsetof(b2TOIOutput, fraction) },
    { "b2ManifoldPoint", NULL, sizeof(b2ManifoldPoint), SELENE_ABI_ALIGNOF(b2ManifoldPoint), 0 },
    { "b2ManifoldPoint", "anchorA", 0, 0, offsetof(b2ManifoldPoint, anchorA) },
    { "b2ManifoldPoint", "anchorB", 0, 0, offsetof(b2ManifoldPoint, anchorB) },
    { "b2ManifoldPoint", "separation", 0, 0, offsetof(b2ManifoldPoint, separation) },
    { "b2ManifoldPoint", "normalImpulse", 0, 0, offsetof(b2ManifoldPoint, normalImpulse) },
    { "b2ManifoldPoint", "tangentImpulse", 0, 0, offsetof(b2ManifoldPoint, tangentImpulse) },
    { "b2ManifoldPoint", "totalNormalImpulse", 0, 0, offsetof(b2ManifoldPoint, totalNormalImpulse) },
    { "b2ManifoldPoint", "normalVelocity", 0, 0, offsetof(b2ManifoldPoint, normalVelocity) },
    { "b2ManifoldPoint", "baseSeparation", 0, 0, offsetof(b2ManifoldPoint, baseSeparation) },
    { "b2ManifoldPoint", "id", 0, 0, offsetof(b2ManifoldPoint, id) },
    { "b2ManifoldPoint", "persisted", 0, 0, offsetof(b2ManifoldPoint, persisted) },
    { "b2Manifold", NULL, sizeof(b2Manifold), SELENE_ABI_ALIGNOF(b2Manifold), 0 },
    { "b2Manifold", "normal", 0, 0, offsetof(b2Manifold, normal) },
    { "b2Manifold", "rollingImpulse", 0, 0, offsetof(b2Manifold, rollingImpulse) },
    { "b2Manifold", "points", 0, 0, offsetof(b2Manifold, points) },
    { "b2Manifold", "pointCount", 0, 0, offsetof(b2Manifold, pointCount) },
    { "b2LocalManifoldPoint", NULL, sizeof(b2LocalManifoldPoint), SELENE_ABI_ALIGNOF(b2LocalManifoldPoint), 0 },
    { "b2LocalManifoldPoint", "point", 0, 0, offsetof(b2LocalManifoldPoint, point) },
    { "b2LocalManifoldPoint", "separation", 0, 0, offsetof(b2LocalManifoldPoint, separation) },
    { "b2LocalManifoldPoint", "id", 0, 0, offsetof(b2LocalManifoldPoint, id) },
    { "b2LocalManifold", NULL, sizeof(b2LocalManifold), SELENE_ABI_ALIGNOF(b2LocalManifold), 0 },
    { "b2LocalManifold", "normal", 0, 0, offsetof(b2LocalManifold, normal) },
    { "b2LocalManifold", "points", 0, 0, offsetof(b2LocalManifold, points) },
    { "b2LocalManifold", "pointCount", 0, 0, offsetof(b2LocalManifold, pointCount) },
    { "b2TreeStats", NULL, sizeof(b2TreeStats), SELENE_ABI_ALIGNOF(b2TreeStats), 0 },
    { "b2TreeStats", "nodeVisits", 0, 0, offsetof(b2TreeStats, nodeVisits) },
    { "b2TreeStats", "leafVisits", 0, 0, offsetof(b2TreeStats, leafVisits) },
    { "b2BoxCastInput", NULL, sizeof(b2BoxCastInput), SELENE_ABI_ALIGNOF(b2BoxCastInput), 0 },
    { "b2BoxCastInput", "box", 0, 0, offsetof(b2BoxCastInput, box) },
    { "b2BoxCastInput", "translation", 0, 0, offsetof(b2BoxCastInput, translation) },
    { "b2BoxCastInput", "maxFraction", 0, 0, offsetof(b2BoxCastInput, maxFraction) },
    { "b2PlaneResult", NULL, sizeof(b2PlaneResult), SELENE_ABI_ALIGNOF(b2PlaneResult), 0 },
    { "b2PlaneResult", "plane", 0, 0, offsetof(b2PlaneResult, plane) },
    { "b2PlaneResult", "point", 0, 0, offsetof(b2PlaneResult, point) },
    { "b2PlaneResult", "hit", 0, 0, offsetof(b2PlaneResult, hit) },
    { "b2CollisionPlane", NULL, sizeof(b2CollisionPlane), SELENE_ABI_ALIGNOF(b2CollisionPlane), 0 },
    { "b2CollisionPlane", "plane", 0, 0, offsetof(b2CollisionPlane, plane) },
    { "b2CollisionPlane", "pushLimit", 0, 0, offsetof(b2CollisionPlane, pushLimit) },
    { "b2CollisionPlane", "push", 0, 0, offsetof(b2CollisionPlane, push) },
    { "b2CollisionPlane", "clipVelocity", 0, 0, offsetof(b2CollisionPlane, clipVelocity) },
    { "b2PlaneSolverResult", NULL, sizeof(b2PlaneSolverResult), SELENE_ABI_ALIGNOF(b2PlaneSolverResult), 0 },
    { "b2PlaneSolverResult", "delta", 0, 0, offsetof(b2PlaneSolverResult, delta) },
    { "b2PlaneSolverResult", "iterationCount", 0, 0, offsetof(b2PlaneSolverResult, iterationCount) },
    { "b2WorldId", NULL, sizeof(b2WorldId), SELENE_ABI_ALIGNOF(b2WorldId), 0 },
    { "b2WorldId", "index1", 0, 0, offsetof(b2WorldId, index1) },
    { "b2WorldId", "generation", 0, 0, offsetof(b2WorldId, generation) },
    { "b2BodyId", NULL, sizeof(b2BodyId), SELENE_ABI_ALIGNOF(b2BodyId), 0 },
    { "b2BodyId", "index1", 0, 0, offsetof(b2BodyId, index1) },
    { "b2BodyId", "world0", 0, 0, offsetof(b2BodyId, world0) },
    { "b2BodyId", "generation", 0, 0, offsetof(b2BodyId, generation) },
    { "b2ShapeId", NULL, sizeof(b2ShapeId), SELENE_ABI_ALIGNOF(b2ShapeId), 0 },
    { "b2ShapeId", "index1", 0, 0, offsetof(b2ShapeId, index1) },
    { "b2ShapeId", "world0", 0, 0, offsetof(b2ShapeId, world0) },
    { "b2ShapeId", "generation", 0, 0, offsetof(b2ShapeId, generation) },
    { "b2ChainId", NULL, sizeof(b2ChainId), SELENE_ABI_ALIGNOF(b2ChainId), 0 },
    { "b2ChainId", "index1", 0, 0, offsetof(b2ChainId, index1) },
    { "b2ChainId", "world0", 0, 0, offsetof(b2ChainId, world0) },
    { "b2ChainId", "generation", 0, 0, offsetof(b2ChainId, generation) },
    { "b2JointId", NULL, sizeof(b2JointId), SELENE_ABI_ALIGNOF(b2JointId), 0 },
    { "b2JointId", "index1", 0, 0, offsetof(b2JointId, index1) },
    { "b2JointId", "world0", 0, 0, offsetof(b2JointId, world0) },
    { "b2JointId", "generation", 0, 0, offsetof(b2JointId, generation) },
    { "b2ContactId", NULL, sizeof(b2ContactId), SELENE_ABI_ALIGNOF(b2ContactId), 0 },
    { "b2ContactId", "index1", 0, 0, offsetof(b2ContactId, index1) },
    { "b2ContactId", "world0", 0, 0, offsetof(b2ContactId, world0) },
    { "b2ContactId", "padding", 0, 0, offsetof(b2ContactId, padding) },
    { "b2ContactId", "generation", 0, 0, offsetof(b2ContactId, generation) },
    { "b2Task", NULL, sizeof(b2Task), SELENE_ABI_ALIGNOF(b2Task), 0 },
    { "b2Task", "fcn", 0, 0, offsetof(b2Task, fcn) },
    { "b2Task", "context", 0, 0, offsetof(b2Task, context) },
    { "b2Task", "type", 0, 0, offsetof(b2Task, type) },
    { "b2Task", "deferred", 0, 0, offsetof(b2Task, deferred) },
    { "b2TaskBatch", NULL, sizeof(b2TaskBatch), SELENE_ABI_ALIGNOF(b2TaskBatch), 0 },
    { "b2TaskBatch", "tasks", 0, 0, offsetof(b2TaskBatch, tasks) },
    { "b2TaskBatch", "count", 0, 0, offsetof(b2TaskBatch, count) },
    { "b2TaskBatch", "joinTasks", 0, 0, offsetof(b2TaskBatch, joinTasks) },
    { "b2TaskBatch", "joinCount", 0, 0, offsetof(b2TaskBatch, joinCount) },
    { "b2RayResult", NULL, sizeof(b2RayResult), SELENE_ABI_ALIGNOF(b2RayResult), 0 },
    { "b2RayResult", "shapeId", 0, 0, offsetof(b2RayResult, shapeId) },
    { "b2RayResult", "point", 0, 0, offsetof(b2RayResult, point) },
    { "b2RayResult", "normal", 0, 0, offsetof(b2RayResult, normal) },
    { "b2RayResult", "fraction", 0, 0, offsetof(b2RayResult, fraction) },
    { "b2RayResult", "nodeVisits", 0, 0, offsetof(b2RayResult, nodeVisits) },
    { "b2RayResult", "leafVisits", 0, 0, offsetof(b2RayResult, leafVisits) },
    { "b2RayResult", "hit", 0, 0, offsetof(b2RayResult, hit) },
    { "b2Capacity", NULL, sizeof(b2Capacity), SELENE_ABI_ALIGNOF(b2Capacity), 0 },
    { "b2Capacity", "staticShapeCount", 0, 0, offsetof(b2Capacity, staticShapeCount) },
    { "b2Capacity", "dynamicShapeCount", 0, 0, offsetof(b2Capacity, dynamicShapeCount) },
    { "b2Capacity", "staticBodyCount", 0, 0, offsetof(b2Capacity, staticBodyCount) },
    { "b2Capacity", "dynamicBodyCount", 0, 0, offsetof(b2Capacity, dynamicBodyCount) },
    { "b2Capacity", "contactCount", 0, 0, offsetof(b2Capacity, contactCount) },
    { "b2Capacity", "arenaByteCount", 0, 0, offsetof(b2Capacity, arenaByteCount) },
    { "b2WorldDef", NULL, sizeof(b2WorldDef), SELENE_ABI_ALIGNOF(b2WorldDef), 0 },
    { "b2WorldDef", "gravity", 0, 0, offsetof(b2WorldDef, gravity) },
    { "b2WorldDef", "restitutionThreshold", 0, 0, offsetof(b2WorldDef, restitutionThreshold) },
    { "b2WorldDef", "restitutionIterations", 0, 0, offsetof(b2WorldDef, restitutionIterations) },
    { "b2WorldDef", "enableRestitutionPropagation", 0, 0, offsetof(b2WorldDef, enableRestitutionPropagation) },
    { "b2WorldDef", "hitEventThreshold", 0, 0, offsetof(b2WorldDef, hitEventThreshold) },
    { "b2WorldDef", "contactHertz", 0, 0, offsetof(b2WorldDef, contactHertz) },
    { "b2WorldDef", "contactDampingRatio", 0, 0, offsetof(b2WorldDef, contactDampingRatio) },
    { "b2WorldDef", "contactSpeed", 0, 0, offsetof(b2WorldDef, contactSpeed) },
    { "b2WorldDef", "maximumLinearSpeed", 0, 0, offsetof(b2WorldDef, maximumLinearSpeed) },
    { "b2WorldDef", "frictionCallback", 0, 0, offsetof(b2WorldDef, frictionCallback) },
    { "b2WorldDef", "restitutionCallback", 0, 0, offsetof(b2WorldDef, restitutionCallback) },
    { "b2WorldDef", "enableSleep", 0, 0, offsetof(b2WorldDef, enableSleep) },
    { "b2WorldDef", "enableContinuous", 0, 0, offsetof(b2WorldDef, enableContinuous) },
    { "b2WorldDef", "workerCount", 0, 0, offsetof(b2WorldDef, workerCount) },
    { "b2WorldDef", "enqueueTask", 0, 0, offsetof(b2WorldDef, enqueueTask) },
    { "b2WorldDef", "finishTask", 0, 0, offsetof(b2WorldDef, finishTask) },
    { "b2WorldDef", "userTaskContext", 0, 0, offsetof(b2WorldDef, userTaskContext) },
    { "b2WorldDef", "userData", 0, 0, offsetof(b2WorldDef, userData) },
    { "b2WorldDef", "capacity", 0, 0, offsetof(b2WorldDef, capacity) },
    { "b2WorldDef", "internalValue", 0, 0, offsetof(b2WorldDef, internalValue) },
    { "b2MotionLocks", NULL, sizeof(b2MotionLocks), SELENE_ABI_ALIGNOF(b2MotionLocks), 0 },
    { "b2MotionLocks", "linearX", 0, 0, offsetof(b2MotionLocks, linearX) },
    { "b2MotionLocks", "linearY", 0, 0, offsetof(b2MotionLocks, linearY) },
    { "b2MotionLocks", "angularZ", 0, 0, offsetof(b2MotionLocks, angularZ) },
    { "b2BodyDef", NULL, sizeof(b2BodyDef), SELENE_ABI_ALIGNOF(b2BodyDef), 0 },
    { "b2BodyDef", "type", 0, 0, offsetof(b2BodyDef, type) },
    { "b2BodyDef", "position", 0, 0, offsetof(b2BodyDef, position) },
    { "b2BodyDef", "rotation", 0, 0, offsetof(b2BodyDef, rotation) },
    { "b2BodyDef", "linearVelocity", 0, 0, offsetof(b2BodyDef, linearVelocity) },
    { "b2BodyDef", "angularVelocity", 0, 0, offsetof(b2BodyDef, angularVelocity) },
    { "b2BodyDef", "linearDamping", 0, 0, offsetof(b2BodyDef, linearDamping) },
    { "b2BodyDef", "angularDamping", 0, 0, offsetof(b2BodyDef, angularDamping) },
    { "b2BodyDef", "gravityScale", 0, 0, offsetof(b2BodyDef, gravityScale) },
    { "b2BodyDef", "sleepThreshold", 0, 0, offsetof(b2BodyDef, sleepThreshold) },
    { "b2BodyDef", "safetyFactor", 0, 0, offsetof(b2BodyDef, safetyFactor) },
    { "b2BodyDef", "name", 0, 0, offsetof(b2BodyDef, name) },
    { "b2BodyDef", "userData", 0, 0, offsetof(b2BodyDef, userData) },
    { "b2BodyDef", "motionLocks", 0, 0, offsetof(b2BodyDef, motionLocks) },
    { "b2BodyDef", "enableSleep", 0, 0, offsetof(b2BodyDef, enableSleep) },
    { "b2BodyDef", "isAwake", 0, 0, offsetof(b2BodyDef, isAwake) },
    { "b2BodyDef", "isBullet", 0, 0, offsetof(b2BodyDef, isBullet) },
    { "b2BodyDef", "isEnabled", 0, 0, offsetof(b2BodyDef, isEnabled) },
    { "b2BodyDef", "allowFastRotation", 0, 0, offsetof(b2BodyDef, allowFastRotation) },
    { "b2BodyDef", "enableContactRecycling", 0, 0, offsetof(b2BodyDef, enableContactRecycling) },
    { "b2BodyDef", "internalValue", 0, 0, offsetof(b2BodyDef, internalValue) },
    { "b2Filter", NULL, sizeof(b2Filter), SELENE_ABI_ALIGNOF(b2Filter), 0 },
    { "b2Filter", "categoryBits", 0, 0, offsetof(b2Filter, categoryBits) },
    { "b2Filter", "maskBits", 0, 0, offsetof(b2Filter, maskBits) },
    { "b2Filter", "groupIndex", 0, 0, offsetof(b2Filter, groupIndex) },
    { "b2QueryFilter", NULL, sizeof(b2QueryFilter), SELENE_ABI_ALIGNOF(b2QueryFilter), 0 },
    { "b2QueryFilter", "categoryBits", 0, 0, offsetof(b2QueryFilter, categoryBits) },
    { "b2QueryFilter", "maskBits", 0, 0, offsetof(b2QueryFilter, maskBits) },
    { "b2SurfaceMaterial", NULL, sizeof(b2SurfaceMaterial), SELENE_ABI_ALIGNOF(b2SurfaceMaterial), 0 },
    { "b2SurfaceMaterial", "friction", 0, 0, offsetof(b2SurfaceMaterial, friction) },
    { "b2SurfaceMaterial", "restitution", 0, 0, offsetof(b2SurfaceMaterial, restitution) },
    { "b2SurfaceMaterial", "rollingResistance", 0, 0, offsetof(b2SurfaceMaterial, rollingResistance) },
    { "b2SurfaceMaterial", "tangentSpeed", 0, 0, offsetof(b2SurfaceMaterial, tangentSpeed) },
    { "b2SurfaceMaterial", "userMaterialId", 0, 0, offsetof(b2SurfaceMaterial, userMaterialId) },
    { "b2SurfaceMaterial", "customColor", 0, 0, offsetof(b2SurfaceMaterial, customColor) },
    { "b2ShapeDef", NULL, sizeof(b2ShapeDef), SELENE_ABI_ALIGNOF(b2ShapeDef), 0 },
    { "b2ShapeDef", "userData", 0, 0, offsetof(b2ShapeDef, userData) },
    { "b2ShapeDef", "material", 0, 0, offsetof(b2ShapeDef, material) },
    { "b2ShapeDef", "density", 0, 0, offsetof(b2ShapeDef, density) },
    { "b2ShapeDef", "filter", 0, 0, offsetof(b2ShapeDef, filter) },
    { "b2ShapeDef", "enableCustomFiltering", 0, 0, offsetof(b2ShapeDef, enableCustomFiltering) },
    { "b2ShapeDef", "isSensor", 0, 0, offsetof(b2ShapeDef, isSensor) },
    { "b2ShapeDef", "enableSensorEvents", 0, 0, offsetof(b2ShapeDef, enableSensorEvents) },
    { "b2ShapeDef", "enableContactEvents", 0, 0, offsetof(b2ShapeDef, enableContactEvents) },
    { "b2ShapeDef", "enableHitEvents", 0, 0, offsetof(b2ShapeDef, enableHitEvents) },
    { "b2ShapeDef", "enablePreSolveEvents", 0, 0, offsetof(b2ShapeDef, enablePreSolveEvents) },
    { "b2ShapeDef", "invokeContactCreation", 0, 0, offsetof(b2ShapeDef, invokeContactCreation) },
    { "b2ShapeDef", "updateBodyMass", 0, 0, offsetof(b2ShapeDef, updateBodyMass) },
    { "b2ShapeDef", "internalValue", 0, 0, offsetof(b2ShapeDef, internalValue) },
    { "b2ChainDef", NULL, sizeof(b2ChainDef), SELENE_ABI_ALIGNOF(b2ChainDef), 0 },
    { "b2ChainDef", "userData", 0, 0, offsetof(b2ChainDef, userData) },
    { "b2ChainDef", "points", 0, 0, offsetof(b2ChainDef, points) },
    { "b2ChainDef", "pointCount", 0, 0, offsetof(b2ChainDef, pointCount) },
    { "b2ChainDef", "ghost1", 0, 0, offsetof(b2ChainDef, ghost1) },
    { "b2ChainDef", "ghost2", 0, 0, offsetof(b2ChainDef, ghost2) },
    { "b2ChainDef", "materials", 0, 0, offsetof(b2ChainDef, materials) },
    { "b2ChainDef", "materialCount", 0, 0, offsetof(b2ChainDef, materialCount) },
    { "b2ChainDef", "filter", 0, 0, offsetof(b2ChainDef, filter) },
    { "b2ChainDef", "isLoop", 0, 0, offsetof(b2ChainDef, isLoop) },
    { "b2ChainDef", "enableSensorEvents", 0, 0, offsetof(b2ChainDef, enableSensorEvents) },
    { "b2ChainDef", "internalValue", 0, 0, offsetof(b2ChainDef, internalValue) },
    { "b2Profile", NULL, sizeof(b2Profile), SELENE_ABI_ALIGNOF(b2Profile), 0 },
    { "b2Profile", "step", 0, 0, offsetof(b2Profile, step) },
    { "b2Profile", "pairs", 0, 0, offsetof(b2Profile, pairs) },
    { "b2Profile", "collide", 0, 0, offsetof(b2Profile, collide) },
    { "b2Profile", "solve", 0, 0, offsetof(b2Profile, solve) },
    { "b2Profile", "solverSetup", 0, 0, offsetof(b2Profile, solverSetup) },
    { "b2Profile", "constraints", 0, 0, offsetof(b2Profile, constraints) },
    { "b2Profile", "prepareConstraints", 0, 0, offsetof(b2Profile, prepareConstraints) },
    { "b2Profile", "integrateVelocities", 0, 0, offsetof(b2Profile, integrateVelocities) },
    { "b2Profile", "warmStart", 0, 0, offsetof(b2Profile, warmStart) },
    { "b2Profile", "solveImpulses", 0, 0, offsetof(b2Profile, solveImpulses) },
    { "b2Profile", "integratePositions", 0, 0, offsetof(b2Profile, integratePositions) },
    { "b2Profile", "relaxImpulses", 0, 0, offsetof(b2Profile, relaxImpulses) },
    { "b2Profile", "restitution", 0, 0, offsetof(b2Profile, restitution) },
    { "b2Profile", "storeImpulses", 0, 0, offsetof(b2Profile, storeImpulses) },
    { "b2Profile", "splitIslands", 0, 0, offsetof(b2Profile, splitIslands) },
    { "b2Profile", "transforms", 0, 0, offsetof(b2Profile, transforms) },
    { "b2Profile", "sensorHits", 0, 0, offsetof(b2Profile, sensorHits) },
    { "b2Profile", "jointEvents", 0, 0, offsetof(b2Profile, jointEvents) },
    { "b2Profile", "hitEvents", 0, 0, offsetof(b2Profile, hitEvents) },
    { "b2Profile", "refit", 0, 0, offsetof(b2Profile, refit) },
    { "b2Profile", "bullets", 0, 0, offsetof(b2Profile, bullets) },
    { "b2Profile", "sleepIslands", 0, 0, offsetof(b2Profile, sleepIslands) },
    { "b2Profile", "sensors", 0, 0, offsetof(b2Profile, sensors) },
    { "b2Counters", NULL, sizeof(b2Counters), SELENE_ABI_ALIGNOF(b2Counters), 0 },
    { "b2Counters", "byteCount", 0, 0, offsetof(b2Counters, byteCount) },
    { "b2Counters", "bodyCount", 0, 0, offsetof(b2Counters, bodyCount) },
    { "b2Counters", "shapeCount", 0, 0, offsetof(b2Counters, shapeCount) },
    { "b2Counters", "contactCount", 0, 0, offsetof(b2Counters, contactCount) },
    { "b2Counters", "jointCount", 0, 0, offsetof(b2Counters, jointCount) },
    { "b2Counters", "islandCount", 0, 0, offsetof(b2Counters, islandCount) },
    { "b2Counters", "stackUsed", 0, 0, offsetof(b2Counters, stackUsed) },
    { "b2Counters", "staticTreeHeight", 0, 0, offsetof(b2Counters, staticTreeHeight) },
    { "b2Counters", "treeHeight", 0, 0, offsetof(b2Counters, treeHeight) },
    { "b2Counters", "taskCount", 0, 0, offsetof(b2Counters, taskCount) },
    { "b2Counters", "enqueueCount", 0, 0, offsetof(b2Counters, enqueueCount) },
    { "b2Counters", "colorCounts", 0, 0, offsetof(b2Counters, colorCounts) },
    { "b2Counters", "awakeContactCount", 0, 0, offsetof(b2Counters, awakeContactCount) },
    { "b2Counters", "recycledContactCount", 0, 0, offsetof(b2Counters, recycledContactCount) },
    { "b2JointDef", NULL, sizeof(b2JointDef), SELENE_ABI_ALIGNOF(b2JointDef), 0 },
    { "b2JointDef", "userData", 0, 0, offsetof(b2JointDef, userData) },
    { "b2JointDef", "bodyIdA", 0, 0, offsetof(b2JointDef, bodyIdA) },
    { "b2JointDef", "bodyIdB", 0, 0, offsetof(b2JointDef, bodyIdB) },
    { "b2JointDef", "localFrameA", 0, 0, offsetof(b2JointDef, localFrameA) },
    { "b2JointDef", "localFrameB", 0, 0, offsetof(b2JointDef, localFrameB) },
    { "b2JointDef", "forceThreshold", 0, 0, offsetof(b2JointDef, forceThreshold) },
    { "b2JointDef", "torqueThreshold", 0, 0, offsetof(b2JointDef, torqueThreshold) },
    { "b2JointDef", "constraintHertz", 0, 0, offsetof(b2JointDef, constraintHertz) },
    { "b2JointDef", "constraintDampingRatio", 0, 0, offsetof(b2JointDef, constraintDampingRatio) },
    { "b2JointDef", "drawScale", 0, 0, offsetof(b2JointDef, drawScale) },
    { "b2JointDef", "collideConnected", 0, 0, offsetof(b2JointDef, collideConnected) },
    { "b2DistanceJointDef", NULL, sizeof(b2DistanceJointDef), SELENE_ABI_ALIGNOF(b2DistanceJointDef), 0 },
    { "b2DistanceJointDef", "base", 0, 0, offsetof(b2DistanceJointDef, base) },
    { "b2DistanceJointDef", "length", 0, 0, offsetof(b2DistanceJointDef, length) },
    { "b2DistanceJointDef", "enableSpring", 0, 0, offsetof(b2DistanceJointDef, enableSpring) },
    { "b2DistanceJointDef", "lowerSpringForce", 0, 0, offsetof(b2DistanceJointDef, lowerSpringForce) },
    { "b2DistanceJointDef", "upperSpringForce", 0, 0, offsetof(b2DistanceJointDef, upperSpringForce) },
    { "b2DistanceJointDef", "hertz", 0, 0, offsetof(b2DistanceJointDef, hertz) },
    { "b2DistanceJointDef", "dampingRatio", 0, 0, offsetof(b2DistanceJointDef, dampingRatio) },
    { "b2DistanceJointDef", "enableLimit", 0, 0, offsetof(b2DistanceJointDef, enableLimit) },
    { "b2DistanceJointDef", "minLength", 0, 0, offsetof(b2DistanceJointDef, minLength) },
    { "b2DistanceJointDef", "maxLength", 0, 0, offsetof(b2DistanceJointDef, maxLength) },
    { "b2DistanceJointDef", "enableMotor", 0, 0, offsetof(b2DistanceJointDef, enableMotor) },
    { "b2DistanceJointDef", "maxMotorForce", 0, 0, offsetof(b2DistanceJointDef, maxMotorForce) },
    { "b2DistanceJointDef", "motorSpeed", 0, 0, offsetof(b2DistanceJointDef, motorSpeed) },
    { "b2DistanceJointDef", "internalValue", 0, 0, offsetof(b2DistanceJointDef, internalValue) },
    { "b2FilterJointDef", NULL, sizeof(b2FilterJointDef), SELENE_ABI_ALIGNOF(b2FilterJointDef), 0 },
    { "b2FilterJointDef", "base", 0, 0, offsetof(b2FilterJointDef, base) },
    { "b2FilterJointDef", "internalValue", 0, 0, offsetof(b2FilterJointDef, internalValue) },
    { "b2MotorJointDef", NULL, sizeof(b2MotorJointDef), SELENE_ABI_ALIGNOF(b2MotorJointDef), 0 },
    { "b2MotorJointDef", "base", 0, 0, offsetof(b2MotorJointDef, base) },
    { "b2MotorJointDef", "linearVelocity", 0, 0, offsetof(b2MotorJointDef, linearVelocity) },
    { "b2MotorJointDef", "maxVelocityForce", 0, 0, offsetof(b2MotorJointDef, maxVelocityForce) },
    { "b2MotorJointDef", "angularVelocity", 0, 0, offsetof(b2MotorJointDef, angularVelocity) },
    { "b2MotorJointDef", "maxVelocityTorque", 0, 0, offsetof(b2MotorJointDef, maxVelocityTorque) },
    { "b2MotorJointDef", "linearHertz", 0, 0, offsetof(b2MotorJointDef, linearHertz) },
    { "b2MotorJointDef", "linearDampingRatio", 0, 0, offsetof(b2MotorJointDef, linearDampingRatio) },
    { "b2MotorJointDef", "maxSpringForce", 0, 0, offsetof(b2MotorJointDef, maxSpringForce) },
    { "b2MotorJointDef", "angularHertz", 0, 0, offsetof(b2MotorJointDef, angularHertz) },
    { "b2MotorJointDef", "angularDampingRatio", 0, 0, offsetof(b2MotorJointDef, angularDampingRatio) },
    { "b2MotorJointDef", "maxSpringTorque", 0, 0, offsetof(b2MotorJointDef, maxSpringTorque) },
    { "b2MotorJointDef", "internalValue", 0, 0, offsetof(b2MotorJointDef, internalValue) },
    { "b2MoverJointDef", NULL, sizeof(b2MoverJointDef), SELENE_ABI_ALIGNOF(b2MoverJointDef), 0 },
    { "b2MoverJointDef", "base", 0, 0, offsetof(b2MoverJointDef, base) },
    { "b2MoverJointDef", "linearVelocity", 0, 0, offsetof(b2MoverJointDef, linearVelocity) },
    { "b2MoverJointDef", "maxVelocityForce", 0, 0, offsetof(b2MoverJointDef, maxVelocityForce) },
    { "b2MoverJointDef", "internalValue", 0, 0, offsetof(b2MoverJointDef, internalValue) },
    { "b2PogoJointDef", NULL, sizeof(b2PogoJointDef), SELENE_ABI_ALIGNOF(b2PogoJointDef), 0 },
    { "b2PogoJointDef", "base", 0, 0, offsetof(b2PogoJointDef, base) },
    { "b2PogoJointDef", "normal", 0, 0, offsetof(b2PogoJointDef, normal) },
    { "b2PogoJointDef", "hertz", 0, 0, offsetof(b2PogoJointDef, hertz) },
    { "b2PogoJointDef", "dampingRatio", 0, 0, offsetof(b2PogoJointDef, dampingRatio) },
    { "b2PogoJointDef", "restLength", 0, 0, offsetof(b2PogoJointDef, restLength) },
    { "b2PogoJointDef", "maxTensionForce", 0, 0, offsetof(b2PogoJointDef, maxTensionForce) },
    { "b2PogoJointDef", "maxCompressionForce", 0, 0, offsetof(b2PogoJointDef, maxCompressionForce) },
    { "b2PogoJointDef", "impulse", 0, 0, offsetof(b2PogoJointDef, impulse) },
    { "b2PogoJointDef", "velocity", 0, 0, offsetof(b2PogoJointDef, velocity) },
    { "b2PogoJointDef", "internalValue", 0, 0, offsetof(b2PogoJointDef, internalValue) },
    { "b2PrismaticJointDef", NULL, sizeof(b2PrismaticJointDef), SELENE_ABI_ALIGNOF(b2PrismaticJointDef), 0 },
    { "b2PrismaticJointDef", "base", 0, 0, offsetof(b2PrismaticJointDef, base) },
    { "b2PrismaticJointDef", "enableSpring", 0, 0, offsetof(b2PrismaticJointDef, enableSpring) },
    { "b2PrismaticJointDef", "hertz", 0, 0, offsetof(b2PrismaticJointDef, hertz) },
    { "b2PrismaticJointDef", "dampingRatio", 0, 0, offsetof(b2PrismaticJointDef, dampingRatio) },
    { "b2PrismaticJointDef", "targetTranslation", 0, 0, offsetof(b2PrismaticJointDef, targetTranslation) },
    { "b2PrismaticJointDef", "enableLimit", 0, 0, offsetof(b2PrismaticJointDef, enableLimit) },
    { "b2PrismaticJointDef", "lowerTranslation", 0, 0, offsetof(b2PrismaticJointDef, lowerTranslation) },
    { "b2PrismaticJointDef", "upperTranslation", 0, 0, offsetof(b2PrismaticJointDef, upperTranslation) },
    { "b2PrismaticJointDef", "enableMotor", 0, 0, offsetof(b2PrismaticJointDef, enableMotor) },
    { "b2PrismaticJointDef", "maxMotorForce", 0, 0, offsetof(b2PrismaticJointDef, maxMotorForce) },
    { "b2PrismaticJointDef", "motorSpeed", 0, 0, offsetof(b2PrismaticJointDef, motorSpeed) },
    { "b2PrismaticJointDef", "internalValue", 0, 0, offsetof(b2PrismaticJointDef, internalValue) },
    { "b2RevoluteJointDef", NULL, sizeof(b2RevoluteJointDef), SELENE_ABI_ALIGNOF(b2RevoluteJointDef), 0 },
    { "b2RevoluteJointDef", "base", 0, 0, offsetof(b2RevoluteJointDef, base) },
    { "b2RevoluteJointDef", "targetAngle", 0, 0, offsetof(b2RevoluteJointDef, targetAngle) },
    { "b2RevoluteJointDef", "enableSpring", 0, 0, offsetof(b2RevoluteJointDef, enableSpring) },
    { "b2RevoluteJointDef", "hertz", 0, 0, offsetof(b2RevoluteJointDef, hertz) },
    { "b2RevoluteJointDef", "dampingRatio", 0, 0, offsetof(b2RevoluteJointDef, dampingRatio) },
    { "b2RevoluteJointDef", "enableLimit", 0, 0, offsetof(b2RevoluteJointDef, enableLimit) },
    { "b2RevoluteJointDef", "lowerAngle", 0, 0, offsetof(b2RevoluteJointDef, lowerAngle) },
    { "b2RevoluteJointDef", "upperAngle", 0, 0, offsetof(b2RevoluteJointDef, upperAngle) },
    { "b2RevoluteJointDef", "enableMotor", 0, 0, offsetof(b2RevoluteJointDef, enableMotor) },
    { "b2RevoluteJointDef", "maxMotorTorque", 0, 0, offsetof(b2RevoluteJointDef, maxMotorTorque) },
    { "b2RevoluteJointDef", "motorSpeed", 0, 0, offsetof(b2RevoluteJointDef, motorSpeed) },
    { "b2RevoluteJointDef", "internalValue", 0, 0, offsetof(b2RevoluteJointDef, internalValue) },
    { "b2WeldJointDef", NULL, sizeof(b2WeldJointDef), SELENE_ABI_ALIGNOF(b2WeldJointDef), 0 },
    { "b2WeldJointDef", "base", 0, 0, offsetof(b2WeldJointDef, base) },
    { "b2WeldJointDef", "linearHertz", 0, 0, offsetof(b2WeldJointDef, linearHertz) },
    { "b2WeldJointDef", "angularHertz", 0, 0, offsetof(b2WeldJointDef, angularHertz) },
    { "b2WeldJointDef", "linearDampingRatio", 0, 0, offsetof(b2WeldJointDef, linearDampingRatio) },
    { "b2WeldJointDef", "angularDampingRatio", 0, 0, offsetof(b2WeldJointDef, angularDampingRatio) },
    { "b2WeldJointDef", "internalValue", 0, 0, offsetof(b2WeldJointDef, internalValue) },
    { "b2WheelJointDef", NULL, sizeof(b2WheelJointDef), SELENE_ABI_ALIGNOF(b2WheelJointDef), 0 },
    { "b2WheelJointDef", "base", 0, 0, offsetof(b2WheelJointDef, base) },
    { "b2WheelJointDef", "enableSpring", 0, 0, offsetof(b2WheelJointDef, enableSpring) },
    { "b2WheelJointDef", "hertz", 0, 0, offsetof(b2WheelJointDef, hertz) },
    { "b2WheelJointDef", "dampingRatio", 0, 0, offsetof(b2WheelJointDef, dampingRatio) },
    { "b2WheelJointDef", "enableLimit", 0, 0, offsetof(b2WheelJointDef, enableLimit) },
    { "b2WheelJointDef", "lowerTranslation", 0, 0, offsetof(b2WheelJointDef, lowerTranslation) },
    { "b2WheelJointDef", "upperTranslation", 0, 0, offsetof(b2WheelJointDef, upperTranslation) },
    { "b2WheelJointDef", "enableMotor", 0, 0, offsetof(b2WheelJointDef, enableMotor) },
    { "b2WheelJointDef", "maxMotorTorque", 0, 0, offsetof(b2WheelJointDef, maxMotorTorque) },
    { "b2WheelJointDef", "motorSpeed", 0, 0, offsetof(b2WheelJointDef, motorSpeed) },
    { "b2WheelJointDef", "internalValue", 0, 0, offsetof(b2WheelJointDef, internalValue) },
    { "b2ExplosionDef", NULL, sizeof(b2ExplosionDef), SELENE_ABI_ALIGNOF(b2ExplosionDef), 0 },
    { "b2ExplosionDef", "maskBits", 0, 0, offsetof(b2ExplosionDef, maskBits) },
    { "b2ExplosionDef", "position", 0, 0, offsetof(b2ExplosionDef, position) },
    { "b2ExplosionDef", "radius", 0, 0, offsetof(b2ExplosionDef, radius) },
    { "b2ExplosionDef", "falloff", 0, 0, offsetof(b2ExplosionDef, falloff) },
    { "b2ExplosionDef", "impulsePerLength", 0, 0, offsetof(b2ExplosionDef, impulsePerLength) },
    { "b2SensorBeginTouchEvent", NULL, sizeof(b2SensorBeginTouchEvent), SELENE_ABI_ALIGNOF(b2SensorBeginTouchEvent), 0 },
    { "b2SensorBeginTouchEvent", "sensorShapeId", 0, 0, offsetof(b2SensorBeginTouchEvent, sensorShapeId) },
    { "b2SensorBeginTouchEvent", "visitorShapeId", 0, 0, offsetof(b2SensorBeginTouchEvent, visitorShapeId) },
    { "b2SensorEndTouchEvent", NULL, sizeof(b2SensorEndTouchEvent), SELENE_ABI_ALIGNOF(b2SensorEndTouchEvent), 0 },
    { "b2SensorEndTouchEvent", "sensorShapeId", 0, 0, offsetof(b2SensorEndTouchEvent, sensorShapeId) },
    { "b2SensorEndTouchEvent", "visitorShapeId", 0, 0, offsetof(b2SensorEndTouchEvent, visitorShapeId) },
    { "b2SensorEvents", NULL, sizeof(b2SensorEvents), SELENE_ABI_ALIGNOF(b2SensorEvents), 0 },
    { "b2SensorEvents", "beginEvents", 0, 0, offsetof(b2SensorEvents, beginEvents) },
    { "b2SensorEvents", "endEvents", 0, 0, offsetof(b2SensorEvents, endEvents) },
    { "b2SensorEvents", "beginCount", 0, 0, offsetof(b2SensorEvents, beginCount) },
    { "b2SensorEvents", "endCount", 0, 0, offsetof(b2SensorEvents, endCount) },
    { "b2ContactBeginTouchEvent", NULL, sizeof(b2ContactBeginTouchEvent), SELENE_ABI_ALIGNOF(b2ContactBeginTouchEvent), 0 },
    { "b2ContactBeginTouchEvent", "shapeIdA", 0, 0, offsetof(b2ContactBeginTouchEvent, shapeIdA) },
    { "b2ContactBeginTouchEvent", "shapeIdB", 0, 0, offsetof(b2ContactBeginTouchEvent, shapeIdB) },
    { "b2ContactBeginTouchEvent", "contactId", 0, 0, offsetof(b2ContactBeginTouchEvent, contactId) },
    { "b2ContactEndTouchEvent", NULL, sizeof(b2ContactEndTouchEvent), SELENE_ABI_ALIGNOF(b2ContactEndTouchEvent), 0 },
    { "b2ContactEndTouchEvent", "shapeIdA", 0, 0, offsetof(b2ContactEndTouchEvent, shapeIdA) },
    { "b2ContactEndTouchEvent", "shapeIdB", 0, 0, offsetof(b2ContactEndTouchEvent, shapeIdB) },
    { "b2ContactEndTouchEvent", "contactId", 0, 0, offsetof(b2ContactEndTouchEvent, contactId) },
    { "b2ContactHitEvent", NULL, sizeof(b2ContactHitEvent), SELENE_ABI_ALIGNOF(b2ContactHitEvent), 0 },
    { "b2ContactHitEvent", "shapeIdA", 0, 0, offsetof(b2ContactHitEvent, shapeIdA) },
    { "b2ContactHitEvent", "shapeIdB", 0, 0, offsetof(b2ContactHitEvent, shapeIdB) },
    { "b2ContactHitEvent", "contactId", 0, 0, offsetof(b2ContactHitEvent, contactId) },
    { "b2ContactHitEvent", "point", 0, 0, offsetof(b2ContactHitEvent, point) },
    { "b2ContactHitEvent", "normal", 0, 0, offsetof(b2ContactHitEvent, normal) },
    { "b2ContactHitEvent", "approachSpeed", 0, 0, offsetof(b2ContactHitEvent, approachSpeed) },
    { "b2ContactEvents", NULL, sizeof(b2ContactEvents), SELENE_ABI_ALIGNOF(b2ContactEvents), 0 },
    { "b2ContactEvents", "beginEvents", 0, 0, offsetof(b2ContactEvents, beginEvents) },
    { "b2ContactEvents", "endEvents", 0, 0, offsetof(b2ContactEvents, endEvents) },
    { "b2ContactEvents", "hitEvents", 0, 0, offsetof(b2ContactEvents, hitEvents) },
    { "b2ContactEvents", "beginCount", 0, 0, offsetof(b2ContactEvents, beginCount) },
    { "b2ContactEvents", "endCount", 0, 0, offsetof(b2ContactEvents, endCount) },
    { "b2ContactEvents", "hitCount", 0, 0, offsetof(b2ContactEvents, hitCount) },
    { "b2BodyMoveEvent", NULL, sizeof(b2BodyMoveEvent), SELENE_ABI_ALIGNOF(b2BodyMoveEvent), 0 },
    { "b2BodyMoveEvent", "userData", 0, 0, offsetof(b2BodyMoveEvent, userData) },
    { "b2BodyMoveEvent", "transform", 0, 0, offsetof(b2BodyMoveEvent, transform) },
    { "b2BodyMoveEvent", "bodyId", 0, 0, offsetof(b2BodyMoveEvent, bodyId) },
    { "b2BodyMoveEvent", "fellAsleep", 0, 0, offsetof(b2BodyMoveEvent, fellAsleep) },
    { "b2BodyEvents", NULL, sizeof(b2BodyEvents), SELENE_ABI_ALIGNOF(b2BodyEvents), 0 },
    { "b2BodyEvents", "moveEvents", 0, 0, offsetof(b2BodyEvents, moveEvents) },
    { "b2BodyEvents", "moveCount", 0, 0, offsetof(b2BodyEvents, moveCount) },
    { "b2JointEvent", NULL, sizeof(b2JointEvent), SELENE_ABI_ALIGNOF(b2JointEvent), 0 },
    { "b2JointEvent", "jointId", 0, 0, offsetof(b2JointEvent, jointId) },
    { "b2JointEvent", "userData", 0, 0, offsetof(b2JointEvent, userData) },
    { "b2JointEvents", NULL, sizeof(b2JointEvents), SELENE_ABI_ALIGNOF(b2JointEvents), 0 },
    { "b2JointEvents", "jointEvents", 0, 0, offsetof(b2JointEvents, jointEvents) },
    { "b2JointEvents", "count", 0, 0, offsetof(b2JointEvents, count) },
    { "b2ContactData", NULL, sizeof(b2ContactData), SELENE_ABI_ALIGNOF(b2ContactData), 0 },
    { "b2ContactData", "contactId", 0, 0, offsetof(b2ContactData, contactId) },
    { "b2ContactData", "shapeIdA", 0, 0, offsetof(b2ContactData, shapeIdA) },
    { "b2ContactData", "shapeIdB", 0, 0, offsetof(b2ContactData, shapeIdB) },
    { "b2ContactData", "manifold", 0, 0, offsetof(b2ContactData, manifold) },
    { "b2DebugDraw", NULL, sizeof(b2DebugDraw), SELENE_ABI_ALIGNOF(b2DebugDraw), 0 },
    { "b2DebugDraw", "drawingBounds", 0, 0, offsetof(b2DebugDraw, drawingBounds) },
    { "b2DebugDraw", "forceScale", 0, 0, offsetof(b2DebugDraw, forceScale) },
    { "b2DebugDraw", "jointScale", 0, 0, offsetof(b2DebugDraw, jointScale) },
    { "b2DebugDraw", "drawContacts", 0, 0, offsetof(b2DebugDraw, drawContacts) },
    { "b2DebugDraw", "drawAnchorA", 0, 0, offsetof(b2DebugDraw, drawAnchorA) },
    { "b2DebugDraw", "drawShapes", 0, 0, offsetof(b2DebugDraw, drawShapes) },
    { "b2DebugDraw", "drawChainNormals", 0, 0, offsetof(b2DebugDraw, drawChainNormals) },
    { "b2DebugDraw", "drawJoints", 0, 0, offsetof(b2DebugDraw, drawJoints) },
    { "b2DebugDraw", "drawJointExtras", 0, 0, offsetof(b2DebugDraw, drawJointExtras) },
    { "b2DebugDraw", "drawBounds", 0, 0, offsetof(b2DebugDraw, drawBounds) },
    { "b2DebugDraw", "drawMass", 0, 0, offsetof(b2DebugDraw, drawMass) },
    { "b2DebugDraw", "drawBodyNames", 0, 0, offsetof(b2DebugDraw, drawBodyNames) },
    { "b2DebugDraw", "drawGraphColors", 0, 0, offsetof(b2DebugDraw, drawGraphColors) },
    { "b2DebugDraw", "drawContactFeatures", 0, 0, offsetof(b2DebugDraw, drawContactFeatures) },
    { "b2DebugDraw", "drawContactNormals", 0, 0, offsetof(b2DebugDraw, drawContactNormals) },
    { "b2DebugDraw", "drawContactForces", 0, 0, offsetof(b2DebugDraw, drawContactForces) },
    { "b2DebugDraw", "drawFrictionForces", 0, 0, offsetof(b2DebugDraw, drawFrictionForces) },
    { "b2DebugDraw", "drawIslands", 0, 0, offsetof(b2DebugDraw, drawIslands) },
    { "b2DebugDraw", "context", 0, 0, offsetof(b2DebugDraw, context) },
    { "b2ReplayInfo", NULL, sizeof(b2ReplayInfo), SELENE_ABI_ALIGNOF(b2ReplayInfo), 0 },
    { "b2ReplayInfo", "frameCount", 0, 0, offsetof(b2ReplayInfo, frameCount) },
    { "b2ReplayInfo", "workerCount", 0, 0, offsetof(b2ReplayInfo, workerCount) },
    { "b2ReplayInfo", "timeStep", 0, 0, offsetof(b2ReplayInfo, timeStep) },
    { "b2ReplayInfo", "subStepCount", 0, 0, offsetof(b2ReplayInfo, subStepCount) },
    { "b2ReplayInfo", "lengthScale", 0, 0, offsetof(b2ReplayInfo, lengthScale) },
    { "b2ReplayInfo", "bounds", 0, 0, offsetof(b2ReplayInfo, bounds) },
    { "b2ReplayQueryInfo", NULL, sizeof(b2ReplayQueryInfo), SELENE_ABI_ALIGNOF(b2ReplayQueryInfo), 0 },
    { "b2ReplayQueryInfo", "type", 0, 0, offsetof(b2ReplayQueryInfo, type) },
    { "b2ReplayQueryInfo", "filter", 0, 0, offsetof(b2ReplayQueryInfo, filter) },
    { "b2ReplayQueryInfo", "aabb", 0, 0, offsetof(b2ReplayQueryInfo, aabb) },
    { "b2ReplayQueryInfo", "origin", 0, 0, offsetof(b2ReplayQueryInfo, origin) },
    { "b2ReplayQueryInfo", "translation", 0, 0, offsetof(b2ReplayQueryInfo, translation) },
    { "b2ReplayQueryInfo", "hitCount", 0, 0, offsetof(b2ReplayQueryInfo, hitCount) },
    { "b2ReplayQueryHit", NULL, sizeof(b2ReplayQueryHit), SELENE_ABI_ALIGNOF(b2ReplayQueryHit), 0 },
    { "b2ReplayQueryHit", "shapeId", 0, 0, offsetof(b2ReplayQueryHit, shapeId) },
    { "b2ReplayQueryHit", "point", 0, 0, offsetof(b2ReplayQueryHit, point) },
    { "b2ReplayQueryHit", "normal", 0, 0, offsetof(b2ReplayQueryHit, normal) },
    { "b2ReplayQueryHit", "fraction", 0, 0, offsetof(b2ReplayQueryHit, fraction) },
    { "b2ChainStatus", NULL, sizeof(b2ChainStatus), SELENE_ABI_ALIGNOF(b2ChainStatus), 0 },
    { "b2TOIState", NULL, sizeof(b2TOIState), SELENE_ABI_ALIGNOF(b2TOIState), 0 },
    { "b2TaskType", NULL, sizeof(b2TaskType), SELENE_ABI_ALIGNOF(b2TaskType), 0 },
    { "b2BodyType", NULL, sizeof(b2BodyType), SELENE_ABI_ALIGNOF(b2BodyType), 0 },
    { "b2ShapeType", NULL, sizeof(b2ShapeType), SELENE_ABI_ALIGNOF(b2ShapeType), 0 },
    { "b2JointType", NULL, sizeof(b2JointType), SELENE_ABI_ALIGNOF(b2JointType), 0 },
    { "b2HexColor", NULL, sizeof(b2HexColor), SELENE_ABI_ALIGNOF(b2HexColor), 0 },
    { "b2ReplayQueryType", NULL, sizeof(b2ReplayQueryType), SELENE_ABI_ALIGNOF(b2ReplayQueryType), 0 },
};

SELENE_FFI_EXPORT const SeleneBox2DFFIAbiRecord *SeleneBox2DGetAbiRecords(size_t *count)
{
    if (count != NULL) *count = sizeof(selene_ffi_abi_records) / sizeof(selene_ffi_abi_records[0]);
    return selene_ffi_abi_records;
}


typedef struct SeleneBox2DConstantRecord {
    const char *name;
    int kind;
    union { int64_t signed_value; uint64_t unsigned_value; double float_value; const char *string_value; } value;
} SeleneBox2DConstantRecord;

#define SELENE_CONSTANT_KIND(V) _Generic((V), float: 2, double: 2, long double: 2, unsigned char: 1, unsigned short: 1, unsigned int: 1, unsigned long: 1, unsigned long long: 1, default: 0)

SELENE_FFI_EXPORT const SeleneBox2DConstantRecord *SeleneBox2DGetConstants(size_t *count)
{
    static SeleneBox2DConstantRecord records[24];
    records[0].name = "B2_AABB_MARGIN_FRACTION";
    records[0].kind = SELENE_CONSTANT_KIND((B2_AABB_MARGIN_FRACTION));
    if (records[0].kind == 2) records[0].value.float_value = (double)(B2_AABB_MARGIN_FRACTION);
    else if (records[0].kind == 1) records[0].value.unsigned_value = (uint64_t)(B2_AABB_MARGIN_FRACTION);
    else records[0].value.signed_value = (int64_t)(B2_AABB_MARGIN_FRACTION);
    records[1].name = "B2_CONTACT_RECYCLE_COS_ANGLE";
    records[1].kind = SELENE_CONSTANT_KIND((B2_CONTACT_RECYCLE_COS_ANGLE));
    if (records[1].kind == 2) records[1].value.float_value = (double)(B2_CONTACT_RECYCLE_COS_ANGLE);
    else if (records[1].kind == 1) records[1].value.unsigned_value = (uint64_t)(B2_CONTACT_RECYCLE_COS_ANGLE);
    else records[1].value.signed_value = (int64_t)(B2_CONTACT_RECYCLE_COS_ANGLE);
    records[2].name = "B2_CONTACT_RECYCLE_DISTANCE";
    records[2].kind = SELENE_CONSTANT_KIND((B2_CONTACT_RECYCLE_DISTANCE));
    if (records[2].kind == 2) records[2].value.float_value = (double)(B2_CONTACT_RECYCLE_DISTANCE);
    else if (records[2].kind == 1) records[2].value.unsigned_value = (uint64_t)(B2_CONTACT_RECYCLE_DISTANCE);
    else records[2].value.signed_value = (int64_t)(B2_CONTACT_RECYCLE_DISTANCE);
    records[3].name = "B2_DEFAULT_CATEGORY_BITS";
    records[3].kind = SELENE_CONSTANT_KIND((B2_DEFAULT_CATEGORY_BITS));
    if (records[3].kind == 2) records[3].value.float_value = (double)(B2_DEFAULT_CATEGORY_BITS);
    else if (records[3].kind == 1) records[3].value.unsigned_value = (uint64_t)(B2_DEFAULT_CATEGORY_BITS);
    else records[3].value.signed_value = (int64_t)(B2_DEFAULT_CATEGORY_BITS);
    records[4].name = "B2_DEFAULT_MASK_BITS";
    records[4].kind = SELENE_CONSTANT_KIND((B2_DEFAULT_MASK_BITS));
    if (records[4].kind == 2) records[4].value.float_value = (double)(B2_DEFAULT_MASK_BITS);
    else if (records[4].kind == 1) records[4].value.unsigned_value = (uint64_t)(B2_DEFAULT_MASK_BITS);
    else records[4].value.signed_value = (int64_t)(B2_DEFAULT_MASK_BITS);
    records[5].name = "B2_GRAPH_COLOR_COUNT";
    records[5].kind = SELENE_CONSTANT_KIND((B2_GRAPH_COLOR_COUNT));
    if (records[5].kind == 2) records[5].value.float_value = (double)(B2_GRAPH_COLOR_COUNT);
    else if (records[5].kind == 1) records[5].value.unsigned_value = (uint64_t)(B2_GRAPH_COLOR_COUNT);
    else records[5].value.signed_value = (int64_t)(B2_GRAPH_COLOR_COUNT);
    records[6].name = "B2_HASH_INIT";
    records[6].kind = SELENE_CONSTANT_KIND((B2_HASH_INIT));
    if (records[6].kind == 2) records[6].value.float_value = (double)(B2_HASH_INIT);
    else if (records[6].kind == 1) records[6].value.unsigned_value = (uint64_t)(B2_HASH_INIT);
    else records[6].value.signed_value = (int64_t)(B2_HASH_INIT);
    records[7].name = "B2_HUGE";
    records[7].kind = SELENE_CONSTANT_KIND((B2_HUGE));
    if (records[7].kind == 2) records[7].value.float_value = (double)(B2_HUGE);
    else if (records[7].kind == 1) records[7].value.unsigned_value = (uint64_t)(B2_HUGE);
    else records[7].value.signed_value = (int64_t)(B2_HUGE);
    records[8].name = "B2_LINEAR_SLOP";
    records[8].kind = SELENE_CONSTANT_KIND((B2_LINEAR_SLOP));
    if (records[8].kind == 2) records[8].value.float_value = (double)(B2_LINEAR_SLOP);
    else if (records[8].kind == 1) records[8].value.unsigned_value = (uint64_t)(B2_LINEAR_SLOP);
    else records[8].value.signed_value = (int64_t)(B2_LINEAR_SLOP);
    records[9].name = "B2_MAX_AABB_MARGIN";
    records[9].kind = SELENE_CONSTANT_KIND((B2_MAX_AABB_MARGIN));
    if (records[9].kind == 2) records[9].value.float_value = (double)(B2_MAX_AABB_MARGIN);
    else if (records[9].kind == 1) records[9].value.unsigned_value = (uint64_t)(B2_MAX_AABB_MARGIN);
    else records[9].value.signed_value = (int64_t)(B2_MAX_AABB_MARGIN);
    records[10].name = "B2_MAX_POLYGON_VERTICES";
    records[10].kind = SELENE_CONSTANT_KIND((B2_MAX_POLYGON_VERTICES));
    if (records[10].kind == 2) records[10].value.float_value = (double)(B2_MAX_POLYGON_VERTICES);
    else if (records[10].kind == 1) records[10].value.unsigned_value = (uint64_t)(B2_MAX_POLYGON_VERTICES);
    else records[10].value.signed_value = (int64_t)(B2_MAX_POLYGON_VERTICES);
    records[11].name = "B2_MAX_RESTITUTION_ITERATIONS";
    records[11].kind = SELENE_CONSTANT_KIND((B2_MAX_RESTITUTION_ITERATIONS));
    if (records[11].kind == 2) records[11].value.float_value = (double)(B2_MAX_RESTITUTION_ITERATIONS);
    else if (records[11].kind == 1) records[11].value.unsigned_value = (uint64_t)(B2_MAX_RESTITUTION_ITERATIONS);
    else records[11].value.signed_value = (int64_t)(B2_MAX_RESTITUTION_ITERATIONS);
    records[12].name = "B2_MAX_ROTATION";
    records[12].kind = SELENE_CONSTANT_KIND((B2_MAX_ROTATION));
    if (records[12].kind == 2) records[12].value.float_value = (double)(B2_MAX_ROTATION);
    else if (records[12].kind == 1) records[12].value.unsigned_value = (uint64_t)(B2_MAX_ROTATION);
    else records[12].value.signed_value = (int64_t)(B2_MAX_ROTATION);
    records[13].name = "B2_MAX_TASKS";
    records[13].kind = SELENE_CONSTANT_KIND((B2_MAX_TASKS));
    if (records[13].kind == 2) records[13].value.float_value = (double)(B2_MAX_TASKS);
    else if (records[13].kind == 1) records[13].value.unsigned_value = (uint64_t)(B2_MAX_TASKS);
    else records[13].value.signed_value = (int64_t)(B2_MAX_TASKS);
    records[14].name = "B2_MAX_WORKERS";
    records[14].kind = SELENE_CONSTANT_KIND((B2_MAX_WORKERS));
    if (records[14].kind == 2) records[14].value.float_value = (double)(B2_MAX_WORKERS);
    else if (records[14].kind == 1) records[14].value.unsigned_value = (uint64_t)(B2_MAX_WORKERS);
    else records[14].value.signed_value = (int64_t)(B2_MAX_WORKERS);
    records[15].name = "B2_MAX_WORLDS";
    records[15].kind = SELENE_CONSTANT_KIND((B2_MAX_WORLDS));
    if (records[15].kind == 2) records[15].value.float_value = (double)(B2_MAX_WORLDS);
    else if (records[15].kind == 1) records[15].value.unsigned_value = (uint64_t)(B2_MAX_WORLDS);
    else records[15].value.signed_value = (int64_t)(B2_MAX_WORLDS);
    records[16].name = "B2_NAME_LENGTH";
    records[16].kind = SELENE_CONSTANT_KIND((B2_NAME_LENGTH));
    if (records[16].kind == 2) records[16].value.float_value = (double)(B2_NAME_LENGTH);
    else if (records[16].kind == 1) records[16].value.unsigned_value = (uint64_t)(B2_NAME_LENGTH);
    else records[16].value.signed_value = (int64_t)(B2_NAME_LENGTH);
    records[17].name = "B2_NULL_INDEX";
    records[17].kind = SELENE_CONSTANT_KIND((B2_NULL_INDEX));
    if (records[17].kind == 2) records[17].value.float_value = (double)(B2_NULL_INDEX);
    else if (records[17].kind == 1) records[17].value.unsigned_value = (uint64_t)(B2_NULL_INDEX);
    else records[17].value.signed_value = (int64_t)(B2_NULL_INDEX);
    records[18].name = "B2_PI";
    records[18].kind = SELENE_CONSTANT_KIND((B2_PI));
    if (records[18].kind == 2) records[18].value.float_value = (double)(B2_PI);
    else if (records[18].kind == 1) records[18].value.unsigned_value = (uint64_t)(B2_PI);
    else records[18].value.signed_value = (int64_t)(B2_PI);
    records[19].name = "B2_SPECULATIVE_DISTANCE";
    records[19].kind = SELENE_CONSTANT_KIND((B2_SPECULATIVE_DISTANCE));
    if (records[19].kind == 2) records[19].value.float_value = (double)(B2_SPECULATIVE_DISTANCE);
    else if (records[19].kind == 1) records[19].value.unsigned_value = (uint64_t)(B2_SPECULATIVE_DISTANCE);
    else records[19].value.signed_value = (int64_t)(B2_SPECULATIVE_DISTANCE);
    records[20].name = "B2_TIME_TO_SLEEP";
    records[20].kind = SELENE_CONSTANT_KIND((B2_TIME_TO_SLEEP));
    if (records[20].kind == 2) records[20].value.float_value = (double)(B2_TIME_TO_SLEEP);
    else if (records[20].kind == 1) records[20].value.unsigned_value = (uint64_t)(B2_TIME_TO_SLEEP);
    else records[20].value.signed_value = (int64_t)(B2_TIME_TO_SLEEP);
    records[21].name = "B2_VERSION_MAJOR";
    records[21].kind = SELENE_CONSTANT_KIND((B2_VERSION_MAJOR));
    if (records[21].kind == 2) records[21].value.float_value = (double)(B2_VERSION_MAJOR);
    else if (records[21].kind == 1) records[21].value.unsigned_value = (uint64_t)(B2_VERSION_MAJOR);
    else records[21].value.signed_value = (int64_t)(B2_VERSION_MAJOR);
    records[22].name = "B2_VERSION_MINOR";
    records[22].kind = SELENE_CONSTANT_KIND((B2_VERSION_MINOR));
    if (records[22].kind == 2) records[22].value.float_value = (double)(B2_VERSION_MINOR);
    else if (records[22].kind == 1) records[22].value.unsigned_value = (uint64_t)(B2_VERSION_MINOR);
    else records[22].value.signed_value = (int64_t)(B2_VERSION_MINOR);
    records[23].name = "B2_VERSION_REVISION";
    records[23].kind = SELENE_CONSTANT_KIND((B2_VERSION_REVISION));
    if (records[23].kind == 2) records[23].value.float_value = (double)(B2_VERSION_REVISION);
    else if (records[23].kind == 1) records[23].value.unsigned_value = (uint64_t)(B2_VERSION_REVISION);
    else records[23].value.signed_value = (int64_t)(B2_VERSION_REVISION);
    if (count != NULL) *count = 24;
    return records;
}
