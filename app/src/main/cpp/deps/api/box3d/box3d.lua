-- AUTO-GENERATED FILE. Do not edit manually.
-- Library: box3d
-- Binding generator: 3.1.0
local ffi = require("ffi")
require("ffi_types")

ffi.cdef[[
typedef struct SeleneBox3DFFIAbiRecord { const char *type_name; const char *field_name; size_t size; size_t alignment; size_t offset; } SeleneBox3DFFIAbiRecord;
const SeleneBox3DFFIAbiRecord *SeleneBox3DGetAbiRecords(size_t *count);
typedef struct SeleneBox3DConstantRecord { const char *name; int kind; union { int64_t signed_value; uint64_t unsigned_value; double float_value; const char *string_value; } value; } SeleneBox3DConstantRecord;
const SeleneBox3DConstantRecord *SeleneBox3DGetConstants(size_t *count);

typedef struct b3DebugShape b3DebugShape;
typedef void * b3AllocFcn ( size_t size , int32_t alignment ) ;
typedef void b3FreeFcn ( void * mem , size_t size ) ;
typedef int b3AssertFcn ( const char * condition , const char * fileName , int lineNumber ) ;
typedef void b3LogFcn ( const char * message ) ;
typedef struct b3Version { int major ; int minor ; int revision ; } b3Version ;
typedef struct b3Vec2 { float x ; float y ; } b3Vec2 ;
typedef struct b3Vec3 { float x ; float y ; float z ; } b3Vec3 ;
typedef struct b3CosSin { float cosine ; float sine ; } b3CosSin ;
typedef struct b3Quat { b3Vec3 v ; float s ; } b3Quat ;
typedef struct b3Transform { b3Vec3 p ; b3Quat q ; } b3Transform ;
typedef b3Vec3 b3Pos ;
typedef b3Transform b3WorldTransform ;
typedef struct b3Matrix3 { b3Vec3 cx , cy , cz ; } b3Matrix3 ;
typedef struct b3AABB { b3Vec3 lowerBound ; b3Vec3 upperBound ; } b3AABB ;
typedef struct b3Plane { b3Vec3 normal ; float offset ; } b3Plane ;
typedef struct b3SegmentDistanceResult { b3Vec3 point1 ; float fraction1 ; b3Vec3 point2 ; float fraction2 ; } b3SegmentDistanceResult ;
typedef struct b3WorldId { uint16_t index1 ; uint16_t generation ; } b3WorldId ;
typedef struct b3BodyId { int32_t index1 ; uint16_t world0 ; uint16_t generation ; } b3BodyId ;
typedef struct b3ShapeId { int32_t index1 ; uint16_t world0 ; uint16_t generation ; } b3ShapeId ;
typedef struct b3JointId { int32_t index1 ; uint16_t world0 ; uint16_t generation ; } b3JointId ;
typedef struct b3ContactId { int32_t index1 ; uint16_t world0 ; int16_t padding ; uint32_t generation ; } b3ContactId ;
typedef void b3TaskCallback ( void * taskContext ) ;
typedef void * b3EnqueueTaskCallback ( b3TaskCallback * task , void * taskContext , void * userContext , const char * taskName ) ;
typedef void b3FinishTaskCallback ( void * userTask , void * userContext ) ;
typedef void * b3CreateDebugShapeCallback ( const b3DebugShape * debugShape , void * userContext ) ;
typedef void b3DestroyDebugShapeCallback ( void * userShape , void * userContext ) ;
typedef float b3FrictionCallback ( float frictionA , uint64_t userMaterialIdA , float frictionB , uint64_t userMaterialIdB ) ;
typedef float b3RestitutionCallback ( float restitutionA , uint64_t userMaterialIdA , float restitutionB , uint64_t userMaterialIdB ) ;
typedef bool b3CustomFilterFcn ( b3ShapeId shapeIdA , b3ShapeId shapeIdB , void * context ) ;
typedef bool b3PreSolveFcn ( b3ShapeId shapeIdA , b3ShapeId shapeIdB , b3Pos point , b3Vec3 normal , void * context ) ;
typedef bool b3OverlapResultFcn ( b3ShapeId shapeId , void * context ) ;
typedef float b3CastResultFcn ( b3ShapeId shapeId , b3Pos point , b3Vec3 normal , float fraction , uint64_t userMaterialId , int triangleIndex , int childIndex , void * context ) ;
typedef struct b3Capacity { int staticShapeCount ; int dynamicShapeCount ; int staticBodyCount ; int dynamicBodyCount ; int contactCount ; } b3Capacity ;
typedef struct b3WorldDef { b3Vec3 gravity ; float restitutionThreshold ; int restitutionIterations ; bool enableRestitutionPropagation ; float hitEventThreshold ; float contactHertz ; float contactDampingRatio ; float contactSpeed ; float maximumLinearSpeed ; float isotropicInertiaTolerance ; b3FrictionCallback * frictionCallback ; b3RestitutionCallback * restitutionCallback ; bool enableSleep ; bool enableContinuous ; uint32_t workerCount ; b3EnqueueTaskCallback * enqueueTask ; b3FinishTaskCallback * finishTask ; void * userTaskContext ; void * userData ; b3CreateDebugShapeCallback * createDebugShape ; b3DestroyDebugShapeCallback * destroyDebugShape ; void * userDebugShapeContext ; b3Capacity capacity ; int internalValue ; } b3WorldDef ;
typedef enum b3BodyType { b3_staticBody = 0 , b3_kinematicBody = 1 , b3_dynamicBody = 2 , b3_bodyTypeCount , } b3BodyType ;
typedef struct b3MotionLocks { bool linearX ; bool linearY ; bool linearZ ; bool angularX ; bool angularY ; bool angularZ ; } b3MotionLocks ;
typedef struct b3BodyDef { b3BodyType type ; b3Pos position ; b3Quat rotation ; b3Vec3 linearVelocity ; b3Vec3 angularVelocity ; float linearDamping ; float angularDamping ; float gravityScale ; float sleepThreshold ; float safetyFactor ; const char * name ; void * userData ; b3MotionLocks motionLocks ; bool enableSleep ; bool isAwake ; bool isBullet ; bool isEnabled ; bool allowFastRotation ; bool enableContactRecycling ; int internalValue ; } b3BodyDef ;
typedef struct b3Filter { uint64_t categoryBits ; uint64_t maskBits ; int groupIndex ; } b3Filter ;
typedef struct b3SurfaceMaterial { float friction ; float restitution ; float rollingResistance ; b3Vec3 tangentVelocity ; uint64_t userMaterialId ; uint32_t customColor ; uint32_t padding ; } b3SurfaceMaterial ;
typedef enum b3ShapeType { b3_capsuleShape , b3_compoundShape , b3_heightShape , b3_hullShape , b3_meshShape , b3_sphereShape , b3_shapeTypeCount } b3ShapeType ;
typedef struct b3ShapeDef { const char * name ; void * userData ; b3SurfaceMaterial * materials ; int materialCount ; b3SurfaceMaterial baseMaterial ; float density ; float explosionScale ; b3Filter filter ; bool enableCustomFiltering ; bool isSensor ; bool enableSensorEvents ; bool enableContactEvents ; bool enableHitEvents ; bool enablePreSolveEvents ; bool invokeContactCreation ; bool updateBodyMass ; bool enableSpeculativeContact ; int internalValue ; } b3ShapeDef ;
typedef struct b3Profile { float step ; float pairs ; float collide ; float solve ; float solverSetup ; float constraints ; float prepareConstraints ; float integrateVelocities ; float warmStart ; float solveImpulses ; float integratePositions ; float relaxImpulses ; float restitution ; float storeImpulses ; float splitIslands ; float transforms ; float sensorHits ; float jointEvents ; float hitEvents ; float refit ; float bullets ; float sleepIslands ; float sensors ; } b3Profile ;
typedef struct b3Counters { int64_t byteCount ; int bodyCount ; int shapeCount ; int contactCount ; int jointCount ; int islandCount ; int stackUsed ; int arenaCapacity ; int staticTreeHeight ; int treeHeight ; int satCallCount ; int satCacheHitCount ; int taskCount ; int colorCounts [ 24 ] ; int manifoldCounts [ 8 ] ; int awakeContactCount ; int recycledContactCount ; int distanceIterations ; int pushBackIterations ; int rootIterations ; } b3Counters ;
typedef enum b3JointType { b3_parallelJoint , b3_distanceJoint , b3_filterJoint , b3_motorJoint , b3_prismaticJoint , b3_revoluteJoint , b3_sphericalJoint , b3_weldJoint , b3_wheelJoint , b3_moverJoint , b3_pogoJoint , } b3JointType ;
typedef struct b3JointDef { void * userData ; b3BodyId bodyIdA ; b3BodyId bodyIdB ; b3Transform localFrameA ; b3Transform localFrameB ; float forceThreshold ; float torqueThreshold ; float constraintHertz ; float constraintDampingRatio ; float drawScale ; bool collideConnected ; int internalValue ; } b3JointDef ;
typedef struct b3DistanceJointDef { b3JointDef base ; float length ; bool enableSpring ; float lowerSpringForce ; float upperSpringForce ; float hertz ; float dampingRatio ; bool enableLimit ; float minLength ; float maxLength ; bool enableMotor ; float maxMotorForce ; float motorSpeed ; } b3DistanceJointDef ;
typedef struct b3MotorJointDef { b3JointDef base ; b3Vec3 linearVelocity ; float maxVelocityForce ; b3Vec3 angularVelocity ; float maxVelocityTorque ; float linearHertz ; float linearDampingRatio ; float maxSpringForce ; float angularHertz ; float angularDampingRatio ; float maxSpringTorque ; } b3MotorJointDef ;
typedef struct b3MoverJointDef { b3JointDef base ; b3Vec3 linearVelocity ; float maxForce ; } b3MoverJointDef ;
typedef struct b3PogoJointDef { b3JointDef base ; b3Vec3 normal ; float hertz ; float dampingRatio ; float restLength ; float maxTensionForce ; float maxCompressionForce ; float impulse ; float velocity ; } b3PogoJointDef ;
typedef struct b3FilterJointDef { b3JointDef base ; } b3FilterJointDef ;
typedef struct b3ParallelJointDef { b3JointDef base ; float hertz ; float dampingRatio ; float maxTorque ; } b3ParallelJointDef ;
typedef struct b3PrismaticJointDef { b3JointDef base ; bool enableSpring ; float hertz ; float dampingRatio ; float targetTranslation ; bool enableLimit ; float lowerTranslation ; float upperTranslation ; bool enableMotor ; float maxMotorForce ; float motorSpeed ; } b3PrismaticJointDef ;
typedef struct b3RevoluteJointDef { b3JointDef base ; float targetAngle ; bool enableSpring ; float hertz ; float dampingRatio ; bool enableLimit ; float lowerAngle ; float upperAngle ; bool enableMotor ; float maxMotorTorque ; float motorSpeed ; } b3RevoluteJointDef ;
typedef struct b3SphericalJointDef { b3JointDef base ; bool enableSpring ; float hertz ; float dampingRatio ; b3Quat targetRotation ; bool enableConeLimit ; float coneAngle ; bool enableTwistLimit ; float lowerTwistAngle ; float upperTwistAngle ; bool enableMotor ; float maxMotorTorque ; b3Vec3 motorVelocity ; } b3SphericalJointDef ;
typedef struct b3WeldJointDef { b3JointDef base ; float linearHertz ; float angularHertz ; float linearDampingRatio ; float angularDampingRatio ; } b3WeldJointDef ;
typedef struct b3WheelJointDef { b3JointDef base ; bool enableSuspensionSpring ; float suspensionHertz ; float suspensionDampingRatio ; bool enableSuspensionLimit ; float lowerSuspensionLimit ; float upperSuspensionLimit ; bool enableSpinMotor ; float maxSpinTorque ; float spinSpeed ; bool enableSteering ; float steeringHertz ; float steeringDampingRatio ; float targetSteeringAngle ; float maxSteeringTorque ; bool enableSteeringLimit ; float lowerSteeringLimit ; float upperSteeringLimit ; } b3WheelJointDef ;
typedef struct b3ExplosionDef { uint64_t maskBits ; b3Pos position ; float radius ; float falloff ; float impulsePerArea ; } b3ExplosionDef ;
typedef struct b3SensorBeginTouchEvent { b3ShapeId sensorShapeId ; b3ShapeId visitorShapeId ; } b3SensorBeginTouchEvent ;
typedef struct b3SensorEndTouchEvent { b3ShapeId sensorShapeId ; b3ShapeId visitorShapeId ; } b3SensorEndTouchEvent ;
typedef struct b3SensorEvents { b3SensorBeginTouchEvent * beginEvents ; b3SensorEndTouchEvent * endEvents ; int beginCount ; int endCount ; } b3SensorEvents ;
typedef struct b3ContactBeginTouchEvent { b3ShapeId shapeIdA ; b3ShapeId shapeIdB ; b3ContactId contactId ; } b3ContactBeginTouchEvent ;
typedef struct b3ContactEndTouchEvent { b3ShapeId shapeIdA ; b3ShapeId shapeIdB ; b3ContactId contactId ; } b3ContactEndTouchEvent ;
typedef struct b3ContactHitEvent { b3ShapeId shapeIdA ; b3ShapeId shapeIdB ; b3ContactId contactId ; b3Pos point ; b3Vec3 normal ; float approachSpeed ; uint64_t userMaterialIdA ; uint64_t userMaterialIdB ; } b3ContactHitEvent ;
typedef struct b3ContactEvents { b3ContactBeginTouchEvent * beginEvents ; b3ContactEndTouchEvent * endEvents ; b3ContactHitEvent * hitEvents ; int beginCount ; int endCount ; int hitCount ; } b3ContactEvents ;
typedef struct b3BodyMoveEvent { void * userData ; b3WorldTransform transform ; b3BodyId bodyId ; bool fellAsleep ; } b3BodyMoveEvent ;
typedef struct b3BodyEvents { b3BodyMoveEvent * moveEvents ; int moveCount ; } b3BodyEvents ;
typedef struct b3JointEvent { b3JointId jointId ; void * userData ; } b3JointEvent ;
typedef struct b3JointEvents { b3JointEvent * jointEvents ; int count ; } b3JointEvents ;
typedef struct b3ContactData { b3ContactId contactId ; b3ShapeId shapeIdA ; b3ShapeId shapeIdB ; const struct b3Manifold * manifolds ; int manifoldCount ; } b3ContactData ;
typedef struct b3QueryFilter { uint64_t categoryBits ; uint64_t maskBits ; uint64_t id ; const char * name ; } b3QueryFilter ;
typedef struct b3RayCastInput { b3Vec3 origin ; b3Vec3 translation ; float maxFraction ; } b3RayCastInput ;
typedef struct b3RayResult { b3ShapeId shapeId ; b3Pos point ; b3Vec3 normal ; uint64_t userMaterialId ; float fraction ; int triangleIndex ; int childIndex ; int nodeVisits ; int leafVisits ; bool hit ; } b3RayResult ;
typedef struct b3ShapeProxy { const b3Vec3 * points ; int count ; float radius ; } b3ShapeProxy ;
typedef struct b3ShapeCastInput { b3ShapeProxy proxy ; b3Vec3 translation ; float maxFraction ; bool canEncroach ; } b3ShapeCastInput ;
typedef struct b3BoxCastInput { b3AABB box ; b3Vec3 translation ; float maxFraction ; } b3BoxCastInput ;
typedef struct b3CastOutput { b3Vec3 normal ; b3Vec3 point ; float fraction ; int iterations ; int triangleIndex ; int childIndex ; int materialIndex ; bool hit ; } b3CastOutput ;
typedef b3CastOutput b3WorldCastOutput ;
typedef struct b3BodyCastResult { b3ShapeId shapeId ; b3Pos point ; b3Vec3 normal ; float fraction ; int triangleIndex ; uint64_t userMaterialId ; int iterations ; bool hit ; } b3BodyCastResult ;
typedef struct b3SimplexCache { float metric ; uint16_t count ; uint8_t indexA [ 4 ] ; uint8_t indexB [ 4 ] ; } b3SimplexCache ;
typedef struct b3ShapeCastPairInput { b3ShapeProxy proxyA ; b3ShapeProxy proxyB ; b3Transform transform ; b3Vec3 translationB ; float maxFraction ; bool canEncroach ; } b3ShapeCastPairInput ;
typedef struct b3DistanceInput { b3ShapeProxy proxyA ; b3ShapeProxy proxyB ; b3Transform transform ; bool useRadii ; } b3DistanceInput ;
typedef struct b3DistanceOutput { b3Vec3 pointA ; b3Vec3 pointB ; b3Vec3 normal ; float distance ; int iterations ; int simplexCount ; } b3DistanceOutput ;
typedef struct b3SimplexVertex { b3Vec3 wA ; b3Vec3 wB ; b3Vec3 w ; float a ; int indexA ; int indexB ; } b3SimplexVertex ;
typedef struct b3Simplex { b3SimplexVertex vertices [ 4 ] ; int count ; } b3Simplex ;
typedef struct b3Sweep { b3Vec3 localCenter ; b3Vec3 c1 ; b3Vec3 c2 ; b3Quat q1 ; b3Quat q2 ; } b3Sweep ;
typedef struct b3TOIInput { b3ShapeProxy proxyA ; b3ShapeProxy proxyB ; b3Sweep sweepA ; b3Sweep sweepB ; float maxFraction ; } b3TOIInput ;
typedef enum b3TOIState { b3_toiStateUnknown , b3_toiStateFailed , b3_toiStateOverlapped , b3_toiStateHit , b3_toiStateSeparated } b3TOIState ;
typedef struct b3TOIOutput { b3TOIState state ; b3Vec3 point ; b3Vec3 normal ; float fraction ; float distance ; int distanceIterations ; int pushBackIterations ; int rootIterations ; bool usedFallback ; } b3TOIOutput ;
typedef struct b3TreeNode { b3AABB aabb ; uint32_t flagIndex ; union { int32_t height ; int32_t shapeIndex ; } ; } b3TreeNode ;
typedef struct b3TreeProxy { uint64_t userData ; uint64_t categoryBits ; int32_t node ; int32_t next ; } b3TreeProxy ;
typedef struct b3DynamicTree { uint64_t version ; b3TreeNode * nodes ; int32_t * parents ; b3TreeProxy * proxies ; int32_t nodeEnd ; int32_t nodeCapacity ; int32_t pairFreeList ; int32_t proxyCount ; int32_t proxyCapacity ; int32_t proxyFreeList ; b3TreeNode * swapNodes ; int32_t * leafIndices ; b3TreeNode * leafNodes ; b3AABB * leafBoxes ; b3Vec3 * leafCenters ; int32_t * binIndices ; int32_t rebuildCapacity ; bool dfsOrdered ; } b3DynamicTree ;
typedef struct b3TreeStats { int nodeVisits ; int leafVisits ; } b3TreeStats ;
typedef bool b3TreeQueryCallbackFcn ( int proxyId , uint64_t userData , void * context ) ;
typedef float b3TreeQueryClosestCallbackFcn ( float distanceSqrMin , int proxyId , uint64_t userData , void * context ) ;
typedef float b3TreeBoxCastCallbackFcn ( const b3BoxCastInput * input , int proxyId , uint64_t userData , void * context ) ;
typedef float b3TreeRayCastCallbackFcn ( const b3RayCastInput * input , int proxyId , uint64_t userData , void * context ) ;
typedef struct b3PlaneResult { b3Plane plane ; b3Vec3 point ; int triangleIndex ; int childIndex ; int materialIndex ; } b3PlaneResult ;
typedef struct b3CollisionPlane { b3Plane plane ; float pushLimit ; float push ; bool clipVelocity ; } b3CollisionPlane ;
typedef struct b3PlaneSolverResult { b3Vec3 delta ; int iterationCount ; } b3PlaneSolverResult ;
typedef struct b3BodyPlaneResult { b3ShapeId shapeId ; b3PlaneResult result ; } b3BodyPlaneResult ;
typedef struct b3BodyTOIResult { b3Pos point ; b3Vec3 normal ; float fraction ; b3ShapeId shapeId ; } b3BodyTOIResult ;
typedef bool b3PlaneResultFcn ( b3ShapeId shapeId , const b3PlaneResult * plane , int planeCount , void * context ) ;
typedef bool b3MoverFilterFcn ( b3ShapeId shapeId , void * context ) ;
typedef struct b3MassData { float mass ; b3Vec3 center ; b3Matrix3 inertia ; } b3MassData ;
typedef struct b3Sphere { b3Vec3 center ; float radius ; } b3Sphere ;
typedef struct b3Capsule { b3Vec3 center1 ; b3Vec3 center2 ; float radius ; } b3Capsule ;
typedef struct b3HullVertex { uint8_t edge ; } b3HullVertex ;
typedef struct b3HullHalfEdge { uint8_t next ; uint8_t twin ; uint8_t origin ; uint8_t face ; } b3HullHalfEdge ;
typedef struct b3HullFace { uint8_t edge ; } b3HullFace ;
typedef struct b3HullData { uint64_t version ; uint64_t hash ; b3AABB aabb ; float surfaceArea ; float volume ; float innerRadius ; b3Vec3 center ; b3Matrix3 centralInertia ; int32_t vertexCount ; int32_t vertexOffset ; int32_t pointOffset ; int32_t edgeCount ; int32_t edgeOffset ; int32_t faceCount ; int32_t planeOffset ; int32_t faceOffset ; int32_t soaVertexOffset ; int32_t soaNormalOffset ; int32_t edgeCosineOffset ; int32_t byteCount ; int32_t padding ; } b3HullData ;
typedef struct b3BoxHull { b3HullData base ; b3HullVertex boxVertices [ 8 ] ; b3Vec3 boxPoints [ 8 ] ; b3HullHalfEdge boxEdges [ 24 ] ; b3Plane boxPlanes [ 6 ] ; b3HullFace boxFaces [ 6 ] ; uint8_t padding [ 2 ] ; float vx [ 8 ] ; float vy [ 8 ] ; float vz [ 8 ] ; float nx [ 8 ] ; float ny [ 8 ] ; float nz [ 8 ] ; float edgeCosines [ 12 ] ; } b3BoxHull ;
typedef struct b3MeshDef { b3Vec3 * vertices ; size_t stride ; int32_t * indices ; uint8_t * materialIndices ; float weldTolerance ; int vertexCount ; int triangleCount ; bool weldVertices ; bool useMedianSplit ; bool identifyEdges ; bool clockWiseWinding ; } b3MeshDef ;
typedef enum b3MeshEdgeFlags { b3_concaveEdge1 = 0x01 , b3_concaveEdge2 = 0x02 , b3_concaveEdge3 = 0x04 , b3_inverseConcaveEdge1 = 0x10 , b3_inverseConcaveEdge2 = 0x20 , b3_inverseConcaveEdge3 = 0x40 , b3_allConcaveEdges = b3_concaveEdge1 | b3_concaveEdge2 | b3_concaveEdge3 , b3_flatEdge1 = b3_concaveEdge1 | b3_inverseConcaveEdge1 , b3_flatEdge2 = b3_concaveEdge2 | b3_inverseConcaveEdge2 , b3_flatEdge3 = b3_concaveEdge3 | b3_inverseConcaveEdge3 , b3_allFlatEdges = b3_flatEdge1 | b3_flatEdge2 | b3_flatEdge3 , } b3MeshEdgeFlags ;
typedef struct b3MeshTriangle { int32_t index1 ; int32_t index2 ; int32_t index3 ; } b3MeshTriangle ;
typedef enum b3MeshVertexFlags { b3_flatVertex = 0x01 , b3_concaveVertex = 0x02 , } b3MeshVertexFlags ;
typedef struct b3MeshNode { b3Vec3 lowerBound ; union { struct { uint32_t axis : 2 ; uint32_t childOffset : 30 ; } asNode ; struct { uint32_t type : 2 ; uint32_t triangleCount : 30 ; } asLeaf ; } data ; b3Vec3 upperBound ; uint32_t triangleOffset ; } b3MeshNode ;
typedef struct b3MeshData { uint64_t version ; uint64_t hash ; int32_t byteCount ; b3AABB bounds ; float surfaceArea ; int32_t treeHeight ; int32_t degenerateCount ; int32_t nodeOffset ; int32_t nodeCount ; int32_t vertexOffset ; int32_t vertexCount ; int32_t triangleOffset ; int32_t triangleCount ; int32_t materialOffset ; int32_t materialCount ; int32_t flagsOffset ; int32_t edgeAngleOffset ; int32_t vertexFlagOffset ; int32_t vertexRingOffset ; } b3MeshData ;
typedef struct b3Mesh { const b3MeshData * data ; b3Vec3 scale ; } b3Mesh ;
typedef struct b3HeightFieldDef { float * heights ; uint8_t * materialIndices ; b3Vec3 scale ; int countX ; int countZ ; float globalMinimumHeight ; float globalMaximumHeight ; bool clockwiseWinding ; } b3HeightFieldDef ;
typedef struct b3HeightFieldData { uint64_t version ; uint64_t hash ; int byteCount ; b3AABB aabb ; float minHeight ; float maxHeight ; float heightScale ; b3Vec3 scale ; int32_t columnCount ; int32_t rowCount ; int32_t heightsOffset ; int32_t materialOffset ; int32_t flagsOffset ; int32_t vertexFlagOffset ; uint8_t clockwise ; uint8_t padding [ 3 ] ; } b3HeightFieldData ;
typedef struct b3CompoundCapsuleDef { b3Capsule capsule ; b3SurfaceMaterial material ; } b3CompoundCapsuleDef ;
typedef struct b3CompoundHullDef { const b3HullData * hull ; b3Transform transform ; b3SurfaceMaterial material ; } b3CompoundHullDef ;
typedef struct b3CompoundMeshDef { const b3MeshData * meshData ; b3Transform transform ; b3Vec3 scale ; const b3SurfaceMaterial * materials ; int materialCount ; } b3CompoundMeshDef ;
typedef struct b3CompoundSphereDef { b3Sphere sphere ; b3SurfaceMaterial material ; } b3CompoundSphereDef ;
typedef struct b3CompoundDef { b3CompoundCapsuleDef * capsules ; int capsuleCount ; b3CompoundHullDef * hulls ; int hullCount ; b3CompoundMeshDef * meshes ; int meshCount ; b3CompoundSphereDef * spheres ; int sphereCount ; } b3CompoundDef ;
typedef struct b3CompoundData { uint64_t version ; int byteCount ; b3AABB bounds ; int treeHeight ; int nodeOffset ; int nodeCount ; int materialOffset ; int materialCount ; int capsuleOffset ; int capsuleCount ; int hullOffset ; int hullCount ; int sharedHullCount ; int meshOffset ; int meshCount ; int sharedMeshCount ; int sphereOffset ; int sphereCount ; } b3CompoundData ;
typedef struct b3CompoundCapsule { b3Capsule capsule ; uint16_t materialIndex ; uint16_t padding ; } b3CompoundCapsule ;
typedef struct b3CompoundHull { const b3HullData * hull ; b3Transform transform ; uint16_t materialIndex ; uint16_t padding ; } b3CompoundHull ;
typedef struct b3CompoundMesh { const b3MeshData * meshData ; b3Transform transform ; b3Vec3 scale ; const uint16_t * materialIndices ; int materialCount ; } b3CompoundMesh ;
typedef struct b3CompoundSphere { b3Sphere sphere ; uint16_t materialIndex ; uint16_t padding ; } b3CompoundSphere ;
typedef struct b3ChildShape { union { b3Capsule capsule ; const b3HullData * hull ; b3Mesh mesh ; b3Sphere sphere ; } ; b3Transform transform ; const uint16_t * materialIndices ; int materialCount ; b3ShapeType type ; } b3ChildShape ;
typedef bool b3CompoundQueryFcn ( const b3CompoundData * compound , int childIndex , void * context ) ;
typedef struct b3ManifoldPoint { b3Vec3 anchorA ; b3Vec3 anchorB ; float separation ; float normalImpulse ; float totalNormalImpulse ; float normalVelocity ; float baseSeparation ; uint32_t featureId ; int triangleIndex ; bool persisted ; uint8_t triangleFeature ; uint8_t meshFlags ; } b3ManifoldPoint ;
typedef struct b3Manifold { b3ManifoldPoint points [ 4 ] ; b3Vec3 normal ; float twistImpulse ; b3Vec3 frictionImpulse ; b3Vec3 rollingImpulse ; int pointCount ; } b3Manifold ;
typedef enum b3SeparatingFeature { b3_invalidAxis = 0 , b3_backsideAxis , b3_faceAxisA , b3_faceAxisB , b3_edgePairAxis , b3_closestPointsAxis , b3_manualFaceAxisA , b3_manualFaceAxisB , b3_manualEdgePairAxis , } b3SeparatingFeature ;
typedef enum b3TriangleFeature { b3_featureNone = 0 , b3_featureTriangleFace , b3_featureHullFace , b3_featureEdge1 , b3_featureEdge2 , b3_featureEdge3 , b3_featureVertex1 , b3_featureVertex2 , b3_featureVertex3 } b3TriangleFeature ;
typedef enum b3MeshContactFlags { b3_meshContactHullFace = 0x01 , b3_meshContactSnapped = 0x02 , b3_meshContactDeep = 0x04 , } b3MeshContactFlags ;
typedef struct { float separation ; uint8_t type ; uint8_t indexA ; uint8_t indexB ; uint8_t hit ; } b3SATCache ;
typedef struct b3FeaturePair { uint8_t owner1 ; uint8_t index1 ; uint8_t owner2 ; uint8_t index2 ; } b3FeaturePair ;
typedef struct b3LocalManifoldPoint { b3Vec3 point ; float separation ; b3FeaturePair pair ; int triangleIndex ; uint8_t triangleFeature ; uint8_t meshFlags ; } b3LocalManifoldPoint ;
typedef struct b3LocalManifold { b3Vec3 normal ; b3Vec3 triangleNormal ; b3LocalManifoldPoint * points ; int pointCount ; int triangleIndex ; b3TriangleFeature feature ; } b3LocalManifold ;
typedef enum b3HexColor { b3_colorAliceBlue = 0xF0F8FF , b3_colorAntiqueWhite = 0xFAEBD7 , b3_colorAqua = 0x00FFFF , b3_colorAquamarine = 0x7FFFD4 , b3_colorAzure = 0xF0FFFF , b3_colorBeige = 0xF5F5DC , b3_colorBisque = 0xFFE4C4 , b3_colorBlack = 0x000000 , b3_colorBlanchedAlmond = 0xFFEBCD , b3_colorBlue = 0x0000FF , b3_colorBlueViolet = 0x8A2BE2 , b3_colorBrown = 0xA52A2A , b3_colorBurlywood = 0xDEB887 , b3_colorCadetBlue = 0x5F9EA0 , b3_colorChartreuse = 0x7FFF00 , b3_colorChocolate = 0xD2691E , b3_colorCoral = 0xFF7F50 , b3_colorCornflowerBlue = 0x6495ED , b3_colorCornsilk = 0xFFF8DC , b3_colorCrimson = 0xDC143C , b3_colorCyan = 0x00FFFF , b3_colorDarkBlue = 0x00008B , b3_colorDarkCyan = 0x008B8B , b3_colorDarkGoldenRod = 0xB8860B , b3_colorDarkGray = 0xA9A9A9 , b3_colorDarkGreen = 0x006400 , b3_colorDarkKhaki = 0xBDB76B , b3_colorDarkMagenta = 0x8B008B , b3_colorDarkOliveGreen = 0x556B2F , b3_colorDarkOrange = 0xFF8C00 , b3_colorDarkOrchid = 0x9932CC , b3_colorDarkRed = 0x8B0000 , b3_colorDarkSalmon = 0xE9967A , b3_colorDarkSeaGreen = 0x8FBC8F , b3_colorDarkSlateBlue = 0x483D8B , b3_colorDarkSlateGray = 0x2F4F4F , b3_colorDarkTurquoise = 0x00CED1 , b3_colorDarkViolet = 0x9400D3 , b3_colorDeepPink = 0xFF1493 , b3_colorDeepSkyBlue = 0x00BFFF , b3_colorDimGray = 0x696969 , b3_colorDodgerBlue = 0x1E90FF , b3_colorFireBrick = 0xB22222 , b3_colorFloralWhite = 0xFFFAF0 , b3_colorForestGreen = 0x228B22 , b3_colorFuchsia = 0xFF00FF , b3_colorGainsboro = 0xDCDCDC , b3_colorGhostWhite = 0xF8F8FF , b3_colorGold = 0xFFD700 , b3_colorGoldenRod = 0xDAA520 , b3_colorGray = 0x808080 , b3_colorGreen = 0x008000 , b3_colorGreenYellow = 0xADFF2F , b3_colorHoneyDew = 0xF0FFF0 , b3_colorHotPink = 0xFF69B4 , b3_colorIndianRed = 0xCD5C5C , b3_colorIndigo = 0x4B0082 , b3_colorIvory = 0xFFFFF0 , b3_colorKhaki = 0xF0E68C , b3_colorLavender = 0xE6E6FA , b3_colorLavenderBlush = 0xFFF0F5 , b3_colorLawnGreen = 0x7CFC00 , b3_colorLemonChiffon = 0xFFFACD , b3_colorLightBlue = 0xADD8E6 , b3_colorLightCoral = 0xF08080 , b3_colorLightCyan = 0xE0FFFF , b3_colorLightGoldenRodYellow = 0xFAFAD2 , b3_colorLightGray = 0xD3D3D3 , b3_colorLightGreen = 0x90EE90 , b3_colorLightPink = 0xFFB6C1 , b3_colorLightSalmon = 0xFFA07A , b3_colorLightSeaGreen = 0x20B2AA , b3_colorLightSkyBlue = 0x87CEFA , b3_colorLightSlateGray = 0x778899 , b3_colorLightSteelBlue = 0xB0C4DE , b3_colorLightYellow = 0xFFFFE0 , b3_colorLime = 0x00FF00 , b3_colorLimeGreen = 0x32CD32 , b3_colorLinen = 0xFAF0E6 , b3_colorMagenta = 0xFF00FF , b3_colorMaroon = 0x800000 , b3_colorMediumAquaMarine = 0x66CDAA , b3_colorMediumBlue = 0x0000CD , b3_colorMediumOrchid = 0xBA55D3 , b3_colorMediumPurple = 0x9370DB , b3_colorMediumSeaGreen = 0x3CB371 , b3_colorMediumSlateBlue = 0x7B68EE , b3_colorMediumSpringGreen = 0x00FA9A , b3_colorMediumTurquoise = 0x48D1CC , b3_colorMediumVioletRed = 0xC71585 , b3_colorMidnightBlue = 0x191970 , b3_colorMintCream = 0xF5FFFA , b3_colorMistyRose = 0xFFE4E1 , b3_colorMoccasin = 0xFFE4B5 , b3_colorNavajoWhite = 0xFFDEAD , b3_colorNavy = 0x000080 , b3_colorOldLace = 0xFDF5E6 , b3_colorOlive = 0x808000 , b3_colorOliveDrab = 0x6B8E23 , b3_colorOrange = 0xFFA500 , b3_colorOrangeRed = 0xFF4500 , b3_colorOrchid = 0xDA70D6 , b3_colorPaleGoldenRod = 0xEEE8AA , b3_colorPaleGreen = 0x98FB98 , b3_colorPaleTurquoise = 0xAFEEEE , b3_colorPaleVioletRed = 0xDB7093 , b3_colorPapayaWhip = 0xFFEFD5 , b3_colorPeachPuff = 0xFFDAB9 , b3_colorPeru = 0xCD853F , b3_colorPink = 0xFFC0CB , b3_colorPlum = 0xDDA0DD , b3_colorPowderBlue = 0xB0E0E6 , b3_colorPurple = 0x800080 , b3_colorRebeccaPurple = 0x663399 , b3_colorRed = 0xFF0000 , b3_colorRosyBrown = 0xBC8F8F , b3_colorRoyalBlue = 0x4169E1 , b3_colorSaddleBrown = 0x8B4513 , b3_colorSalmon = 0xFA8072 , b3_colorSandyBrown = 0xF4A460 , b3_colorSeaGreen = 0x2E8B57 , b3_colorSeaShell = 0xFFF5EE , b3_colorSienna = 0xA0522D , b3_colorSilver = 0xC0C0C0 , b3_colorSkyBlue = 0x87CEEB , b3_colorSlateBlue = 0x6A5ACD , b3_colorSlateGray = 0x708090 , b3_colorSnow = 0xFFFAFA , b3_colorSpringGreen = 0x00FF7F , b3_colorSteelBlue = 0x4682B4 , b3_colorTan = 0xD2B48C , b3_colorTeal = 0x008080 , b3_colorThistle = 0xD8BFD8 , b3_colorTomato = 0xFF6347 , b3_colorTurquoise = 0x40E0D0 , b3_colorViolet = 0xEE82EE , b3_colorWheat = 0xF5DEB3 , b3_colorWhite = 0xFFFFFF , b3_colorWhiteSmoke = 0xF5F5F5 , b3_colorYellow = 0xFFFF00 , b3_colorYellowGreen = 0x9ACD32 , b3_colorBox2DRed = 0xDC3132 , b3_colorBox2DBlue = 0x30AEBF , b3_colorBox2DGreen = 0x8CC924 , b3_colorBox2DYellow = 0xFFEE8C } b3HexColor ;
typedef enum b3DebugMaterial { b3_debugMaterialDefault = 0 , b3_debugMaterialMatte , b3_debugMaterialSoft , b3_debugMaterialDead , b3_debugMaterialGlossy , b3_debugMaterialMetallic } b3DebugMaterial ;
typedef struct b3DebugShape { b3ShapeId shapeId ; b3ShapeType type ; union { const b3Capsule * capsule ; const b3CompoundData * compound ; const b3HeightFieldData * heightField ; const b3HullData * hull ; const b3Mesh * mesh ; const b3Sphere * sphere ; } ; } b3DebugShape ;
typedef struct b3DebugDraw { void ( * DrawShapeFcn ) ( void * userShape , b3WorldTransform transform , b3HexColor color , void * context ) ; void ( * DrawSegmentFcn ) ( b3Pos p1 , b3Pos p2 , b3HexColor color , void * context ) ; void ( * DrawTransformFcn ) ( b3WorldTransform transform , void * context ) ; void ( * DrawPointFcn ) ( b3Pos p , float size , b3HexColor color , void * context ) ; void ( * DrawSphereFcn ) ( b3Pos p , float radius , b3HexColor color , float alpha , void * context ) ; void ( * DrawCapsuleFcn ) ( b3Pos p1 , b3Pos p2 , float radius , b3HexColor color , float alpha , void * context ) ; void ( * DrawBoundsFcn ) ( b3AABB aabb , b3HexColor color , void * context ) ; void ( * DrawBoxFcn ) ( b3Vec3 extents , b3WorldTransform transform , b3HexColor color , void * context ) ; void ( * DrawStringFcn ) ( b3Pos p , const char * s , b3HexColor color , void * context ) ; b3AABB drawingBounds ; float forceScale ; float jointScale ; bool drawShapes ; bool drawJoints ; bool drawJointExtras ; bool drawBounds ; bool drawMass ; bool drawSleep ; bool drawBodyNames ; bool drawContacts ; bool drawAnchorA ; bool drawGraphColors ; bool drawContactFeatures ; bool drawContactNormals ; bool drawContactForces ; bool drawIslands ; void * context ; } b3DebugDraw ;
typedef bool b3MeshQueryFcn ( b3Vec3 a , b3Vec3 b , b3Vec3 c , int triangleIndex , void * context ) ;
typedef struct b3Point2D { b3Vec2 p ; float separation ; int originalIndex ; } b3Point2D ;
typedef enum b3Hull2DFlags { b3_hull2DKeepCollinear = 0x01 , b3_hull2DExactMerge = 0x02 , b3_hull2DIndexOrder = 0x04 , } b3Hull2DFlags ;
typedef struct b3Recording b3Recording ;
typedef struct b3RecPlayer b3RecPlayer ;
typedef struct b3RecPlayerInfo { int frameCount ; int workerCount ; float timeStep ; int subStepCount ; float lengthScale ; b3AABB bounds ; } b3RecPlayerInfo ;
typedef enum b3RecQueryType { b3_recQueryOverlapAABB , b3_recQueryOverlapShape , b3_recQueryCastRay , b3_recQueryCastShape , b3_recQueryCastRayClosest , b3_recQueryCastMover , b3_recQueryCollideMover , } b3RecQueryType ;
typedef struct b3RecQueryInfo { b3RecQueryType type ; b3QueryFilter filter ; b3AABB aabb ; b3Pos origin ; b3Vec3 translation ; int hitCount ; uint64_t key ; uint64_t id ; const char * name ; } b3RecQueryInfo ;
typedef struct b3RecQueryHit { b3ShapeId shape ; b3Pos point ; b3Vec3 normal ; float fraction ; } b3RecQueryHit ;

void b3SetAllocator(b3AllocFcn * allocFcn, b3FreeFcn * freeFcn);
int64_t b3GetByteCount(void);
void b3SetAssertFcn(b3AssertFcn * assertFcn);
void b3SetLogFcn(b3LogFcn * logFcn);
b3Version b3GetVersion(void);
bool b3IsDoublePrecision(void);
int b3GetMaxManifoldPoints(void);
bool b3IsAVX2Available(void);
b3CosSin b3ComputeCosSin(float radians);
b3Quat b3MakeQuatFromMatrix(const b3Matrix3 * m);
b3Quat b3ComputeQuatBetweenUnitVectors(b3Vec3 v1, b3Vec3 v2);
b3Matrix3 b3Steiner(float mass, b3Vec3 origin);
b3Vec3 b3PointToSegmentDistance(b3Vec3 a, b3Vec3 b, b3Vec3 q);
b3SegmentDistanceResult b3LineDistance(b3Vec3 p1, b3Vec3 d1, b3Vec3 p2, b3Vec3 d2);
b3SegmentDistanceResult b3SegmentDistance(b3Vec3 p1, b3Vec3 q1, b3Vec3 p2, b3Vec3 q2);
bool b3IsValidFloat(float a);
bool b3IsValidVec3(b3Vec3 a);
bool b3IsValidQuat(b3Quat q);
bool b3IsValidTransform(b3Transform a);
bool b3IsValidMatrix3(b3Matrix3 a);
bool b3IsValidAABB(b3AABB a);
bool b3IsBoundedAABB(b3AABB a);
bool b3IsSaneAABB(b3AABB a);
bool b3IsValidPlane(b3Plane a);
bool b3IsValidPosition(b3Pos p);
bool b3IsValidWorldTransform(b3WorldTransform t);
void b3SetLengthUnitsPerMeter(float lengthUnits);
float b3GetLengthUnitsPerMeter(void);
b3WorldDef b3DefaultWorldDef(void);
b3BodyDef b3DefaultBodyDef(void);
b3Filter b3DefaultFilter(void);
b3SurfaceMaterial b3DefaultSurfaceMaterial(void);
b3ShapeDef b3DefaultShapeDef(void);
b3DistanceJointDef b3DefaultDistanceJointDef(void);
b3MotorJointDef b3DefaultMotorJointDef(void);
b3MoverJointDef b3DefaultMoverJointDef(void);
b3PogoJointDef b3DefaultPogoJointDef(void);
b3FilterJointDef b3DefaultFilterJointDef(void);
b3ParallelJointDef b3DefaultParallelJointDef(void);
b3PrismaticJointDef b3DefaultPrismaticJointDef(void);
b3RevoluteJointDef b3DefaultRevoluteJointDef(void);
b3SphericalJointDef b3DefaultSphericalJointDef(void);
b3WeldJointDef b3DefaultWeldJointDef(void);
b3WheelJointDef b3DefaultWheelJointDef(void);
b3ExplosionDef b3DefaultExplosionDef(void);
b3QueryFilter b3DefaultQueryFilter(void);
b3HexColor b3GetGraphColor(int index);
b3DebugDraw b3DefaultDebugDraw(void);
b3DynamicTree b3DynamicTree_Create(int proxyCapacity);
void b3DynamicTree_Destroy(b3DynamicTree * tree);
int b3DynamicTree_CreateProxy(b3DynamicTree * tree, b3AABB aabb, uint64_t categoryBits, uint64_t userData);
void b3DynamicTree_DestroyProxy(b3DynamicTree * tree, int proxyId);
void b3DynamicTree_MoveProxy(b3DynamicTree * tree, int proxyId, b3AABB aabb);
void b3DynamicTree_EnlargeProxy(b3DynamicTree * tree, int proxyId, b3AABB aabb);
void b3DynamicTree_SetCategoryBits(b3DynamicTree * tree, int proxyId, uint64_t categoryBits);
uint64_t b3DynamicTree_GetCategoryBits(b3DynamicTree * tree, int proxyId);
b3TreeStats b3DynamicTree_Query(const b3DynamicTree * tree, b3AABB aabb, uint64_t maskBits, bool requireAllBits, b3TreeQueryCallbackFcn * callback, void * context);
b3TreeStats b3DynamicTree_QueryClosest(const b3DynamicTree * tree, b3Vec3 point, uint64_t maskBits, bool requireAllBits, b3TreeQueryClosestCallbackFcn * callback, void * context, float * minDistanceSqr);
b3TreeStats b3DynamicTree_RayCast(const b3DynamicTree * tree, const b3RayCastInput * input, uint64_t maskBits, bool requireAllBits, b3TreeRayCastCallbackFcn * callback, void * context);
b3TreeStats b3DynamicTree_BoxCast(const b3DynamicTree * tree, const b3BoxCastInput * input, uint64_t maskBits, bool requireAllBits, b3TreeBoxCastCallbackFcn * callback, void * context);
int b3DynamicTree_GetHeight(const b3DynamicTree * tree);
float b3DynamicTree_GetAreaRatio(const b3DynamicTree * tree);
b3AABB b3DynamicTree_GetRootBounds(const b3DynamicTree * tree);
int b3DynamicTree_GetProxyCount(const b3DynamicTree * tree);
int b3DynamicTree_Rebuild(b3DynamicTree * tree, bool fullBuild);
int b3DynamicTree_GetByteCount(const b3DynamicTree * tree);
void b3DynamicTree_Validate(const b3DynamicTree * tree);
void b3DynamicTree_ValidateNoMoved(const b3DynamicTree * tree);
void b3DynamicTree_Save(const b3DynamicTree * tree, const char * fileName);
b3DynamicTree b3DynamicTree_Load(const char * fileName, float scale);
b3HullData * b3CreateCylinder(float height, float radius, float yOffset, int sides);
b3HullData * b3CreateCone(float height, float radius1, float radius2, int slices);
b3HullData * b3CreateRock(float radius);
b3HullData * b3CreateComplexHull(float radius);
b3HullData * b3CreateHull(const b3Vec3 * points, int pointCount, int maxVertexCount);
b3HullData * b3CloneHull(const b3HullData * hull);
b3HullData * b3CloneAndTransformHull(const b3HullData * original, b3Transform transform, b3Vec3 scale);
void b3DestroyHull(b3HullData * hull);
b3BoxHull b3MakeCubeHull(float halfWidth);
b3BoxHull b3MakeBoxHull(float hx, float hy, float hz);
b3BoxHull b3MakeOffsetBoxHull(float hx, float hy, float hz, b3Vec3 offset);
b3BoxHull b3MakeTransformedBoxHull(float hx, float hy, float hz, b3Transform transform);
b3BoxHull b3MakeScaledBoxHull(b3Vec3 halfWidths, b3Transform transform, b3Vec3 postScale);
void b3ScaleBox(b3Vec3 * halfWidths, b3Transform * transform, b3Vec3 postScale, float minHalfWidth);
b3MeshData * b3CreateGridMesh(int xCount, int zCount, float cellWidth, int materialCount, bool identifyEdges);
b3MeshData * b3CreateWaveMesh(int xCount, int zCount, float cellWidth, float amplitude, float rowFrequency, float columnFrequency);
b3MeshData * b3CreateTorusMesh(int radialResolution, int tubularResolution, float radius, float thickness);
b3MeshData * b3CreateBoxMesh(b3Vec3 center, b3Vec3 extent, bool identifyEdges);
b3MeshData * b3CreateHollowBoxMesh(b3Vec3 center, b3Vec3 extent);
b3MeshData * b3CreatePlatformMesh(b3Vec3 center, float height, float topWidth, float bottomWidth);
b3MeshData * b3CreateMesh(const b3MeshDef * def, int * degenerateTriangleIndices, int degenerateCapacity);
void b3DestroyMesh(b3MeshData * mesh);
int b3GetHeight(const b3MeshData * mesh);
b3HeightFieldData * b3CreateHeightField(const b3HeightFieldDef * data);
b3HeightFieldData * b3CreateGrid(int rowCount, int columnCount, b3Vec3 scale, bool makeHoles);
b3HeightFieldData * b3CreateWave(int rowCount, int columnCount, b3Vec3 scale, float rowFrequency, float columnFrequency, bool makeHoles);
void b3DestroyHeightField(b3HeightFieldData * heightField);
void b3DumpHeightData(const b3HeightFieldDef * data, const char * fileName);
b3HeightFieldData * b3LoadHeightField(const char * fileName);
b3ChildShape b3GetCompoundChild(const b3CompoundData * compound, int childIndex);
void b3QueryCompound(const b3CompoundData * compound, b3AABB aabb, b3CompoundQueryFcn * fcn, void * context);
b3CompoundCapsule b3GetCompoundCapsule(const b3CompoundData * compound, int index);
b3CompoundHull b3GetCompoundHull(const b3CompoundData * compound, int index);
b3CompoundMesh b3GetCompoundMesh(const b3CompoundData * compound, int index);
b3CompoundSphere b3GetCompoundSphere(const b3CompoundData * compound, int index);
const b3SurfaceMaterial * b3GetCompoundMaterials(const b3CompoundData * compound);
b3CompoundData * b3CreateCompound(const b3CompoundDef * def);
void b3DestroyCompound(b3CompoundData * compound);
const b3CompoundData * b3ValidateCompound(const uint8_t * bytes, int byteCount);
b3MassData b3ComputeSphereMass(const b3Sphere * shape, float density);
b3MassData b3ComputeCapsuleMass(const b3Capsule * shape, float density);
b3MassData b3ComputeHullMass(const b3HullData * shape, float density);
b3AABB b3ComputeSphereAABB(const b3Sphere * shape, b3Transform transform);
b3AABB b3ComputeCapsuleAABB(const b3Capsule * shape, b3Transform transform);
b3AABB b3ComputeHullAABB(const b3HullData * shape, b3Transform transform);
b3AABB b3ComputeMeshAABB(const b3MeshData * shape, b3Transform transform, b3Vec3 scale);
b3AABB b3ComputeHeightFieldAABB(const b3HeightFieldData * shape, b3Transform transform);
b3AABB b3ComputeCompoundAABB(const b3CompoundData * shape, b3Transform transform);
bool b3IsValidRay(const b3RayCastInput * input);
bool b3OverlapCapsule(const b3Capsule * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapCompound(const b3CompoundData * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapHeightField(const b3HeightFieldData * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapHull(const b3HullData * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapMesh(const b3Mesh * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
bool b3OverlapSphere(const b3Sphere * shape, b3Transform shapeTransform, const b3ShapeProxy * proxy);
b3CastOutput b3RayCastSphere(const b3Sphere * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastHollowSphere(const b3Sphere * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastCapsule(const b3Capsule * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastCompound(const b3CompoundData * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastHull(const b3HullData * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastMesh(const b3Mesh * shape, const b3RayCastInput * input);
b3CastOutput b3RayCastHeightField(const b3HeightFieldData * shape, const b3RayCastInput * input);
b3CastOutput b3ShapeCastSphere(const b3Sphere * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastCapsule(const b3Capsule * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastCompound(const b3CompoundData * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastHull(const b3HullData * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastMesh(const b3Mesh * shape, const b3ShapeCastInput * input);
b3CastOutput b3ShapeCastHeightField(const b3HeightFieldData * shape, const b3ShapeCastInput * input);
void b3QueryMesh(const b3Mesh * mesh, const b3AABB bounds, b3MeshQueryFcn * fcn, void * context);
void b3QueryHeightField(const b3HeightFieldData * heightField, b3AABB bounds, b3MeshQueryFcn * fcn, void * context);
b3DistanceOutput b3ShapeDistance(const b3DistanceInput * input, b3SimplexCache * cache, b3Simplex * simplexes, int simplexCapacity);
b3CastOutput b3ShapeCast(const b3ShapeCastPairInput * input);
b3Transform b3GetSweepTransform(const b3Sweep * sweep, float time);
b3TOIOutput b3TimeOfImpact(const b3TOIInput * input);
void b3CollideSpheres(b3LocalManifold * manifold, int capacity, const b3Sphere * sphereA, const b3Sphere * sphereB, b3Transform transformBtoA);
void b3CollideCapsuleAndSphere(b3LocalManifold * manifold, int capacity, const b3Capsule * capsuleA, const b3Sphere * sphereB, b3Transform transformBtoA);
void b3CollideHullAndSphere(b3LocalManifold * manifold, int capacity, const b3HullData * hullA, const b3Sphere * sphereB, b3Transform transformBtoA, b3SimplexCache * cache);
void b3CollideCapsules(b3LocalManifold * manifold, int capacity, const b3Capsule * capsuleA, const b3Capsule * capsuleB, b3Transform transformBtoA);
void b3CollideHullAndCapsule(b3LocalManifold * manifold, int capacity, const b3HullData * hullA, const b3Capsule * capsuleB, b3Transform transformBtoA, b3SimplexCache * cache);
void b3CollideHulls(b3LocalManifold * manifold, int capacity, const b3HullData * hullA, const b3HullData * hullB, b3Transform transformBtoA, b3SATCache * cache);
void b3CollideTriangleAndCapsule(b3LocalManifold * manifold, int capacity, const b3Vec3 * triangleA, const b3Capsule * capsuleB, b3SimplexCache * cache);
void b3CollideTriangleAndHull(b3LocalManifold * manifold, int capacity, b3Vec3 v1, b3Vec3 v2, b3Vec3 v3, const b3HullData * hullB, b3SATCache * cache, bool enableSpeculative);
void b3CollideTriangleAndSphere(b3LocalManifold * manifold, int capacity, const b3Vec3 * triangleA, const b3Sphere * sphereB);
int b3CollideMeshAndHull(b3Manifold * manifolds, int capacity, const b3Mesh * mesh, const b3HullData * hull, b3Transform transformBtoA, bool enableSpeculative, bool handleGhosts);
int b3CollideMeshAndSphere(b3Manifold * manifolds, int capacity, const b3Mesh * mesh, const b3Sphere * sphere, b3Transform transformBtoA, bool enableSpeculative, bool handleGhosts);
int b3Hull2D(b3Point2D * pts, int count, b3Point2D * hull, int flags);
int b3SimplifyHull2D(b3Point2D * hull, int count, int target);
b3PlaneSolverResult b3SolvePlanes(b3Vec3 targetDelta, b3CollisionPlane * planes, int count);
b3Vec3 b3ClipVector(b3Vec3 vector, const b3CollisionPlane * planes, int count);
b3WorldId b3CreateWorld(const b3WorldDef * def);
void b3DestroyWorld(b3WorldId worldId);
int b3GetWorldCount(void);
int b3GetMaxWorldCount(void);
bool b3World_IsValid(b3WorldId id);
void b3World_Step(b3WorldId worldId, float timeStep, int subStepCount);
void b3World_Draw(b3WorldId worldId, b3DebugDraw * draw, uint64_t maskBits);
b3AABB b3World_GetBounds(b3WorldId worldId);
b3BodyEvents b3World_GetBodyEvents(b3WorldId worldId);
b3SensorEvents b3World_GetSensorEvents(b3WorldId worldId);
b3ContactEvents b3World_GetContactEvents(b3WorldId worldId);
b3JointEvents b3World_GetJointEvents(b3WorldId worldId);
b3TreeStats b3World_OverlapAABB(b3WorldId worldId, b3AABB aabb, b3QueryFilter filter, b3OverlapResultFcn * fcn, void * context);
b3TreeStats b3World_OverlapShape(b3WorldId worldId, b3Pos origin, const b3ShapeProxy * proxy, b3QueryFilter filter, b3OverlapResultFcn * fcn, void * context);
b3TreeStats b3World_CastRay(b3WorldId worldId, b3Pos origin, b3Vec3 translation, b3QueryFilter filter, b3CastResultFcn * fcn, void * context);
b3RayResult b3World_CastRayClosest(b3WorldId worldId, b3Pos origin, b3Vec3 translation, b3QueryFilter filter);
b3TreeStats b3World_CastShape(b3WorldId worldId, b3Pos origin, const b3ShapeProxy * proxy, b3Vec3 translation, b3QueryFilter filter, b3CastResultFcn * fcn, void * context);
b3TreeStats b3World_OverlapAABB_Static(b3WorldId worldId, b3AABB aabb, b3QueryFilter filter, b3OverlapResultFcn * fcn, void * context);
b3TreeStats b3World_OverlapShape_Static(b3WorldId worldId, b3Pos origin, const b3ShapeProxy * proxy, b3QueryFilter filter, b3OverlapResultFcn * fcn, void * context);
b3TreeStats b3World_CastRay_Static(b3WorldId worldId, b3Pos origin, b3Vec3 translation, b3QueryFilter filter, b3CastResultFcn * fcn, void * context);
b3TreeStats b3World_CastShape_Static(b3WorldId worldId, b3Pos origin, const b3ShapeProxy * proxy, b3Vec3 translation, b3QueryFilter filter, b3CastResultFcn * fcn, void * context);
float b3World_CastMover(b3WorldId worldId, b3Pos origin, const b3Capsule * mover, b3Vec3 translation, b3QueryFilter filter, b3MoverFilterFcn * fcn, void * context);
void b3World_CollideMover(b3WorldId worldId, b3Pos origin, const b3Capsule * mover, b3QueryFilter filter, b3PlaneResultFcn * fcn, void * context);
void b3World_EnableSleeping(b3WorldId worldId, bool flag);
bool b3World_IsSleepingEnabled(b3WorldId worldId);
void b3World_EnableContinuous(b3WorldId worldId, bool flag);
bool b3World_IsContinuousEnabled(b3WorldId worldId);
void b3World_SetRestitutionThreshold(b3WorldId worldId, float value);
float b3World_GetRestitutionThreshold(b3WorldId worldId);
void b3World_SetRestitutionIterations(b3WorldId worldId, int iterations);
int b3World_GetRestitutionIterations(b3WorldId worldId);
void b3World_EnableRestitutionPropagation(b3WorldId worldId, bool flag);
bool b3World_IsRestitutionPropagationEnabled(b3WorldId worldId);
void b3World_SetHitEventThreshold(b3WorldId worldId, float value);
float b3World_GetHitEventThreshold(b3WorldId worldId);
void b3World_SetCustomFilterCallback(b3WorldId worldId, b3CustomFilterFcn * fcn, void * context);
void b3World_SetPreSolveCallback(b3WorldId worldId, b3PreSolveFcn * fcn, void * context);
void b3World_SetGravity(b3WorldId worldId, b3Vec3 gravity);
b3Vec3 b3World_GetGravity(b3WorldId worldId);
void b3World_Explode(b3WorldId worldId, const b3ExplosionDef * explosionDef);
void b3World_SetContactTuning(b3WorldId worldId, float hertz, float dampingRatio, float contactSpeed);
void b3World_SetContactRecycleDistance(b3WorldId worldId, float recycleDistance);
float b3World_GetContactRecycleDistance(b3WorldId worldId);
void b3World_SetMaximumLinearSpeed(b3WorldId worldId, float maximumLinearSpeed);
float b3World_GetMaximumLinearSpeed(b3WorldId worldId);
void b3World_SetIsotropicInertiaTolerance(b3WorldId worldId, float tolerance);
float b3World_GetIsotropicInertiaTolerance(b3WorldId worldId);
void b3World_EnableWarmStarting(b3WorldId worldId, bool flag);
bool b3World_IsWarmStartingEnabled(b3WorldId worldId);
void b3World_EnableSSE2Fallback(b3WorldId worldId, bool flag);
int b3World_GetAwakeBodyCount(b3WorldId worldId);
b3Profile b3World_GetProfile(b3WorldId worldId);
b3Counters b3World_GetCounters(b3WorldId worldId);
b3Capacity b3World_GetMaxCapacity(b3WorldId worldId);
void b3World_SetUserData(b3WorldId worldId, void * userData);
void * b3World_GetUserData(b3WorldId worldId);
void b3World_SetFrictionCallback(b3WorldId worldId, b3FrictionCallback * callback);
void b3World_SetRestitutionCallback(b3WorldId worldId, b3RestitutionCallback * callback);
void b3World_SetWorkerCount(b3WorldId worldId, int count);
int b3World_GetWorkerCount(b3WorldId worldId);
void b3World_DumpMemoryStats(b3WorldId worldId);
void b3World_EnableSpeculative(b3WorldId worldId, bool flag);
b3Recording * b3CreateRecording(int byteCapacity);
void b3DestroyRecording(b3Recording * recording);
const uint8_t * b3Recording_GetData(const b3Recording * recording);
int b3Recording_GetSize(const b3Recording * recording);
void b3World_StartRecording(b3WorldId worldId, b3Recording * recording);
void b3World_StopRecording(b3WorldId worldId);
bool b3SaveRecordingToFile(const b3Recording * recording, const char * path);
b3Recording * b3LoadRecordingFromFile(const char * path);
bool b3ValidateReplay(const void * data, int size, int workerCount);
b3RecPlayer * b3CreatePlayer(const void * data, int size, int workerCount);
void b3DestroyPlayer(b3RecPlayer * player);
bool b3RecPlayer_StepFrame(b3RecPlayer * player);
void b3RecPlayer_SubStepFrame(b3RecPlayer * player);
void b3RecPlayer_Restart(b3RecPlayer * player);
void b3RecPlayer_SeekFrame(b3RecPlayer * player, int targetFrame);
b3WorldId b3RecPlayer_GetWorldId(const b3RecPlayer * player);
int b3RecPlayer_GetFrame(const b3RecPlayer * player);
int b3RecPlayer_GetFrameCount(const b3RecPlayer * player);
bool b3RecPlayer_IsAtEnd(const b3RecPlayer * player);
bool b3RecPlayer_IsAtPreStep(const b3RecPlayer * player);
bool b3RecPlayer_HasDiverged(const b3RecPlayer * player);
b3RecPlayerInfo b3RecPlayer_GetInfo(const b3RecPlayer * player);
int b3RecPlayer_GetDivergeFrame(const b3RecPlayer * player);
void b3RecPlayer_SetWorkerCount(b3RecPlayer * player, int count);
void b3RecPlayer_SetKeyframePolicy(b3RecPlayer * player, size_t budgetBytes, int minIntervalFrames);
size_t b3RecPlayer_GetKeyframeBudget(const b3RecPlayer * player);
int b3RecPlayer_GetKeyframeMinInterval(const b3RecPlayer * player);
int b3RecPlayer_GetKeyframeInterval(const b3RecPlayer * player);
size_t b3RecPlayer_GetKeyframeBytes(const b3RecPlayer * player);
int b3RecPlayer_GetBodyCount(const b3RecPlayer * player);
b3BodyId b3RecPlayer_GetBodyId(const b3RecPlayer * player, int index);
void b3RecPlayer_SetDebugShapeCallbacks(b3RecPlayer * player, b3CreateDebugShapeCallback * createDebugShape, b3DestroyDebugShapeCallback * destroyDebugShape, void * context);
void b3RecPlayer_DrawFrameQueries(b3RecPlayer * player, b3DebugDraw * draw, int queryIndex, int selectedIndex);
int b3RecPlayer_GetFrameQueryCount(const b3RecPlayer * player);
b3RecQueryInfo b3RecPlayer_GetFrameQuery(const b3RecPlayer * player, int index);
b3RecQueryHit b3RecPlayer_GetFrameQueryHit(const b3RecPlayer * player, int queryIndex, int hitIndex);
b3BodyId b3CreateBody(b3WorldId worldId, const b3BodyDef * def);
void b3DestroyBody(b3BodyId bodyId);
bool b3Body_IsValid(b3BodyId id);
b3BodyType b3Body_GetType(b3BodyId bodyId);
void b3Body_SetType(b3BodyId bodyId, b3BodyType type);
void b3Body_SetName(b3BodyId bodyId, const char * name);
const char * b3Body_GetName(b3BodyId bodyId);
void b3Body_SetUserData(b3BodyId bodyId, void * userData);
void * b3Body_GetUserData(b3BodyId bodyId);
b3Pos b3Body_GetPosition(b3BodyId bodyId);
b3Quat b3Body_GetRotation(b3BodyId bodyId);
b3WorldTransform b3Body_GetTransform(b3BodyId bodyId);
void b3Body_SetTransform(b3BodyId bodyId, b3Pos position, b3Quat rotation);
b3Vec3 b3Body_GetLocalPoint(b3BodyId bodyId, b3Pos worldPoint);
b3Pos b3Body_GetWorldPoint(b3BodyId bodyId, b3Vec3 localPoint);
b3Vec3 b3Body_GetLocalVector(b3BodyId bodyId, b3Vec3 worldVector);
b3Vec3 b3Body_GetWorldVector(b3BodyId bodyId, b3Vec3 localVector);
b3Vec3 b3Body_GetLinearVelocity(b3BodyId bodyId);
b3Vec3 b3Body_GetAngularVelocity(b3BodyId bodyId);
void b3Body_SetLinearVelocity(b3BodyId bodyId, b3Vec3 linearVelocity);
void b3Body_SetAngularVelocity(b3BodyId bodyId, b3Vec3 angularVelocity);
void b3Body_SetTargetTransform(b3BodyId bodyId, b3WorldTransform target, float timeStep, bool wake);
b3Vec3 b3Body_GetLocalPointVelocity(b3BodyId bodyId, b3Vec3 localPoint);
b3Vec3 b3Body_GetWorldPointVelocity(b3BodyId bodyId, b3Pos worldPoint);
void b3Body_ApplyForce(b3BodyId bodyId, b3Vec3 force, b3Pos point, bool wake);
void b3Body_ApplyForceToCenter(b3BodyId bodyId, b3Vec3 force, bool wake);
void b3Body_ApplyTorque(b3BodyId bodyId, b3Vec3 torque, bool wake);
void b3Body_ApplyLinearImpulse(b3BodyId bodyId, b3Vec3 impulse, b3Pos point, bool wake);
void b3Body_ApplyLinearImpulseToCenter(b3BodyId bodyId, b3Vec3 impulse, bool wake);
void b3Body_ApplyAngularImpulse(b3BodyId bodyId, b3Vec3 impulse, bool wake);
float b3Body_GetMass(b3BodyId bodyId);
b3Matrix3 b3Body_GetLocalRotationalInertia(b3BodyId bodyId);
float b3Body_GetInverseMass(b3BodyId bodyId);
b3Matrix3 b3Body_GetWorldInverseRotationalInertia(b3BodyId bodyId);
b3Vec3 b3Body_GetLocalCenter(b3BodyId bodyId);
b3Pos b3Body_GetWorldCenter(b3BodyId bodyId);
void b3Body_SetMassData(b3BodyId bodyId, b3MassData massData);
b3MassData b3Body_GetMassData(b3BodyId bodyId);
void b3Body_ApplyMassFromShapes(b3BodyId bodyId);
void b3Body_SetLinearDamping(b3BodyId bodyId, float linearDamping);
float b3Body_GetLinearDamping(b3BodyId bodyId);
void b3Body_SetAngularDamping(b3BodyId bodyId, float angularDamping);
float b3Body_GetAngularDamping(b3BodyId bodyId);
void b3Body_SetGravityScale(b3BodyId bodyId, float gravityScale);
float b3Body_GetGravityScale(b3BodyId bodyId);
bool b3Body_IsAwake(b3BodyId bodyId);
void b3Body_SetAwake(b3BodyId bodyId, bool awake);
void b3Body_EnableSleep(b3BodyId bodyId, bool enableSleep);
bool b3Body_IsSleepEnabled(b3BodyId bodyId);
void b3Body_SetSleepThreshold(b3BodyId bodyId, float sleepThreshold);
float b3Body_GetSleepThreshold(b3BodyId bodyId);
void b3Body_SetSafetyFactor(b3BodyId bodyId, float safetyFactor);
float b3Body_GetSafetyFactor(b3BodyId bodyId);
bool b3Body_IsEnabled(b3BodyId bodyId);
void b3Body_Disable(b3BodyId bodyId);
void b3Body_Enable(b3BodyId bodyId);
void b3Body_SetMotionLocks(b3BodyId bodyId, b3MotionLocks locks);
b3MotionLocks b3Body_GetMotionLocks(b3BodyId bodyId);
void b3Body_SetBullet(b3BodyId bodyId, bool flag);
bool b3Body_IsBullet(b3BodyId bodyId);
void b3Body_AllowFastRotation(b3BodyId bodyId, bool flag);
bool b3Body_IsFastRotationAllowed(b3BodyId bodyId);
void b3Body_EnableContactRecycling(b3BodyId bodyId, bool flag);
bool b3Body_IsContactRecyclingEnabled(b3BodyId bodyId);
void b3Body_EnableHitEvents(b3BodyId bodyId, bool flag);
b3WorldId b3Body_GetWorld(b3BodyId bodyId);
int b3Body_GetShapeCount(b3BodyId bodyId);
int b3Body_GetShapes(b3BodyId bodyId, b3ShapeId * shapeArray, int capacity);
int b3Body_GetJointCount(b3BodyId bodyId);
int b3Body_GetJoints(b3BodyId bodyId, b3JointId * jointArray, int capacity);
int b3Body_GetContactCapacity(b3BodyId bodyId);
int b3Body_GetContactData(b3BodyId bodyId, b3ContactData * contactData, int capacity);
b3AABB b3Body_ComputeAABB(b3BodyId bodyId);
float b3Body_GetMinExtent(b3BodyId bodyId);
b3Vec3 b3Body_GetMaxExtent(b3BodyId bodyId);
b3Vec3 b3Body_GetMaxExtentOrigin(b3BodyId bodyId);
float b3Body_GetClosestPoint(b3BodyId bodyId, b3Vec3 * result, b3Vec3 target);
b3BodyCastResult b3Body_CastRay(b3BodyId bodyId, b3Pos origin, b3Vec3 translation, b3QueryFilter filter, float maxFraction, b3WorldTransform bodyTransform);
b3BodyCastResult b3Body_CastShape(b3BodyId bodyId, b3Pos origin, const b3ShapeProxy * proxy, b3Vec3 translation, b3QueryFilter filter, float maxFraction, bool canEncroach, b3WorldTransform bodyTransform);
bool b3Body_OverlapShape(b3BodyId bodyId, b3Pos origin, const b3ShapeProxy * proxy, b3QueryFilter filter, b3WorldTransform bodyTransform);
int b3Body_CollideMover(b3BodyId bodyId, b3BodyPlaneResult * bodyPlanes, int planeCapacity, b3Pos origin, const b3Capsule * mover, b3QueryFilter filter, b3WorldTransform bodyTransform);
b3BodyTOIResult b3Body_TimeOfImpactMover(b3BodyId bodyId, b3Pos origin, const b3Capsule * mover, b3Vec3 moverTranslation, b3QueryFilter filter, b3WorldTransform bodyTransform1, b3WorldTransform bodyTransform2);
b3ShapeId b3CreateSphereShape(b3BodyId bodyId, const b3ShapeDef * def, const b3Sphere * sphere);
b3ShapeId b3CreateCapsuleShape(b3BodyId bodyId, const b3ShapeDef * def, const b3Capsule * capsule);
b3ShapeId b3CreateHullShape(b3BodyId bodyId, const b3ShapeDef * def, const b3HullData * hull);
b3ShapeId b3CreateTransformedHullShape(b3BodyId bodyId, const b3ShapeDef * def, const b3HullData * hull, b3Transform transform, b3Vec3 scale);
b3ShapeId b3CreateMeshShape(b3BodyId bodyId, const b3ShapeDef * def, const b3MeshData * mesh, b3Vec3 scale);
b3ShapeId b3CreateHeightFieldShape(b3BodyId bodyId, const b3ShapeDef * def, const b3HeightFieldData * heightField);
b3ShapeId b3CreateBakedCompoundShape(b3BodyId bodyId, b3ShapeDef * def, const b3CompoundData * compound);
void b3DestroyShape(b3ShapeId shapeId, bool updateBodyMass);
bool b3Shape_IsValid(b3ShapeId id);
b3ShapeType b3Shape_GetType(b3ShapeId shapeId);
b3BodyId b3Shape_GetBody(b3ShapeId shapeId);
b3WorldId b3Shape_GetWorld(b3ShapeId shapeId);
bool b3Shape_IsSensor(b3ShapeId shapeId);
void b3Shape_SetName(b3ShapeId shapeId, const char * name);
const char * b3Shape_GetName(b3ShapeId shapeId);
void b3Shape_SetUserData(b3ShapeId shapeId, void * userData);
void * b3Shape_GetUserData(b3ShapeId shapeId);
void b3Shape_SetDensity(b3ShapeId shapeId, float density, bool updateBodyMass);
float b3Shape_GetDensity(b3ShapeId shapeId);
void b3Shape_SetFriction(b3ShapeId shapeId, float friction);
float b3Shape_GetFriction(b3ShapeId shapeId);
void b3Shape_SetRestitution(b3ShapeId shapeId, float restitution);
float b3Shape_GetRestitution(b3ShapeId shapeId);
void b3Shape_SetSurfaceMaterial(b3ShapeId shapeId, b3SurfaceMaterial surfaceMaterial);
b3SurfaceMaterial b3Shape_GetSurfaceMaterial(b3ShapeId shapeId);
int b3Shape_GetMeshMaterialCount(b3ShapeId shapeId);
void b3Shape_SetMeshMaterial(b3ShapeId shapeId, b3SurfaceMaterial surfaceMaterial, int index);
b3SurfaceMaterial b3Shape_GetMeshSurfaceMaterial(b3ShapeId shapeId, int index);
b3Filter b3Shape_GetFilter(b3ShapeId shapeId);
void b3Shape_SetFilter(b3ShapeId shapeId, b3Filter filter, bool invokeContacts);
void b3Shape_EnableSensorEvents(b3ShapeId shapeId, bool flag);
bool b3Shape_AreSensorEventsEnabled(b3ShapeId shapeId);
void b3Shape_EnableContactEvents(b3ShapeId shapeId, bool flag);
bool b3Shape_AreContactEventsEnabled(b3ShapeId shapeId);
void b3Shape_EnablePreSolveEvents(b3ShapeId shapeId, bool flag);
bool b3Shape_ArePreSolveEventsEnabled(b3ShapeId shapeId);
void b3Shape_EnableHitEvents(b3ShapeId shapeId, bool flag);
bool b3Shape_AreHitEventsEnabled(b3ShapeId shapeId);
b3WorldCastOutput b3Shape_RayCast(b3ShapeId shapeId, b3Pos origin, b3Vec3 translation);
b3Sphere b3Shape_GetSphere(b3ShapeId shapeId);
b3Capsule b3Shape_GetCapsule(b3ShapeId shapeId);
const b3HullData * b3Shape_GetHull(b3ShapeId shapeId);
b3Mesh b3Shape_GetMesh(b3ShapeId shapeId);
const b3HeightFieldData * b3Shape_GetHeightField(b3ShapeId shapeId);
const b3CompoundData * b3Shape_GetCompound(b3ShapeId shapeId);
void b3Shape_SetSphere(b3ShapeId shapeId, const b3Sphere * sphere);
void b3Shape_SetCapsule(b3ShapeId shapeId, const b3Capsule * capsule);
void b3Shape_SetHull(b3ShapeId shapeId, const b3HullData * hull);
void b3Shape_SetMesh(b3ShapeId shapeId, const b3MeshData * meshData, b3Vec3 scale);
int b3Shape_GetContactCapacity(b3ShapeId shapeId);
int b3Shape_GetContactData(b3ShapeId shapeId, b3ContactData * contactData, int capacity);
int b3Shape_GetSensorCapacity(b3ShapeId shapeId);
int b3Shape_GetSensorData(b3ShapeId shapeId, b3ShapeId * visitorIds, int capacity);
b3AABB b3Shape_GetAABB(b3ShapeId shapeId);
b3MassData b3Shape_ComputeMassData(b3ShapeId shapeId);
b3Vec3 b3Shape_GetClosestPoint(b3ShapeId shapeId, b3Vec3 target);
void b3Shape_ApplyWind(b3ShapeId shapeId, b3Vec3 wind, float drag, float lift, float maxSpeed, bool wake);
void b3DestroyJoint(b3JointId jointId, bool wakeAttached);
bool b3Joint_IsValid(b3JointId id);
b3JointType b3Joint_GetType(b3JointId jointId);
b3BodyId b3Joint_GetBodyA(b3JointId jointId);
b3BodyId b3Joint_GetBodyB(b3JointId jointId);
b3WorldId b3Joint_GetWorld(b3JointId jointId);
void b3Joint_SetLocalFrameA(b3JointId jointId, b3Transform localFrame);
b3Transform b3Joint_GetLocalFrameA(b3JointId jointId);
void b3Joint_SetLocalFrameB(b3JointId jointId, b3Transform localFrame);
b3Transform b3Joint_GetLocalFrameB(b3JointId jointId);
void b3Joint_SetCollideConnected(b3JointId jointId, bool shouldCollide);
bool b3Joint_GetCollideConnected(b3JointId jointId);
void b3Joint_SetUserData(b3JointId jointId, void * userData);
void * b3Joint_GetUserData(b3JointId jointId);
void b3Joint_WakeBodies(b3JointId jointId);
bool b3Joint_IsAwake(b3JointId jointId);
b3Vec3 b3Joint_GetConstraintForce(b3JointId jointId);
b3Vec3 b3Joint_GetConstraintTorque(b3JointId jointId);
float b3Joint_GetLinearSeparation(b3JointId jointId);
float b3Joint_GetAngularSeparation(b3JointId jointId);
void b3Joint_SetConstraintTuning(b3JointId jointId, float hertz, float dampingRatio);
void b3Joint_GetConstraintTuning(b3JointId jointId, float * hertz, float * dampingRatio);
void b3Joint_SetForceThreshold(b3JointId jointId, float threshold);
float b3Joint_GetForceThreshold(b3JointId jointId);
void b3Joint_SetTorqueThreshold(b3JointId jointId, float threshold);
float b3Joint_GetTorqueThreshold(b3JointId jointId);
b3JointId b3CreateParallelJoint(b3WorldId worldId, const b3ParallelJointDef * def);
void b3ParallelJoint_SetSpringHertz(b3JointId jointId, float hertz);
void b3ParallelJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3ParallelJoint_GetSpringHertz(b3JointId jointId);
float b3ParallelJoint_GetSpringDampingRatio(b3JointId jointId);
void b3ParallelJoint_SetMaxTorque(b3JointId jointId, float force);
float b3ParallelJoint_GetMaxTorque(b3JointId jointId);
b3JointId b3CreateDistanceJoint(b3WorldId worldId, const b3DistanceJointDef * def);
void b3DistanceJoint_SetLength(b3JointId jointId, float length);
float b3DistanceJoint_GetLength(b3JointId jointId);
void b3DistanceJoint_EnableSpring(b3JointId jointId, bool enableSpring);
bool b3DistanceJoint_IsSpringEnabled(b3JointId jointId);
void b3DistanceJoint_SetSpringForceRange(b3JointId jointId, float lowerForce, float upperForce);
void b3DistanceJoint_GetSpringForceRange(b3JointId jointId, float * lowerForce, float * upperForce);
void b3DistanceJoint_SetSpringHertz(b3JointId jointId, float hertz);
void b3DistanceJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3DistanceJoint_GetSpringHertz(b3JointId jointId);
float b3DistanceJoint_GetSpringDampingRatio(b3JointId jointId);
void b3DistanceJoint_EnableLimit(b3JointId jointId, bool enableLimit);
bool b3DistanceJoint_IsLimitEnabled(b3JointId jointId);
void b3DistanceJoint_SetLengthRange(b3JointId jointId, float minLength, float maxLength);
float b3DistanceJoint_GetMinLength(b3JointId jointId);
float b3DistanceJoint_GetMaxLength(b3JointId jointId);
float b3DistanceJoint_GetCurrentLength(b3JointId jointId);
void b3DistanceJoint_EnableMotor(b3JointId jointId, bool enableMotor);
bool b3DistanceJoint_IsMotorEnabled(b3JointId jointId);
void b3DistanceJoint_SetMotorSpeed(b3JointId jointId, float motorSpeed);
float b3DistanceJoint_GetMotorSpeed(b3JointId jointId);
void b3DistanceJoint_SetMaxMotorForce(b3JointId jointId, float force);
float b3DistanceJoint_GetMaxMotorForce(b3JointId jointId);
float b3DistanceJoint_GetMotorForce(b3JointId jointId);
b3JointId b3CreateMotorJoint(b3WorldId worldId, const b3MotorJointDef * def);
void b3MotorJoint_SetLinearVelocity(b3JointId jointId, b3Vec3 velocity);
b3Vec3 b3MotorJoint_GetLinearVelocity(b3JointId jointId);
void b3MotorJoint_SetAngularVelocity(b3JointId jointId, b3Vec3 velocity);
b3Vec3 b3MotorJoint_GetAngularVelocity(b3JointId jointId);
void b3MotorJoint_SetMaxVelocityForce(b3JointId jointId, float maxForce);
float b3MotorJoint_GetMaxVelocityForce(b3JointId jointId);
void b3MotorJoint_SetMaxVelocityTorque(b3JointId jointId, float maxTorque);
float b3MotorJoint_GetMaxVelocityTorque(b3JointId jointId);
void b3MotorJoint_SetLinearHertz(b3JointId jointId, float hertz);
float b3MotorJoint_GetLinearHertz(b3JointId jointId);
void b3MotorJoint_SetLinearDampingRatio(b3JointId jointId, float damping);
float b3MotorJoint_GetLinearDampingRatio(b3JointId jointId);
void b3MotorJoint_SetAngularHertz(b3JointId jointId, float hertz);
float b3MotorJoint_GetAngularHertz(b3JointId jointId);
void b3MotorJoint_SetAngularDampingRatio(b3JointId jointId, float damping);
float b3MotorJoint_GetAngularDampingRatio(b3JointId jointId);
void b3MotorJoint_SetMaxSpringForce(b3JointId jointId, float maxForce);
float b3MotorJoint_GetMaxSpringForce(b3JointId jointId);
void b3MotorJoint_SetMaxSpringTorque(b3JointId jointId, float maxTorque);
float b3MotorJoint_GetMaxSpringTorque(b3JointId jointId);
b3JointId b3CreateMoverJoint(b3WorldId worldId, const b3MoverJointDef * def);
void b3MoverJoint_SetLinearVelocity(b3JointId jointId, b3Vec3 velocity);
b3Vec3 b3MoverJoint_GetLinearVelocity(b3JointId jointId);
void b3MoverJoint_SetMaxVelocityForce(b3JointId jointId, float maxForce);
float b3MoverJoint_GetMaxVelocityForce(b3JointId jointId);
b3JointId b3CreatePogoJoint(b3WorldId worldId, const b3PogoJointDef * def);
void b3PogoJoint_SetRestLength(b3JointId jointId, float length);
float b3PogoJoint_GetRestLength(b3JointId jointId);
void b3PogoJoint_SetSpringHertz(b3JointId jointId, float hertz);
float b3PogoJoint_GetSpringHertz(b3JointId jointId);
void b3PogoJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3PogoJoint_GetSpringDampingRatio(b3JointId jointId);
void b3PogoJoint_SetMaxTensionForce(b3JointId jointId, float force);
float b3PogoJoint_GetMaxTensionForce(b3JointId jointId);
void b3PogoJoint_SetMaxCompressionForce(b3JointId jointId, float force);
float b3PogoJoint_GetMaxCompressionForce(b3JointId jointId);
void b3PogoJoint_SetNormal(b3JointId jointId, b3Vec3 normal);
b3Vec3 b3PogoJoint_GetNormal(b3JointId jointId);
float b3PogoJoint_GetCurrentLength(b3JointId jointId);
float b3PogoJoint_GetCurrentSpeed(b3JointId jointId);
float b3PogoJoint_GetImpulse(b3JointId jointId);
b3JointId b3CreateFilterJoint(b3WorldId worldId, const b3FilterJointDef * def);
b3JointId b3CreatePrismaticJoint(b3WorldId worldId, const b3PrismaticJointDef * def);
void b3PrismaticJoint_EnableSpring(b3JointId jointId, bool enableSpring);
bool b3PrismaticJoint_IsSpringEnabled(b3JointId jointId);
void b3PrismaticJoint_SetSpringHertz(b3JointId jointId, float hertz);
float b3PrismaticJoint_GetSpringHertz(b3JointId jointId);
void b3PrismaticJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3PrismaticJoint_GetSpringDampingRatio(b3JointId jointId);
void b3PrismaticJoint_SetTargetTranslation(b3JointId jointId, float targetTranslation);
float b3PrismaticJoint_GetTargetTranslation(b3JointId jointId);
void b3PrismaticJoint_EnableLimit(b3JointId jointId, bool enableLimit);
bool b3PrismaticJoint_IsLimitEnabled(b3JointId jointId);
float b3PrismaticJoint_GetLowerLimit(b3JointId jointId);
float b3PrismaticJoint_GetUpperLimit(b3JointId jointId);
void b3PrismaticJoint_SetLimits(b3JointId jointId, float lower, float upper);
void b3PrismaticJoint_EnableMotor(b3JointId jointId, bool enableMotor);
bool b3PrismaticJoint_IsMotorEnabled(b3JointId jointId);
void b3PrismaticJoint_SetMotorSpeed(b3JointId jointId, float motorSpeed);
float b3PrismaticJoint_GetMotorSpeed(b3JointId jointId);
void b3PrismaticJoint_SetMaxMotorForce(b3JointId jointId, float force);
float b3PrismaticJoint_GetMaxMotorForce(b3JointId jointId);
float b3PrismaticJoint_GetMotorForce(b3JointId jointId);
float b3PrismaticJoint_GetTranslation(b3JointId jointId);
float b3PrismaticJoint_GetSpeed(b3JointId jointId);
b3JointId b3CreateRevoluteJoint(b3WorldId worldId, const b3RevoluteJointDef * def);
void b3RevoluteJoint_EnableSpring(b3JointId jointId, bool enableSpring);
bool b3RevoluteJoint_IsSpringEnabled(b3JointId jointId);
void b3RevoluteJoint_SetSpringHertz(b3JointId jointId, float hertz);
float b3RevoluteJoint_GetSpringHertz(b3JointId jointId);
void b3RevoluteJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3RevoluteJoint_GetSpringDampingRatio(b3JointId jointId);
void b3RevoluteJoint_SetTargetAngle(b3JointId jointId, float targetRadians);
float b3RevoluteJoint_GetTargetAngle(b3JointId jointId);
float b3RevoluteJoint_GetAngle(b3JointId jointId);
void b3RevoluteJoint_EnableLimit(b3JointId jointId, bool enableLimit);
bool b3RevoluteJoint_IsLimitEnabled(b3JointId jointId);
float b3RevoluteJoint_GetLowerLimit(b3JointId jointId);
float b3RevoluteJoint_GetUpperLimit(b3JointId jointId);
void b3RevoluteJoint_SetLimits(b3JointId jointId, float lowerLimitRadians, float upperLimitRadians);
void b3RevoluteJoint_EnableMotor(b3JointId jointId, bool enableMotor);
bool b3RevoluteJoint_IsMotorEnabled(b3JointId jointId);
void b3RevoluteJoint_SetMotorSpeed(b3JointId jointId, float motorSpeed);
float b3RevoluteJoint_GetMotorSpeed(b3JointId jointId);
float b3RevoluteJoint_GetMotorTorque(b3JointId jointId);
void b3RevoluteJoint_SetMaxMotorTorque(b3JointId jointId, float torque);
float b3RevoluteJoint_GetMaxMotorTorque(b3JointId jointId);
b3JointId b3CreateSphericalJoint(b3WorldId worldId, const b3SphericalJointDef * def);
void b3SphericalJoint_EnableConeLimit(b3JointId jointId, bool enableLimit);
bool b3SphericalJoint_IsConeLimitEnabled(b3JointId jointId);
float b3SphericalJoint_GetConeLimit(b3JointId jointId);
void b3SphericalJoint_SetConeLimit(b3JointId jointId, float angleRadians);
float b3SphericalJoint_GetConeAngle(b3JointId jointId);
void b3SphericalJoint_EnableTwistLimit(b3JointId jointId, bool enableLimit);
bool b3SphericalJoint_IsTwistLimitEnabled(b3JointId jointId);
float b3SphericalJoint_GetLowerTwistLimit(b3JointId jointId);
float b3SphericalJoint_GetUpperTwistLimit(b3JointId jointId);
void b3SphericalJoint_SetTwistLimits(b3JointId jointId, float lowerLimitRadians, float upperLimitRadians);
float b3SphericalJoint_GetTwistAngle(b3JointId jointId);
void b3SphericalJoint_EnableSpring(b3JointId jointId, bool enableSpring);
bool b3SphericalJoint_IsSpringEnabled(b3JointId jointId);
void b3SphericalJoint_SetSpringHertz(b3JointId jointId, float hertz);
float b3SphericalJoint_GetSpringHertz(b3JointId jointId);
void b3SphericalJoint_SetSpringDampingRatio(b3JointId jointId, float dampingRatio);
float b3SphericalJoint_GetSpringDampingRatio(b3JointId jointId);
void b3SphericalJoint_SetTargetRotation(b3JointId jointId, b3Quat targetRotation);
b3Quat b3SphericalJoint_GetTargetRotation(b3JointId jointId);
void b3SphericalJoint_EnableMotor(b3JointId jointId, bool enableMotor);
bool b3SphericalJoint_IsMotorEnabled(b3JointId jointId);
void b3SphericalJoint_SetMotorVelocity(b3JointId jointId, b3Vec3 motorVelocity);
b3Vec3 b3SphericalJoint_GetMotorVelocity(b3JointId jointId);
b3Vec3 b3SphericalJoint_GetMotorTorque(b3JointId jointId);
void b3SphericalJoint_SetMaxMotorTorque(b3JointId jointId, float torque);
float b3SphericalJoint_GetMaxMotorTorque(b3JointId jointId);
b3JointId b3CreateWeldJoint(b3WorldId worldId, const b3WeldJointDef * def);
void b3WeldJoint_SetLinearHertz(b3JointId jointId, float hertz);
float b3WeldJoint_GetLinearHertz(b3JointId jointId);
void b3WeldJoint_SetLinearDampingRatio(b3JointId jointId, float dampingRatio);
float b3WeldJoint_GetLinearDampingRatio(b3JointId jointId);
void b3WeldJoint_SetAngularHertz(b3JointId jointId, float hertz);
float b3WeldJoint_GetAngularHertz(b3JointId jointId);
void b3WeldJoint_SetAngularDampingRatio(b3JointId jointId, float dampingRatio);
float b3WeldJoint_GetAngularDampingRatio(b3JointId jointId);
b3JointId b3CreateWheelJoint(b3WorldId worldId, const b3WheelJointDef * def);
void b3WheelJoint_EnableSuspension(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSuspensionEnabled(b3JointId jointId);
void b3WheelJoint_SetSuspensionHertz(b3JointId jointId, float hertz);
float b3WheelJoint_GetSuspensionHertz(b3JointId jointId);
void b3WheelJoint_SetSuspensionDampingRatio(b3JointId jointId, float dampingRatio);
float b3WheelJoint_GetSuspensionDampingRatio(b3JointId jointId);
void b3WheelJoint_EnableSuspensionLimit(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSuspensionLimitEnabled(b3JointId jointId);
float b3WheelJoint_GetLowerSuspensionLimit(b3JointId jointId);
float b3WheelJoint_GetUpperSuspensionLimit(b3JointId jointId);
void b3WheelJoint_SetSuspensionLimits(b3JointId jointId, float lower, float upper);
void b3WheelJoint_EnableSpinMotor(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSpinMotorEnabled(b3JointId jointId);
void b3WheelJoint_SetSpinMotorSpeed(b3JointId jointId, float speed);
float b3WheelJoint_GetSpinMotorSpeed(b3JointId jointId);
void b3WheelJoint_SetMaxSpinTorque(b3JointId jointId, float torque);
float b3WheelJoint_GetMaxSpinTorque(b3JointId jointId);
float b3WheelJoint_GetSpinSpeed(b3JointId jointId);
float b3WheelJoint_GetSpinTorque(b3JointId jointId);
void b3WheelJoint_EnableSteering(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSteeringEnabled(b3JointId jointId);
void b3WheelJoint_SetSteeringHertz(b3JointId jointId, float hertz);
float b3WheelJoint_GetSteeringHertz(b3JointId jointId);
void b3WheelJoint_SetSteeringDampingRatio(b3JointId jointId, float dampingRatio);
float b3WheelJoint_GetSteeringDampingRatio(b3JointId jointId);
void b3WheelJoint_SetMaxSteeringTorque(b3JointId jointId, float torque);
float b3WheelJoint_GetMaxSteeringTorque(b3JointId jointId);
void b3WheelJoint_EnableSteeringLimit(b3JointId jointId, bool flag);
bool b3WheelJoint_IsSteeringLimitEnabled(b3JointId jointId);
float b3WheelJoint_GetLowerSteeringLimit(b3JointId jointId);
float b3WheelJoint_GetUpperSteeringLimit(b3JointId jointId);
void b3WheelJoint_SetSteeringLimits(b3JointId jointId, float lowerRadians, float upperRadians);
void b3WheelJoint_SetTargetSteeringAngle(b3JointId jointId, float radians);
float b3WheelJoint_GetTargetSteeringAngle(b3JointId jointId);
float b3WheelJoint_GetSteeringAngle(b3JointId jointId);
float b3WheelJoint_GetSteeringTorque(b3JointId jointId);
bool b3Contact_IsValid(b3ContactId id);
b3ContactData b3Contact_GetData(b3ContactId contactId);
]]

local M = {}
M.new = function(ctype, ...) return ffi.new(ctype, ...) end
do
    local count = ffi.new('size_t[1]')
    local records = ffi.C["SeleneBox3DGetAbiRecords"](count)
    for i = 0, tonumber(count[0]) - 1 do
        local record = records[i]
        local type_name = ffi.string(record.type_name)
        if record.field_name == nil then
            assert(ffi.sizeof(type_name) == tonumber(record.size), 'ABI sizeof mismatch: ' .. type_name)
            assert(ffi.alignof(type_name) == tonumber(record.alignment), 'ABI alignof mismatch: ' .. type_name)
        else
            local field_name = ffi.string(record.field_name)
            assert(ffi.offsetof(type_name, field_name) == tonumber(record.offset), 'ABI offsetof mismatch: ' .. type_name .. '.' .. field_name)
        end
    end
end
M["b3SetAllocator"] = ffi.C["b3SetAllocator"]
M["b3GetByteCount"] = ffi.C["b3GetByteCount"]
M["b3SetAssertFcn"] = ffi.C["b3SetAssertFcn"]
M["b3SetLogFcn"] = ffi.C["b3SetLogFcn"]
M["b3GetVersion"] = ffi.C["b3GetVersion"]
M["b3IsDoublePrecision"] = ffi.C["b3IsDoublePrecision"]
M["b3GetMaxManifoldPoints"] = ffi.C["b3GetMaxManifoldPoints"]
M["b3IsAVX2Available"] = ffi.C["b3IsAVX2Available"]
M["b3ComputeCosSin"] = ffi.C["b3ComputeCosSin"]
M["b3MakeQuatFromMatrix"] = ffi.C["b3MakeQuatFromMatrix"]
M["b3ComputeQuatBetweenUnitVectors"] = ffi.C["b3ComputeQuatBetweenUnitVectors"]
M["b3Steiner"] = ffi.C["b3Steiner"]
M["b3PointToSegmentDistance"] = ffi.C["b3PointToSegmentDistance"]
M["b3LineDistance"] = ffi.C["b3LineDistance"]
M["b3SegmentDistance"] = ffi.C["b3SegmentDistance"]
M["b3IsValidFloat"] = ffi.C["b3IsValidFloat"]
M["b3IsValidVec3"] = ffi.C["b3IsValidVec3"]
M["b3IsValidQuat"] = ffi.C["b3IsValidQuat"]
M["b3IsValidTransform"] = ffi.C["b3IsValidTransform"]
M["b3IsValidMatrix3"] = ffi.C["b3IsValidMatrix3"]
M["b3IsValidAABB"] = ffi.C["b3IsValidAABB"]
M["b3IsBoundedAABB"] = ffi.C["b3IsBoundedAABB"]
M["b3IsSaneAABB"] = ffi.C["b3IsSaneAABB"]
M["b3IsValidPlane"] = ffi.C["b3IsValidPlane"]
M["b3IsValidPosition"] = ffi.C["b3IsValidPosition"]
M["b3IsValidWorldTransform"] = ffi.C["b3IsValidWorldTransform"]
M["b3SetLengthUnitsPerMeter"] = ffi.C["b3SetLengthUnitsPerMeter"]
M["b3GetLengthUnitsPerMeter"] = ffi.C["b3GetLengthUnitsPerMeter"]
M["b3DefaultWorldDef"] = ffi.C["b3DefaultWorldDef"]
M["b3DefaultBodyDef"] = ffi.C["b3DefaultBodyDef"]
M["b3DefaultFilter"] = ffi.C["b3DefaultFilter"]
M["b3DefaultSurfaceMaterial"] = ffi.C["b3DefaultSurfaceMaterial"]
M["b3DefaultShapeDef"] = ffi.C["b3DefaultShapeDef"]
M["b3DefaultDistanceJointDef"] = ffi.C["b3DefaultDistanceJointDef"]
M["b3DefaultMotorJointDef"] = ffi.C["b3DefaultMotorJointDef"]
M["b3DefaultMoverJointDef"] = ffi.C["b3DefaultMoverJointDef"]
M["b3DefaultPogoJointDef"] = ffi.C["b3DefaultPogoJointDef"]
M["b3DefaultFilterJointDef"] = ffi.C["b3DefaultFilterJointDef"]
M["b3DefaultParallelJointDef"] = ffi.C["b3DefaultParallelJointDef"]
M["b3DefaultPrismaticJointDef"] = ffi.C["b3DefaultPrismaticJointDef"]
M["b3DefaultRevoluteJointDef"] = ffi.C["b3DefaultRevoluteJointDef"]
M["b3DefaultSphericalJointDef"] = ffi.C["b3DefaultSphericalJointDef"]
M["b3DefaultWeldJointDef"] = ffi.C["b3DefaultWeldJointDef"]
M["b3DefaultWheelJointDef"] = ffi.C["b3DefaultWheelJointDef"]
M["b3DefaultExplosionDef"] = ffi.C["b3DefaultExplosionDef"]
M["b3DefaultQueryFilter"] = ffi.C["b3DefaultQueryFilter"]
M["b3GetGraphColor"] = ffi.C["b3GetGraphColor"]
M["b3DefaultDebugDraw"] = ffi.C["b3DefaultDebugDraw"]
M["b3DynamicTree_Create"] = ffi.C["b3DynamicTree_Create"]
M["b3DynamicTree_Destroy"] = ffi.C["b3DynamicTree_Destroy"]
M["b3DynamicTree_CreateProxy"] = ffi.C["b3DynamicTree_CreateProxy"]
M["b3DynamicTree_DestroyProxy"] = ffi.C["b3DynamicTree_DestroyProxy"]
M["b3DynamicTree_MoveProxy"] = ffi.C["b3DynamicTree_MoveProxy"]
M["b3DynamicTree_EnlargeProxy"] = ffi.C["b3DynamicTree_EnlargeProxy"]
M["b3DynamicTree_SetCategoryBits"] = ffi.C["b3DynamicTree_SetCategoryBits"]
M["b3DynamicTree_GetCategoryBits"] = ffi.C["b3DynamicTree_GetCategoryBits"]
M["b3DynamicTree_Query"] = ffi.C["b3DynamicTree_Query"]
M["b3DynamicTree_QueryClosest"] = ffi.C["b3DynamicTree_QueryClosest"]
M["b3DynamicTree_RayCast"] = ffi.C["b3DynamicTree_RayCast"]
M["b3DynamicTree_BoxCast"] = ffi.C["b3DynamicTree_BoxCast"]
M["b3DynamicTree_GetHeight"] = ffi.C["b3DynamicTree_GetHeight"]
M["b3DynamicTree_GetAreaRatio"] = ffi.C["b3DynamicTree_GetAreaRatio"]
M["b3DynamicTree_GetRootBounds"] = ffi.C["b3DynamicTree_GetRootBounds"]
M["b3DynamicTree_GetProxyCount"] = ffi.C["b3DynamicTree_GetProxyCount"]
M["b3DynamicTree_Rebuild"] = ffi.C["b3DynamicTree_Rebuild"]
M["b3DynamicTree_GetByteCount"] = ffi.C["b3DynamicTree_GetByteCount"]
M["b3DynamicTree_Validate"] = ffi.C["b3DynamicTree_Validate"]
M["b3DynamicTree_ValidateNoMoved"] = ffi.C["b3DynamicTree_ValidateNoMoved"]
M["b3DynamicTree_Save"] = ffi.C["b3DynamicTree_Save"]
M["b3DynamicTree_Load"] = ffi.C["b3DynamicTree_Load"]
M["b3CreateCylinder"] = ffi.C["b3CreateCylinder"]
M["b3CreateCone"] = ffi.C["b3CreateCone"]
M["b3CreateRock"] = ffi.C["b3CreateRock"]
M["b3CreateComplexHull"] = ffi.C["b3CreateComplexHull"]
M["b3CreateHull"] = ffi.C["b3CreateHull"]
M["b3CloneHull"] = ffi.C["b3CloneHull"]
M["b3CloneAndTransformHull"] = ffi.C["b3CloneAndTransformHull"]
M["b3DestroyHull"] = ffi.C["b3DestroyHull"]
M["b3MakeCubeHull"] = ffi.C["b3MakeCubeHull"]
M["b3MakeBoxHull"] = ffi.C["b3MakeBoxHull"]
M["b3MakeOffsetBoxHull"] = ffi.C["b3MakeOffsetBoxHull"]
M["b3MakeTransformedBoxHull"] = ffi.C["b3MakeTransformedBoxHull"]
M["b3MakeScaledBoxHull"] = ffi.C["b3MakeScaledBoxHull"]
M["b3ScaleBox"] = ffi.C["b3ScaleBox"]
M["b3CreateGridMesh"] = ffi.C["b3CreateGridMesh"]
M["b3CreateWaveMesh"] = ffi.C["b3CreateWaveMesh"]
M["b3CreateTorusMesh"] = ffi.C["b3CreateTorusMesh"]
M["b3CreateBoxMesh"] = ffi.C["b3CreateBoxMesh"]
M["b3CreateHollowBoxMesh"] = ffi.C["b3CreateHollowBoxMesh"]
M["b3CreatePlatformMesh"] = ffi.C["b3CreatePlatformMesh"]
M["b3CreateMesh"] = ffi.C["b3CreateMesh"]
M["b3DestroyMesh"] = ffi.C["b3DestroyMesh"]
M["b3GetHeight"] = ffi.C["b3GetHeight"]
M["b3CreateHeightField"] = ffi.C["b3CreateHeightField"]
M["b3CreateGrid"] = ffi.C["b3CreateGrid"]
M["b3CreateWave"] = ffi.C["b3CreateWave"]
M["b3DestroyHeightField"] = ffi.C["b3DestroyHeightField"]
M["b3DumpHeightData"] = ffi.C["b3DumpHeightData"]
M["b3LoadHeightField"] = ffi.C["b3LoadHeightField"]
M["b3GetCompoundChild"] = ffi.C["b3GetCompoundChild"]
M["b3QueryCompound"] = ffi.C["b3QueryCompound"]
M["b3GetCompoundCapsule"] = ffi.C["b3GetCompoundCapsule"]
M["b3GetCompoundHull"] = ffi.C["b3GetCompoundHull"]
M["b3GetCompoundMesh"] = ffi.C["b3GetCompoundMesh"]
M["b3GetCompoundSphere"] = ffi.C["b3GetCompoundSphere"]
M["b3GetCompoundMaterials"] = ffi.C["b3GetCompoundMaterials"]
M["b3CreateCompound"] = ffi.C["b3CreateCompound"]
M["b3DestroyCompound"] = ffi.C["b3DestroyCompound"]
M["b3ValidateCompound"] = ffi.C["b3ValidateCompound"]
M["b3ComputeSphereMass"] = ffi.C["b3ComputeSphereMass"]
M["b3ComputeCapsuleMass"] = ffi.C["b3ComputeCapsuleMass"]
M["b3ComputeHullMass"] = ffi.C["b3ComputeHullMass"]
M["b3ComputeSphereAABB"] = ffi.C["b3ComputeSphereAABB"]
M["b3ComputeCapsuleAABB"] = ffi.C["b3ComputeCapsuleAABB"]
M["b3ComputeHullAABB"] = ffi.C["b3ComputeHullAABB"]
M["b3ComputeMeshAABB"] = ffi.C["b3ComputeMeshAABB"]
M["b3ComputeHeightFieldAABB"] = ffi.C["b3ComputeHeightFieldAABB"]
M["b3ComputeCompoundAABB"] = ffi.C["b3ComputeCompoundAABB"]
M["b3IsValidRay"] = ffi.C["b3IsValidRay"]
M["b3OverlapCapsule"] = ffi.C["b3OverlapCapsule"]
M["b3OverlapCompound"] = ffi.C["b3OverlapCompound"]
M["b3OverlapHeightField"] = ffi.C["b3OverlapHeightField"]
M["b3OverlapHull"] = ffi.C["b3OverlapHull"]
M["b3OverlapMesh"] = ffi.C["b3OverlapMesh"]
M["b3OverlapSphere"] = ffi.C["b3OverlapSphere"]
M["b3RayCastSphere"] = ffi.C["b3RayCastSphere"]
M["b3RayCastHollowSphere"] = ffi.C["b3RayCastHollowSphere"]
M["b3RayCastCapsule"] = ffi.C["b3RayCastCapsule"]
M["b3RayCastCompound"] = ffi.C["b3RayCastCompound"]
M["b3RayCastHull"] = ffi.C["b3RayCastHull"]
M["b3RayCastMesh"] = ffi.C["b3RayCastMesh"]
M["b3RayCastHeightField"] = ffi.C["b3RayCastHeightField"]
M["b3ShapeCastSphere"] = ffi.C["b3ShapeCastSphere"]
M["b3ShapeCastCapsule"] = ffi.C["b3ShapeCastCapsule"]
M["b3ShapeCastCompound"] = ffi.C["b3ShapeCastCompound"]
M["b3ShapeCastHull"] = ffi.C["b3ShapeCastHull"]
M["b3ShapeCastMesh"] = ffi.C["b3ShapeCastMesh"]
M["b3ShapeCastHeightField"] = ffi.C["b3ShapeCastHeightField"]
M["b3QueryMesh"] = ffi.C["b3QueryMesh"]
M["b3QueryHeightField"] = ffi.C["b3QueryHeightField"]
M["b3ShapeDistance"] = ffi.C["b3ShapeDistance"]
M["b3ShapeCast"] = ffi.C["b3ShapeCast"]
M["b3GetSweepTransform"] = ffi.C["b3GetSweepTransform"]
M["b3TimeOfImpact"] = ffi.C["b3TimeOfImpact"]
M["b3CollideSpheres"] = ffi.C["b3CollideSpheres"]
M["b3CollideCapsuleAndSphere"] = ffi.C["b3CollideCapsuleAndSphere"]
M["b3CollideHullAndSphere"] = ffi.C["b3CollideHullAndSphere"]
M["b3CollideCapsules"] = ffi.C["b3CollideCapsules"]
M["b3CollideHullAndCapsule"] = ffi.C["b3CollideHullAndCapsule"]
M["b3CollideHulls"] = ffi.C["b3CollideHulls"]
M["b3CollideTriangleAndCapsule"] = ffi.C["b3CollideTriangleAndCapsule"]
M["b3CollideTriangleAndHull"] = ffi.C["b3CollideTriangleAndHull"]
M["b3CollideTriangleAndSphere"] = ffi.C["b3CollideTriangleAndSphere"]
M["b3CollideMeshAndHull"] = ffi.C["b3CollideMeshAndHull"]
M["b3CollideMeshAndSphere"] = ffi.C["b3CollideMeshAndSphere"]
M["b3Hull2D"] = ffi.C["b3Hull2D"]
M["b3SimplifyHull2D"] = ffi.C["b3SimplifyHull2D"]
M["b3SolvePlanes"] = ffi.C["b3SolvePlanes"]
M["b3ClipVector"] = ffi.C["b3ClipVector"]
M["b3CreateWorld"] = ffi.C["b3CreateWorld"]
M["b3DestroyWorld"] = ffi.C["b3DestroyWorld"]
M["b3GetWorldCount"] = ffi.C["b3GetWorldCount"]
M["b3GetMaxWorldCount"] = ffi.C["b3GetMaxWorldCount"]
M["b3World_IsValid"] = ffi.C["b3World_IsValid"]
M["b3World_Step"] = ffi.C["b3World_Step"]
M["b3World_Draw"] = ffi.C["b3World_Draw"]
M["b3World_GetBounds"] = ffi.C["b3World_GetBounds"]
M["b3World_GetBodyEvents"] = ffi.C["b3World_GetBodyEvents"]
M["b3World_GetSensorEvents"] = ffi.C["b3World_GetSensorEvents"]
M["b3World_GetContactEvents"] = ffi.C["b3World_GetContactEvents"]
M["b3World_GetJointEvents"] = ffi.C["b3World_GetJointEvents"]
M["b3World_OverlapAABB"] = ffi.C["b3World_OverlapAABB"]
M["b3World_OverlapShape"] = ffi.C["b3World_OverlapShape"]
M["b3World_CastRay"] = ffi.C["b3World_CastRay"]
M["b3World_CastRayClosest"] = ffi.C["b3World_CastRayClosest"]
M["b3World_CastShape"] = ffi.C["b3World_CastShape"]
M["b3World_OverlapAABB_Static"] = ffi.C["b3World_OverlapAABB_Static"]
M["b3World_OverlapShape_Static"] = ffi.C["b3World_OverlapShape_Static"]
M["b3World_CastRay_Static"] = ffi.C["b3World_CastRay_Static"]
M["b3World_CastShape_Static"] = ffi.C["b3World_CastShape_Static"]
M["b3World_CastMover"] = ffi.C["b3World_CastMover"]
M["b3World_CollideMover"] = ffi.C["b3World_CollideMover"]
M["b3World_EnableSleeping"] = ffi.C["b3World_EnableSleeping"]
M["b3World_IsSleepingEnabled"] = ffi.C["b3World_IsSleepingEnabled"]
M["b3World_EnableContinuous"] = ffi.C["b3World_EnableContinuous"]
M["b3World_IsContinuousEnabled"] = ffi.C["b3World_IsContinuousEnabled"]
M["b3World_SetRestitutionThreshold"] = ffi.C["b3World_SetRestitutionThreshold"]
M["b3World_GetRestitutionThreshold"] = ffi.C["b3World_GetRestitutionThreshold"]
M["b3World_SetRestitutionIterations"] = ffi.C["b3World_SetRestitutionIterations"]
M["b3World_GetRestitutionIterations"] = ffi.C["b3World_GetRestitutionIterations"]
M["b3World_EnableRestitutionPropagation"] = ffi.C["b3World_EnableRestitutionPropagation"]
M["b3World_IsRestitutionPropagationEnabled"] = ffi.C["b3World_IsRestitutionPropagationEnabled"]
M["b3World_SetHitEventThreshold"] = ffi.C["b3World_SetHitEventThreshold"]
M["b3World_GetHitEventThreshold"] = ffi.C["b3World_GetHitEventThreshold"]
M["b3World_SetCustomFilterCallback"] = ffi.C["b3World_SetCustomFilterCallback"]
M["b3World_SetPreSolveCallback"] = ffi.C["b3World_SetPreSolveCallback"]
M["b3World_SetGravity"] = ffi.C["b3World_SetGravity"]
M["b3World_GetGravity"] = ffi.C["b3World_GetGravity"]
M["b3World_Explode"] = ffi.C["b3World_Explode"]
M["b3World_SetContactTuning"] = ffi.C["b3World_SetContactTuning"]
M["b3World_SetContactRecycleDistance"] = ffi.C["b3World_SetContactRecycleDistance"]
M["b3World_GetContactRecycleDistance"] = ffi.C["b3World_GetContactRecycleDistance"]
M["b3World_SetMaximumLinearSpeed"] = ffi.C["b3World_SetMaximumLinearSpeed"]
M["b3World_GetMaximumLinearSpeed"] = ffi.C["b3World_GetMaximumLinearSpeed"]
M["b3World_SetIsotropicInertiaTolerance"] = ffi.C["b3World_SetIsotropicInertiaTolerance"]
M["b3World_GetIsotropicInertiaTolerance"] = ffi.C["b3World_GetIsotropicInertiaTolerance"]
M["b3World_EnableWarmStarting"] = ffi.C["b3World_EnableWarmStarting"]
M["b3World_IsWarmStartingEnabled"] = ffi.C["b3World_IsWarmStartingEnabled"]
M["b3World_EnableSSE2Fallback"] = ffi.C["b3World_EnableSSE2Fallback"]
M["b3World_GetAwakeBodyCount"] = ffi.C["b3World_GetAwakeBodyCount"]
M["b3World_GetProfile"] = ffi.C["b3World_GetProfile"]
M["b3World_GetCounters"] = ffi.C["b3World_GetCounters"]
M["b3World_GetMaxCapacity"] = ffi.C["b3World_GetMaxCapacity"]
M["b3World_SetUserData"] = ffi.C["b3World_SetUserData"]
M["b3World_GetUserData"] = ffi.C["b3World_GetUserData"]
M["b3World_SetFrictionCallback"] = ffi.C["b3World_SetFrictionCallback"]
M["b3World_SetRestitutionCallback"] = ffi.C["b3World_SetRestitutionCallback"]
M["b3World_SetWorkerCount"] = ffi.C["b3World_SetWorkerCount"]
M["b3World_GetWorkerCount"] = ffi.C["b3World_GetWorkerCount"]
M["b3World_DumpMemoryStats"] = ffi.C["b3World_DumpMemoryStats"]
M["b3World_EnableSpeculative"] = ffi.C["b3World_EnableSpeculative"]
M["b3CreateRecording"] = ffi.C["b3CreateRecording"]
M["b3DestroyRecording"] = ffi.C["b3DestroyRecording"]
M["b3Recording_GetData"] = ffi.C["b3Recording_GetData"]
M["b3Recording_GetSize"] = ffi.C["b3Recording_GetSize"]
M["b3World_StartRecording"] = ffi.C["b3World_StartRecording"]
M["b3World_StopRecording"] = ffi.C["b3World_StopRecording"]
M["b3SaveRecordingToFile"] = ffi.C["b3SaveRecordingToFile"]
M["b3LoadRecordingFromFile"] = ffi.C["b3LoadRecordingFromFile"]
M["b3ValidateReplay"] = ffi.C["b3ValidateReplay"]
M["b3CreatePlayer"] = ffi.C["b3CreatePlayer"]
M["b3DestroyPlayer"] = ffi.C["b3DestroyPlayer"]
M["b3RecPlayer_StepFrame"] = ffi.C["b3RecPlayer_StepFrame"]
M["b3RecPlayer_SubStepFrame"] = ffi.C["b3RecPlayer_SubStepFrame"]
M["b3RecPlayer_Restart"] = ffi.C["b3RecPlayer_Restart"]
M["b3RecPlayer_SeekFrame"] = ffi.C["b3RecPlayer_SeekFrame"]
M["b3RecPlayer_GetWorldId"] = ffi.C["b3RecPlayer_GetWorldId"]
M["b3RecPlayer_GetFrame"] = ffi.C["b3RecPlayer_GetFrame"]
M["b3RecPlayer_GetFrameCount"] = ffi.C["b3RecPlayer_GetFrameCount"]
M["b3RecPlayer_IsAtEnd"] = ffi.C["b3RecPlayer_IsAtEnd"]
M["b3RecPlayer_IsAtPreStep"] = ffi.C["b3RecPlayer_IsAtPreStep"]
M["b3RecPlayer_HasDiverged"] = ffi.C["b3RecPlayer_HasDiverged"]
M["b3RecPlayer_GetInfo"] = ffi.C["b3RecPlayer_GetInfo"]
M["b3RecPlayer_GetDivergeFrame"] = ffi.C["b3RecPlayer_GetDivergeFrame"]
M["b3RecPlayer_SetWorkerCount"] = ffi.C["b3RecPlayer_SetWorkerCount"]
M["b3RecPlayer_SetKeyframePolicy"] = ffi.C["b3RecPlayer_SetKeyframePolicy"]
M["b3RecPlayer_GetKeyframeBudget"] = ffi.C["b3RecPlayer_GetKeyframeBudget"]
M["b3RecPlayer_GetKeyframeMinInterval"] = ffi.C["b3RecPlayer_GetKeyframeMinInterval"]
M["b3RecPlayer_GetKeyframeInterval"] = ffi.C["b3RecPlayer_GetKeyframeInterval"]
M["b3RecPlayer_GetKeyframeBytes"] = ffi.C["b3RecPlayer_GetKeyframeBytes"]
M["b3RecPlayer_GetBodyCount"] = ffi.C["b3RecPlayer_GetBodyCount"]
M["b3RecPlayer_GetBodyId"] = ffi.C["b3RecPlayer_GetBodyId"]
M["b3RecPlayer_SetDebugShapeCallbacks"] = ffi.C["b3RecPlayer_SetDebugShapeCallbacks"]
M["b3RecPlayer_DrawFrameQueries"] = ffi.C["b3RecPlayer_DrawFrameQueries"]
M["b3RecPlayer_GetFrameQueryCount"] = ffi.C["b3RecPlayer_GetFrameQueryCount"]
M["b3RecPlayer_GetFrameQuery"] = ffi.C["b3RecPlayer_GetFrameQuery"]
M["b3RecPlayer_GetFrameQueryHit"] = ffi.C["b3RecPlayer_GetFrameQueryHit"]
M["b3CreateBody"] = ffi.C["b3CreateBody"]
M["b3DestroyBody"] = ffi.C["b3DestroyBody"]
M["b3Body_IsValid"] = ffi.C["b3Body_IsValid"]
M["b3Body_GetType"] = ffi.C["b3Body_GetType"]
M["b3Body_SetType"] = ffi.C["b3Body_SetType"]
M["b3Body_SetName"] = ffi.C["b3Body_SetName"]
M["b3Body_GetName"] = ffi.C["b3Body_GetName"]
M["b3Body_SetUserData"] = ffi.C["b3Body_SetUserData"]
M["b3Body_GetUserData"] = ffi.C["b3Body_GetUserData"]
M["b3Body_GetPosition"] = ffi.C["b3Body_GetPosition"]
M["b3Body_GetRotation"] = ffi.C["b3Body_GetRotation"]
M["b3Body_GetTransform"] = ffi.C["b3Body_GetTransform"]
M["b3Body_SetTransform"] = ffi.C["b3Body_SetTransform"]
M["b3Body_GetLocalPoint"] = ffi.C["b3Body_GetLocalPoint"]
M["b3Body_GetWorldPoint"] = ffi.C["b3Body_GetWorldPoint"]
M["b3Body_GetLocalVector"] = ffi.C["b3Body_GetLocalVector"]
M["b3Body_GetWorldVector"] = ffi.C["b3Body_GetWorldVector"]
M["b3Body_GetLinearVelocity"] = ffi.C["b3Body_GetLinearVelocity"]
M["b3Body_GetAngularVelocity"] = ffi.C["b3Body_GetAngularVelocity"]
M["b3Body_SetLinearVelocity"] = ffi.C["b3Body_SetLinearVelocity"]
M["b3Body_SetAngularVelocity"] = ffi.C["b3Body_SetAngularVelocity"]
M["b3Body_SetTargetTransform"] = ffi.C["b3Body_SetTargetTransform"]
M["b3Body_GetLocalPointVelocity"] = ffi.C["b3Body_GetLocalPointVelocity"]
M["b3Body_GetWorldPointVelocity"] = ffi.C["b3Body_GetWorldPointVelocity"]
M["b3Body_ApplyForce"] = ffi.C["b3Body_ApplyForce"]
M["b3Body_ApplyForceToCenter"] = ffi.C["b3Body_ApplyForceToCenter"]
M["b3Body_ApplyTorque"] = ffi.C["b3Body_ApplyTorque"]
M["b3Body_ApplyLinearImpulse"] = ffi.C["b3Body_ApplyLinearImpulse"]
M["b3Body_ApplyLinearImpulseToCenter"] = ffi.C["b3Body_ApplyLinearImpulseToCenter"]
M["b3Body_ApplyAngularImpulse"] = ffi.C["b3Body_ApplyAngularImpulse"]
M["b3Body_GetMass"] = ffi.C["b3Body_GetMass"]
M["b3Body_GetLocalRotationalInertia"] = ffi.C["b3Body_GetLocalRotationalInertia"]
M["b3Body_GetInverseMass"] = ffi.C["b3Body_GetInverseMass"]
M["b3Body_GetWorldInverseRotationalInertia"] = ffi.C["b3Body_GetWorldInverseRotationalInertia"]
M["b3Body_GetLocalCenter"] = ffi.C["b3Body_GetLocalCenter"]
M["b3Body_GetWorldCenter"] = ffi.C["b3Body_GetWorldCenter"]
M["b3Body_SetMassData"] = ffi.C["b3Body_SetMassData"]
M["b3Body_GetMassData"] = ffi.C["b3Body_GetMassData"]
M["b3Body_ApplyMassFromShapes"] = ffi.C["b3Body_ApplyMassFromShapes"]
M["b3Body_SetLinearDamping"] = ffi.C["b3Body_SetLinearDamping"]
M["b3Body_GetLinearDamping"] = ffi.C["b3Body_GetLinearDamping"]
M["b3Body_SetAngularDamping"] = ffi.C["b3Body_SetAngularDamping"]
M["b3Body_GetAngularDamping"] = ffi.C["b3Body_GetAngularDamping"]
M["b3Body_SetGravityScale"] = ffi.C["b3Body_SetGravityScale"]
M["b3Body_GetGravityScale"] = ffi.C["b3Body_GetGravityScale"]
M["b3Body_IsAwake"] = ffi.C["b3Body_IsAwake"]
M["b3Body_SetAwake"] = ffi.C["b3Body_SetAwake"]
M["b3Body_EnableSleep"] = ffi.C["b3Body_EnableSleep"]
M["b3Body_IsSleepEnabled"] = ffi.C["b3Body_IsSleepEnabled"]
M["b3Body_SetSleepThreshold"] = ffi.C["b3Body_SetSleepThreshold"]
M["b3Body_GetSleepThreshold"] = ffi.C["b3Body_GetSleepThreshold"]
M["b3Body_SetSafetyFactor"] = ffi.C["b3Body_SetSafetyFactor"]
M["b3Body_GetSafetyFactor"] = ffi.C["b3Body_GetSafetyFactor"]
M["b3Body_IsEnabled"] = ffi.C["b3Body_IsEnabled"]
M["b3Body_Disable"] = ffi.C["b3Body_Disable"]
M["b3Body_Enable"] = ffi.C["b3Body_Enable"]
M["b3Body_SetMotionLocks"] = ffi.C["b3Body_SetMotionLocks"]
M["b3Body_GetMotionLocks"] = ffi.C["b3Body_GetMotionLocks"]
M["b3Body_SetBullet"] = ffi.C["b3Body_SetBullet"]
M["b3Body_IsBullet"] = ffi.C["b3Body_IsBullet"]
M["b3Body_AllowFastRotation"] = ffi.C["b3Body_AllowFastRotation"]
M["b3Body_IsFastRotationAllowed"] = ffi.C["b3Body_IsFastRotationAllowed"]
M["b3Body_EnableContactRecycling"] = ffi.C["b3Body_EnableContactRecycling"]
M["b3Body_IsContactRecyclingEnabled"] = ffi.C["b3Body_IsContactRecyclingEnabled"]
M["b3Body_EnableHitEvents"] = ffi.C["b3Body_EnableHitEvents"]
M["b3Body_GetWorld"] = ffi.C["b3Body_GetWorld"]
M["b3Body_GetShapeCount"] = ffi.C["b3Body_GetShapeCount"]
M["b3Body_GetShapes"] = ffi.C["b3Body_GetShapes"]
M["b3Body_GetJointCount"] = ffi.C["b3Body_GetJointCount"]
M["b3Body_GetJoints"] = ffi.C["b3Body_GetJoints"]
M["b3Body_GetContactCapacity"] = ffi.C["b3Body_GetContactCapacity"]
M["b3Body_GetContactData"] = ffi.C["b3Body_GetContactData"]
M["b3Body_ComputeAABB"] = ffi.C["b3Body_ComputeAABB"]
M["b3Body_GetMinExtent"] = ffi.C["b3Body_GetMinExtent"]
M["b3Body_GetMaxExtent"] = ffi.C["b3Body_GetMaxExtent"]
M["b3Body_GetMaxExtentOrigin"] = ffi.C["b3Body_GetMaxExtentOrigin"]
M["b3Body_GetClosestPoint"] = ffi.C["b3Body_GetClosestPoint"]
M["b3Body_CastRay"] = ffi.C["b3Body_CastRay"]
M["b3Body_CastShape"] = ffi.C["b3Body_CastShape"]
M["b3Body_OverlapShape"] = ffi.C["b3Body_OverlapShape"]
M["b3Body_CollideMover"] = ffi.C["b3Body_CollideMover"]
M["b3Body_TimeOfImpactMover"] = ffi.C["b3Body_TimeOfImpactMover"]
M["b3CreateSphereShape"] = ffi.C["b3CreateSphereShape"]
M["b3CreateCapsuleShape"] = ffi.C["b3CreateCapsuleShape"]
M["b3CreateHullShape"] = ffi.C["b3CreateHullShape"]
M["b3CreateTransformedHullShape"] = ffi.C["b3CreateTransformedHullShape"]
M["b3CreateMeshShape"] = ffi.C["b3CreateMeshShape"]
M["b3CreateHeightFieldShape"] = ffi.C["b3CreateHeightFieldShape"]
M["b3CreateBakedCompoundShape"] = ffi.C["b3CreateBakedCompoundShape"]
M["b3DestroyShape"] = ffi.C["b3DestroyShape"]
M["b3Shape_IsValid"] = ffi.C["b3Shape_IsValid"]
M["b3Shape_GetType"] = ffi.C["b3Shape_GetType"]
M["b3Shape_GetBody"] = ffi.C["b3Shape_GetBody"]
M["b3Shape_GetWorld"] = ffi.C["b3Shape_GetWorld"]
M["b3Shape_IsSensor"] = ffi.C["b3Shape_IsSensor"]
M["b3Shape_SetName"] = ffi.C["b3Shape_SetName"]
M["b3Shape_GetName"] = ffi.C["b3Shape_GetName"]
M["b3Shape_SetUserData"] = ffi.C["b3Shape_SetUserData"]
M["b3Shape_GetUserData"] = ffi.C["b3Shape_GetUserData"]
M["b3Shape_SetDensity"] = ffi.C["b3Shape_SetDensity"]
M["b3Shape_GetDensity"] = ffi.C["b3Shape_GetDensity"]
M["b3Shape_SetFriction"] = ffi.C["b3Shape_SetFriction"]
M["b3Shape_GetFriction"] = ffi.C["b3Shape_GetFriction"]
M["b3Shape_SetRestitution"] = ffi.C["b3Shape_SetRestitution"]
M["b3Shape_GetRestitution"] = ffi.C["b3Shape_GetRestitution"]
M["b3Shape_SetSurfaceMaterial"] = ffi.C["b3Shape_SetSurfaceMaterial"]
M["b3Shape_GetSurfaceMaterial"] = ffi.C["b3Shape_GetSurfaceMaterial"]
M["b3Shape_GetMeshMaterialCount"] = ffi.C["b3Shape_GetMeshMaterialCount"]
M["b3Shape_SetMeshMaterial"] = ffi.C["b3Shape_SetMeshMaterial"]
M["b3Shape_GetMeshSurfaceMaterial"] = ffi.C["b3Shape_GetMeshSurfaceMaterial"]
M["b3Shape_GetFilter"] = ffi.C["b3Shape_GetFilter"]
M["b3Shape_SetFilter"] = ffi.C["b3Shape_SetFilter"]
M["b3Shape_EnableSensorEvents"] = ffi.C["b3Shape_EnableSensorEvents"]
M["b3Shape_AreSensorEventsEnabled"] = ffi.C["b3Shape_AreSensorEventsEnabled"]
M["b3Shape_EnableContactEvents"] = ffi.C["b3Shape_EnableContactEvents"]
M["b3Shape_AreContactEventsEnabled"] = ffi.C["b3Shape_AreContactEventsEnabled"]
M["b3Shape_EnablePreSolveEvents"] = ffi.C["b3Shape_EnablePreSolveEvents"]
M["b3Shape_ArePreSolveEventsEnabled"] = ffi.C["b3Shape_ArePreSolveEventsEnabled"]
M["b3Shape_EnableHitEvents"] = ffi.C["b3Shape_EnableHitEvents"]
M["b3Shape_AreHitEventsEnabled"] = ffi.C["b3Shape_AreHitEventsEnabled"]
M["b3Shape_RayCast"] = ffi.C["b3Shape_RayCast"]
M["b3Shape_GetSphere"] = ffi.C["b3Shape_GetSphere"]
M["b3Shape_GetCapsule"] = ffi.C["b3Shape_GetCapsule"]
M["b3Shape_GetHull"] = ffi.C["b3Shape_GetHull"]
M["b3Shape_GetMesh"] = ffi.C["b3Shape_GetMesh"]
M["b3Shape_GetHeightField"] = ffi.C["b3Shape_GetHeightField"]
M["b3Shape_GetCompound"] = ffi.C["b3Shape_GetCompound"]
M["b3Shape_SetSphere"] = ffi.C["b3Shape_SetSphere"]
M["b3Shape_SetCapsule"] = ffi.C["b3Shape_SetCapsule"]
M["b3Shape_SetHull"] = ffi.C["b3Shape_SetHull"]
M["b3Shape_SetMesh"] = ffi.C["b3Shape_SetMesh"]
M["b3Shape_GetContactCapacity"] = ffi.C["b3Shape_GetContactCapacity"]
M["b3Shape_GetContactData"] = ffi.C["b3Shape_GetContactData"]
M["b3Shape_GetSensorCapacity"] = ffi.C["b3Shape_GetSensorCapacity"]
M["b3Shape_GetSensorData"] = ffi.C["b3Shape_GetSensorData"]
M["b3Shape_GetAABB"] = ffi.C["b3Shape_GetAABB"]
M["b3Shape_ComputeMassData"] = ffi.C["b3Shape_ComputeMassData"]
M["b3Shape_GetClosestPoint"] = ffi.C["b3Shape_GetClosestPoint"]
M["b3Shape_ApplyWind"] = ffi.C["b3Shape_ApplyWind"]
M["b3DestroyJoint"] = ffi.C["b3DestroyJoint"]
M["b3Joint_IsValid"] = ffi.C["b3Joint_IsValid"]
M["b3Joint_GetType"] = ffi.C["b3Joint_GetType"]
M["b3Joint_GetBodyA"] = ffi.C["b3Joint_GetBodyA"]
M["b3Joint_GetBodyB"] = ffi.C["b3Joint_GetBodyB"]
M["b3Joint_GetWorld"] = ffi.C["b3Joint_GetWorld"]
M["b3Joint_SetLocalFrameA"] = ffi.C["b3Joint_SetLocalFrameA"]
M["b3Joint_GetLocalFrameA"] = ffi.C["b3Joint_GetLocalFrameA"]
M["b3Joint_SetLocalFrameB"] = ffi.C["b3Joint_SetLocalFrameB"]
M["b3Joint_GetLocalFrameB"] = ffi.C["b3Joint_GetLocalFrameB"]
M["b3Joint_SetCollideConnected"] = ffi.C["b3Joint_SetCollideConnected"]
M["b3Joint_GetCollideConnected"] = ffi.C["b3Joint_GetCollideConnected"]
M["b3Joint_SetUserData"] = ffi.C["b3Joint_SetUserData"]
M["b3Joint_GetUserData"] = ffi.C["b3Joint_GetUserData"]
M["b3Joint_WakeBodies"] = ffi.C["b3Joint_WakeBodies"]
M["b3Joint_IsAwake"] = ffi.C["b3Joint_IsAwake"]
M["b3Joint_GetConstraintForce"] = ffi.C["b3Joint_GetConstraintForce"]
M["b3Joint_GetConstraintTorque"] = ffi.C["b3Joint_GetConstraintTorque"]
M["b3Joint_GetLinearSeparation"] = ffi.C["b3Joint_GetLinearSeparation"]
M["b3Joint_GetAngularSeparation"] = ffi.C["b3Joint_GetAngularSeparation"]
M["b3Joint_SetConstraintTuning"] = ffi.C["b3Joint_SetConstraintTuning"]
M["b3Joint_GetConstraintTuning"] = ffi.C["b3Joint_GetConstraintTuning"]
M["b3Joint_SetForceThreshold"] = ffi.C["b3Joint_SetForceThreshold"]
M["b3Joint_GetForceThreshold"] = ffi.C["b3Joint_GetForceThreshold"]
M["b3Joint_SetTorqueThreshold"] = ffi.C["b3Joint_SetTorqueThreshold"]
M["b3Joint_GetTorqueThreshold"] = ffi.C["b3Joint_GetTorqueThreshold"]
M["b3CreateParallelJoint"] = ffi.C["b3CreateParallelJoint"]
M["b3ParallelJoint_SetSpringHertz"] = ffi.C["b3ParallelJoint_SetSpringHertz"]
M["b3ParallelJoint_SetSpringDampingRatio"] = ffi.C["b3ParallelJoint_SetSpringDampingRatio"]
M["b3ParallelJoint_GetSpringHertz"] = ffi.C["b3ParallelJoint_GetSpringHertz"]
M["b3ParallelJoint_GetSpringDampingRatio"] = ffi.C["b3ParallelJoint_GetSpringDampingRatio"]
M["b3ParallelJoint_SetMaxTorque"] = ffi.C["b3ParallelJoint_SetMaxTorque"]
M["b3ParallelJoint_GetMaxTorque"] = ffi.C["b3ParallelJoint_GetMaxTorque"]
M["b3CreateDistanceJoint"] = ffi.C["b3CreateDistanceJoint"]
M["b3DistanceJoint_SetLength"] = ffi.C["b3DistanceJoint_SetLength"]
M["b3DistanceJoint_GetLength"] = ffi.C["b3DistanceJoint_GetLength"]
M["b3DistanceJoint_EnableSpring"] = ffi.C["b3DistanceJoint_EnableSpring"]
M["b3DistanceJoint_IsSpringEnabled"] = ffi.C["b3DistanceJoint_IsSpringEnabled"]
M["b3DistanceJoint_SetSpringForceRange"] = ffi.C["b3DistanceJoint_SetSpringForceRange"]
M["b3DistanceJoint_GetSpringForceRange"] = ffi.C["b3DistanceJoint_GetSpringForceRange"]
M["b3DistanceJoint_SetSpringHertz"] = ffi.C["b3DistanceJoint_SetSpringHertz"]
M["b3DistanceJoint_SetSpringDampingRatio"] = ffi.C["b3DistanceJoint_SetSpringDampingRatio"]
M["b3DistanceJoint_GetSpringHertz"] = ffi.C["b3DistanceJoint_GetSpringHertz"]
M["b3DistanceJoint_GetSpringDampingRatio"] = ffi.C["b3DistanceJoint_GetSpringDampingRatio"]
M["b3DistanceJoint_EnableLimit"] = ffi.C["b3DistanceJoint_EnableLimit"]
M["b3DistanceJoint_IsLimitEnabled"] = ffi.C["b3DistanceJoint_IsLimitEnabled"]
M["b3DistanceJoint_SetLengthRange"] = ffi.C["b3DistanceJoint_SetLengthRange"]
M["b3DistanceJoint_GetMinLength"] = ffi.C["b3DistanceJoint_GetMinLength"]
M["b3DistanceJoint_GetMaxLength"] = ffi.C["b3DistanceJoint_GetMaxLength"]
M["b3DistanceJoint_GetCurrentLength"] = ffi.C["b3DistanceJoint_GetCurrentLength"]
M["b3DistanceJoint_EnableMotor"] = ffi.C["b3DistanceJoint_EnableMotor"]
M["b3DistanceJoint_IsMotorEnabled"] = ffi.C["b3DistanceJoint_IsMotorEnabled"]
M["b3DistanceJoint_SetMotorSpeed"] = ffi.C["b3DistanceJoint_SetMotorSpeed"]
M["b3DistanceJoint_GetMotorSpeed"] = ffi.C["b3DistanceJoint_GetMotorSpeed"]
M["b3DistanceJoint_SetMaxMotorForce"] = ffi.C["b3DistanceJoint_SetMaxMotorForce"]
M["b3DistanceJoint_GetMaxMotorForce"] = ffi.C["b3DistanceJoint_GetMaxMotorForce"]
M["b3DistanceJoint_GetMotorForce"] = ffi.C["b3DistanceJoint_GetMotorForce"]
M["b3CreateMotorJoint"] = ffi.C["b3CreateMotorJoint"]
M["b3MotorJoint_SetLinearVelocity"] = ffi.C["b3MotorJoint_SetLinearVelocity"]
M["b3MotorJoint_GetLinearVelocity"] = ffi.C["b3MotorJoint_GetLinearVelocity"]
M["b3MotorJoint_SetAngularVelocity"] = ffi.C["b3MotorJoint_SetAngularVelocity"]
M["b3MotorJoint_GetAngularVelocity"] = ffi.C["b3MotorJoint_GetAngularVelocity"]
M["b3MotorJoint_SetMaxVelocityForce"] = ffi.C["b3MotorJoint_SetMaxVelocityForce"]
M["b3MotorJoint_GetMaxVelocityForce"] = ffi.C["b3MotorJoint_GetMaxVelocityForce"]
M["b3MotorJoint_SetMaxVelocityTorque"] = ffi.C["b3MotorJoint_SetMaxVelocityTorque"]
M["b3MotorJoint_GetMaxVelocityTorque"] = ffi.C["b3MotorJoint_GetMaxVelocityTorque"]
M["b3MotorJoint_SetLinearHertz"] = ffi.C["b3MotorJoint_SetLinearHertz"]
M["b3MotorJoint_GetLinearHertz"] = ffi.C["b3MotorJoint_GetLinearHertz"]
M["b3MotorJoint_SetLinearDampingRatio"] = ffi.C["b3MotorJoint_SetLinearDampingRatio"]
M["b3MotorJoint_GetLinearDampingRatio"] = ffi.C["b3MotorJoint_GetLinearDampingRatio"]
M["b3MotorJoint_SetAngularHertz"] = ffi.C["b3MotorJoint_SetAngularHertz"]
M["b3MotorJoint_GetAngularHertz"] = ffi.C["b3MotorJoint_GetAngularHertz"]
M["b3MotorJoint_SetAngularDampingRatio"] = ffi.C["b3MotorJoint_SetAngularDampingRatio"]
M["b3MotorJoint_GetAngularDampingRatio"] = ffi.C["b3MotorJoint_GetAngularDampingRatio"]
M["b3MotorJoint_SetMaxSpringForce"] = ffi.C["b3MotorJoint_SetMaxSpringForce"]
M["b3MotorJoint_GetMaxSpringForce"] = ffi.C["b3MotorJoint_GetMaxSpringForce"]
M["b3MotorJoint_SetMaxSpringTorque"] = ffi.C["b3MotorJoint_SetMaxSpringTorque"]
M["b3MotorJoint_GetMaxSpringTorque"] = ffi.C["b3MotorJoint_GetMaxSpringTorque"]
M["b3CreateMoverJoint"] = ffi.C["b3CreateMoverJoint"]
M["b3MoverJoint_SetLinearVelocity"] = ffi.C["b3MoverJoint_SetLinearVelocity"]
M["b3MoverJoint_GetLinearVelocity"] = ffi.C["b3MoverJoint_GetLinearVelocity"]
M["b3MoverJoint_SetMaxVelocityForce"] = ffi.C["b3MoverJoint_SetMaxVelocityForce"]
M["b3MoverJoint_GetMaxVelocityForce"] = ffi.C["b3MoverJoint_GetMaxVelocityForce"]
M["b3CreatePogoJoint"] = ffi.C["b3CreatePogoJoint"]
M["b3PogoJoint_SetRestLength"] = ffi.C["b3PogoJoint_SetRestLength"]
M["b3PogoJoint_GetRestLength"] = ffi.C["b3PogoJoint_GetRestLength"]
M["b3PogoJoint_SetSpringHertz"] = ffi.C["b3PogoJoint_SetSpringHertz"]
M["b3PogoJoint_GetSpringHertz"] = ffi.C["b3PogoJoint_GetSpringHertz"]
M["b3PogoJoint_SetSpringDampingRatio"] = ffi.C["b3PogoJoint_SetSpringDampingRatio"]
M["b3PogoJoint_GetSpringDampingRatio"] = ffi.C["b3PogoJoint_GetSpringDampingRatio"]
M["b3PogoJoint_SetMaxTensionForce"] = ffi.C["b3PogoJoint_SetMaxTensionForce"]
M["b3PogoJoint_GetMaxTensionForce"] = ffi.C["b3PogoJoint_GetMaxTensionForce"]
M["b3PogoJoint_SetMaxCompressionForce"] = ffi.C["b3PogoJoint_SetMaxCompressionForce"]
M["b3PogoJoint_GetMaxCompressionForce"] = ffi.C["b3PogoJoint_GetMaxCompressionForce"]
M["b3PogoJoint_SetNormal"] = ffi.C["b3PogoJoint_SetNormal"]
M["b3PogoJoint_GetNormal"] = ffi.C["b3PogoJoint_GetNormal"]
M["b3PogoJoint_GetCurrentLength"] = ffi.C["b3PogoJoint_GetCurrentLength"]
M["b3PogoJoint_GetCurrentSpeed"] = ffi.C["b3PogoJoint_GetCurrentSpeed"]
M["b3PogoJoint_GetImpulse"] = ffi.C["b3PogoJoint_GetImpulse"]
M["b3CreateFilterJoint"] = ffi.C["b3CreateFilterJoint"]
M["b3CreatePrismaticJoint"] = ffi.C["b3CreatePrismaticJoint"]
M["b3PrismaticJoint_EnableSpring"] = ffi.C["b3PrismaticJoint_EnableSpring"]
M["b3PrismaticJoint_IsSpringEnabled"] = ffi.C["b3PrismaticJoint_IsSpringEnabled"]
M["b3PrismaticJoint_SetSpringHertz"] = ffi.C["b3PrismaticJoint_SetSpringHertz"]
M["b3PrismaticJoint_GetSpringHertz"] = ffi.C["b3PrismaticJoint_GetSpringHertz"]
M["b3PrismaticJoint_SetSpringDampingRatio"] = ffi.C["b3PrismaticJoint_SetSpringDampingRatio"]
M["b3PrismaticJoint_GetSpringDampingRatio"] = ffi.C["b3PrismaticJoint_GetSpringDampingRatio"]
M["b3PrismaticJoint_SetTargetTranslation"] = ffi.C["b3PrismaticJoint_SetTargetTranslation"]
M["b3PrismaticJoint_GetTargetTranslation"] = ffi.C["b3PrismaticJoint_GetTargetTranslation"]
M["b3PrismaticJoint_EnableLimit"] = ffi.C["b3PrismaticJoint_EnableLimit"]
M["b3PrismaticJoint_IsLimitEnabled"] = ffi.C["b3PrismaticJoint_IsLimitEnabled"]
M["b3PrismaticJoint_GetLowerLimit"] = ffi.C["b3PrismaticJoint_GetLowerLimit"]
M["b3PrismaticJoint_GetUpperLimit"] = ffi.C["b3PrismaticJoint_GetUpperLimit"]
M["b3PrismaticJoint_SetLimits"] = ffi.C["b3PrismaticJoint_SetLimits"]
M["b3PrismaticJoint_EnableMotor"] = ffi.C["b3PrismaticJoint_EnableMotor"]
M["b3PrismaticJoint_IsMotorEnabled"] = ffi.C["b3PrismaticJoint_IsMotorEnabled"]
M["b3PrismaticJoint_SetMotorSpeed"] = ffi.C["b3PrismaticJoint_SetMotorSpeed"]
M["b3PrismaticJoint_GetMotorSpeed"] = ffi.C["b3PrismaticJoint_GetMotorSpeed"]
M["b3PrismaticJoint_SetMaxMotorForce"] = ffi.C["b3PrismaticJoint_SetMaxMotorForce"]
M["b3PrismaticJoint_GetMaxMotorForce"] = ffi.C["b3PrismaticJoint_GetMaxMotorForce"]
M["b3PrismaticJoint_GetMotorForce"] = ffi.C["b3PrismaticJoint_GetMotorForce"]
M["b3PrismaticJoint_GetTranslation"] = ffi.C["b3PrismaticJoint_GetTranslation"]
M["b3PrismaticJoint_GetSpeed"] = ffi.C["b3PrismaticJoint_GetSpeed"]
M["b3CreateRevoluteJoint"] = ffi.C["b3CreateRevoluteJoint"]
M["b3RevoluteJoint_EnableSpring"] = ffi.C["b3RevoluteJoint_EnableSpring"]
M["b3RevoluteJoint_IsSpringEnabled"] = ffi.C["b3RevoluteJoint_IsSpringEnabled"]
M["b3RevoluteJoint_SetSpringHertz"] = ffi.C["b3RevoluteJoint_SetSpringHertz"]
M["b3RevoluteJoint_GetSpringHertz"] = ffi.C["b3RevoluteJoint_GetSpringHertz"]
M["b3RevoluteJoint_SetSpringDampingRatio"] = ffi.C["b3RevoluteJoint_SetSpringDampingRatio"]
M["b3RevoluteJoint_GetSpringDampingRatio"] = ffi.C["b3RevoluteJoint_GetSpringDampingRatio"]
M["b3RevoluteJoint_SetTargetAngle"] = ffi.C["b3RevoluteJoint_SetTargetAngle"]
M["b3RevoluteJoint_GetTargetAngle"] = ffi.C["b3RevoluteJoint_GetTargetAngle"]
M["b3RevoluteJoint_GetAngle"] = ffi.C["b3RevoluteJoint_GetAngle"]
M["b3RevoluteJoint_EnableLimit"] = ffi.C["b3RevoluteJoint_EnableLimit"]
M["b3RevoluteJoint_IsLimitEnabled"] = ffi.C["b3RevoluteJoint_IsLimitEnabled"]
M["b3RevoluteJoint_GetLowerLimit"] = ffi.C["b3RevoluteJoint_GetLowerLimit"]
M["b3RevoluteJoint_GetUpperLimit"] = ffi.C["b3RevoluteJoint_GetUpperLimit"]
M["b3RevoluteJoint_SetLimits"] = ffi.C["b3RevoluteJoint_SetLimits"]
M["b3RevoluteJoint_EnableMotor"] = ffi.C["b3RevoluteJoint_EnableMotor"]
M["b3RevoluteJoint_IsMotorEnabled"] = ffi.C["b3RevoluteJoint_IsMotorEnabled"]
M["b3RevoluteJoint_SetMotorSpeed"] = ffi.C["b3RevoluteJoint_SetMotorSpeed"]
M["b3RevoluteJoint_GetMotorSpeed"] = ffi.C["b3RevoluteJoint_GetMotorSpeed"]
M["b3RevoluteJoint_GetMotorTorque"] = ffi.C["b3RevoluteJoint_GetMotorTorque"]
M["b3RevoluteJoint_SetMaxMotorTorque"] = ffi.C["b3RevoluteJoint_SetMaxMotorTorque"]
M["b3RevoluteJoint_GetMaxMotorTorque"] = ffi.C["b3RevoluteJoint_GetMaxMotorTorque"]
M["b3CreateSphericalJoint"] = ffi.C["b3CreateSphericalJoint"]
M["b3SphericalJoint_EnableConeLimit"] = ffi.C["b3SphericalJoint_EnableConeLimit"]
M["b3SphericalJoint_IsConeLimitEnabled"] = ffi.C["b3SphericalJoint_IsConeLimitEnabled"]
M["b3SphericalJoint_GetConeLimit"] = ffi.C["b3SphericalJoint_GetConeLimit"]
M["b3SphericalJoint_SetConeLimit"] = ffi.C["b3SphericalJoint_SetConeLimit"]
M["b3SphericalJoint_GetConeAngle"] = ffi.C["b3SphericalJoint_GetConeAngle"]
M["b3SphericalJoint_EnableTwistLimit"] = ffi.C["b3SphericalJoint_EnableTwistLimit"]
M["b3SphericalJoint_IsTwistLimitEnabled"] = ffi.C["b3SphericalJoint_IsTwistLimitEnabled"]
M["b3SphericalJoint_GetLowerTwistLimit"] = ffi.C["b3SphericalJoint_GetLowerTwistLimit"]
M["b3SphericalJoint_GetUpperTwistLimit"] = ffi.C["b3SphericalJoint_GetUpperTwistLimit"]
M["b3SphericalJoint_SetTwistLimits"] = ffi.C["b3SphericalJoint_SetTwistLimits"]
M["b3SphericalJoint_GetTwistAngle"] = ffi.C["b3SphericalJoint_GetTwistAngle"]
M["b3SphericalJoint_EnableSpring"] = ffi.C["b3SphericalJoint_EnableSpring"]
M["b3SphericalJoint_IsSpringEnabled"] = ffi.C["b3SphericalJoint_IsSpringEnabled"]
M["b3SphericalJoint_SetSpringHertz"] = ffi.C["b3SphericalJoint_SetSpringHertz"]
M["b3SphericalJoint_GetSpringHertz"] = ffi.C["b3SphericalJoint_GetSpringHertz"]
M["b3SphericalJoint_SetSpringDampingRatio"] = ffi.C["b3SphericalJoint_SetSpringDampingRatio"]
M["b3SphericalJoint_GetSpringDampingRatio"] = ffi.C["b3SphericalJoint_GetSpringDampingRatio"]
M["b3SphericalJoint_SetTargetRotation"] = ffi.C["b3SphericalJoint_SetTargetRotation"]
M["b3SphericalJoint_GetTargetRotation"] = ffi.C["b3SphericalJoint_GetTargetRotation"]
M["b3SphericalJoint_EnableMotor"] = ffi.C["b3SphericalJoint_EnableMotor"]
M["b3SphericalJoint_IsMotorEnabled"] = ffi.C["b3SphericalJoint_IsMotorEnabled"]
M["b3SphericalJoint_SetMotorVelocity"] = ffi.C["b3SphericalJoint_SetMotorVelocity"]
M["b3SphericalJoint_GetMotorVelocity"] = ffi.C["b3SphericalJoint_GetMotorVelocity"]
M["b3SphericalJoint_GetMotorTorque"] = ffi.C["b3SphericalJoint_GetMotorTorque"]
M["b3SphericalJoint_SetMaxMotorTorque"] = ffi.C["b3SphericalJoint_SetMaxMotorTorque"]
M["b3SphericalJoint_GetMaxMotorTorque"] = ffi.C["b3SphericalJoint_GetMaxMotorTorque"]
M["b3CreateWeldJoint"] = ffi.C["b3CreateWeldJoint"]
M["b3WeldJoint_SetLinearHertz"] = ffi.C["b3WeldJoint_SetLinearHertz"]
M["b3WeldJoint_GetLinearHertz"] = ffi.C["b3WeldJoint_GetLinearHertz"]
M["b3WeldJoint_SetLinearDampingRatio"] = ffi.C["b3WeldJoint_SetLinearDampingRatio"]
M["b3WeldJoint_GetLinearDampingRatio"] = ffi.C["b3WeldJoint_GetLinearDampingRatio"]
M["b3WeldJoint_SetAngularHertz"] = ffi.C["b3WeldJoint_SetAngularHertz"]
M["b3WeldJoint_GetAngularHertz"] = ffi.C["b3WeldJoint_GetAngularHertz"]
M["b3WeldJoint_SetAngularDampingRatio"] = ffi.C["b3WeldJoint_SetAngularDampingRatio"]
M["b3WeldJoint_GetAngularDampingRatio"] = ffi.C["b3WeldJoint_GetAngularDampingRatio"]
M["b3CreateWheelJoint"] = ffi.C["b3CreateWheelJoint"]
M["b3WheelJoint_EnableSuspension"] = ffi.C["b3WheelJoint_EnableSuspension"]
M["b3WheelJoint_IsSuspensionEnabled"] = ffi.C["b3WheelJoint_IsSuspensionEnabled"]
M["b3WheelJoint_SetSuspensionHertz"] = ffi.C["b3WheelJoint_SetSuspensionHertz"]
M["b3WheelJoint_GetSuspensionHertz"] = ffi.C["b3WheelJoint_GetSuspensionHertz"]
M["b3WheelJoint_SetSuspensionDampingRatio"] = ffi.C["b3WheelJoint_SetSuspensionDampingRatio"]
M["b3WheelJoint_GetSuspensionDampingRatio"] = ffi.C["b3WheelJoint_GetSuspensionDampingRatio"]
M["b3WheelJoint_EnableSuspensionLimit"] = ffi.C["b3WheelJoint_EnableSuspensionLimit"]
M["b3WheelJoint_IsSuspensionLimitEnabled"] = ffi.C["b3WheelJoint_IsSuspensionLimitEnabled"]
M["b3WheelJoint_GetLowerSuspensionLimit"] = ffi.C["b3WheelJoint_GetLowerSuspensionLimit"]
M["b3WheelJoint_GetUpperSuspensionLimit"] = ffi.C["b3WheelJoint_GetUpperSuspensionLimit"]
M["b3WheelJoint_SetSuspensionLimits"] = ffi.C["b3WheelJoint_SetSuspensionLimits"]
M["b3WheelJoint_EnableSpinMotor"] = ffi.C["b3WheelJoint_EnableSpinMotor"]
M["b3WheelJoint_IsSpinMotorEnabled"] = ffi.C["b3WheelJoint_IsSpinMotorEnabled"]
M["b3WheelJoint_SetSpinMotorSpeed"] = ffi.C["b3WheelJoint_SetSpinMotorSpeed"]
M["b3WheelJoint_GetSpinMotorSpeed"] = ffi.C["b3WheelJoint_GetSpinMotorSpeed"]
M["b3WheelJoint_SetMaxSpinTorque"] = ffi.C["b3WheelJoint_SetMaxSpinTorque"]
M["b3WheelJoint_GetMaxSpinTorque"] = ffi.C["b3WheelJoint_GetMaxSpinTorque"]
M["b3WheelJoint_GetSpinSpeed"] = ffi.C["b3WheelJoint_GetSpinSpeed"]
M["b3WheelJoint_GetSpinTorque"] = ffi.C["b3WheelJoint_GetSpinTorque"]
M["b3WheelJoint_EnableSteering"] = ffi.C["b3WheelJoint_EnableSteering"]
M["b3WheelJoint_IsSteeringEnabled"] = ffi.C["b3WheelJoint_IsSteeringEnabled"]
M["b3WheelJoint_SetSteeringHertz"] = ffi.C["b3WheelJoint_SetSteeringHertz"]
M["b3WheelJoint_GetSteeringHertz"] = ffi.C["b3WheelJoint_GetSteeringHertz"]
M["b3WheelJoint_SetSteeringDampingRatio"] = ffi.C["b3WheelJoint_SetSteeringDampingRatio"]
M["b3WheelJoint_GetSteeringDampingRatio"] = ffi.C["b3WheelJoint_GetSteeringDampingRatio"]
M["b3WheelJoint_SetMaxSteeringTorque"] = ffi.C["b3WheelJoint_SetMaxSteeringTorque"]
M["b3WheelJoint_GetMaxSteeringTorque"] = ffi.C["b3WheelJoint_GetMaxSteeringTorque"]
M["b3WheelJoint_EnableSteeringLimit"] = ffi.C["b3WheelJoint_EnableSteeringLimit"]
M["b3WheelJoint_IsSteeringLimitEnabled"] = ffi.C["b3WheelJoint_IsSteeringLimitEnabled"]
M["b3WheelJoint_GetLowerSteeringLimit"] = ffi.C["b3WheelJoint_GetLowerSteeringLimit"]
M["b3WheelJoint_GetUpperSteeringLimit"] = ffi.C["b3WheelJoint_GetUpperSteeringLimit"]
M["b3WheelJoint_SetSteeringLimits"] = ffi.C["b3WheelJoint_SetSteeringLimits"]
M["b3WheelJoint_SetTargetSteeringAngle"] = ffi.C["b3WheelJoint_SetTargetSteeringAngle"]
M["b3WheelJoint_GetTargetSteeringAngle"] = ffi.C["b3WheelJoint_GetTargetSteeringAngle"]
M["b3WheelJoint_GetSteeringAngle"] = ffi.C["b3WheelJoint_GetSteeringAngle"]
M["b3WheelJoint_GetSteeringTorque"] = ffi.C["b3WheelJoint_GetSteeringTorque"]
M["b3Contact_IsValid"] = ffi.C["b3Contact_IsValid"]
M["b3Contact_GetData"] = ffi.C["b3Contact_GetData"]
local function decode_constant(constant)
    if constant.kind == 3 then return ffi.string(constant.value.string_value) end
    if constant.kind == 2 then return constant.value.float_value end
    if constant.kind == 1 then
        local value = constant.value.unsigned_value
        if value <= 9007199254740991 then return tonumber(value) end
        return value
    end
    local value = constant.value.signed_value
    if value >= -9007199254740991 and value <= 9007199254740991 then return tonumber(value) end
    return value
end
do
    local count = ffi.new('size_t[1]')
    local records = ffi.C["SeleneBox3DGetConstants"](count)
    for i = 0, tonumber(count[0]) - 1 do
        local constant = records[i]
        M[ffi.string(constant.name)] = decode_constant(constant)
    end
end
function M.get_constant(name)
    local count = ffi.new('size_t[1]')
    local records = ffi.C["SeleneBox3DGetConstants"](count)
    for i = 0, tonumber(count[0]) - 1 do
        local constant = records[i]
        if ffi.string(constant.name) == name then return decode_constant(constant) end
    end
    return nil
end
M["b3_allConcaveEdges"] = ffi.C["b3_allConcaveEdges"]
M["b3_allFlatEdges"] = ffi.C["b3_allFlatEdges"]
M["b3_backsideAxis"] = ffi.C["b3_backsideAxis"]
M["b3_bodyTypeCount"] = ffi.C["b3_bodyTypeCount"]
M["b3_capsuleShape"] = ffi.C["b3_capsuleShape"]
M["b3_closestPointsAxis"] = ffi.C["b3_closestPointsAxis"]
M["b3_colorAliceBlue"] = ffi.C["b3_colorAliceBlue"]
M["b3_colorAntiqueWhite"] = ffi.C["b3_colorAntiqueWhite"]
M["b3_colorAqua"] = ffi.C["b3_colorAqua"]
M["b3_colorAquamarine"] = ffi.C["b3_colorAquamarine"]
M["b3_colorAzure"] = ffi.C["b3_colorAzure"]
M["b3_colorBeige"] = ffi.C["b3_colorBeige"]
M["b3_colorBisque"] = ffi.C["b3_colorBisque"]
M["b3_colorBlack"] = ffi.C["b3_colorBlack"]
M["b3_colorBlanchedAlmond"] = ffi.C["b3_colorBlanchedAlmond"]
M["b3_colorBlue"] = ffi.C["b3_colorBlue"]
M["b3_colorBlueViolet"] = ffi.C["b3_colorBlueViolet"]
M["b3_colorBox2DBlue"] = ffi.C["b3_colorBox2DBlue"]
M["b3_colorBox2DGreen"] = ffi.C["b3_colorBox2DGreen"]
M["b3_colorBox2DRed"] = ffi.C["b3_colorBox2DRed"]
M["b3_colorBox2DYellow"] = ffi.C["b3_colorBox2DYellow"]
M["b3_colorBrown"] = ffi.C["b3_colorBrown"]
M["b3_colorBurlywood"] = ffi.C["b3_colorBurlywood"]
M["b3_colorCadetBlue"] = ffi.C["b3_colorCadetBlue"]
M["b3_colorChartreuse"] = ffi.C["b3_colorChartreuse"]
M["b3_colorChocolate"] = ffi.C["b3_colorChocolate"]
M["b3_colorCoral"] = ffi.C["b3_colorCoral"]
M["b3_colorCornflowerBlue"] = ffi.C["b3_colorCornflowerBlue"]
M["b3_colorCornsilk"] = ffi.C["b3_colorCornsilk"]
M["b3_colorCrimson"] = ffi.C["b3_colorCrimson"]
M["b3_colorCyan"] = ffi.C["b3_colorCyan"]
M["b3_colorDarkBlue"] = ffi.C["b3_colorDarkBlue"]
M["b3_colorDarkCyan"] = ffi.C["b3_colorDarkCyan"]
M["b3_colorDarkGoldenRod"] = ffi.C["b3_colorDarkGoldenRod"]
M["b3_colorDarkGray"] = ffi.C["b3_colorDarkGray"]
M["b3_colorDarkGreen"] = ffi.C["b3_colorDarkGreen"]
M["b3_colorDarkKhaki"] = ffi.C["b3_colorDarkKhaki"]
M["b3_colorDarkMagenta"] = ffi.C["b3_colorDarkMagenta"]
M["b3_colorDarkOliveGreen"] = ffi.C["b3_colorDarkOliveGreen"]
M["b3_colorDarkOrange"] = ffi.C["b3_colorDarkOrange"]
M["b3_colorDarkOrchid"] = ffi.C["b3_colorDarkOrchid"]
M["b3_colorDarkRed"] = ffi.C["b3_colorDarkRed"]
M["b3_colorDarkSalmon"] = ffi.C["b3_colorDarkSalmon"]
M["b3_colorDarkSeaGreen"] = ffi.C["b3_colorDarkSeaGreen"]
M["b3_colorDarkSlateBlue"] = ffi.C["b3_colorDarkSlateBlue"]
M["b3_colorDarkSlateGray"] = ffi.C["b3_colorDarkSlateGray"]
M["b3_colorDarkTurquoise"] = ffi.C["b3_colorDarkTurquoise"]
M["b3_colorDarkViolet"] = ffi.C["b3_colorDarkViolet"]
M["b3_colorDeepPink"] = ffi.C["b3_colorDeepPink"]
M["b3_colorDeepSkyBlue"] = ffi.C["b3_colorDeepSkyBlue"]
M["b3_colorDimGray"] = ffi.C["b3_colorDimGray"]
M["b3_colorDodgerBlue"] = ffi.C["b3_colorDodgerBlue"]
M["b3_colorFireBrick"] = ffi.C["b3_colorFireBrick"]
M["b3_colorFloralWhite"] = ffi.C["b3_colorFloralWhite"]
M["b3_colorForestGreen"] = ffi.C["b3_colorForestGreen"]
M["b3_colorFuchsia"] = ffi.C["b3_colorFuchsia"]
M["b3_colorGainsboro"] = ffi.C["b3_colorGainsboro"]
M["b3_colorGhostWhite"] = ffi.C["b3_colorGhostWhite"]
M["b3_colorGold"] = ffi.C["b3_colorGold"]
M["b3_colorGoldenRod"] = ffi.C["b3_colorGoldenRod"]
M["b3_colorGray"] = ffi.C["b3_colorGray"]
M["b3_colorGreen"] = ffi.C["b3_colorGreen"]
M["b3_colorGreenYellow"] = ffi.C["b3_colorGreenYellow"]
M["b3_colorHoneyDew"] = ffi.C["b3_colorHoneyDew"]
M["b3_colorHotPink"] = ffi.C["b3_colorHotPink"]
M["b3_colorIndianRed"] = ffi.C["b3_colorIndianRed"]
M["b3_colorIndigo"] = ffi.C["b3_colorIndigo"]
M["b3_colorIvory"] = ffi.C["b3_colorIvory"]
M["b3_colorKhaki"] = ffi.C["b3_colorKhaki"]
M["b3_colorLavender"] = ffi.C["b3_colorLavender"]
M["b3_colorLavenderBlush"] = ffi.C["b3_colorLavenderBlush"]
M["b3_colorLawnGreen"] = ffi.C["b3_colorLawnGreen"]
M["b3_colorLemonChiffon"] = ffi.C["b3_colorLemonChiffon"]
M["b3_colorLightBlue"] = ffi.C["b3_colorLightBlue"]
M["b3_colorLightCoral"] = ffi.C["b3_colorLightCoral"]
M["b3_colorLightCyan"] = ffi.C["b3_colorLightCyan"]
M["b3_colorLightGoldenRodYellow"] = ffi.C["b3_colorLightGoldenRodYellow"]
M["b3_colorLightGray"] = ffi.C["b3_colorLightGray"]
M["b3_colorLightGreen"] = ffi.C["b3_colorLightGreen"]
M["b3_colorLightPink"] = ffi.C["b3_colorLightPink"]
M["b3_colorLightSalmon"] = ffi.C["b3_colorLightSalmon"]
M["b3_colorLightSeaGreen"] = ffi.C["b3_colorLightSeaGreen"]
M["b3_colorLightSkyBlue"] = ffi.C["b3_colorLightSkyBlue"]
M["b3_colorLightSlateGray"] = ffi.C["b3_colorLightSlateGray"]
M["b3_colorLightSteelBlue"] = ffi.C["b3_colorLightSteelBlue"]
M["b3_colorLightYellow"] = ffi.C["b3_colorLightYellow"]
M["b3_colorLime"] = ffi.C["b3_colorLime"]
M["b3_colorLimeGreen"] = ffi.C["b3_colorLimeGreen"]
M["b3_colorLinen"] = ffi.C["b3_colorLinen"]
M["b3_colorMagenta"] = ffi.C["b3_colorMagenta"]
M["b3_colorMaroon"] = ffi.C["b3_colorMaroon"]
M["b3_colorMediumAquaMarine"] = ffi.C["b3_colorMediumAquaMarine"]
M["b3_colorMediumBlue"] = ffi.C["b3_colorMediumBlue"]
M["b3_colorMediumOrchid"] = ffi.C["b3_colorMediumOrchid"]
M["b3_colorMediumPurple"] = ffi.C["b3_colorMediumPurple"]
M["b3_colorMediumSeaGreen"] = ffi.C["b3_colorMediumSeaGreen"]
M["b3_colorMediumSlateBlue"] = ffi.C["b3_colorMediumSlateBlue"]
M["b3_colorMediumSpringGreen"] = ffi.C["b3_colorMediumSpringGreen"]
M["b3_colorMediumTurquoise"] = ffi.C["b3_colorMediumTurquoise"]
M["b3_colorMediumVioletRed"] = ffi.C["b3_colorMediumVioletRed"]
M["b3_colorMidnightBlue"] = ffi.C["b3_colorMidnightBlue"]
M["b3_colorMintCream"] = ffi.C["b3_colorMintCream"]
M["b3_colorMistyRose"] = ffi.C["b3_colorMistyRose"]
M["b3_colorMoccasin"] = ffi.C["b3_colorMoccasin"]
M["b3_colorNavajoWhite"] = ffi.C["b3_colorNavajoWhite"]
M["b3_colorNavy"] = ffi.C["b3_colorNavy"]
M["b3_colorOldLace"] = ffi.C["b3_colorOldLace"]
M["b3_colorOlive"] = ffi.C["b3_colorOlive"]
M["b3_colorOliveDrab"] = ffi.C["b3_colorOliveDrab"]
M["b3_colorOrange"] = ffi.C["b3_colorOrange"]
M["b3_colorOrangeRed"] = ffi.C["b3_colorOrangeRed"]
M["b3_colorOrchid"] = ffi.C["b3_colorOrchid"]
M["b3_colorPaleGoldenRod"] = ffi.C["b3_colorPaleGoldenRod"]
M["b3_colorPaleGreen"] = ffi.C["b3_colorPaleGreen"]
M["b3_colorPaleTurquoise"] = ffi.C["b3_colorPaleTurquoise"]
M["b3_colorPaleVioletRed"] = ffi.C["b3_colorPaleVioletRed"]
M["b3_colorPapayaWhip"] = ffi.C["b3_colorPapayaWhip"]
M["b3_colorPeachPuff"] = ffi.C["b3_colorPeachPuff"]
M["b3_colorPeru"] = ffi.C["b3_colorPeru"]
M["b3_colorPink"] = ffi.C["b3_colorPink"]
M["b3_colorPlum"] = ffi.C["b3_colorPlum"]
M["b3_colorPowderBlue"] = ffi.C["b3_colorPowderBlue"]
M["b3_colorPurple"] = ffi.C["b3_colorPurple"]
M["b3_colorRebeccaPurple"] = ffi.C["b3_colorRebeccaPurple"]
M["b3_colorRed"] = ffi.C["b3_colorRed"]
M["b3_colorRosyBrown"] = ffi.C["b3_colorRosyBrown"]
M["b3_colorRoyalBlue"] = ffi.C["b3_colorRoyalBlue"]
M["b3_colorSaddleBrown"] = ffi.C["b3_colorSaddleBrown"]
M["b3_colorSalmon"] = ffi.C["b3_colorSalmon"]
M["b3_colorSandyBrown"] = ffi.C["b3_colorSandyBrown"]
M["b3_colorSeaGreen"] = ffi.C["b3_colorSeaGreen"]
M["b3_colorSeaShell"] = ffi.C["b3_colorSeaShell"]
M["b3_colorSienna"] = ffi.C["b3_colorSienna"]
M["b3_colorSilver"] = ffi.C["b3_colorSilver"]
M["b3_colorSkyBlue"] = ffi.C["b3_colorSkyBlue"]
M["b3_colorSlateBlue"] = ffi.C["b3_colorSlateBlue"]
M["b3_colorSlateGray"] = ffi.C["b3_colorSlateGray"]
M["b3_colorSnow"] = ffi.C["b3_colorSnow"]
M["b3_colorSpringGreen"] = ffi.C["b3_colorSpringGreen"]
M["b3_colorSteelBlue"] = ffi.C["b3_colorSteelBlue"]
M["b3_colorTan"] = ffi.C["b3_colorTan"]
M["b3_colorTeal"] = ffi.C["b3_colorTeal"]
M["b3_colorThistle"] = ffi.C["b3_colorThistle"]
M["b3_colorTomato"] = ffi.C["b3_colorTomato"]
M["b3_colorTurquoise"] = ffi.C["b3_colorTurquoise"]
M["b3_colorViolet"] = ffi.C["b3_colorViolet"]
M["b3_colorWheat"] = ffi.C["b3_colorWheat"]
M["b3_colorWhite"] = ffi.C["b3_colorWhite"]
M["b3_colorWhiteSmoke"] = ffi.C["b3_colorWhiteSmoke"]
M["b3_colorYellow"] = ffi.C["b3_colorYellow"]
M["b3_colorYellowGreen"] = ffi.C["b3_colorYellowGreen"]
M["b3_compoundShape"] = ffi.C["b3_compoundShape"]
M["b3_concaveEdge1"] = ffi.C["b3_concaveEdge1"]
M["b3_concaveEdge2"] = ffi.C["b3_concaveEdge2"]
M["b3_concaveEdge3"] = ffi.C["b3_concaveEdge3"]
M["b3_concaveVertex"] = ffi.C["b3_concaveVertex"]
M["b3_debugMaterialDead"] = ffi.C["b3_debugMaterialDead"]
M["b3_debugMaterialDefault"] = ffi.C["b3_debugMaterialDefault"]
M["b3_debugMaterialGlossy"] = ffi.C["b3_debugMaterialGlossy"]
M["b3_debugMaterialMatte"] = ffi.C["b3_debugMaterialMatte"]
M["b3_debugMaterialMetallic"] = ffi.C["b3_debugMaterialMetallic"]
M["b3_debugMaterialSoft"] = ffi.C["b3_debugMaterialSoft"]
M["b3_distanceJoint"] = ffi.C["b3_distanceJoint"]
M["b3_dynamicBody"] = ffi.C["b3_dynamicBody"]
M["b3_edgePairAxis"] = ffi.C["b3_edgePairAxis"]
M["b3_faceAxisA"] = ffi.C["b3_faceAxisA"]
M["b3_faceAxisB"] = ffi.C["b3_faceAxisB"]
M["b3_featureEdge1"] = ffi.C["b3_featureEdge1"]
M["b3_featureEdge2"] = ffi.C["b3_featureEdge2"]
M["b3_featureEdge3"] = ffi.C["b3_featureEdge3"]
M["b3_featureHullFace"] = ffi.C["b3_featureHullFace"]
M["b3_featureNone"] = ffi.C["b3_featureNone"]
M["b3_featureTriangleFace"] = ffi.C["b3_featureTriangleFace"]
M["b3_featureVertex1"] = ffi.C["b3_featureVertex1"]
M["b3_featureVertex2"] = ffi.C["b3_featureVertex2"]
M["b3_featureVertex3"] = ffi.C["b3_featureVertex3"]
M["b3_filterJoint"] = ffi.C["b3_filterJoint"]
M["b3_flatEdge1"] = ffi.C["b3_flatEdge1"]
M["b3_flatEdge2"] = ffi.C["b3_flatEdge2"]
M["b3_flatEdge3"] = ffi.C["b3_flatEdge3"]
M["b3_flatVertex"] = ffi.C["b3_flatVertex"]
M["b3_heightShape"] = ffi.C["b3_heightShape"]
M["b3_hull2DExactMerge"] = ffi.C["b3_hull2DExactMerge"]
M["b3_hull2DIndexOrder"] = ffi.C["b3_hull2DIndexOrder"]
M["b3_hull2DKeepCollinear"] = ffi.C["b3_hull2DKeepCollinear"]
M["b3_hullShape"] = ffi.C["b3_hullShape"]
M["b3_invalidAxis"] = ffi.C["b3_invalidAxis"]
M["b3_inverseConcaveEdge1"] = ffi.C["b3_inverseConcaveEdge1"]
M["b3_inverseConcaveEdge2"] = ffi.C["b3_inverseConcaveEdge2"]
M["b3_inverseConcaveEdge3"] = ffi.C["b3_inverseConcaveEdge3"]
M["b3_kinematicBody"] = ffi.C["b3_kinematicBody"]
M["b3_manualEdgePairAxis"] = ffi.C["b3_manualEdgePairAxis"]
M["b3_manualFaceAxisA"] = ffi.C["b3_manualFaceAxisA"]
M["b3_manualFaceAxisB"] = ffi.C["b3_manualFaceAxisB"]
M["b3_meshContactDeep"] = ffi.C["b3_meshContactDeep"]
M["b3_meshContactHullFace"] = ffi.C["b3_meshContactHullFace"]
M["b3_meshContactSnapped"] = ffi.C["b3_meshContactSnapped"]
M["b3_meshShape"] = ffi.C["b3_meshShape"]
M["b3_motorJoint"] = ffi.C["b3_motorJoint"]
M["b3_moverJoint"] = ffi.C["b3_moverJoint"]
M["b3_parallelJoint"] = ffi.C["b3_parallelJoint"]
M["b3_pogoJoint"] = ffi.C["b3_pogoJoint"]
M["b3_prismaticJoint"] = ffi.C["b3_prismaticJoint"]
M["b3_recQueryCastMover"] = ffi.C["b3_recQueryCastMover"]
M["b3_recQueryCastRay"] = ffi.C["b3_recQueryCastRay"]
M["b3_recQueryCastRayClosest"] = ffi.C["b3_recQueryCastRayClosest"]
M["b3_recQueryCastShape"] = ffi.C["b3_recQueryCastShape"]
M["b3_recQueryCollideMover"] = ffi.C["b3_recQueryCollideMover"]
M["b3_recQueryOverlapAABB"] = ffi.C["b3_recQueryOverlapAABB"]
M["b3_recQueryOverlapShape"] = ffi.C["b3_recQueryOverlapShape"]
M["b3_revoluteJoint"] = ffi.C["b3_revoluteJoint"]
M["b3_shapeTypeCount"] = ffi.C["b3_shapeTypeCount"]
M["b3_sphereShape"] = ffi.C["b3_sphereShape"]
M["b3_sphericalJoint"] = ffi.C["b3_sphericalJoint"]
M["b3_staticBody"] = ffi.C["b3_staticBody"]
M["b3_toiStateFailed"] = ffi.C["b3_toiStateFailed"]
M["b3_toiStateHit"] = ffi.C["b3_toiStateHit"]
M["b3_toiStateOverlapped"] = ffi.C["b3_toiStateOverlapped"]
M["b3_toiStateSeparated"] = ffi.C["b3_toiStateSeparated"]
M["b3_toiStateUnknown"] = ffi.C["b3_toiStateUnknown"]
M["b3_weldJoint"] = ffi.C["b3_weldJoint"]
M["b3_wheelJoint"] = ffi.C["b3_wheelJoint"]

return setmetatable(M, {
    __index = function(_, name)
        local ok, value = pcall(function() return ffi.C[name] end)
        if ok then return value end
        return nil
    end,
    __newindex = function() error('Library binding is read-only', 2) end,
})
