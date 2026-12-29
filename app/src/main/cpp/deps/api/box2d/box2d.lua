-- AUTO-GENERATED FILE. Do not edit manually.
-- Library: box2d
-- Binding generator: 3.1.0
local ffi = require("ffi")
require("ffi_types")

ffi.cdef[[
typedef struct SeleneBox2DFFIAbiRecord { const char *type_name; const char *field_name; size_t size; size_t alignment; size_t offset; } SeleneBox2DFFIAbiRecord;
const SeleneBox2DFFIAbiRecord *SeleneBox2DGetAbiRecords(size_t *count);
typedef struct SeleneBox2DConstantRecord { const char *name; int kind; union { int64_t signed_value; uint64_t unsigned_value; double float_value; const char *string_value; } value; } SeleneBox2DConstantRecord;
const SeleneBox2DConstantRecord *SeleneBox2DGetConstants(size_t *count);

typedef void * b2AllocCallbackFcn ( size_t size , int alignment ) ;
typedef void b2FreeCallbackFcn ( void * mem , size_t size ) ;
typedef int b2AssertCallbackFcn ( const char * condition , const char * fileName , int lineNumber ) ;
typedef void b2LogCallbackFcn ( const char * message ) ;
typedef struct b2Version { int major ; int minor ; int revision ; } b2Version ;
typedef struct b2Vec2 { float x , y ; } b2Vec2 ;
typedef struct b2CosSin { float cosine ; float sine ; } b2CosSin ;
typedef struct b2Rot { float c , s ; } b2Rot ;
typedef struct b2Transform { b2Vec2 p ; b2Rot q ; } b2Transform ;
typedef b2Vec2 b2Pos ;
typedef b2Transform b2WorldTransform ;
typedef struct b2Mat22 { b2Vec2 cx , cy ; } b2Mat22 ;
typedef struct b2AABB { b2Vec2 lowerBound ; b2Vec2 upperBound ; } b2AABB ;
typedef struct b2Plane { b2Vec2 normal ; float offset ; } b2Plane ;
typedef struct b2RayCastInput { b2Vec2 origin ; b2Vec2 translation ; float maxFraction ; } b2RayCastInput ;
typedef struct b2ShapeProxy { b2Vec2 points [ 8 ] ; int count ; float radius ; } b2ShapeProxy ;
typedef struct b2ShapeCastInput { b2ShapeProxy proxy ; b2Vec2 translation ; float maxFraction ; bool canEncroach ; } b2ShapeCastInput ;
typedef struct b2CastOutput { b2Vec2 normal ; b2Vec2 point ; float fraction ; int iterations ; bool hit ; } b2CastOutput ;
typedef b2CastOutput b2WorldCastOutput ;
typedef struct b2MassData { float mass ; b2Vec2 center ; float rotationalInertia ; } b2MassData ;
typedef struct b2Circle { b2Vec2 center ; float radius ; } b2Circle ;
typedef struct b2Capsule { b2Vec2 center1 ; b2Vec2 center2 ; float radius ; } b2Capsule ;
typedef struct b2Polygon { b2Vec2 vertices [ 8 ] ; b2Vec2 normals [ 8 ] ; b2Vec2 centroid ; float radius ; int count ; } b2Polygon ;
typedef struct b2Segment { b2Vec2 point1 ; b2Vec2 point2 ; } b2Segment ;
typedef struct b2ChainSegment { b2Vec2 ghost1 ; b2Segment segment ; b2Vec2 ghost2 ; int chainId ; } b2ChainSegment ;
typedef struct b2Hull { b2Vec2 points [ 8 ] ; int count ; } b2Hull ;
typedef enum b2ChainStatus { b2_chainStatusSuccess , b2_chainStatusCornerTouch , b2_chainStatusOverlap , } b2ChainStatus ;
typedef struct b2ChainData { b2Vec2 * points ; int count ; } b2ChainData ;
typedef struct b2ChainResult { b2ChainData * chains ; int chainCount ; b2ChainStatus status ; } b2ChainResult ;
typedef struct b2SegmentDistanceResult { b2Vec2 closest1 ; b2Vec2 closest2 ; float fraction1 ; float fraction2 ; float distanceSquared ; } b2SegmentDistanceResult ;
typedef struct b2SimplexCache { uint16_t count ; uint8_t indexA [ 3 ] ; uint8_t indexB [ 3 ] ; } b2SimplexCache ;
typedef struct b2DistanceInput { b2ShapeProxy proxyA ; b2ShapeProxy proxyB ; b2Transform transform ; bool useRadii ; } b2DistanceInput ;
typedef struct b2DistanceOutput { b2Vec2 pointA ; b2Vec2 pointB ; b2Vec2 normal ; float distance ; int iterations ; int simplexCount ; } b2DistanceOutput ;
typedef struct b2SimplexVertex { b2Vec2 wA ; b2Vec2 wB ; b2Vec2 w ; float a ; int indexA ; int indexB ; } b2SimplexVertex ;
typedef struct b2Simplex { b2SimplexVertex v1 , v2 , v3 ; int count ; } b2Simplex ;
typedef struct b2ShapeCastPairInput { b2ShapeProxy proxyA ; b2ShapeProxy proxyB ; b2Transform transform ; b2Vec2 translationB ; float maxFraction ; bool canEncroach ; } b2ShapeCastPairInput ;
typedef struct b2Sweep { b2Vec2 localCenter ; b2Vec2 c1 ; b2Vec2 c2 ; b2Rot q1 ; b2Rot q2 ; } b2Sweep ;
typedef struct b2TOIInput { b2ShapeProxy proxyA ; b2ShapeProxy proxyB ; b2Sweep sweepA ; b2Sweep sweepB ; float maxFraction ; } b2TOIInput ;
typedef enum b2TOIState { b2_toiStateUnknown , b2_toiStateFailed , b2_toiStateOverlapped , b2_toiStateHit , b2_toiStateSeparated } b2TOIState ;
typedef struct b2TOIOutput { b2TOIState state ; b2Vec2 point ; b2Vec2 normal ; float fraction ; } b2TOIOutput ;
typedef struct b2ManifoldPoint { b2Vec2 anchorA ; b2Vec2 anchorB ; float separation ; float normalImpulse ; float tangentImpulse ; float totalNormalImpulse ; float normalVelocity ; float baseSeparation ; uint16_t id ; bool persisted ; } b2ManifoldPoint ;
typedef struct b2Manifold { b2Vec2 normal ; float rollingImpulse ; b2ManifoldPoint points [ 2 ] ; int pointCount ; } b2Manifold ;
typedef struct b2LocalManifoldPoint { b2Vec2 point ; float separation ; uint16_t id ; } b2LocalManifoldPoint ;
typedef struct b2LocalManifold { b2Vec2 normal ; b2LocalManifoldPoint points [ 2 ] ; int pointCount ; } b2LocalManifold ;
typedef struct b2DynamicTree b2DynamicTree ;
typedef struct b2TreeStats { int nodeVisits ; int leafVisits ; } b2TreeStats ;
typedef bool b2TreeQueryCallbackFcn ( int proxyId , uint64_t userData , void * context ) ;
typedef float b2TreeRayCastCallbackFcn ( const b2RayCastInput * input , int proxyId , uint64_t userData , void * context ) ;
typedef struct b2BoxCastInput { b2AABB box ; b2Vec2 translation ; float maxFraction ; } b2BoxCastInput ;
typedef float b2TreeBoxCastCallbackFcn ( const b2BoxCastInput * input , int proxyId , uint64_t userData , void * context ) ;
typedef struct b2PlaneResult { b2Plane plane ; b2Vec2 point ; bool hit ; } b2PlaneResult ;
typedef struct b2CollisionPlane { b2Plane plane ; float pushLimit ; float push ; bool clipVelocity ; } b2CollisionPlane ;
typedef struct b2PlaneSolverResult { b2Vec2 delta ; int iterationCount ; } b2PlaneSolverResult ;
typedef struct b2WorldId { uint16_t index1 ; uint16_t generation ; } b2WorldId ;
typedef struct b2BodyId { int32_t index1 ; uint16_t world0 ; uint16_t generation ; } b2BodyId ;
typedef struct b2ShapeId { int32_t index1 ; uint16_t world0 ; uint16_t generation ; } b2ShapeId ;
typedef struct b2ChainId { int32_t index1 ; uint16_t world0 ; uint16_t generation ; } b2ChainId ;
typedef struct b2JointId { int32_t index1 ; uint16_t world0 ; uint16_t generation ; } b2JointId ;
typedef struct b2ContactId { int32_t index1 ; uint16_t world0 ; int16_t padding ; uint32_t generation ; } b2ContactId ;
typedef void b2TaskCallbackFcn ( void * taskContext ) ;
typedef void * b2EnqueueTaskCallbackFcn ( b2TaskCallbackFcn * task , void * taskContext , void * userContext ) ;
typedef void b2FinishTaskCallbackFcn ( void * userTask , void * userContext ) ;
typedef enum b2TaskType { b2_taskPairs , b2_taskCollide , b2_taskTreeRebuild , b2_taskIslandSplit , b2_taskSolver , b2_taskFinalize , b2_taskContinuous , b2_taskSensors , b2_taskTypeCount } b2TaskType ;
typedef struct b2Task { b2TaskCallbackFcn * fcn ; void * context ; b2TaskType type ; bool deferred ; } b2Task ;
typedef struct b2TaskBatch { const b2Task * tasks ; int count ; const b2Task * joinTasks ; int joinCount ; } b2TaskBatch ;
typedef float b2FrictionCallbackFcn ( float frictionA , uint64_t userMaterialIdA , float frictionB , uint64_t userMaterialIdB ) ;
typedef float b2RestitutionCallbackFcn ( float restitutionA , uint64_t userMaterialIdA , float restitutionB , uint64_t userMaterialIdB ) ;
typedef struct b2RayResult { b2ShapeId shapeId ; b2Pos point ; b2Vec2 normal ; float fraction ; int nodeVisits ; int leafVisits ; bool hit ; } b2RayResult ;
typedef struct b2Capacity { int staticShapeCount ; int dynamicShapeCount ; int staticBodyCount ; int dynamicBodyCount ; int contactCount ; int arenaByteCount ; } b2Capacity ;
typedef struct b2WorldDef { b2Vec2 gravity ; float restitutionThreshold ; int restitutionIterations ; bool enableRestitutionPropagation ; float hitEventThreshold ; float contactHertz ; float contactDampingRatio ; float contactSpeed ; float maximumLinearSpeed ; b2FrictionCallbackFcn * frictionCallback ; b2RestitutionCallbackFcn * restitutionCallback ; bool enableSleep ; bool enableContinuous ; int workerCount ; b2EnqueueTaskCallbackFcn * enqueueTask ; b2FinishTaskCallbackFcn * finishTask ; void * userTaskContext ; void * userData ; b2Capacity capacity ; int internalValue ; } b2WorldDef ;
typedef enum b2BodyType { b2_staticBody = 0 , b2_kinematicBody = 1 , b2_dynamicBody = 2 , b2_bodyTypeCount , } b2BodyType ;
typedef struct b2MotionLocks { bool linearX ; bool linearY ; bool angularZ ; } b2MotionLocks ;
typedef struct b2BodyDef { b2BodyType type ; b2Pos position ; b2Rot rotation ; b2Vec2 linearVelocity ; float angularVelocity ; float linearDamping ; float angularDamping ; float gravityScale ; float sleepThreshold ; float safetyFactor ; const char * name ; void * userData ; b2MotionLocks motionLocks ; bool enableSleep ; bool isAwake ; bool isBullet ; bool isEnabled ; bool allowFastRotation ; bool enableContactRecycling ; int internalValue ; } b2BodyDef ;
typedef struct b2Filter { uint64_t categoryBits ; uint64_t maskBits ; int groupIndex ; } b2Filter ;
typedef struct b2QueryFilter { uint64_t categoryBits ; uint64_t maskBits ; } b2QueryFilter ;
typedef enum b2ShapeType { b2_circleShape , b2_capsuleShape , b2_segmentShape , b2_polygonShape , b2_chainSegmentShape , b2_shapeTypeCount } b2ShapeType ;
typedef struct b2SurfaceMaterial { float friction ; float restitution ; float rollingResistance ; float tangentSpeed ; uint64_t userMaterialId ; uint32_t customColor ; } b2SurfaceMaterial ;
typedef struct b2ShapeDef { void * userData ; b2SurfaceMaterial material ; float density ; b2Filter filter ; bool enableCustomFiltering ; bool isSensor ; bool enableSensorEvents ; bool enableContactEvents ; bool enableHitEvents ; bool enablePreSolveEvents ; bool invokeContactCreation ; bool updateBodyMass ; int internalValue ; } b2ShapeDef ;
typedef struct b2ChainDef { void * userData ; const b2Vec2 * points ; int pointCount ; b2Vec2 ghost1 ; b2Vec2 ghost2 ; const b2SurfaceMaterial * materials ; int materialCount ; b2Filter filter ; bool isLoop ; bool enableSensorEvents ; int internalValue ; } b2ChainDef ;
typedef struct b2Profile { float step ; float pairs ; float collide ; float solve ; float solverSetup ; float constraints ; float prepareConstraints ; float integrateVelocities ; float warmStart ; float solveImpulses ; float integratePositions ; float relaxImpulses ; float restitution ; float storeImpulses ; float splitIslands ; float transforms ; float sensorHits ; float jointEvents ; float hitEvents ; float refit ; float bullets ; float sleepIslands ; float sensors ; } b2Profile ;
typedef struct b2Counters { size_t byteCount ; int bodyCount ; int shapeCount ; int contactCount ; int jointCount ; int islandCount ; int stackUsed ; int staticTreeHeight ; int treeHeight ; int taskCount ; int enqueueCount ; int colorCounts [ 24 ] ; int awakeContactCount ; int recycledContactCount ; } b2Counters ;
typedef enum b2JointType { b2_distanceJoint , b2_filterJoint , b2_motorJoint , b2_moverJoint , b2_pogoJoint , b2_prismaticJoint , b2_revoluteJoint , b2_weldJoint , b2_wheelJoint , } b2JointType ;
typedef struct b2JointDef { void * userData ; b2BodyId bodyIdA ; b2BodyId bodyIdB ; b2Transform localFrameA ; b2Transform localFrameB ; float forceThreshold ; float torqueThreshold ; float constraintHertz ; float constraintDampingRatio ; float drawScale ; bool collideConnected ; } b2JointDef ;
typedef struct b2DistanceJointDef { b2JointDef base ; float length ; bool enableSpring ; float lowerSpringForce ; float upperSpringForce ; float hertz ; float dampingRatio ; bool enableLimit ; float minLength ; float maxLength ; bool enableMotor ; float maxMotorForce ; float motorSpeed ; int internalValue ; } b2DistanceJointDef ;
typedef struct b2FilterJointDef { b2JointDef base ; int internalValue ; } b2FilterJointDef ;
typedef struct b2MotorJointDef { b2JointDef base ; b2Vec2 linearVelocity ; float maxVelocityForce ; float angularVelocity ; float maxVelocityTorque ; float linearHertz ; float linearDampingRatio ; float maxSpringForce ; float angularHertz ; float angularDampingRatio ; float maxSpringTorque ; int internalValue ; } b2MotorJointDef ;
typedef struct b2MoverJointDef { b2JointDef base ; b2Vec2 linearVelocity ; b2Vec2 maxVelocityForce ; int internalValue ; } b2MoverJointDef ;
typedef struct b2PogoJointDef { b2JointDef base ; b2Vec2 normal ; float hertz ; float dampingRatio ; float restLength ; float maxTensionForce ; float maxCompressionForce ; float impulse ; float velocity ; int internalValue ; } b2PogoJointDef ;
typedef struct b2PrismaticJointDef { b2JointDef base ; bool enableSpring ; float hertz ; float dampingRatio ; float targetTranslation ; bool enableLimit ; float lowerTranslation ; float upperTranslation ; bool enableMotor ; float maxMotorForce ; float motorSpeed ; int internalValue ; } b2PrismaticJointDef ;
typedef struct b2RevoluteJointDef { b2JointDef base ; float targetAngle ; bool enableSpring ; float hertz ; float dampingRatio ; bool enableLimit ; float lowerAngle ; float upperAngle ; bool enableMotor ; float maxMotorTorque ; float motorSpeed ; int internalValue ; } b2RevoluteJointDef ;
typedef struct b2WeldJointDef { b2JointDef base ; float linearHertz ; float angularHertz ; float linearDampingRatio ; float angularDampingRatio ; int internalValue ; } b2WeldJointDef ;
typedef struct b2WheelJointDef { b2JointDef base ; bool enableSpring ; float hertz ; float dampingRatio ; bool enableLimit ; float lowerTranslation ; float upperTranslation ; bool enableMotor ; float maxMotorTorque ; float motorSpeed ; int internalValue ; } b2WheelJointDef ;
typedef struct b2ExplosionDef { uint64_t maskBits ; b2Pos position ; float radius ; float falloff ; float impulsePerLength ; } b2ExplosionDef ;
typedef struct b2SensorBeginTouchEvent { b2ShapeId sensorShapeId ; b2ShapeId visitorShapeId ; } b2SensorBeginTouchEvent ;
typedef struct b2SensorEndTouchEvent { b2ShapeId sensorShapeId ; b2ShapeId visitorShapeId ; } b2SensorEndTouchEvent ;
typedef struct b2SensorEvents { b2SensorBeginTouchEvent * beginEvents ; b2SensorEndTouchEvent * endEvents ; int beginCount ; int endCount ; } b2SensorEvents ;
typedef struct b2ContactBeginTouchEvent { b2ShapeId shapeIdA ; b2ShapeId shapeIdB ; b2ContactId contactId ; } b2ContactBeginTouchEvent ;
typedef struct b2ContactEndTouchEvent { b2ShapeId shapeIdA ; b2ShapeId shapeIdB ; b2ContactId contactId ; } b2ContactEndTouchEvent ;
typedef struct b2ContactHitEvent { b2ShapeId shapeIdA ; b2ShapeId shapeIdB ; b2ContactId contactId ; b2Pos point ; b2Vec2 normal ; float approachSpeed ; } b2ContactHitEvent ;
typedef struct b2ContactEvents { b2ContactBeginTouchEvent * beginEvents ; b2ContactEndTouchEvent * endEvents ; b2ContactHitEvent * hitEvents ; int beginCount ; int endCount ; int hitCount ; } b2ContactEvents ;
typedef struct b2BodyMoveEvent { void * userData ; b2WorldTransform transform ; b2BodyId bodyId ; bool fellAsleep ; } b2BodyMoveEvent ;
typedef struct b2BodyEvents { b2BodyMoveEvent * moveEvents ; int moveCount ; } b2BodyEvents ;
typedef struct b2JointEvent { b2JointId jointId ; void * userData ; } b2JointEvent ;
typedef struct b2JointEvents { b2JointEvent * jointEvents ; int count ; } b2JointEvents ;
typedef struct b2ContactData { b2ContactId contactId ; b2ShapeId shapeIdA ; b2ShapeId shapeIdB ; b2Manifold manifold ; } b2ContactData ;
typedef bool b2CustomFilterCallbackFcn ( b2ShapeId shapeIdA , b2ShapeId shapeIdB , void * context ) ;
typedef void b2PreSolveCallbackFcn ( b2ShapeId shapeIdA , b2ShapeId shapeIdB , b2Manifold * manifold , void * context ) ;
typedef bool b2PreContinuousCallbackFcn ( b2ShapeId shapeIdA , b2ShapeId shapeIdB , b2Pos point , b2Vec2 normal , void * context ) ;
typedef bool b2OverlapResultCallbackFcn ( b2ShapeId shapeId , void * context ) ;
typedef float b2CastResultCallbackFcn ( b2ShapeId shapeId , b2Pos point , b2Vec2 normal , float fraction , void * context ) ;
typedef bool b2PlaneResultCallbackFcn ( b2ShapeId shapeId , const b2PlaneResult * plane , void * context ) ;
typedef enum b2HexColor { b2_colorAliceBlue = 0xF0F8FF , b2_colorAntiqueWhite = 0xFAEBD7 , b2_colorAqua = 0x00FFFF , b2_colorAquamarine = 0x7FFFD4 , b2_colorAzure = 0xF0FFFF , b2_colorBeige = 0xF5F5DC , b2_colorBisque = 0xFFE4C4 , b2_colorBlack = 0x000000 , b2_colorBlanchedAlmond = 0xFFEBCD , b2_colorBlue = 0x0000FF , b2_colorBlueViolet = 0x8A2BE2 , b2_colorBrown = 0xA52A2A , b2_colorBurlywood = 0xDEB887 , b2_colorCadetBlue = 0x5F9EA0 , b2_colorChartreuse = 0x7FFF00 , b2_colorChocolate = 0xD2691E , b2_colorCoral = 0xFF7F50 , b2_colorCornflowerBlue = 0x6495ED , b2_colorCornsilk = 0xFFF8DC , b2_colorCrimson = 0xDC143C , b2_colorCyan = 0x00FFFF , b2_colorDarkBlue = 0x00008B , b2_colorDarkCyan = 0x008B8B , b2_colorDarkGoldenRod = 0xB8860B , b2_colorDarkGray = 0xA9A9A9 , b2_colorDarkGreen = 0x006400 , b2_colorDarkKhaki = 0xBDB76B , b2_colorDarkMagenta = 0x8B008B , b2_colorDarkOliveGreen = 0x556B2F , b2_colorDarkOrange = 0xFF8C00 , b2_colorDarkOrchid = 0x9932CC , b2_colorDarkRed = 0x8B0000 , b2_colorDarkSalmon = 0xE9967A , b2_colorDarkSeaGreen = 0x8FBC8F , b2_colorDarkSlateBlue = 0x483D8B , b2_colorDarkSlateGray = 0x2F4F4F , b2_colorDarkTurquoise = 0x00CED1 , b2_colorDarkViolet = 0x9400D3 , b2_colorDeepPink = 0xFF1493 , b2_colorDeepSkyBlue = 0x00BFFF , b2_colorDimGray = 0x696969 , b2_colorDodgerBlue = 0x1E90FF , b2_colorFireBrick = 0xB22222 , b2_colorFloralWhite = 0xFFFAF0 , b2_colorForestGreen = 0x228B22 , b2_colorFuchsia = 0xFF00FF , b2_colorGainsboro = 0xDCDCDC , b2_colorGhostWhite = 0xF8F8FF , b2_colorGold = 0xFFD700 , b2_colorGoldenRod = 0xDAA520 , b2_colorGray = 0x808080 , b2_colorGreen = 0x008000 , b2_colorGreenYellow = 0xADFF2F , b2_colorHoneyDew = 0xF0FFF0 , b2_colorHotPink = 0xFF69B4 , b2_colorIndianRed = 0xCD5C5C , b2_colorIndigo = 0x4B0082 , b2_colorIvory = 0xFFFFF0 , b2_colorKhaki = 0xF0E68C , b2_colorLavender = 0xE6E6FA , b2_colorLavenderBlush = 0xFFF0F5 , b2_colorLawnGreen = 0x7CFC00 , b2_colorLemonChiffon = 0xFFFACD , b2_colorLightBlue = 0xADD8E6 , b2_colorLightCoral = 0xF08080 , b2_colorLightCyan = 0xE0FFFF , b2_colorLightGoldenRodYellow = 0xFAFAD2 , b2_colorLightGray = 0xD3D3D3 , b2_colorLightGreen = 0x90EE90 , b2_colorLightPink = 0xFFB6C1 , b2_colorLightSalmon = 0xFFA07A , b2_colorLightSeaGreen = 0x20B2AA , b2_colorLightSkyBlue = 0x87CEFA , b2_colorLightSlateGray = 0x778899 , b2_colorLightSteelBlue = 0xB0C4DE , b2_colorLightYellow = 0xFFFFE0 , b2_colorLime = 0x00FF00 , b2_colorLimeGreen = 0x32CD32 , b2_colorLinen = 0xFAF0E6 , b2_colorMagenta = 0xFF00FF , b2_colorMaroon = 0x800000 , b2_colorMediumAquaMarine = 0x66CDAA , b2_colorMediumBlue = 0x0000CD , b2_colorMediumOrchid = 0xBA55D3 , b2_colorMediumPurple = 0x9370DB , b2_colorMediumSeaGreen = 0x3CB371 , b2_colorMediumSlateBlue = 0x7B68EE , b2_colorMediumSpringGreen = 0x00FA9A , b2_colorMediumTurquoise = 0x48D1CC , b2_colorMediumVioletRed = 0xC71585 , b2_colorMidnightBlue = 0x191970 , b2_colorMintCream = 0xF5FFFA , b2_colorMistyRose = 0xFFE4E1 , b2_colorMoccasin = 0xFFE4B5 , b2_colorNavajoWhite = 0xFFDEAD , b2_colorNavy = 0x000080 , b2_colorOldLace = 0xFDF5E6 , b2_colorOlive = 0x808000 , b2_colorOliveDrab = 0x6B8E23 , b2_colorOrange = 0xFFA500 , b2_colorOrangeRed = 0xFF4500 , b2_colorOrchid = 0xDA70D6 , b2_colorPaleGoldenRod = 0xEEE8AA , b2_colorPaleGreen = 0x98FB98 , b2_colorPaleTurquoise = 0xAFEEEE , b2_colorPaleVioletRed = 0xDB7093 , b2_colorPapayaWhip = 0xFFEFD5 , b2_colorPeachPuff = 0xFFDAB9 , b2_colorPeru = 0xCD853F , b2_colorPink = 0xFFC0CB , b2_colorPlum = 0xDDA0DD , b2_colorPowderBlue = 0xB0E0E6 , b2_colorPurple = 0x800080 , b2_colorRebeccaPurple = 0x663399 , b2_colorRed = 0xFF0000 , b2_colorRosyBrown = 0xBC8F8F , b2_colorRoyalBlue = 0x4169E1 , b2_colorSaddleBrown = 0x8B4513 , b2_colorSalmon = 0xFA8072 , b2_colorSandyBrown = 0xF4A460 , b2_colorSeaGreen = 0x2E8B57 , b2_colorSeaShell = 0xFFF5EE , b2_colorSienna = 0xA0522D , b2_colorSilver = 0xC0C0C0 , b2_colorSkyBlue = 0x87CEEB , b2_colorSlateBlue = 0x6A5ACD , b2_colorSlateGray = 0x708090 , b2_colorSnow = 0xFFFAFA , b2_colorSpringGreen = 0x00FF7F , b2_colorSteelBlue = 0x4682B4 , b2_colorTan = 0xD2B48C , b2_colorTeal = 0x008080 , b2_colorThistle = 0xD8BFD8 , b2_colorTomato = 0xFF6347 , b2_colorTurquoise = 0x40E0D0 , b2_colorViolet = 0xEE82EE , b2_colorWheat = 0xF5DEB3 , b2_colorWhite = 0xFFFFFF , b2_colorWhiteSmoke = 0xF5F5F5 , b2_colorYellow = 0xFFFF00 , b2_colorYellowGreen = 0x9ACD32 , b2_colorBox2DRed = 0xDC3132 , b2_colorBox2DBlue = 0x30AEBF , b2_colorBox2DGreen = 0x8CC924 , b2_colorBox2DYellow = 0xFFEE8C } b2HexColor ;
typedef struct b2DebugDraw { void ( * DrawPolygonFcn ) ( b2WorldTransform transform , const b2Vec2 * vertices , int vertexCount , b2HexColor color , void * context ) ; void ( * DrawSolidPolygonFcn ) ( b2WorldTransform transform , const b2Vec2 * vertices , int vertexCount , float radius , b2HexColor color , void * context ) ; void ( * DrawCircleFcn ) ( b2Pos center , float radius , b2HexColor color , void * context ) ; void ( * DrawSolidCircleFcn ) ( b2WorldTransform transform , b2Vec2 center , float radius , b2HexColor color , void * context ) ; void ( * DrawSolidCapsuleFcn ) ( b2Pos p1 , b2Pos p2 , float radius , b2HexColor color , void * context ) ; void ( * DrawLineFcn ) ( b2Pos p1 , b2Pos p2 , b2HexColor color , void * context ) ; void ( * DrawTransformFcn ) ( b2WorldTransform transform , void * context ) ; void ( * DrawPointFcn ) ( b2Pos p , float size , b2HexColor color , void * context ) ; void ( * DrawStringFcn ) ( b2Pos p , const char * s , b2HexColor color , void * context ) ; void ( * DrawBoundsFcn ) ( b2AABB aabb , b2HexColor color , void * context ) ; b2AABB drawingBounds ; float forceScale ; float jointScale ; bool drawContacts ; bool drawAnchorA ; bool drawShapes ; bool drawChainNormals ; bool drawJoints ; bool drawJointExtras ; bool drawBounds ; bool drawMass ; bool drawBodyNames ; bool drawGraphColors ; bool drawContactFeatures ; bool drawContactNormals ; bool drawContactForces ; bool drawFrictionForces ; bool drawIslands ; void * context ; } b2DebugDraw ;
typedef struct b2Replay b2Replay ;
typedef struct b2ReplayInfo { int frameCount ; int workerCount ; float timeStep ; int subStepCount ; float lengthScale ; b2AABB bounds ; } b2ReplayInfo ;
typedef enum b2ReplayQueryType { b2_replayQueryOverlapAABB , b2_replayQueryOverlapShape , b2_replayQueryCastRay , b2_replayQueryCastShape , b2_replayQueryCollideMover , b2_replayQueryCastRayClosest , b2_replayQueryCastMover , } b2ReplayQueryType ;
typedef struct b2ReplayQueryInfo { b2ReplayQueryType type ; b2QueryFilter filter ; b2AABB aabb ; b2Pos origin ; b2Vec2 translation ; int hitCount ; } b2ReplayQueryInfo ;
typedef struct b2ReplayQueryHit { b2ShapeId shapeId ; b2Pos point ; b2Vec2 normal ; float fraction ; } b2ReplayQueryHit ;
typedef struct b2Recording b2Recording ;

void b2SetAllocator(b2AllocCallbackFcn * allocFcn, b2FreeCallbackFcn * freeFcn);
size_t b2GetByteCount(void);
void b2SetAssertCallback(b2AssertCallbackFcn * assertFcn);
void b2SetLogCallback(b2LogCallbackFcn * logFcn);
b2Version b2GetVersion(void);
bool b2IsDoublePrecision(void);
bool b2IsAVX2Available(void);
uint64_t b2GetTicks(void);
float b2GetMilliseconds(uint64_t ticks);
float b2GetMillisecondsAndReset(uint64_t * ticks);
void b2Yield(void);
uint32_t b2Hash(uint32_t hash, const uint8_t * data, int count);
bool b2IsValidRay(const b2RayCastInput * input);
b2Polygon b2MakePolygon(const b2Hull * hull, float radius);
b2Polygon b2MakeOffsetPolygon(const b2Hull * hull, b2Vec2 position, b2Rot rotation);
b2Polygon b2MakeOffsetRoundedPolygon(const b2Hull * hull, b2Vec2 position, b2Rot rotation, float radius);
b2Polygon b2MakeSquare(float halfWidth);
b2Polygon b2MakeBox(float halfWidth, float halfHeight);
b2Polygon b2MakeRoundedBox(float halfWidth, float halfHeight, float radius);
b2Polygon b2MakeOffsetBox(float halfWidth, float halfHeight, b2Vec2 center, b2Rot rotation);
b2Polygon b2MakeOffsetRoundedBox(float halfWidth, float halfHeight, b2Vec2 center, b2Rot rotation, float radius);
b2Polygon b2TransformPolygon(b2Transform transform, const b2Polygon * polygon);
b2MassData b2ComputeCircleMass(const b2Circle * shape, float density);
b2MassData b2ComputeCapsuleMass(const b2Capsule * shape, float density);
b2MassData b2ComputePolygonMass(const b2Polygon * shape, float density);
b2AABB b2ComputeCircleBounds(const b2Circle * shape, b2WorldTransform transform);
b2AABB b2ComputeCapsuleBounds(const b2Capsule * shape, b2WorldTransform transform);
b2AABB b2ComputePolygonBounds(const b2Polygon * shape, b2WorldTransform transform);
b2AABB b2ComputeSegmentBounds(const b2Segment * shape, b2WorldTransform transform);
bool b2PointInCircle(const b2Circle * shape, b2Vec2 point);
bool b2PointInCapsule(const b2Capsule * shape, b2Vec2 point);
bool b2PointInPolygon(const b2Polygon * shape, b2Vec2 point);
b2CastOutput b2CastRayCircle(const b2Circle * shape, const b2RayCastInput * input);
b2CastOutput b2CastRayCapsule(const b2Capsule * shape, const b2RayCastInput * input);
b2CastOutput b2CastRaySegment(const b2Segment * shape, const b2RayCastInput * input, bool oneSided);
b2CastOutput b2CastRayPolygon(const b2Polygon * shape, const b2RayCastInput * input);
b2CastOutput b2CastShapeCircle(const b2Circle * shape, const b2ShapeCastInput * input);
b2CastOutput b2CastShapeCapsule(const b2Capsule * shape, const b2ShapeCastInput * input);
b2CastOutput b2CastShapeSegment(const b2Segment * shape, const b2ShapeCastInput * input);
b2CastOutput b2CastShapePolygon(const b2Polygon * shape, const b2ShapeCastInput * input);
b2Hull b2ComputeHull(const b2Vec2 * points, int count);
bool b2ValidateHull(const b2Hull * hull);
b2ChainResult b2ComputeChains(const b2Polygon * polygons, int polygonCount, float weldTolerance);
void b2FreeChains(b2ChainResult * result);
b2SegmentDistanceResult b2ComputeSegmentDistance(b2Vec2 p1, b2Vec2 q1, b2Vec2 p2, b2Vec2 q2);
b2DistanceOutput b2ComputeShapeDistance(const b2DistanceInput * input, b2SimplexCache * cache, b2Simplex * simplexes, int simplexCapacity);
b2CastOutput b2CastShape(const b2ShapeCastPairInput * input);
b2ShapeProxy b2MakeProxy(const b2Vec2 * points, int count, float radius);
b2ShapeProxy b2MakeOffsetProxy(const b2Vec2 * points, int count, float radius, b2Vec2 position, b2Rot rotation);
b2Transform b2GetSweepTransform(const b2Sweep * sweep, float time);
b2TOIOutput b2ComputeTimeOfImpact(const b2TOIInput * input);
b2LocalManifold b2CollideCircles(const b2Circle * circleA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollideCapsuleAndCircle(const b2Capsule * capsuleA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollideSegmentAndCircle(const b2Segment * segmentA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollidePolygonAndCircle(const b2Polygon * polygonA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollideCapsules(const b2Capsule * capsuleA, const b2Capsule * capsuleB, b2Transform xf);
b2LocalManifold b2CollideSegmentAndCapsule(const b2Segment * segmentA, const b2Capsule * capsuleB, b2Transform xf);
b2LocalManifold b2CollidePolygonAndCapsule(const b2Polygon * polygonA, const b2Capsule * capsuleB, b2Transform xf);
b2LocalManifold b2CollidePolygons(const b2Polygon * polygonA, const b2Polygon * polygonB, b2Transform xf);
b2LocalManifold b2CollideSegmentAndPolygon(const b2Segment * segmentA, const b2Polygon * polygonB, b2Transform xf);
b2LocalManifold b2CollideChainSegmentAndCircle(const b2ChainSegment * segmentA, const b2Circle * circleB, b2Transform xf);
b2LocalManifold b2CollideChainSegmentAndCapsule(const b2ChainSegment * segmentA, const b2Capsule * capsuleB, b2Transform xf, b2SimplexCache * cache);
b2LocalManifold b2CollideChainSegmentAndPolygon(const b2ChainSegment * segmentA, const b2Polygon * polygonB, b2Transform xf, b2SimplexCache * cache);
b2DynamicTree * b2CreateDynamicTree(int proxyCapacity);
void b2DestroyDynamicTree(b2DynamicTree * tree);
int b2CreateTreeProxy(b2DynamicTree * tree, b2AABB aabb, uint64_t categoryBits, uint64_t userData);
void b2DestroyTreeProxy(b2DynamicTree * tree, int proxyId);
void b2DynamicTree_MoveProxy(b2DynamicTree * tree, int proxyId, b2AABB aabb);
void b2DynamicTree_SetCategoryBits(b2DynamicTree * tree, int proxyId, uint64_t categoryBits);
uint64_t b2DynamicTree_GetCategoryBits(b2DynamicTree * tree, int proxyId);
b2TreeStats b2DynamicTree_OverlapAABB(const b2DynamicTree * tree, b2AABB aabb, uint64_t maskBits, b2TreeQueryCallbackFcn * callback, void * context);
b2TreeStats b2DynamicTree_OverlapAABBAll(const b2DynamicTree * tree, b2AABB aabb, b2TreeQueryCallbackFcn * callback, void * context);
b2TreeStats b2DynamicTree_CastRay(const b2DynamicTree * tree, const b2RayCastInput * input, uint64_t maskBits, b2TreeRayCastCallbackFcn * callback, void * context);
b2TreeStats b2DynamicTree_CastBox(const b2DynamicTree * tree, const b2BoxCastInput * input, uint64_t maskBits, b2TreeBoxCastCallbackFcn * callback, void * context);
int b2DynamicTree_GetHeight(const b2DynamicTree * tree);
float b2DynamicTree_GetAreaRatio(const b2DynamicTree * tree);
b2AABB b2DynamicTree_GetRootBounds(const b2DynamicTree * tree);
int b2DynamicTree_GetProxyCount(const b2DynamicTree * tree);
size_t b2DynamicTree_GetByteCount(const b2DynamicTree * tree);
uint64_t b2DynamicTree_GetUserData(const b2DynamicTree * tree, int proxyId);
b2AABB b2DynamicTree_GetProxyBounds(const b2DynamicTree * tree, int proxyId);
void b2DynamicTree_Validate(const b2DynamicTree * tree);
b2PlaneSolverResult b2SolvePlanes(b2Vec2 targetDelta, b2CollisionPlane * planes, int count);
b2Vec2 b2ClipVector(b2Vec2 vector, const b2CollisionPlane * planes, int count);
bool b2IsValidFloat(float a);
bool b2IsValidVec2(b2Vec2 v);
bool b2IsValidRot(b2Rot q);
bool b2IsValidTransform(b2Transform t);
bool b2IsValidAABB(b2AABB aabb);
bool b2IsValidPlane(b2Plane a);
bool b2IsValidPos(b2Pos p);
bool b2IsValidWorldTransform(b2WorldTransform t);
float b2Atan2(float y, float x);
b2CosSin b2ComputeCosSin(float radians);
b2Rot b2ComputeRotationBetweenUnitVectors(b2Vec2 v1, b2Vec2 v2);
void b2SetLengthUnitsPerMeter(float lengthUnits);
float b2GetLengthUnitsPerMeter(void);
b2WorldDef b2DefaultWorldDef(void);
b2BodyDef b2DefaultBodyDef(void);
b2Filter b2DefaultFilter(void);
b2QueryFilter b2DefaultQueryFilter(void);
b2SurfaceMaterial b2DefaultSurfaceMaterial(void);
b2ShapeDef b2DefaultShapeDef(void);
b2ChainDef b2DefaultChainDef(void);
b2DistanceJointDef b2DefaultDistanceJointDef(void);
b2FilterJointDef b2DefaultFilterJointDef(void);
b2MotorJointDef b2DefaultMotorJointDef(void);
b2MoverJointDef b2DefaultMoverJointDef(void);
b2PogoJointDef b2DefaultPogoJointDef(void);
b2PrismaticJointDef b2DefaultPrismaticJointDef(void);
b2RevoluteJointDef b2DefaultRevoluteJointDef(void);
b2WeldJointDef b2DefaultWeldJointDef(void);
b2WheelJointDef b2DefaultWheelJointDef(void);
b2ExplosionDef b2DefaultExplosionDef(void);
b2HexColor b2GetGraphColor(int index);
b2DebugDraw b2DefaultDebugDraw(void);
b2WorldId b2CreateWorld(const b2WorldDef * def);
void b2DestroyWorld(b2WorldId worldId);
bool b2World_IsValid(b2WorldId id);
void b2World_Step(b2WorldId worldId, float timeStep, int subStepCount);
b2TaskBatch b2World_BeginStep(b2WorldId worldId, float timeStep, int subStepCount);
b2TaskBatch b2World_ContinueStep(b2WorldId worldId);
void b2World_Draw(b2WorldId worldId, b2DebugDraw * draw);
b2AABB b2World_GetBounds(b2WorldId worldId);
b2BodyEvents b2World_GetBodyEvents(b2WorldId worldId);
b2SensorEvents b2World_GetSensorEvents(b2WorldId worldId);
b2ContactEvents b2World_GetContactEvents(b2WorldId worldId);
b2JointEvents b2World_GetJointEvents(b2WorldId worldId);
b2TreeStats b2World_OverlapAABB(b2WorldId worldId, b2Pos origin, b2AABB aabb, b2QueryFilter filter, b2OverlapResultCallbackFcn * fcn, void * context);
b2TreeStats b2World_OverlapShape(b2WorldId worldId, b2Pos origin, const b2ShapeProxy * proxy, b2QueryFilter filter, b2OverlapResultCallbackFcn * fcn, void * context);
b2TreeStats b2World_CastRay(b2WorldId worldId, b2Pos origin, b2Vec2 translation, b2QueryFilter filter, b2CastResultCallbackFcn * fcn, void * context);
b2RayResult b2World_CastRayClosest(b2WorldId worldId, b2Pos origin, b2Vec2 translation, b2QueryFilter filter);
b2TreeStats b2World_CastShape(b2WorldId worldId, b2Pos origin, const b2ShapeProxy * proxy, b2Vec2 translation, b2QueryFilter filter, b2CastResultCallbackFcn * fcn, void * context);
float b2World_CastMover(b2WorldId worldId, b2Pos origin, const b2Capsule * mover, b2Vec2 translation, b2QueryFilter filter);
void b2World_CollideMover(b2WorldId worldId, b2Pos origin, const b2Capsule * mover, b2QueryFilter filter, b2PlaneResultCallbackFcn * fcn, void * context);
void b2World_EnableSleeping(b2WorldId worldId, bool flag);
bool b2World_IsSleepingEnabled(b2WorldId worldId);
void b2World_EnableContinuous(b2WorldId worldId, bool flag);
bool b2World_IsContinuousEnabled(b2WorldId worldId);
void b2World_SetRestitutionThreshold(b2WorldId worldId, float value);
float b2World_GetRestitutionThreshold(b2WorldId worldId);
void b2World_SetRestitutionIterations(b2WorldId worldId, int iterations);
int b2World_GetRestitutionIterations(b2WorldId worldId);
void b2World_EnableRestitutionPropagation(b2WorldId worldId, bool flag);
bool b2World_IsRestitutionPropagationEnabled(b2WorldId worldId);
void b2World_SetHitEventThreshold(b2WorldId worldId, float value);
float b2World_GetHitEventThreshold(b2WorldId worldId);
void b2World_SetCustomFilterCallback(b2WorldId worldId, b2CustomFilterCallbackFcn * fcn, void * context);
void b2World_SetPreSolveCallback(b2WorldId worldId, b2PreSolveCallbackFcn * preSolveFcn, b2PreContinuousCallbackFcn * preContinuousFcn, void * context);
void b2World_SetGravity(b2WorldId worldId, b2Vec2 gravity);
b2Vec2 b2World_GetGravity(b2WorldId worldId);
void b2World_Explode(b2WorldId worldId, const b2ExplosionDef * explosionDef);
void b2World_SetContactTuning(b2WorldId worldId, float hertz, float dampingRatio, float pushSpeed);
void b2World_GetContactTuning(b2WorldId worldId, float * hertz, float * dampingRatio, float * pushSpeed);
void b2World_SetContactRecycleDistance(b2WorldId worldId, float recycleDistance);
float b2World_GetContactRecycleDistance(b2WorldId worldId);
void b2World_SetMaxLinearSpeed(b2WorldId worldId, float maximumLinearSpeed);
float b2World_GetMaxLinearSpeed(b2WorldId worldId);
void b2World_EnableWarmStarting(b2WorldId worldId, bool flag);
bool b2World_IsWarmStartingEnabled(b2WorldId worldId);
void b2World_EnableSSE2Fallback(b2WorldId worldId, bool flag);
int b2World_GetAwakeBodyCount(b2WorldId worldId);
b2Profile b2World_GetProfile(b2WorldId worldId);
b2Counters b2World_GetCounters(b2WorldId worldId);
b2Capacity b2World_GetMaxCapacity(b2WorldId worldId);
void b2World_SetUserData(b2WorldId worldId, void * userData);
void * b2World_GetUserData(b2WorldId worldId);
void b2World_SetFrictionCallback(b2WorldId worldId, b2FrictionCallbackFcn * callback);
void b2World_SetRestitutionCallback(b2WorldId worldId, b2RestitutionCallbackFcn * callback);
void b2World_SetWorkerCount(b2WorldId worldId, int count);
int b2World_GetWorkerCount(b2WorldId worldId);
void b2World_DumpMemoryStats(b2WorldId worldId);
void b2World_RebuildStaticTree(b2WorldId worldId);
uint64_t b2World_GetStateHash(b2WorldId worldId);
b2Recording * b2CreateRecording(int byteCapacity);
void b2DestroyRecording(b2Recording * recording);
const uint8_t * b2Recording_GetData(const b2Recording * recording);
int b2Recording_GetSize(const b2Recording * recording);
void b2World_StartRecording(b2WorldId worldId, b2Recording * recording);
void b2World_StopRecording(b2WorldId worldId);
bool b2Recording_SaveToFile(const b2Recording * recording, const char * path);
b2Recording * b2CreateRecordingFromFile(const char * path);
int b2World_GetSnapshot(b2WorldId worldId, uint8_t * image, int capacity);
bool b2World_RestoreFromSnapshot(b2WorldId worldId, const uint8_t * image, int size);
b2WorldId b2CreateWorldFromSnapshot(const uint8_t * image, int size, int workerCount);
b2BodyId b2CreateBody(b2WorldId worldId, const b2BodyDef * def);
void b2DestroyBody(b2BodyId bodyId);
bool b2Body_IsValid(b2BodyId id);
b2BodyType b2Body_GetType(b2BodyId bodyId);
void b2Body_SetType(b2BodyId bodyId, b2BodyType type);
void b2Body_SetName(b2BodyId bodyId, const char * name);
const char * b2Body_GetName(b2BodyId bodyId);
void b2Body_SetUserData(b2BodyId bodyId, void * userData);
void * b2Body_GetUserData(b2BodyId bodyId);
b2Pos b2Body_GetPosition(b2BodyId bodyId);
b2Rot b2Body_GetRotation(b2BodyId bodyId);
b2WorldTransform b2Body_GetTransform(b2BodyId bodyId);
void b2Body_SetTransform(b2BodyId bodyId, b2Pos position, b2Rot rotation);
b2Vec2 b2Body_GetLocalPoint(b2BodyId bodyId, b2Pos worldPoint);
b2Pos b2Body_GetWorldPoint(b2BodyId bodyId, b2Vec2 localPoint);
b2Vec2 b2Body_GetLocalVector(b2BodyId bodyId, b2Vec2 worldVector);
b2Vec2 b2Body_GetWorldVector(b2BodyId bodyId, b2Vec2 localVector);
b2Vec2 b2Body_GetLinearVelocity(b2BodyId bodyId);
float b2Body_GetAngularVelocity(b2BodyId bodyId);
void b2Body_SetLinearVelocity(b2BodyId bodyId, b2Vec2 linearVelocity);
void b2Body_SetAngularVelocity(b2BodyId bodyId, float angularVelocity);
void b2Body_SetTargetTransform(b2BodyId bodyId, b2WorldTransform target, float timeStep, bool wake);
b2Vec2 b2Body_GetLocalPointVelocity(b2BodyId bodyId, b2Vec2 localPoint);
b2Vec2 b2Body_GetWorldPointVelocity(b2BodyId bodyId, b2Pos worldPoint);
void b2Body_ApplyForce(b2BodyId bodyId, b2Vec2 force, b2Pos point, bool wake);
void b2Body_ApplyForceToCenter(b2BodyId bodyId, b2Vec2 force, bool wake);
void b2Body_ApplyTorque(b2BodyId bodyId, float torque, bool wake);
void b2Body_ClearForces(b2BodyId bodyId);
void b2Body_ApplyLinearImpulse(b2BodyId bodyId, b2Vec2 impulse, b2Pos point, bool wake);
void b2Body_ApplyLinearImpulseToCenter(b2BodyId bodyId, b2Vec2 impulse, bool wake);
void b2Body_ApplyAngularImpulse(b2BodyId bodyId, float impulse, bool wake);
float b2Body_GetMass(b2BodyId bodyId);
float b2Body_GetRotationalInertia(b2BodyId bodyId);
b2Vec2 b2Body_GetLocalCenter(b2BodyId bodyId);
b2Pos b2Body_GetWorldCenter(b2BodyId bodyId);
void b2Body_SetMassData(b2BodyId bodyId, b2MassData massData);
b2MassData b2Body_GetMassData(b2BodyId bodyId);
void b2Body_UpdateMassFromShapes(b2BodyId bodyId);
void b2Body_SetLinearDamping(b2BodyId bodyId, float linearDamping);
float b2Body_GetLinearDamping(b2BodyId bodyId);
void b2Body_SetAngularDamping(b2BodyId bodyId, float angularDamping);
float b2Body_GetAngularDamping(b2BodyId bodyId);
void b2Body_SetGravityScale(b2BodyId bodyId, float gravityScale);
float b2Body_GetGravityScale(b2BodyId bodyId);
bool b2Body_IsAwake(b2BodyId bodyId);
void b2Body_SetAwake(b2BodyId bodyId, bool awake);
void b2Body_WakeTouching(b2BodyId bodyId);
void b2Body_EnableSleeping(b2BodyId bodyId, bool enableSleep);
bool b2Body_IsSleepingEnabled(b2BodyId bodyId);
void b2Body_SetSleepThreshold(b2BodyId bodyId, float sleepThreshold);
float b2Body_GetSleepThreshold(b2BodyId bodyId);
void b2Body_SetSafetyFactor(b2BodyId bodyId, float safetyFactor);
float b2Body_GetSafetyFactor(b2BodyId bodyId);
bool b2Body_IsEnabled(b2BodyId bodyId);
void b2Body_Disable(b2BodyId bodyId);
void b2Body_Enable(b2BodyId bodyId);
void b2Body_SetMotionLocks(b2BodyId bodyId, b2MotionLocks locks);
b2MotionLocks b2Body_GetMotionLocks(b2BodyId bodyId);
void b2Body_SetBullet(b2BodyId bodyId, bool flag);
bool b2Body_IsBullet(b2BodyId bodyId);
void b2Body_EnableContactRecycling(b2BodyId bodyId, bool flag);
bool b2Body_IsContactRecyclingEnabled(b2BodyId bodyId);
void b2Body_EnableContactEvents(b2BodyId bodyId, bool flag);
void b2Body_EnableHitEvents(b2BodyId bodyId, bool flag);
b2WorldId b2Body_GetWorld(b2BodyId bodyId);
int b2Body_GetShapeCount(b2BodyId bodyId);
int b2Body_GetShapes(b2BodyId bodyId, b2ShapeId * shapeArray, int capacity);
int b2Body_GetJointCount(b2BodyId bodyId);
int b2Body_GetJoints(b2BodyId bodyId, b2JointId * jointArray, int capacity);
int b2Body_GetContactCapacity(b2BodyId bodyId);
int b2Body_GetContactData(b2BodyId bodyId, b2ContactData * contactData, int capacity);
b2AABB b2Body_ComputeBounds(b2BodyId bodyId);
float b2Body_GetMinExtent(b2BodyId bodyId);
float b2Body_GetMaxExtent(b2BodyId bodyId);
float b2Body_GetMaxExtentFromOrigin(b2BodyId bodyId);
b2ShapeId b2CreateCircleShape(b2BodyId bodyId, const b2ShapeDef * def, const b2Circle * circle);
b2ShapeId b2CreateSegmentShape(b2BodyId bodyId, const b2ShapeDef * def, const b2Segment * segment);
b2ShapeId b2CreateChainSegmentShape(b2BodyId bodyId, const b2ShapeDef * def, const b2ChainSegment * chainSegment);
b2ShapeId b2CreateCapsuleShape(b2BodyId bodyId, const b2ShapeDef * def, const b2Capsule * capsule);
b2ShapeId b2CreatePolygonShape(b2BodyId bodyId, const b2ShapeDef * def, const b2Polygon * polygon);
void b2DestroyShape(b2ShapeId shapeId, bool updateBodyMass);
bool b2Shape_IsValid(b2ShapeId id);
b2ShapeType b2Shape_GetType(b2ShapeId shapeId);
b2BodyId b2Shape_GetBody(b2ShapeId shapeId);
b2WorldId b2Shape_GetWorld(b2ShapeId shapeId);
bool b2Shape_IsSensor(b2ShapeId shapeId);
void b2Shape_SetUserData(b2ShapeId shapeId, void * userData);
void * b2Shape_GetUserData(b2ShapeId shapeId);
void b2Shape_SetDensity(b2ShapeId shapeId, float density, bool updateBodyMass);
float b2Shape_GetDensity(b2ShapeId shapeId);
void b2Shape_SetFriction(b2ShapeId shapeId, float friction);
float b2Shape_GetFriction(b2ShapeId shapeId);
void b2Shape_SetRestitution(b2ShapeId shapeId, float restitution);
float b2Shape_GetRestitution(b2ShapeId shapeId);
void b2Shape_SetUserMaterial(b2ShapeId shapeId, uint64_t material);
uint64_t b2Shape_GetUserMaterial(b2ShapeId shapeId);
void b2Shape_SetSurfaceMaterial(b2ShapeId shapeId, const b2SurfaceMaterial * surfaceMaterial);
b2SurfaceMaterial b2Shape_GetSurfaceMaterial(b2ShapeId shapeId);
b2Filter b2Shape_GetFilter(b2ShapeId shapeId);
void b2Shape_SetFilter(b2ShapeId shapeId, b2Filter filter);
void b2Shape_EnableSensorEvents(b2ShapeId shapeId, bool flag);
bool b2Shape_AreSensorEventsEnabled(b2ShapeId shapeId);
void b2Shape_EnableContactEvents(b2ShapeId shapeId, bool flag);
bool b2Shape_AreContactEventsEnabled(b2ShapeId shapeId);
void b2Shape_EnablePreSolveEvents(b2ShapeId shapeId, bool flag);
bool b2Shape_ArePreSolveEventsEnabled(b2ShapeId shapeId);
void b2Shape_EnableHitEvents(b2ShapeId shapeId, bool flag);
bool b2Shape_AreHitEventsEnabled(b2ShapeId shapeId);
bool b2Shape_TestPoint(b2ShapeId shapeId, b2Pos point);
b2WorldCastOutput b2Shape_CastRay(b2ShapeId shapeId, b2Pos origin, b2Vec2 translation);
b2Circle b2Shape_GetCircle(b2ShapeId shapeId);
b2Segment b2Shape_GetSegment(b2ShapeId shapeId);
b2ChainSegment b2Shape_GetChainSegment(b2ShapeId shapeId);
b2Capsule b2Shape_GetCapsule(b2ShapeId shapeId);
b2Polygon b2Shape_GetPolygon(b2ShapeId shapeId);
void b2Shape_SetCircle(b2ShapeId shapeId, const b2Circle * circle);
void b2Shape_SetCapsule(b2ShapeId shapeId, const b2Capsule * capsule);
void b2Shape_SetSegment(b2ShapeId shapeId, const b2Segment * segment);
void b2Shape_SetPolygon(b2ShapeId shapeId, const b2Polygon * polygon);
void b2Shape_SetChainSegment(b2ShapeId shapeId, const b2ChainSegment * chainSegment);
b2ChainId b2Shape_GetParentChain(b2ShapeId shapeId);
int b2Shape_GetContactCapacity(b2ShapeId shapeId);
int b2Shape_GetContactData(b2ShapeId shapeId, b2ContactData * contactData, int capacity);
int b2Shape_GetSensorCapacity(b2ShapeId shapeId);
int b2Shape_GetSensorData(b2ShapeId shapeId, b2ShapeId * visitorIds, int capacity);
b2AABB b2Shape_GetBounds(b2ShapeId shapeId);
b2MassData b2Shape_ComputeMassData(b2ShapeId shapeId);
b2Pos b2Shape_GetClosestPoint(b2ShapeId shapeId, b2Pos target);
void b2Shape_ApplyWind(b2ShapeId shapeId, b2Vec2 wind, float drag, float lift, bool wake);
b2ChainId b2CreateChain(b2BodyId bodyId, const b2ChainDef * def);
void b2DestroyChain(b2ChainId chainId);
b2WorldId b2Chain_GetWorld(b2ChainId chainId);
int b2Chain_GetSegmentCount(b2ChainId chainId);
int b2Chain_GetSegments(b2ChainId chainId, b2ShapeId * segmentArray, int capacity);
void b2Chain_SetAllSurfaceMaterials(b2ChainId chainId, const b2SurfaceMaterial * material);
void b2Chain_SetSurfaceMaterial(b2ChainId chainId, const b2SurfaceMaterial * material, int segmentIndex);
b2SurfaceMaterial b2Chain_GetSurfaceMaterial(b2ChainId chainId, int segmentIndex);
bool b2Chain_IsValid(b2ChainId id);
void b2DestroyJoint(b2JointId jointId);
bool b2Joint_IsValid(b2JointId id);
b2JointType b2Joint_GetType(b2JointId jointId);
b2BodyId b2Joint_GetBodyA(b2JointId jointId);
b2BodyId b2Joint_GetBodyB(b2JointId jointId);
b2WorldId b2Joint_GetWorld(b2JointId jointId);
void b2Joint_SetLocalFrameA(b2JointId jointId, b2Transform localFrame);
b2Transform b2Joint_GetLocalFrameA(b2JointId jointId);
void b2Joint_SetLocalFrameB(b2JointId jointId, b2Transform localFrame);
b2Transform b2Joint_GetLocalFrameB(b2JointId jointId);
void b2Joint_SetCollideConnected(b2JointId jointId, bool shouldCollide);
bool b2Joint_GetCollideConnected(b2JointId jointId);
void b2Joint_SetUserData(b2JointId jointId, void * userData);
void * b2Joint_GetUserData(b2JointId jointId);
void b2Joint_WakeBodies(b2JointId jointId);
b2Vec2 b2Joint_GetConstraintForce(b2JointId jointId);
float b2Joint_GetConstraintTorque(b2JointId jointId);
float b2Joint_GetLinearSeparation(b2JointId jointId);
float b2Joint_GetAngularSeparation(b2JointId jointId);
void b2Joint_SetConstraintTuning(b2JointId jointId, float hertz, float dampingRatio);
void b2Joint_GetConstraintTuning(b2JointId jointId, float * hertz, float * dampingRatio);
void b2Joint_SetForceThreshold(b2JointId jointId, float threshold);
float b2Joint_GetForceThreshold(b2JointId jointId);
void b2Joint_SetTorqueThreshold(b2JointId jointId, float threshold);
float b2Joint_GetTorqueThreshold(b2JointId jointId);
b2JointId b2CreateDistanceJoint(b2WorldId worldId, const b2DistanceJointDef * def);
void b2DistanceJoint_SetRestLength(b2JointId jointId, float length);
float b2DistanceJoint_GetRestLength(b2JointId jointId);
void b2DistanceJoint_EnableSpring(b2JointId jointId, bool enableSpring);
bool b2DistanceJoint_IsSpringEnabled(b2JointId jointId);
void b2DistanceJoint_SetSpringForceRange(b2JointId jointId, float lowerForce, float upperForce);
void b2DistanceJoint_GetSpringForceRange(b2JointId jointId, float * lowerForce, float * upperForce);
void b2DistanceJoint_SetSpringHertz(b2JointId jointId, float hertz);
void b2DistanceJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2DistanceJoint_GetSpringHertz(b2JointId jointId);
float b2DistanceJoint_GetSpringDampingRatio(b2JointId jointId);
float b2DistanceJoint_GetSpringForce(b2JointId jointId);
void b2DistanceJoint_EnableLimit(b2JointId jointId, bool enableLimit);
bool b2DistanceJoint_IsLimitEnabled(b2JointId jointId);
void b2DistanceJoint_SetLimits(b2JointId jointId, float minLength, float maxLength);
float b2DistanceJoint_GetLowerLimit(b2JointId jointId);
float b2DistanceJoint_GetUpperLimit(b2JointId jointId);
float b2DistanceJoint_GetCurrentLength(b2JointId jointId);
void b2DistanceJoint_EnableMotor(b2JointId jointId, bool enableMotor);
bool b2DistanceJoint_IsMotorEnabled(b2JointId jointId);
void b2DistanceJoint_SetTargetMotorSpeed(b2JointId jointId, float motorSpeed);
float b2DistanceJoint_GetTargetMotorSpeed(b2JointId jointId);
void b2DistanceJoint_SetMaxMotorForce(b2JointId jointId, float force);
float b2DistanceJoint_GetMaxMotorForce(b2JointId jointId);
float b2DistanceJoint_GetCurrentMotorForce(b2JointId jointId);
b2JointId b2CreateFilterJoint(b2WorldId worldId, const b2FilterJointDef * def);
b2JointId b2CreateMotorJoint(b2WorldId worldId, const b2MotorJointDef * def);
void b2MotorJoint_SetLinearVelocity(b2JointId jointId, b2Vec2 velocity);
b2Vec2 b2MotorJoint_GetLinearVelocity(b2JointId jointId);
void b2MotorJoint_SetAngularVelocity(b2JointId jointId, float velocity);
float b2MotorJoint_GetAngularVelocity(b2JointId jointId);
void b2MotorJoint_SetMaxVelocityForce(b2JointId jointId, float maxForce);
float b2MotorJoint_GetMaxVelocityForce(b2JointId jointId);
void b2MotorJoint_SetMaxVelocityTorque(b2JointId jointId, float maxTorque);
float b2MotorJoint_GetMaxVelocityTorque(b2JointId jointId);
void b2MotorJoint_SetLinearHertz(b2JointId jointId, float hertz);
float b2MotorJoint_GetLinearHertz(b2JointId jointId);
void b2MotorJoint_SetLinearDampingRatio(b2JointId jointId, float damping);
float b2MotorJoint_GetLinearDampingRatio(b2JointId jointId);
void b2MotorJoint_SetAngularHertz(b2JointId jointId, float hertz);
float b2MotorJoint_GetAngularHertz(b2JointId jointId);
void b2MotorJoint_SetAngularDampingRatio(b2JointId jointId, float damping);
float b2MotorJoint_GetAngularDampingRatio(b2JointId jointId);
void b2MotorJoint_SetMaxSpringForce(b2JointId jointId, float maxForce);
float b2MotorJoint_GetMaxSpringForce(b2JointId jointId);
void b2MotorJoint_SetMaxSpringTorque(b2JointId jointId, float maxTorque);
float b2MotorJoint_GetMaxSpringTorque(b2JointId jointId);
b2JointId b2CreateMoverJoint(b2WorldId worldId, const b2MoverJointDef * def);
void b2MoverJoint_SetLinearVelocity(b2JointId jointId, b2Vec2 velocity);
b2Vec2 b2MoverJoint_GetLinearVelocity(b2JointId jointId);
void b2MoverJoint_SetMaxVelocityForce(b2JointId jointId, b2Vec2 maxForce);
b2Vec2 b2MoverJoint_GetMaxVelocityForce(b2JointId jointId);
b2JointId b2CreatePogoJoint(b2WorldId worldId, const b2PogoJointDef * def);
void b2PogoJoint_SetRestLength(b2JointId jointId, float length);
float b2PogoJoint_GetRestLength(b2JointId jointId);
void b2PogoJoint_SetSpringHertz(b2JointId jointId, float hertz);
float b2PogoJoint_GetSpringHertz(b2JointId jointId);
void b2PogoJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2PogoJoint_GetSpringDampingRatio(b2JointId jointId);
float b2PogoJoint_GetCurrentLength(b2JointId jointId);
float b2PogoJoint_GetCurrentSpeed(b2JointId jointId);
float b2PogoJoint_GetImpulse(b2JointId jointId);
b2JointId b2CreatePrismaticJoint(b2WorldId worldId, const b2PrismaticJointDef * def);
void b2PrismaticJoint_EnableSpring(b2JointId jointId, bool enableSpring);
bool b2PrismaticJoint_IsSpringEnabled(b2JointId jointId);
void b2PrismaticJoint_SetSpringHertz(b2JointId jointId, float hertz);
float b2PrismaticJoint_GetSpringHertz(b2JointId jointId);
void b2PrismaticJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2PrismaticJoint_GetSpringDampingRatio(b2JointId jointId);
void b2PrismaticJoint_SetTargetTranslation(b2JointId jointId, float translation);
float b2PrismaticJoint_GetTargetTranslation(b2JointId jointId);
void b2PrismaticJoint_EnableLimit(b2JointId jointId, bool enableLimit);
bool b2PrismaticJoint_IsLimitEnabled(b2JointId jointId);
float b2PrismaticJoint_GetLowerLimit(b2JointId jointId);
float b2PrismaticJoint_GetUpperLimit(b2JointId jointId);
void b2PrismaticJoint_SetLimits(b2JointId jointId, float lower, float upper);
void b2PrismaticJoint_EnableMotor(b2JointId jointId, bool enableMotor);
bool b2PrismaticJoint_IsMotorEnabled(b2JointId jointId);
void b2PrismaticJoint_SetTargetMotorSpeed(b2JointId jointId, float motorSpeed);
float b2PrismaticJoint_GetTargetMotorSpeed(b2JointId jointId);
void b2PrismaticJoint_SetMaxMotorForce(b2JointId jointId, float force);
float b2PrismaticJoint_GetMaxMotorForce(b2JointId jointId);
float b2PrismaticJoint_GetCurrentTranslation(b2JointId jointId);
float b2PrismaticJoint_GetCurrentSpeed(b2JointId jointId);
float b2PrismaticJoint_GetCurrentMotorForce(b2JointId jointId);
b2JointId b2CreateRevoluteJoint(b2WorldId worldId, const b2RevoluteJointDef * def);
void b2RevoluteJoint_EnableSpring(b2JointId jointId, bool enableSpring);
bool b2RevoluteJoint_IsSpringEnabled(b2JointId jointId);
void b2RevoluteJoint_SetSpringHertz(b2JointId jointId, float hertz);
float b2RevoluteJoint_GetSpringHertz(b2JointId jointId);
void b2RevoluteJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2RevoluteJoint_GetSpringDampingRatio(b2JointId jointId);
void b2RevoluteJoint_SetTargetAngle(b2JointId jointId, float angle);
float b2RevoluteJoint_GetTargetAngle(b2JointId jointId);
void b2RevoluteJoint_EnableLimit(b2JointId jointId, bool enableLimit);
bool b2RevoluteJoint_IsLimitEnabled(b2JointId jointId);
float b2RevoluteJoint_GetLowerLimit(b2JointId jointId);
float b2RevoluteJoint_GetUpperLimit(b2JointId jointId);
void b2RevoluteJoint_SetLimits(b2JointId jointId, float lower, float upper);
void b2RevoluteJoint_EnableMotor(b2JointId jointId, bool enableMotor);
bool b2RevoluteJoint_IsMotorEnabled(b2JointId jointId);
void b2RevoluteJoint_SetTargetMotorSpeed(b2JointId jointId, float motorSpeed);
float b2RevoluteJoint_GetTargetMotorSpeed(b2JointId jointId);
void b2RevoluteJoint_SetMaxMotorTorque(b2JointId jointId, float torque);
float b2RevoluteJoint_GetMaxMotorTorque(b2JointId jointId);
float b2RevoluteJoint_GetCurrentAngle(b2JointId jointId);
float b2RevoluteJoint_GetCurrentSpeed(b2JointId jointId);
float b2RevoluteJoint_GetCurrentMotorTorque(b2JointId jointId);
b2JointId b2CreateWeldJoint(b2WorldId worldId, const b2WeldJointDef * def);
void b2WeldJoint_SetLinearHertz(b2JointId jointId, float hertz);
float b2WeldJoint_GetLinearHertz(b2JointId jointId);
void b2WeldJoint_SetLinearDampingRatio(b2JointId jointId, float dampingRatio);
float b2WeldJoint_GetLinearDampingRatio(b2JointId jointId);
void b2WeldJoint_SetAngularHertz(b2JointId jointId, float hertz);
float b2WeldJoint_GetAngularHertz(b2JointId jointId);
void b2WeldJoint_SetAngularDampingRatio(b2JointId jointId, float dampingRatio);
float b2WeldJoint_GetAngularDampingRatio(b2JointId jointId);
b2JointId b2CreateWheelJoint(b2WorldId worldId, const b2WheelJointDef * def);
void b2WheelJoint_EnableSpring(b2JointId jointId, bool enableSpring);
bool b2WheelJoint_IsSpringEnabled(b2JointId jointId);
void b2WheelJoint_SetSpringHertz(b2JointId jointId, float hertz);
float b2WheelJoint_GetSpringHertz(b2JointId jointId);
void b2WheelJoint_SetSpringDampingRatio(b2JointId jointId, float dampingRatio);
float b2WheelJoint_GetSpringDampingRatio(b2JointId jointId);
void b2WheelJoint_EnableLimit(b2JointId jointId, bool enableLimit);
bool b2WheelJoint_IsLimitEnabled(b2JointId jointId);
float b2WheelJoint_GetLowerLimit(b2JointId jointId);
float b2WheelJoint_GetUpperLimit(b2JointId jointId);
void b2WheelJoint_SetLimits(b2JointId jointId, float lower, float upper);
void b2WheelJoint_EnableMotor(b2JointId jointId, bool enableMotor);
bool b2WheelJoint_IsMotorEnabled(b2JointId jointId);
void b2WheelJoint_SetTargetMotorSpeed(b2JointId jointId, float motorSpeed);
float b2WheelJoint_GetTargetMotorSpeed(b2JointId jointId);
void b2WheelJoint_SetMaxMotorTorque(b2JointId jointId, float torque);
float b2WheelJoint_GetMaxMotorTorque(b2JointId jointId);
float b2WheelJoint_GetCurrentMotorTorque(b2JointId jointId);
bool b2Contact_IsValid(b2ContactId id);
b2ContactData b2Contact_GetData(b2ContactId contactId);
bool b2ValidateRecording(const void * data, int size, int workerCount);
b2Replay * b2CreateReplay(const void * data, int size, int workerCount);
void b2DestroyReplay(b2Replay * player);
bool b2Replay_StepFrame(b2Replay * player);
b2WorldId b2Replay_GetWorldId(const b2Replay * player);
void b2Replay_Restart(b2Replay * player);
void b2Replay_SeekFrame(b2Replay * player, int targetFrame);
int b2Replay_GetFrame(const b2Replay * player);
b2ReplayInfo b2Replay_GetInfo(const b2Replay * player);
bool b2Replay_IsAtEnd(const b2Replay * player);
bool b2Replay_HasDiverged(const b2Replay * player);
int b2Replay_GetDivergeFrame(const b2Replay * player);
void b2Replay_SetKeyframePolicy(b2Replay * player, size_t budgetBytes, int minIntervalFrames);
size_t b2Replay_GetKeyframeBudget(const b2Replay * player);
int b2Replay_GetKeyframeMinInterval(const b2Replay * player);
int b2Replay_GetKeyframeInterval(const b2Replay * player);
size_t b2Replay_GetKeyframeBytes(const b2Replay * player);
void b2Replay_DrawFrameQueries(b2Replay * player, b2DebugDraw * draw, int queryIndex);
int b2Replay_GetFrameQueryCount(const b2Replay * player);
b2ReplayQueryInfo b2Replay_GetFrameQuery(const b2Replay * player, int index);
b2ReplayQueryHit b2Replay_GetFrameQueryHit(const b2Replay * player, int queryIndex, int hitIndex);
int b2Replay_GetBodyCount(const b2Replay * player);
b2BodyId b2Replay_GetBodyId(const b2Replay * player, int index);
]]

local M = {}
M.new = function(ctype, ...) return ffi.new(ctype, ...) end
do
    local count = ffi.new('size_t[1]')
    local records = ffi.C["SeleneBox2DGetAbiRecords"](count)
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
M["b2SetAllocator"] = ffi.C["b2SetAllocator"]
M["b2GetByteCount"] = ffi.C["b2GetByteCount"]
M["b2SetAssertCallback"] = ffi.C["b2SetAssertCallback"]
M["b2SetLogCallback"] = ffi.C["b2SetLogCallback"]
M["b2GetVersion"] = ffi.C["b2GetVersion"]
M["b2IsDoublePrecision"] = ffi.C["b2IsDoublePrecision"]
M["b2IsAVX2Available"] = ffi.C["b2IsAVX2Available"]
M["b2GetTicks"] = ffi.C["b2GetTicks"]
M["b2GetMilliseconds"] = ffi.C["b2GetMilliseconds"]
M["b2GetMillisecondsAndReset"] = ffi.C["b2GetMillisecondsAndReset"]
M["b2Yield"] = ffi.C["b2Yield"]
M["b2Hash"] = ffi.C["b2Hash"]
M["b2IsValidRay"] = ffi.C["b2IsValidRay"]
M["b2MakePolygon"] = ffi.C["b2MakePolygon"]
M["b2MakeOffsetPolygon"] = ffi.C["b2MakeOffsetPolygon"]
M["b2MakeOffsetRoundedPolygon"] = ffi.C["b2MakeOffsetRoundedPolygon"]
M["b2MakeSquare"] = ffi.C["b2MakeSquare"]
M["b2MakeBox"] = ffi.C["b2MakeBox"]
M["b2MakeRoundedBox"] = ffi.C["b2MakeRoundedBox"]
M["b2MakeOffsetBox"] = ffi.C["b2MakeOffsetBox"]
M["b2MakeOffsetRoundedBox"] = ffi.C["b2MakeOffsetRoundedBox"]
M["b2TransformPolygon"] = ffi.C["b2TransformPolygon"]
M["b2ComputeCircleMass"] = ffi.C["b2ComputeCircleMass"]
M["b2ComputeCapsuleMass"] = ffi.C["b2ComputeCapsuleMass"]
M["b2ComputePolygonMass"] = ffi.C["b2ComputePolygonMass"]
M["b2ComputeCircleBounds"] = ffi.C["b2ComputeCircleBounds"]
M["b2ComputeCapsuleBounds"] = ffi.C["b2ComputeCapsuleBounds"]
M["b2ComputePolygonBounds"] = ffi.C["b2ComputePolygonBounds"]
M["b2ComputeSegmentBounds"] = ffi.C["b2ComputeSegmentBounds"]
M["b2PointInCircle"] = ffi.C["b2PointInCircle"]
M["b2PointInCapsule"] = ffi.C["b2PointInCapsule"]
M["b2PointInPolygon"] = ffi.C["b2PointInPolygon"]
M["b2CastRayCircle"] = ffi.C["b2CastRayCircle"]
M["b2CastRayCapsule"] = ffi.C["b2CastRayCapsule"]
M["b2CastRaySegment"] = ffi.C["b2CastRaySegment"]
M["b2CastRayPolygon"] = ffi.C["b2CastRayPolygon"]
M["b2CastShapeCircle"] = ffi.C["b2CastShapeCircle"]
M["b2CastShapeCapsule"] = ffi.C["b2CastShapeCapsule"]
M["b2CastShapeSegment"] = ffi.C["b2CastShapeSegment"]
M["b2CastShapePolygon"] = ffi.C["b2CastShapePolygon"]
M["b2ComputeHull"] = ffi.C["b2ComputeHull"]
M["b2ValidateHull"] = ffi.C["b2ValidateHull"]
M["b2ComputeChains"] = ffi.C["b2ComputeChains"]
M["b2FreeChains"] = ffi.C["b2FreeChains"]
M["b2ComputeSegmentDistance"] = ffi.C["b2ComputeSegmentDistance"]
M["b2ComputeShapeDistance"] = ffi.C["b2ComputeShapeDistance"]
M["b2CastShape"] = ffi.C["b2CastShape"]
M["b2MakeProxy"] = ffi.C["b2MakeProxy"]
M["b2MakeOffsetProxy"] = ffi.C["b2MakeOffsetProxy"]
M["b2GetSweepTransform"] = ffi.C["b2GetSweepTransform"]
M["b2ComputeTimeOfImpact"] = ffi.C["b2ComputeTimeOfImpact"]
M["b2CollideCircles"] = ffi.C["b2CollideCircles"]
M["b2CollideCapsuleAndCircle"] = ffi.C["b2CollideCapsuleAndCircle"]
M["b2CollideSegmentAndCircle"] = ffi.C["b2CollideSegmentAndCircle"]
M["b2CollidePolygonAndCircle"] = ffi.C["b2CollidePolygonAndCircle"]
M["b2CollideCapsules"] = ffi.C["b2CollideCapsules"]
M["b2CollideSegmentAndCapsule"] = ffi.C["b2CollideSegmentAndCapsule"]
M["b2CollidePolygonAndCapsule"] = ffi.C["b2CollidePolygonAndCapsule"]
M["b2CollidePolygons"] = ffi.C["b2CollidePolygons"]
M["b2CollideSegmentAndPolygon"] = ffi.C["b2CollideSegmentAndPolygon"]
M["b2CollideChainSegmentAndCircle"] = ffi.C["b2CollideChainSegmentAndCircle"]
M["b2CollideChainSegmentAndCapsule"] = ffi.C["b2CollideChainSegmentAndCapsule"]
M["b2CollideChainSegmentAndPolygon"] = ffi.C["b2CollideChainSegmentAndPolygon"]
M["b2CreateDynamicTree"] = ffi.C["b2CreateDynamicTree"]
M["b2DestroyDynamicTree"] = ffi.C["b2DestroyDynamicTree"]
M["b2CreateTreeProxy"] = ffi.C["b2CreateTreeProxy"]
M["b2DestroyTreeProxy"] = ffi.C["b2DestroyTreeProxy"]
M["b2DynamicTree_MoveProxy"] = ffi.C["b2DynamicTree_MoveProxy"]
M["b2DynamicTree_SetCategoryBits"] = ffi.C["b2DynamicTree_SetCategoryBits"]
M["b2DynamicTree_GetCategoryBits"] = ffi.C["b2DynamicTree_GetCategoryBits"]
M["b2DynamicTree_OverlapAABB"] = ffi.C["b2DynamicTree_OverlapAABB"]
M["b2DynamicTree_OverlapAABBAll"] = ffi.C["b2DynamicTree_OverlapAABBAll"]
M["b2DynamicTree_CastRay"] = ffi.C["b2DynamicTree_CastRay"]
M["b2DynamicTree_CastBox"] = ffi.C["b2DynamicTree_CastBox"]
M["b2DynamicTree_GetHeight"] = ffi.C["b2DynamicTree_GetHeight"]
M["b2DynamicTree_GetAreaRatio"] = ffi.C["b2DynamicTree_GetAreaRatio"]
M["b2DynamicTree_GetRootBounds"] = ffi.C["b2DynamicTree_GetRootBounds"]
M["b2DynamicTree_GetProxyCount"] = ffi.C["b2DynamicTree_GetProxyCount"]
M["b2DynamicTree_GetByteCount"] = ffi.C["b2DynamicTree_GetByteCount"]
M["b2DynamicTree_GetUserData"] = ffi.C["b2DynamicTree_GetUserData"]
M["b2DynamicTree_GetProxyBounds"] = ffi.C["b2DynamicTree_GetProxyBounds"]
M["b2DynamicTree_Validate"] = ffi.C["b2DynamicTree_Validate"]
M["b2SolvePlanes"] = ffi.C["b2SolvePlanes"]
M["b2ClipVector"] = ffi.C["b2ClipVector"]
M["b2IsValidFloat"] = ffi.C["b2IsValidFloat"]
M["b2IsValidVec2"] = ffi.C["b2IsValidVec2"]
M["b2IsValidRot"] = ffi.C["b2IsValidRot"]
M["b2IsValidTransform"] = ffi.C["b2IsValidTransform"]
M["b2IsValidAABB"] = ffi.C["b2IsValidAABB"]
M["b2IsValidPlane"] = ffi.C["b2IsValidPlane"]
M["b2IsValidPos"] = ffi.C["b2IsValidPos"]
M["b2IsValidWorldTransform"] = ffi.C["b2IsValidWorldTransform"]
M["b2Atan2"] = ffi.C["b2Atan2"]
M["b2ComputeCosSin"] = ffi.C["b2ComputeCosSin"]
M["b2ComputeRotationBetweenUnitVectors"] = ffi.C["b2ComputeRotationBetweenUnitVectors"]
M["b2SetLengthUnitsPerMeter"] = ffi.C["b2SetLengthUnitsPerMeter"]
M["b2GetLengthUnitsPerMeter"] = ffi.C["b2GetLengthUnitsPerMeter"]
M["b2DefaultWorldDef"] = ffi.C["b2DefaultWorldDef"]
M["b2DefaultBodyDef"] = ffi.C["b2DefaultBodyDef"]
M["b2DefaultFilter"] = ffi.C["b2DefaultFilter"]
M["b2DefaultQueryFilter"] = ffi.C["b2DefaultQueryFilter"]
M["b2DefaultSurfaceMaterial"] = ffi.C["b2DefaultSurfaceMaterial"]
M["b2DefaultShapeDef"] = ffi.C["b2DefaultShapeDef"]
M["b2DefaultChainDef"] = ffi.C["b2DefaultChainDef"]
M["b2DefaultDistanceJointDef"] = ffi.C["b2DefaultDistanceJointDef"]
M["b2DefaultFilterJointDef"] = ffi.C["b2DefaultFilterJointDef"]
M["b2DefaultMotorJointDef"] = ffi.C["b2DefaultMotorJointDef"]
M["b2DefaultMoverJointDef"] = ffi.C["b2DefaultMoverJointDef"]
M["b2DefaultPogoJointDef"] = ffi.C["b2DefaultPogoJointDef"]
M["b2DefaultPrismaticJointDef"] = ffi.C["b2DefaultPrismaticJointDef"]
M["b2DefaultRevoluteJointDef"] = ffi.C["b2DefaultRevoluteJointDef"]
M["b2DefaultWeldJointDef"] = ffi.C["b2DefaultWeldJointDef"]
M["b2DefaultWheelJointDef"] = ffi.C["b2DefaultWheelJointDef"]
M["b2DefaultExplosionDef"] = ffi.C["b2DefaultExplosionDef"]
M["b2GetGraphColor"] = ffi.C["b2GetGraphColor"]
M["b2DefaultDebugDraw"] = ffi.C["b2DefaultDebugDraw"]
M["b2CreateWorld"] = ffi.C["b2CreateWorld"]
M["b2DestroyWorld"] = ffi.C["b2DestroyWorld"]
M["b2World_IsValid"] = ffi.C["b2World_IsValid"]
M["b2World_Step"] = ffi.C["b2World_Step"]
M["b2World_BeginStep"] = ffi.C["b2World_BeginStep"]
M["b2World_ContinueStep"] = ffi.C["b2World_ContinueStep"]
M["b2World_Draw"] = ffi.C["b2World_Draw"]
M["b2World_GetBounds"] = ffi.C["b2World_GetBounds"]
M["b2World_GetBodyEvents"] = ffi.C["b2World_GetBodyEvents"]
M["b2World_GetSensorEvents"] = ffi.C["b2World_GetSensorEvents"]
M["b2World_GetContactEvents"] = ffi.C["b2World_GetContactEvents"]
M["b2World_GetJointEvents"] = ffi.C["b2World_GetJointEvents"]
M["b2World_OverlapAABB"] = ffi.C["b2World_OverlapAABB"]
M["b2World_OverlapShape"] = ffi.C["b2World_OverlapShape"]
M["b2World_CastRay"] = ffi.C["b2World_CastRay"]
M["b2World_CastRayClosest"] = ffi.C["b2World_CastRayClosest"]
M["b2World_CastShape"] = ffi.C["b2World_CastShape"]
M["b2World_CastMover"] = ffi.C["b2World_CastMover"]
M["b2World_CollideMover"] = ffi.C["b2World_CollideMover"]
M["b2World_EnableSleeping"] = ffi.C["b2World_EnableSleeping"]
M["b2World_IsSleepingEnabled"] = ffi.C["b2World_IsSleepingEnabled"]
M["b2World_EnableContinuous"] = ffi.C["b2World_EnableContinuous"]
M["b2World_IsContinuousEnabled"] = ffi.C["b2World_IsContinuousEnabled"]
M["b2World_SetRestitutionThreshold"] = ffi.C["b2World_SetRestitutionThreshold"]
M["b2World_GetRestitutionThreshold"] = ffi.C["b2World_GetRestitutionThreshold"]
M["b2World_SetRestitutionIterations"] = ffi.C["b2World_SetRestitutionIterations"]
M["b2World_GetRestitutionIterations"] = ffi.C["b2World_GetRestitutionIterations"]
M["b2World_EnableRestitutionPropagation"] = ffi.C["b2World_EnableRestitutionPropagation"]
M["b2World_IsRestitutionPropagationEnabled"] = ffi.C["b2World_IsRestitutionPropagationEnabled"]
M["b2World_SetHitEventThreshold"] = ffi.C["b2World_SetHitEventThreshold"]
M["b2World_GetHitEventThreshold"] = ffi.C["b2World_GetHitEventThreshold"]
M["b2World_SetCustomFilterCallback"] = ffi.C["b2World_SetCustomFilterCallback"]
M["b2World_SetPreSolveCallback"] = ffi.C["b2World_SetPreSolveCallback"]
M["b2World_SetGravity"] = ffi.C["b2World_SetGravity"]
M["b2World_GetGravity"] = ffi.C["b2World_GetGravity"]
M["b2World_Explode"] = ffi.C["b2World_Explode"]
M["b2World_SetContactTuning"] = ffi.C["b2World_SetContactTuning"]
M["b2World_GetContactTuning"] = ffi.C["b2World_GetContactTuning"]
M["b2World_SetContactRecycleDistance"] = ffi.C["b2World_SetContactRecycleDistance"]
M["b2World_GetContactRecycleDistance"] = ffi.C["b2World_GetContactRecycleDistance"]
M["b2World_SetMaxLinearSpeed"] = ffi.C["b2World_SetMaxLinearSpeed"]
M["b2World_GetMaxLinearSpeed"] = ffi.C["b2World_GetMaxLinearSpeed"]
M["b2World_EnableWarmStarting"] = ffi.C["b2World_EnableWarmStarting"]
M["b2World_IsWarmStartingEnabled"] = ffi.C["b2World_IsWarmStartingEnabled"]
M["b2World_EnableSSE2Fallback"] = ffi.C["b2World_EnableSSE2Fallback"]
M["b2World_GetAwakeBodyCount"] = ffi.C["b2World_GetAwakeBodyCount"]
M["b2World_GetProfile"] = ffi.C["b2World_GetProfile"]
M["b2World_GetCounters"] = ffi.C["b2World_GetCounters"]
M["b2World_GetMaxCapacity"] = ffi.C["b2World_GetMaxCapacity"]
M["b2World_SetUserData"] = ffi.C["b2World_SetUserData"]
M["b2World_GetUserData"] = ffi.C["b2World_GetUserData"]
M["b2World_SetFrictionCallback"] = ffi.C["b2World_SetFrictionCallback"]
M["b2World_SetRestitutionCallback"] = ffi.C["b2World_SetRestitutionCallback"]
M["b2World_SetWorkerCount"] = ffi.C["b2World_SetWorkerCount"]
M["b2World_GetWorkerCount"] = ffi.C["b2World_GetWorkerCount"]
M["b2World_DumpMemoryStats"] = ffi.C["b2World_DumpMemoryStats"]
M["b2World_RebuildStaticTree"] = ffi.C["b2World_RebuildStaticTree"]
M["b2World_GetStateHash"] = ffi.C["b2World_GetStateHash"]
M["b2CreateRecording"] = ffi.C["b2CreateRecording"]
M["b2DestroyRecording"] = ffi.C["b2DestroyRecording"]
M["b2Recording_GetData"] = ffi.C["b2Recording_GetData"]
M["b2Recording_GetSize"] = ffi.C["b2Recording_GetSize"]
M["b2World_StartRecording"] = ffi.C["b2World_StartRecording"]
M["b2World_StopRecording"] = ffi.C["b2World_StopRecording"]
M["b2Recording_SaveToFile"] = ffi.C["b2Recording_SaveToFile"]
M["b2CreateRecordingFromFile"] = ffi.C["b2CreateRecordingFromFile"]
M["b2World_GetSnapshot"] = ffi.C["b2World_GetSnapshot"]
M["b2World_RestoreFromSnapshot"] = ffi.C["b2World_RestoreFromSnapshot"]
M["b2CreateWorldFromSnapshot"] = ffi.C["b2CreateWorldFromSnapshot"]
M["b2CreateBody"] = ffi.C["b2CreateBody"]
M["b2DestroyBody"] = ffi.C["b2DestroyBody"]
M["b2Body_IsValid"] = ffi.C["b2Body_IsValid"]
M["b2Body_GetType"] = ffi.C["b2Body_GetType"]
M["b2Body_SetType"] = ffi.C["b2Body_SetType"]
M["b2Body_SetName"] = ffi.C["b2Body_SetName"]
M["b2Body_GetName"] = ffi.C["b2Body_GetName"]
M["b2Body_SetUserData"] = ffi.C["b2Body_SetUserData"]
M["b2Body_GetUserData"] = ffi.C["b2Body_GetUserData"]
M["b2Body_GetPosition"] = ffi.C["b2Body_GetPosition"]
M["b2Body_GetRotation"] = ffi.C["b2Body_GetRotation"]
M["b2Body_GetTransform"] = ffi.C["b2Body_GetTransform"]
M["b2Body_SetTransform"] = ffi.C["b2Body_SetTransform"]
M["b2Body_GetLocalPoint"] = ffi.C["b2Body_GetLocalPoint"]
M["b2Body_GetWorldPoint"] = ffi.C["b2Body_GetWorldPoint"]
M["b2Body_GetLocalVector"] = ffi.C["b2Body_GetLocalVector"]
M["b2Body_GetWorldVector"] = ffi.C["b2Body_GetWorldVector"]
M["b2Body_GetLinearVelocity"] = ffi.C["b2Body_GetLinearVelocity"]
M["b2Body_GetAngularVelocity"] = ffi.C["b2Body_GetAngularVelocity"]
M["b2Body_SetLinearVelocity"] = ffi.C["b2Body_SetLinearVelocity"]
M["b2Body_SetAngularVelocity"] = ffi.C["b2Body_SetAngularVelocity"]
M["b2Body_SetTargetTransform"] = ffi.C["b2Body_SetTargetTransform"]
M["b2Body_GetLocalPointVelocity"] = ffi.C["b2Body_GetLocalPointVelocity"]
M["b2Body_GetWorldPointVelocity"] = ffi.C["b2Body_GetWorldPointVelocity"]
M["b2Body_ApplyForce"] = ffi.C["b2Body_ApplyForce"]
M["b2Body_ApplyForceToCenter"] = ffi.C["b2Body_ApplyForceToCenter"]
M["b2Body_ApplyTorque"] = ffi.C["b2Body_ApplyTorque"]
M["b2Body_ClearForces"] = ffi.C["b2Body_ClearForces"]
M["b2Body_ApplyLinearImpulse"] = ffi.C["b2Body_ApplyLinearImpulse"]
M["b2Body_ApplyLinearImpulseToCenter"] = ffi.C["b2Body_ApplyLinearImpulseToCenter"]
M["b2Body_ApplyAngularImpulse"] = ffi.C["b2Body_ApplyAngularImpulse"]
M["b2Body_GetMass"] = ffi.C["b2Body_GetMass"]
M["b2Body_GetRotationalInertia"] = ffi.C["b2Body_GetRotationalInertia"]
M["b2Body_GetLocalCenter"] = ffi.C["b2Body_GetLocalCenter"]
M["b2Body_GetWorldCenter"] = ffi.C["b2Body_GetWorldCenter"]
M["b2Body_SetMassData"] = ffi.C["b2Body_SetMassData"]
M["b2Body_GetMassData"] = ffi.C["b2Body_GetMassData"]
M["b2Body_UpdateMassFromShapes"] = ffi.C["b2Body_UpdateMassFromShapes"]
M["b2Body_SetLinearDamping"] = ffi.C["b2Body_SetLinearDamping"]
M["b2Body_GetLinearDamping"] = ffi.C["b2Body_GetLinearDamping"]
M["b2Body_SetAngularDamping"] = ffi.C["b2Body_SetAngularDamping"]
M["b2Body_GetAngularDamping"] = ffi.C["b2Body_GetAngularDamping"]
M["b2Body_SetGravityScale"] = ffi.C["b2Body_SetGravityScale"]
M["b2Body_GetGravityScale"] = ffi.C["b2Body_GetGravityScale"]
M["b2Body_IsAwake"] = ffi.C["b2Body_IsAwake"]
M["b2Body_SetAwake"] = ffi.C["b2Body_SetAwake"]
M["b2Body_WakeTouching"] = ffi.C["b2Body_WakeTouching"]
M["b2Body_EnableSleeping"] = ffi.C["b2Body_EnableSleeping"]
M["b2Body_IsSleepingEnabled"] = ffi.C["b2Body_IsSleepingEnabled"]
M["b2Body_SetSleepThreshold"] = ffi.C["b2Body_SetSleepThreshold"]
M["b2Body_GetSleepThreshold"] = ffi.C["b2Body_GetSleepThreshold"]
M["b2Body_SetSafetyFactor"] = ffi.C["b2Body_SetSafetyFactor"]
M["b2Body_GetSafetyFactor"] = ffi.C["b2Body_GetSafetyFactor"]
M["b2Body_IsEnabled"] = ffi.C["b2Body_IsEnabled"]
M["b2Body_Disable"] = ffi.C["b2Body_Disable"]
M["b2Body_Enable"] = ffi.C["b2Body_Enable"]
M["b2Body_SetMotionLocks"] = ffi.C["b2Body_SetMotionLocks"]
M["b2Body_GetMotionLocks"] = ffi.C["b2Body_GetMotionLocks"]
M["b2Body_SetBullet"] = ffi.C["b2Body_SetBullet"]
M["b2Body_IsBullet"] = ffi.C["b2Body_IsBullet"]
M["b2Body_EnableContactRecycling"] = ffi.C["b2Body_EnableContactRecycling"]
M["b2Body_IsContactRecyclingEnabled"] = ffi.C["b2Body_IsContactRecyclingEnabled"]
M["b2Body_EnableContactEvents"] = ffi.C["b2Body_EnableContactEvents"]
M["b2Body_EnableHitEvents"] = ffi.C["b2Body_EnableHitEvents"]
M["b2Body_GetWorld"] = ffi.C["b2Body_GetWorld"]
M["b2Body_GetShapeCount"] = ffi.C["b2Body_GetShapeCount"]
M["b2Body_GetShapes"] = ffi.C["b2Body_GetShapes"]
M["b2Body_GetJointCount"] = ffi.C["b2Body_GetJointCount"]
M["b2Body_GetJoints"] = ffi.C["b2Body_GetJoints"]
M["b2Body_GetContactCapacity"] = ffi.C["b2Body_GetContactCapacity"]
M["b2Body_GetContactData"] = ffi.C["b2Body_GetContactData"]
M["b2Body_ComputeBounds"] = ffi.C["b2Body_ComputeBounds"]
M["b2Body_GetMinExtent"] = ffi.C["b2Body_GetMinExtent"]
M["b2Body_GetMaxExtent"] = ffi.C["b2Body_GetMaxExtent"]
M["b2Body_GetMaxExtentFromOrigin"] = ffi.C["b2Body_GetMaxExtentFromOrigin"]
M["b2CreateCircleShape"] = ffi.C["b2CreateCircleShape"]
M["b2CreateSegmentShape"] = ffi.C["b2CreateSegmentShape"]
M["b2CreateChainSegmentShape"] = ffi.C["b2CreateChainSegmentShape"]
M["b2CreateCapsuleShape"] = ffi.C["b2CreateCapsuleShape"]
M["b2CreatePolygonShape"] = ffi.C["b2CreatePolygonShape"]
M["b2DestroyShape"] = ffi.C["b2DestroyShape"]
M["b2Shape_IsValid"] = ffi.C["b2Shape_IsValid"]
M["b2Shape_GetType"] = ffi.C["b2Shape_GetType"]
M["b2Shape_GetBody"] = ffi.C["b2Shape_GetBody"]
M["b2Shape_GetWorld"] = ffi.C["b2Shape_GetWorld"]
M["b2Shape_IsSensor"] = ffi.C["b2Shape_IsSensor"]
M["b2Shape_SetUserData"] = ffi.C["b2Shape_SetUserData"]
M["b2Shape_GetUserData"] = ffi.C["b2Shape_GetUserData"]
M["b2Shape_SetDensity"] = ffi.C["b2Shape_SetDensity"]
M["b2Shape_GetDensity"] = ffi.C["b2Shape_GetDensity"]
M["b2Shape_SetFriction"] = ffi.C["b2Shape_SetFriction"]
M["b2Shape_GetFriction"] = ffi.C["b2Shape_GetFriction"]
M["b2Shape_SetRestitution"] = ffi.C["b2Shape_SetRestitution"]
M["b2Shape_GetRestitution"] = ffi.C["b2Shape_GetRestitution"]
M["b2Shape_SetUserMaterial"] = ffi.C["b2Shape_SetUserMaterial"]
M["b2Shape_GetUserMaterial"] = ffi.C["b2Shape_GetUserMaterial"]
M["b2Shape_SetSurfaceMaterial"] = ffi.C["b2Shape_SetSurfaceMaterial"]
M["b2Shape_GetSurfaceMaterial"] = ffi.C["b2Shape_GetSurfaceMaterial"]
M["b2Shape_GetFilter"] = ffi.C["b2Shape_GetFilter"]
M["b2Shape_SetFilter"] = ffi.C["b2Shape_SetFilter"]
M["b2Shape_EnableSensorEvents"] = ffi.C["b2Shape_EnableSensorEvents"]
M["b2Shape_AreSensorEventsEnabled"] = ffi.C["b2Shape_AreSensorEventsEnabled"]
M["b2Shape_EnableContactEvents"] = ffi.C["b2Shape_EnableContactEvents"]
M["b2Shape_AreContactEventsEnabled"] = ffi.C["b2Shape_AreContactEventsEnabled"]
M["b2Shape_EnablePreSolveEvents"] = ffi.C["b2Shape_EnablePreSolveEvents"]
M["b2Shape_ArePreSolveEventsEnabled"] = ffi.C["b2Shape_ArePreSolveEventsEnabled"]
M["b2Shape_EnableHitEvents"] = ffi.C["b2Shape_EnableHitEvents"]
M["b2Shape_AreHitEventsEnabled"] = ffi.C["b2Shape_AreHitEventsEnabled"]
M["b2Shape_TestPoint"] = ffi.C["b2Shape_TestPoint"]
M["b2Shape_CastRay"] = ffi.C["b2Shape_CastRay"]
M["b2Shape_GetCircle"] = ffi.C["b2Shape_GetCircle"]
M["b2Shape_GetSegment"] = ffi.C["b2Shape_GetSegment"]
M["b2Shape_GetChainSegment"] = ffi.C["b2Shape_GetChainSegment"]
M["b2Shape_GetCapsule"] = ffi.C["b2Shape_GetCapsule"]
M["b2Shape_GetPolygon"] = ffi.C["b2Shape_GetPolygon"]
M["b2Shape_SetCircle"] = ffi.C["b2Shape_SetCircle"]
M["b2Shape_SetCapsule"] = ffi.C["b2Shape_SetCapsule"]
M["b2Shape_SetSegment"] = ffi.C["b2Shape_SetSegment"]
M["b2Shape_SetPolygon"] = ffi.C["b2Shape_SetPolygon"]
M["b2Shape_SetChainSegment"] = ffi.C["b2Shape_SetChainSegment"]
M["b2Shape_GetParentChain"] = ffi.C["b2Shape_GetParentChain"]
M["b2Shape_GetContactCapacity"] = ffi.C["b2Shape_GetContactCapacity"]
M["b2Shape_GetContactData"] = ffi.C["b2Shape_GetContactData"]
M["b2Shape_GetSensorCapacity"] = ffi.C["b2Shape_GetSensorCapacity"]
M["b2Shape_GetSensorData"] = ffi.C["b2Shape_GetSensorData"]
M["b2Shape_GetBounds"] = ffi.C["b2Shape_GetBounds"]
M["b2Shape_ComputeMassData"] = ffi.C["b2Shape_ComputeMassData"]
M["b2Shape_GetClosestPoint"] = ffi.C["b2Shape_GetClosestPoint"]
M["b2Shape_ApplyWind"] = ffi.C["b2Shape_ApplyWind"]
M["b2CreateChain"] = ffi.C["b2CreateChain"]
M["b2DestroyChain"] = ffi.C["b2DestroyChain"]
M["b2Chain_GetWorld"] = ffi.C["b2Chain_GetWorld"]
M["b2Chain_GetSegmentCount"] = ffi.C["b2Chain_GetSegmentCount"]
M["b2Chain_GetSegments"] = ffi.C["b2Chain_GetSegments"]
M["b2Chain_SetAllSurfaceMaterials"] = ffi.C["b2Chain_SetAllSurfaceMaterials"]
M["b2Chain_SetSurfaceMaterial"] = ffi.C["b2Chain_SetSurfaceMaterial"]
M["b2Chain_GetSurfaceMaterial"] = ffi.C["b2Chain_GetSurfaceMaterial"]
M["b2Chain_IsValid"] = ffi.C["b2Chain_IsValid"]
M["b2DestroyJoint"] = ffi.C["b2DestroyJoint"]
M["b2Joint_IsValid"] = ffi.C["b2Joint_IsValid"]
M["b2Joint_GetType"] = ffi.C["b2Joint_GetType"]
M["b2Joint_GetBodyA"] = ffi.C["b2Joint_GetBodyA"]
M["b2Joint_GetBodyB"] = ffi.C["b2Joint_GetBodyB"]
M["b2Joint_GetWorld"] = ffi.C["b2Joint_GetWorld"]
M["b2Joint_SetLocalFrameA"] = ffi.C["b2Joint_SetLocalFrameA"]
M["b2Joint_GetLocalFrameA"] = ffi.C["b2Joint_GetLocalFrameA"]
M["b2Joint_SetLocalFrameB"] = ffi.C["b2Joint_SetLocalFrameB"]
M["b2Joint_GetLocalFrameB"] = ffi.C["b2Joint_GetLocalFrameB"]
M["b2Joint_SetCollideConnected"] = ffi.C["b2Joint_SetCollideConnected"]
M["b2Joint_GetCollideConnected"] = ffi.C["b2Joint_GetCollideConnected"]
M["b2Joint_SetUserData"] = ffi.C["b2Joint_SetUserData"]
M["b2Joint_GetUserData"] = ffi.C["b2Joint_GetUserData"]
M["b2Joint_WakeBodies"] = ffi.C["b2Joint_WakeBodies"]
M["b2Joint_GetConstraintForce"] = ffi.C["b2Joint_GetConstraintForce"]
M["b2Joint_GetConstraintTorque"] = ffi.C["b2Joint_GetConstraintTorque"]
M["b2Joint_GetLinearSeparation"] = ffi.C["b2Joint_GetLinearSeparation"]
M["b2Joint_GetAngularSeparation"] = ffi.C["b2Joint_GetAngularSeparation"]
M["b2Joint_SetConstraintTuning"] = ffi.C["b2Joint_SetConstraintTuning"]
M["b2Joint_GetConstraintTuning"] = ffi.C["b2Joint_GetConstraintTuning"]
M["b2Joint_SetForceThreshold"] = ffi.C["b2Joint_SetForceThreshold"]
M["b2Joint_GetForceThreshold"] = ffi.C["b2Joint_GetForceThreshold"]
M["b2Joint_SetTorqueThreshold"] = ffi.C["b2Joint_SetTorqueThreshold"]
M["b2Joint_GetTorqueThreshold"] = ffi.C["b2Joint_GetTorqueThreshold"]
M["b2CreateDistanceJoint"] = ffi.C["b2CreateDistanceJoint"]
M["b2DistanceJoint_SetRestLength"] = ffi.C["b2DistanceJoint_SetRestLength"]
M["b2DistanceJoint_GetRestLength"] = ffi.C["b2DistanceJoint_GetRestLength"]
M["b2DistanceJoint_EnableSpring"] = ffi.C["b2DistanceJoint_EnableSpring"]
M["b2DistanceJoint_IsSpringEnabled"] = ffi.C["b2DistanceJoint_IsSpringEnabled"]
M["b2DistanceJoint_SetSpringForceRange"] = ffi.C["b2DistanceJoint_SetSpringForceRange"]
M["b2DistanceJoint_GetSpringForceRange"] = ffi.C["b2DistanceJoint_GetSpringForceRange"]
M["b2DistanceJoint_SetSpringHertz"] = ffi.C["b2DistanceJoint_SetSpringHertz"]
M["b2DistanceJoint_SetSpringDampingRatio"] = ffi.C["b2DistanceJoint_SetSpringDampingRatio"]
M["b2DistanceJoint_GetSpringHertz"] = ffi.C["b2DistanceJoint_GetSpringHertz"]
M["b2DistanceJoint_GetSpringDampingRatio"] = ffi.C["b2DistanceJoint_GetSpringDampingRatio"]
M["b2DistanceJoint_GetSpringForce"] = ffi.C["b2DistanceJoint_GetSpringForce"]
M["b2DistanceJoint_EnableLimit"] = ffi.C["b2DistanceJoint_EnableLimit"]
M["b2DistanceJoint_IsLimitEnabled"] = ffi.C["b2DistanceJoint_IsLimitEnabled"]
M["b2DistanceJoint_SetLimits"] = ffi.C["b2DistanceJoint_SetLimits"]
M["b2DistanceJoint_GetLowerLimit"] = ffi.C["b2DistanceJoint_GetLowerLimit"]
M["b2DistanceJoint_GetUpperLimit"] = ffi.C["b2DistanceJoint_GetUpperLimit"]
M["b2DistanceJoint_GetCurrentLength"] = ffi.C["b2DistanceJoint_GetCurrentLength"]
M["b2DistanceJoint_EnableMotor"] = ffi.C["b2DistanceJoint_EnableMotor"]
M["b2DistanceJoint_IsMotorEnabled"] = ffi.C["b2DistanceJoint_IsMotorEnabled"]
M["b2DistanceJoint_SetTargetMotorSpeed"] = ffi.C["b2DistanceJoint_SetTargetMotorSpeed"]
M["b2DistanceJoint_GetTargetMotorSpeed"] = ffi.C["b2DistanceJoint_GetTargetMotorSpeed"]
M["b2DistanceJoint_SetMaxMotorForce"] = ffi.C["b2DistanceJoint_SetMaxMotorForce"]
M["b2DistanceJoint_GetMaxMotorForce"] = ffi.C["b2DistanceJoint_GetMaxMotorForce"]
M["b2DistanceJoint_GetCurrentMotorForce"] = ffi.C["b2DistanceJoint_GetCurrentMotorForce"]
M["b2CreateFilterJoint"] = ffi.C["b2CreateFilterJoint"]
M["b2CreateMotorJoint"] = ffi.C["b2CreateMotorJoint"]
M["b2MotorJoint_SetLinearVelocity"] = ffi.C["b2MotorJoint_SetLinearVelocity"]
M["b2MotorJoint_GetLinearVelocity"] = ffi.C["b2MotorJoint_GetLinearVelocity"]
M["b2MotorJoint_SetAngularVelocity"] = ffi.C["b2MotorJoint_SetAngularVelocity"]
M["b2MotorJoint_GetAngularVelocity"] = ffi.C["b2MotorJoint_GetAngularVelocity"]
M["b2MotorJoint_SetMaxVelocityForce"] = ffi.C["b2MotorJoint_SetMaxVelocityForce"]
M["b2MotorJoint_GetMaxVelocityForce"] = ffi.C["b2MotorJoint_GetMaxVelocityForce"]
M["b2MotorJoint_SetMaxVelocityTorque"] = ffi.C["b2MotorJoint_SetMaxVelocityTorque"]
M["b2MotorJoint_GetMaxVelocityTorque"] = ffi.C["b2MotorJoint_GetMaxVelocityTorque"]
M["b2MotorJoint_SetLinearHertz"] = ffi.C["b2MotorJoint_SetLinearHertz"]
M["b2MotorJoint_GetLinearHertz"] = ffi.C["b2MotorJoint_GetLinearHertz"]
M["b2MotorJoint_SetLinearDampingRatio"] = ffi.C["b2MotorJoint_SetLinearDampingRatio"]
M["b2MotorJoint_GetLinearDampingRatio"] = ffi.C["b2MotorJoint_GetLinearDampingRatio"]
M["b2MotorJoint_SetAngularHertz"] = ffi.C["b2MotorJoint_SetAngularHertz"]
M["b2MotorJoint_GetAngularHertz"] = ffi.C["b2MotorJoint_GetAngularHertz"]
M["b2MotorJoint_SetAngularDampingRatio"] = ffi.C["b2MotorJoint_SetAngularDampingRatio"]
M["b2MotorJoint_GetAngularDampingRatio"] = ffi.C["b2MotorJoint_GetAngularDampingRatio"]
M["b2MotorJoint_SetMaxSpringForce"] = ffi.C["b2MotorJoint_SetMaxSpringForce"]
M["b2MotorJoint_GetMaxSpringForce"] = ffi.C["b2MotorJoint_GetMaxSpringForce"]
M["b2MotorJoint_SetMaxSpringTorque"] = ffi.C["b2MotorJoint_SetMaxSpringTorque"]
M["b2MotorJoint_GetMaxSpringTorque"] = ffi.C["b2MotorJoint_GetMaxSpringTorque"]
M["b2CreateMoverJoint"] = ffi.C["b2CreateMoverJoint"]
M["b2MoverJoint_SetLinearVelocity"] = ffi.C["b2MoverJoint_SetLinearVelocity"]
M["b2MoverJoint_GetLinearVelocity"] = ffi.C["b2MoverJoint_GetLinearVelocity"]
M["b2MoverJoint_SetMaxVelocityForce"] = ffi.C["b2MoverJoint_SetMaxVelocityForce"]
M["b2MoverJoint_GetMaxVelocityForce"] = ffi.C["b2MoverJoint_GetMaxVelocityForce"]
M["b2CreatePogoJoint"] = ffi.C["b2CreatePogoJoint"]
M["b2PogoJoint_SetRestLength"] = ffi.C["b2PogoJoint_SetRestLength"]
M["b2PogoJoint_GetRestLength"] = ffi.C["b2PogoJoint_GetRestLength"]
M["b2PogoJoint_SetSpringHertz"] = ffi.C["b2PogoJoint_SetSpringHertz"]
M["b2PogoJoint_GetSpringHertz"] = ffi.C["b2PogoJoint_GetSpringHertz"]
M["b2PogoJoint_SetSpringDampingRatio"] = ffi.C["b2PogoJoint_SetSpringDampingRatio"]
M["b2PogoJoint_GetSpringDampingRatio"] = ffi.C["b2PogoJoint_GetSpringDampingRatio"]
M["b2PogoJoint_GetCurrentLength"] = ffi.C["b2PogoJoint_GetCurrentLength"]
M["b2PogoJoint_GetCurrentSpeed"] = ffi.C["b2PogoJoint_GetCurrentSpeed"]
M["b2PogoJoint_GetImpulse"] = ffi.C["b2PogoJoint_GetImpulse"]
M["b2CreatePrismaticJoint"] = ffi.C["b2CreatePrismaticJoint"]
M["b2PrismaticJoint_EnableSpring"] = ffi.C["b2PrismaticJoint_EnableSpring"]
M["b2PrismaticJoint_IsSpringEnabled"] = ffi.C["b2PrismaticJoint_IsSpringEnabled"]
M["b2PrismaticJoint_SetSpringHertz"] = ffi.C["b2PrismaticJoint_SetSpringHertz"]
M["b2PrismaticJoint_GetSpringHertz"] = ffi.C["b2PrismaticJoint_GetSpringHertz"]
M["b2PrismaticJoint_SetSpringDampingRatio"] = ffi.C["b2PrismaticJoint_SetSpringDampingRatio"]
M["b2PrismaticJoint_GetSpringDampingRatio"] = ffi.C["b2PrismaticJoint_GetSpringDampingRatio"]
M["b2PrismaticJoint_SetTargetTranslation"] = ffi.C["b2PrismaticJoint_SetTargetTranslation"]
M["b2PrismaticJoint_GetTargetTranslation"] = ffi.C["b2PrismaticJoint_GetTargetTranslation"]
M["b2PrismaticJoint_EnableLimit"] = ffi.C["b2PrismaticJoint_EnableLimit"]
M["b2PrismaticJoint_IsLimitEnabled"] = ffi.C["b2PrismaticJoint_IsLimitEnabled"]
M["b2PrismaticJoint_GetLowerLimit"] = ffi.C["b2PrismaticJoint_GetLowerLimit"]
M["b2PrismaticJoint_GetUpperLimit"] = ffi.C["b2PrismaticJoint_GetUpperLimit"]
M["b2PrismaticJoint_SetLimits"] = ffi.C["b2PrismaticJoint_SetLimits"]
M["b2PrismaticJoint_EnableMotor"] = ffi.C["b2PrismaticJoint_EnableMotor"]
M["b2PrismaticJoint_IsMotorEnabled"] = ffi.C["b2PrismaticJoint_IsMotorEnabled"]
M["b2PrismaticJoint_SetTargetMotorSpeed"] = ffi.C["b2PrismaticJoint_SetTargetMotorSpeed"]
M["b2PrismaticJoint_GetTargetMotorSpeed"] = ffi.C["b2PrismaticJoint_GetTargetMotorSpeed"]
M["b2PrismaticJoint_SetMaxMotorForce"] = ffi.C["b2PrismaticJoint_SetMaxMotorForce"]
M["b2PrismaticJoint_GetMaxMotorForce"] = ffi.C["b2PrismaticJoint_GetMaxMotorForce"]
M["b2PrismaticJoint_GetCurrentTranslation"] = ffi.C["b2PrismaticJoint_GetCurrentTranslation"]
M["b2PrismaticJoint_GetCurrentSpeed"] = ffi.C["b2PrismaticJoint_GetCurrentSpeed"]
M["b2PrismaticJoint_GetCurrentMotorForce"] = ffi.C["b2PrismaticJoint_GetCurrentMotorForce"]
M["b2CreateRevoluteJoint"] = ffi.C["b2CreateRevoluteJoint"]
M["b2RevoluteJoint_EnableSpring"] = ffi.C["b2RevoluteJoint_EnableSpring"]
M["b2RevoluteJoint_IsSpringEnabled"] = ffi.C["b2RevoluteJoint_IsSpringEnabled"]
M["b2RevoluteJoint_SetSpringHertz"] = ffi.C["b2RevoluteJoint_SetSpringHertz"]
M["b2RevoluteJoint_GetSpringHertz"] = ffi.C["b2RevoluteJoint_GetSpringHertz"]
M["b2RevoluteJoint_SetSpringDampingRatio"] = ffi.C["b2RevoluteJoint_SetSpringDampingRatio"]
M["b2RevoluteJoint_GetSpringDampingRatio"] = ffi.C["b2RevoluteJoint_GetSpringDampingRatio"]
M["b2RevoluteJoint_SetTargetAngle"] = ffi.C["b2RevoluteJoint_SetTargetAngle"]
M["b2RevoluteJoint_GetTargetAngle"] = ffi.C["b2RevoluteJoint_GetTargetAngle"]
M["b2RevoluteJoint_EnableLimit"] = ffi.C["b2RevoluteJoint_EnableLimit"]
M["b2RevoluteJoint_IsLimitEnabled"] = ffi.C["b2RevoluteJoint_IsLimitEnabled"]
M["b2RevoluteJoint_GetLowerLimit"] = ffi.C["b2RevoluteJoint_GetLowerLimit"]
M["b2RevoluteJoint_GetUpperLimit"] = ffi.C["b2RevoluteJoint_GetUpperLimit"]
M["b2RevoluteJoint_SetLimits"] = ffi.C["b2RevoluteJoint_SetLimits"]
M["b2RevoluteJoint_EnableMotor"] = ffi.C["b2RevoluteJoint_EnableMotor"]
M["b2RevoluteJoint_IsMotorEnabled"] = ffi.C["b2RevoluteJoint_IsMotorEnabled"]
M["b2RevoluteJoint_SetTargetMotorSpeed"] = ffi.C["b2RevoluteJoint_SetTargetMotorSpeed"]
M["b2RevoluteJoint_GetTargetMotorSpeed"] = ffi.C["b2RevoluteJoint_GetTargetMotorSpeed"]
M["b2RevoluteJoint_SetMaxMotorTorque"] = ffi.C["b2RevoluteJoint_SetMaxMotorTorque"]
M["b2RevoluteJoint_GetMaxMotorTorque"] = ffi.C["b2RevoluteJoint_GetMaxMotorTorque"]
M["b2RevoluteJoint_GetCurrentAngle"] = ffi.C["b2RevoluteJoint_GetCurrentAngle"]
M["b2RevoluteJoint_GetCurrentSpeed"] = ffi.C["b2RevoluteJoint_GetCurrentSpeed"]
M["b2RevoluteJoint_GetCurrentMotorTorque"] = ffi.C["b2RevoluteJoint_GetCurrentMotorTorque"]
M["b2CreateWeldJoint"] = ffi.C["b2CreateWeldJoint"]
M["b2WeldJoint_SetLinearHertz"] = ffi.C["b2WeldJoint_SetLinearHertz"]
M["b2WeldJoint_GetLinearHertz"] = ffi.C["b2WeldJoint_GetLinearHertz"]
M["b2WeldJoint_SetLinearDampingRatio"] = ffi.C["b2WeldJoint_SetLinearDampingRatio"]
M["b2WeldJoint_GetLinearDampingRatio"] = ffi.C["b2WeldJoint_GetLinearDampingRatio"]
M["b2WeldJoint_SetAngularHertz"] = ffi.C["b2WeldJoint_SetAngularHertz"]
M["b2WeldJoint_GetAngularHertz"] = ffi.C["b2WeldJoint_GetAngularHertz"]
M["b2WeldJoint_SetAngularDampingRatio"] = ffi.C["b2WeldJoint_SetAngularDampingRatio"]
M["b2WeldJoint_GetAngularDampingRatio"] = ffi.C["b2WeldJoint_GetAngularDampingRatio"]
M["b2CreateWheelJoint"] = ffi.C["b2CreateWheelJoint"]
M["b2WheelJoint_EnableSpring"] = ffi.C["b2WheelJoint_EnableSpring"]
M["b2WheelJoint_IsSpringEnabled"] = ffi.C["b2WheelJoint_IsSpringEnabled"]
M["b2WheelJoint_SetSpringHertz"] = ffi.C["b2WheelJoint_SetSpringHertz"]
M["b2WheelJoint_GetSpringHertz"] = ffi.C["b2WheelJoint_GetSpringHertz"]
M["b2WheelJoint_SetSpringDampingRatio"] = ffi.C["b2WheelJoint_SetSpringDampingRatio"]
M["b2WheelJoint_GetSpringDampingRatio"] = ffi.C["b2WheelJoint_GetSpringDampingRatio"]
M["b2WheelJoint_EnableLimit"] = ffi.C["b2WheelJoint_EnableLimit"]
M["b2WheelJoint_IsLimitEnabled"] = ffi.C["b2WheelJoint_IsLimitEnabled"]
M["b2WheelJoint_GetLowerLimit"] = ffi.C["b2WheelJoint_GetLowerLimit"]
M["b2WheelJoint_GetUpperLimit"] = ffi.C["b2WheelJoint_GetUpperLimit"]
M["b2WheelJoint_SetLimits"] = ffi.C["b2WheelJoint_SetLimits"]
M["b2WheelJoint_EnableMotor"] = ffi.C["b2WheelJoint_EnableMotor"]
M["b2WheelJoint_IsMotorEnabled"] = ffi.C["b2WheelJoint_IsMotorEnabled"]
M["b2WheelJoint_SetTargetMotorSpeed"] = ffi.C["b2WheelJoint_SetTargetMotorSpeed"]
M["b2WheelJoint_GetTargetMotorSpeed"] = ffi.C["b2WheelJoint_GetTargetMotorSpeed"]
M["b2WheelJoint_SetMaxMotorTorque"] = ffi.C["b2WheelJoint_SetMaxMotorTorque"]
M["b2WheelJoint_GetMaxMotorTorque"] = ffi.C["b2WheelJoint_GetMaxMotorTorque"]
M["b2WheelJoint_GetCurrentMotorTorque"] = ffi.C["b2WheelJoint_GetCurrentMotorTorque"]
M["b2Contact_IsValid"] = ffi.C["b2Contact_IsValid"]
M["b2Contact_GetData"] = ffi.C["b2Contact_GetData"]
M["b2ValidateRecording"] = ffi.C["b2ValidateRecording"]
M["b2CreateReplay"] = ffi.C["b2CreateReplay"]
M["b2DestroyReplay"] = ffi.C["b2DestroyReplay"]
M["b2Replay_StepFrame"] = ffi.C["b2Replay_StepFrame"]
M["b2Replay_GetWorldId"] = ffi.C["b2Replay_GetWorldId"]
M["b2Replay_Restart"] = ffi.C["b2Replay_Restart"]
M["b2Replay_SeekFrame"] = ffi.C["b2Replay_SeekFrame"]
M["b2Replay_GetFrame"] = ffi.C["b2Replay_GetFrame"]
M["b2Replay_GetInfo"] = ffi.C["b2Replay_GetInfo"]
M["b2Replay_IsAtEnd"] = ffi.C["b2Replay_IsAtEnd"]
M["b2Replay_HasDiverged"] = ffi.C["b2Replay_HasDiverged"]
M["b2Replay_GetDivergeFrame"] = ffi.C["b2Replay_GetDivergeFrame"]
M["b2Replay_SetKeyframePolicy"] = ffi.C["b2Replay_SetKeyframePolicy"]
M["b2Replay_GetKeyframeBudget"] = ffi.C["b2Replay_GetKeyframeBudget"]
M["b2Replay_GetKeyframeMinInterval"] = ffi.C["b2Replay_GetKeyframeMinInterval"]
M["b2Replay_GetKeyframeInterval"] = ffi.C["b2Replay_GetKeyframeInterval"]
M["b2Replay_GetKeyframeBytes"] = ffi.C["b2Replay_GetKeyframeBytes"]
M["b2Replay_DrawFrameQueries"] = ffi.C["b2Replay_DrawFrameQueries"]
M["b2Replay_GetFrameQueryCount"] = ffi.C["b2Replay_GetFrameQueryCount"]
M["b2Replay_GetFrameQuery"] = ffi.C["b2Replay_GetFrameQuery"]
M["b2Replay_GetFrameQueryHit"] = ffi.C["b2Replay_GetFrameQueryHit"]
M["b2Replay_GetBodyCount"] = ffi.C["b2Replay_GetBodyCount"]
M["b2Replay_GetBodyId"] = ffi.C["b2Replay_GetBodyId"]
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
    local records = ffi.C["SeleneBox2DGetConstants"](count)
    for i = 0, tonumber(count[0]) - 1 do
        local constant = records[i]
        M[ffi.string(constant.name)] = decode_constant(constant)
    end
end
function M.get_constant(name)
    local count = ffi.new('size_t[1]')
    local records = ffi.C["SeleneBox2DGetConstants"](count)
    for i = 0, tonumber(count[0]) - 1 do
        local constant = records[i]
        if ffi.string(constant.name) == name then return decode_constant(constant) end
    end
    return nil
end
M["b2_bodyTypeCount"] = ffi.C["b2_bodyTypeCount"]
M["b2_capsuleShape"] = ffi.C["b2_capsuleShape"]
M["b2_chainSegmentShape"] = ffi.C["b2_chainSegmentShape"]
M["b2_chainStatusCornerTouch"] = ffi.C["b2_chainStatusCornerTouch"]
M["b2_chainStatusOverlap"] = ffi.C["b2_chainStatusOverlap"]
M["b2_chainStatusSuccess"] = ffi.C["b2_chainStatusSuccess"]
M["b2_circleShape"] = ffi.C["b2_circleShape"]
M["b2_colorAliceBlue"] = ffi.C["b2_colorAliceBlue"]
M["b2_colorAntiqueWhite"] = ffi.C["b2_colorAntiqueWhite"]
M["b2_colorAqua"] = ffi.C["b2_colorAqua"]
M["b2_colorAquamarine"] = ffi.C["b2_colorAquamarine"]
M["b2_colorAzure"] = ffi.C["b2_colorAzure"]
M["b2_colorBeige"] = ffi.C["b2_colorBeige"]
M["b2_colorBisque"] = ffi.C["b2_colorBisque"]
M["b2_colorBlack"] = ffi.C["b2_colorBlack"]
M["b2_colorBlanchedAlmond"] = ffi.C["b2_colorBlanchedAlmond"]
M["b2_colorBlue"] = ffi.C["b2_colorBlue"]
M["b2_colorBlueViolet"] = ffi.C["b2_colorBlueViolet"]
M["b2_colorBox2DBlue"] = ffi.C["b2_colorBox2DBlue"]
M["b2_colorBox2DGreen"] = ffi.C["b2_colorBox2DGreen"]
M["b2_colorBox2DRed"] = ffi.C["b2_colorBox2DRed"]
M["b2_colorBox2DYellow"] = ffi.C["b2_colorBox2DYellow"]
M["b2_colorBrown"] = ffi.C["b2_colorBrown"]
M["b2_colorBurlywood"] = ffi.C["b2_colorBurlywood"]
M["b2_colorCadetBlue"] = ffi.C["b2_colorCadetBlue"]
M["b2_colorChartreuse"] = ffi.C["b2_colorChartreuse"]
M["b2_colorChocolate"] = ffi.C["b2_colorChocolate"]
M["b2_colorCoral"] = ffi.C["b2_colorCoral"]
M["b2_colorCornflowerBlue"] = ffi.C["b2_colorCornflowerBlue"]
M["b2_colorCornsilk"] = ffi.C["b2_colorCornsilk"]
M["b2_colorCrimson"] = ffi.C["b2_colorCrimson"]
M["b2_colorCyan"] = ffi.C["b2_colorCyan"]
M["b2_colorDarkBlue"] = ffi.C["b2_colorDarkBlue"]
M["b2_colorDarkCyan"] = ffi.C["b2_colorDarkCyan"]
M["b2_colorDarkGoldenRod"] = ffi.C["b2_colorDarkGoldenRod"]
M["b2_colorDarkGray"] = ffi.C["b2_colorDarkGray"]
M["b2_colorDarkGreen"] = ffi.C["b2_colorDarkGreen"]
M["b2_colorDarkKhaki"] = ffi.C["b2_colorDarkKhaki"]
M["b2_colorDarkMagenta"] = ffi.C["b2_colorDarkMagenta"]
M["b2_colorDarkOliveGreen"] = ffi.C["b2_colorDarkOliveGreen"]
M["b2_colorDarkOrange"] = ffi.C["b2_colorDarkOrange"]
M["b2_colorDarkOrchid"] = ffi.C["b2_colorDarkOrchid"]
M["b2_colorDarkRed"] = ffi.C["b2_colorDarkRed"]
M["b2_colorDarkSalmon"] = ffi.C["b2_colorDarkSalmon"]
M["b2_colorDarkSeaGreen"] = ffi.C["b2_colorDarkSeaGreen"]
M["b2_colorDarkSlateBlue"] = ffi.C["b2_colorDarkSlateBlue"]
M["b2_colorDarkSlateGray"] = ffi.C["b2_colorDarkSlateGray"]
M["b2_colorDarkTurquoise"] = ffi.C["b2_colorDarkTurquoise"]
M["b2_colorDarkViolet"] = ffi.C["b2_colorDarkViolet"]
M["b2_colorDeepPink"] = ffi.C["b2_colorDeepPink"]
M["b2_colorDeepSkyBlue"] = ffi.C["b2_colorDeepSkyBlue"]
M["b2_colorDimGray"] = ffi.C["b2_colorDimGray"]
M["b2_colorDodgerBlue"] = ffi.C["b2_colorDodgerBlue"]
M["b2_colorFireBrick"] = ffi.C["b2_colorFireBrick"]
M["b2_colorFloralWhite"] = ffi.C["b2_colorFloralWhite"]
M["b2_colorForestGreen"] = ffi.C["b2_colorForestGreen"]
M["b2_colorFuchsia"] = ffi.C["b2_colorFuchsia"]
M["b2_colorGainsboro"] = ffi.C["b2_colorGainsboro"]
M["b2_colorGhostWhite"] = ffi.C["b2_colorGhostWhite"]
M["b2_colorGold"] = ffi.C["b2_colorGold"]
M["b2_colorGoldenRod"] = ffi.C["b2_colorGoldenRod"]
M["b2_colorGray"] = ffi.C["b2_colorGray"]
M["b2_colorGreen"] = ffi.C["b2_colorGreen"]
M["b2_colorGreenYellow"] = ffi.C["b2_colorGreenYellow"]
M["b2_colorHoneyDew"] = ffi.C["b2_colorHoneyDew"]
M["b2_colorHotPink"] = ffi.C["b2_colorHotPink"]
M["b2_colorIndianRed"] = ffi.C["b2_colorIndianRed"]
M["b2_colorIndigo"] = ffi.C["b2_colorIndigo"]
M["b2_colorIvory"] = ffi.C["b2_colorIvory"]
M["b2_colorKhaki"] = ffi.C["b2_colorKhaki"]
M["b2_colorLavender"] = ffi.C["b2_colorLavender"]
M["b2_colorLavenderBlush"] = ffi.C["b2_colorLavenderBlush"]
M["b2_colorLawnGreen"] = ffi.C["b2_colorLawnGreen"]
M["b2_colorLemonChiffon"] = ffi.C["b2_colorLemonChiffon"]
M["b2_colorLightBlue"] = ffi.C["b2_colorLightBlue"]
M["b2_colorLightCoral"] = ffi.C["b2_colorLightCoral"]
M["b2_colorLightCyan"] = ffi.C["b2_colorLightCyan"]
M["b2_colorLightGoldenRodYellow"] = ffi.C["b2_colorLightGoldenRodYellow"]
M["b2_colorLightGray"] = ffi.C["b2_colorLightGray"]
M["b2_colorLightGreen"] = ffi.C["b2_colorLightGreen"]
M["b2_colorLightPink"] = ffi.C["b2_colorLightPink"]
M["b2_colorLightSalmon"] = ffi.C["b2_colorLightSalmon"]
M["b2_colorLightSeaGreen"] = ffi.C["b2_colorLightSeaGreen"]
M["b2_colorLightSkyBlue"] = ffi.C["b2_colorLightSkyBlue"]
M["b2_colorLightSlateGray"] = ffi.C["b2_colorLightSlateGray"]
M["b2_colorLightSteelBlue"] = ffi.C["b2_colorLightSteelBlue"]
M["b2_colorLightYellow"] = ffi.C["b2_colorLightYellow"]
M["b2_colorLime"] = ffi.C["b2_colorLime"]
M["b2_colorLimeGreen"] = ffi.C["b2_colorLimeGreen"]
M["b2_colorLinen"] = ffi.C["b2_colorLinen"]
M["b2_colorMagenta"] = ffi.C["b2_colorMagenta"]
M["b2_colorMaroon"] = ffi.C["b2_colorMaroon"]
M["b2_colorMediumAquaMarine"] = ffi.C["b2_colorMediumAquaMarine"]
M["b2_colorMediumBlue"] = ffi.C["b2_colorMediumBlue"]
M["b2_colorMediumOrchid"] = ffi.C["b2_colorMediumOrchid"]
M["b2_colorMediumPurple"] = ffi.C["b2_colorMediumPurple"]
M["b2_colorMediumSeaGreen"] = ffi.C["b2_colorMediumSeaGreen"]
M["b2_colorMediumSlateBlue"] = ffi.C["b2_colorMediumSlateBlue"]
M["b2_colorMediumSpringGreen"] = ffi.C["b2_colorMediumSpringGreen"]
M["b2_colorMediumTurquoise"] = ffi.C["b2_colorMediumTurquoise"]
M["b2_colorMediumVioletRed"] = ffi.C["b2_colorMediumVioletRed"]
M["b2_colorMidnightBlue"] = ffi.C["b2_colorMidnightBlue"]
M["b2_colorMintCream"] = ffi.C["b2_colorMintCream"]
M["b2_colorMistyRose"] = ffi.C["b2_colorMistyRose"]
M["b2_colorMoccasin"] = ffi.C["b2_colorMoccasin"]
M["b2_colorNavajoWhite"] = ffi.C["b2_colorNavajoWhite"]
M["b2_colorNavy"] = ffi.C["b2_colorNavy"]
M["b2_colorOldLace"] = ffi.C["b2_colorOldLace"]
M["b2_colorOlive"] = ffi.C["b2_colorOlive"]
M["b2_colorOliveDrab"] = ffi.C["b2_colorOliveDrab"]
M["b2_colorOrange"] = ffi.C["b2_colorOrange"]
M["b2_colorOrangeRed"] = ffi.C["b2_colorOrangeRed"]
M["b2_colorOrchid"] = ffi.C["b2_colorOrchid"]
M["b2_colorPaleGoldenRod"] = ffi.C["b2_colorPaleGoldenRod"]
M["b2_colorPaleGreen"] = ffi.C["b2_colorPaleGreen"]
M["b2_colorPaleTurquoise"] = ffi.C["b2_colorPaleTurquoise"]
M["b2_colorPaleVioletRed"] = ffi.C["b2_colorPaleVioletRed"]
M["b2_colorPapayaWhip"] = ffi.C["b2_colorPapayaWhip"]
M["b2_colorPeachPuff"] = ffi.C["b2_colorPeachPuff"]
M["b2_colorPeru"] = ffi.C["b2_colorPeru"]
M["b2_colorPink"] = ffi.C["b2_colorPink"]
M["b2_colorPlum"] = ffi.C["b2_colorPlum"]
M["b2_colorPowderBlue"] = ffi.C["b2_colorPowderBlue"]
M["b2_colorPurple"] = ffi.C["b2_colorPurple"]
M["b2_colorRebeccaPurple"] = ffi.C["b2_colorRebeccaPurple"]
M["b2_colorRed"] = ffi.C["b2_colorRed"]
M["b2_colorRosyBrown"] = ffi.C["b2_colorRosyBrown"]
M["b2_colorRoyalBlue"] = ffi.C["b2_colorRoyalBlue"]
M["b2_colorSaddleBrown"] = ffi.C["b2_colorSaddleBrown"]
M["b2_colorSalmon"] = ffi.C["b2_colorSalmon"]
M["b2_colorSandyBrown"] = ffi.C["b2_colorSandyBrown"]
M["b2_colorSeaGreen"] = ffi.C["b2_colorSeaGreen"]
M["b2_colorSeaShell"] = ffi.C["b2_colorSeaShell"]
M["b2_colorSienna"] = ffi.C["b2_colorSienna"]
M["b2_colorSilver"] = ffi.C["b2_colorSilver"]
M["b2_colorSkyBlue"] = ffi.C["b2_colorSkyBlue"]
M["b2_colorSlateBlue"] = ffi.C["b2_colorSlateBlue"]
M["b2_colorSlateGray"] = ffi.C["b2_colorSlateGray"]
M["b2_colorSnow"] = ffi.C["b2_colorSnow"]
M["b2_colorSpringGreen"] = ffi.C["b2_colorSpringGreen"]
M["b2_colorSteelBlue"] = ffi.C["b2_colorSteelBlue"]
M["b2_colorTan"] = ffi.C["b2_colorTan"]
M["b2_colorTeal"] = ffi.C["b2_colorTeal"]
M["b2_colorThistle"] = ffi.C["b2_colorThistle"]
M["b2_colorTomato"] = ffi.C["b2_colorTomato"]
M["b2_colorTurquoise"] = ffi.C["b2_colorTurquoise"]
M["b2_colorViolet"] = ffi.C["b2_colorViolet"]
M["b2_colorWheat"] = ffi.C["b2_colorWheat"]
M["b2_colorWhite"] = ffi.C["b2_colorWhite"]
M["b2_colorWhiteSmoke"] = ffi.C["b2_colorWhiteSmoke"]
M["b2_colorYellow"] = ffi.C["b2_colorYellow"]
M["b2_colorYellowGreen"] = ffi.C["b2_colorYellowGreen"]
M["b2_distanceJoint"] = ffi.C["b2_distanceJoint"]
M["b2_dynamicBody"] = ffi.C["b2_dynamicBody"]
M["b2_filterJoint"] = ffi.C["b2_filterJoint"]
M["b2_kinematicBody"] = ffi.C["b2_kinematicBody"]
M["b2_motorJoint"] = ffi.C["b2_motorJoint"]
M["b2_moverJoint"] = ffi.C["b2_moverJoint"]
M["b2_pogoJoint"] = ffi.C["b2_pogoJoint"]
M["b2_polygonShape"] = ffi.C["b2_polygonShape"]
M["b2_prismaticJoint"] = ffi.C["b2_prismaticJoint"]
M["b2_replayQueryCastMover"] = ffi.C["b2_replayQueryCastMover"]
M["b2_replayQueryCastRay"] = ffi.C["b2_replayQueryCastRay"]
M["b2_replayQueryCastRayClosest"] = ffi.C["b2_replayQueryCastRayClosest"]
M["b2_replayQueryCastShape"] = ffi.C["b2_replayQueryCastShape"]
M["b2_replayQueryCollideMover"] = ffi.C["b2_replayQueryCollideMover"]
M["b2_replayQueryOverlapAABB"] = ffi.C["b2_replayQueryOverlapAABB"]
M["b2_replayQueryOverlapShape"] = ffi.C["b2_replayQueryOverlapShape"]
M["b2_revoluteJoint"] = ffi.C["b2_revoluteJoint"]
M["b2_segmentShape"] = ffi.C["b2_segmentShape"]
M["b2_shapeTypeCount"] = ffi.C["b2_shapeTypeCount"]
M["b2_staticBody"] = ffi.C["b2_staticBody"]
M["b2_taskCollide"] = ffi.C["b2_taskCollide"]
M["b2_taskContinuous"] = ffi.C["b2_taskContinuous"]
M["b2_taskFinalize"] = ffi.C["b2_taskFinalize"]
M["b2_taskIslandSplit"] = ffi.C["b2_taskIslandSplit"]
M["b2_taskPairs"] = ffi.C["b2_taskPairs"]
M["b2_taskSensors"] = ffi.C["b2_taskSensors"]
M["b2_taskSolver"] = ffi.C["b2_taskSolver"]
M["b2_taskTreeRebuild"] = ffi.C["b2_taskTreeRebuild"]
M["b2_taskTypeCount"] = ffi.C["b2_taskTypeCount"]
M["b2_toiStateFailed"] = ffi.C["b2_toiStateFailed"]
M["b2_toiStateHit"] = ffi.C["b2_toiStateHit"]
M["b2_toiStateOverlapped"] = ffi.C["b2_toiStateOverlapped"]
M["b2_toiStateSeparated"] = ffi.C["b2_toiStateSeparated"]
M["b2_toiStateUnknown"] = ffi.C["b2_toiStateUnknown"]
M["b2_weldJoint"] = ffi.C["b2_weldJoint"]
M["b2_wheelJoint"] = ffi.C["b2_wheelJoint"]

return setmetatable(M, {
    __index = function(_, name)
        local ok, value = pcall(function() return ffi.C[name] end)
        if ok then return value end
        return nil
    end,
    __newindex = function() error('Library binding is read-only', 2) end,
})
