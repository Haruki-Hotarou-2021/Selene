-- AUTO-GENERATED FILE.
-- Module: raylib
-- Raylib version: 6.5-dev
-- Binding generator: 3.0.0
-- DO NOT EDIT MANUALLY.

local ffi = require("ffi")
require("ffi_types")

ffi.cdef[[

/* Opaque internal types */

typedef struct rAudioBuffer rAudioBuffer;
typedef struct rAudioProcessor rAudioProcessor;

/* Enums */

/* System/Window config flags */
typedef enum {
    FLAG_VSYNC_HINT = 64, /* Set to try enabling V-Sync on GPU */
    FLAG_FULLSCREEN_MODE = 2, /* Set to run program in fullscreen */
    FLAG_WINDOW_RESIZABLE = 4, /* Set to allow resizable window */
    FLAG_WINDOW_UNDECORATED = 8, /* Set to disable window decoration (frame and buttons) */
    FLAG_WINDOW_HIDDEN = 128, /* Set to hide window */
    FLAG_WINDOW_MINIMIZED = 512, /* Set to minimize window (iconify) */
    FLAG_WINDOW_MAXIMIZED = 1024, /* Set to maximize window (expanded to monitor) */
    FLAG_WINDOW_UNFOCUSED = 2048, /* Set to window non focused */
    FLAG_WINDOW_TOPMOST = 4096, /* Set to window always on top */
    FLAG_WINDOW_ALWAYS_RUN = 256, /* Set to allow windows running while minimized */
    FLAG_WINDOW_TRANSPARENT = 16, /* Set to allow transparent framebuffer */
    FLAG_WINDOW_HIGHDPI = 8192, /* Set to support HighDPI */
    FLAG_WINDOW_MOUSE_PASSTHROUGH = 16384, /* Set to support mouse passthrough, only supported when FLAG_WINDOW_UNDECORATED */
    FLAG_BORDERLESS_WINDOWED_MODE = 32768, /* Set to run program in borderless windowed mode */
    FLAG_MSAA_4X_HINT = 32, /* Set to try enabling MSAA 4X */
    FLAG_INTERLACED_HINT = 65536 /* Set to try enabling interlaced video format (for V3D) */
} ConfigFlags;

/* Trace log level */
typedef enum {
    LOG_ALL = 0, /* Display all logs */
    LOG_TRACE = 1, /* Trace logging, intended for internal use only */
    LOG_DEBUG = 2, /* Debug logging, used for internal debugging, it should be disabled on release builds */
    LOG_INFO = 3, /* Info logging, used for program execution info */
    LOG_WARNING = 4, /* Warning logging, used on recoverable failures */
    LOG_ERROR = 5, /* Error logging, used on unrecoverable failures */
    LOG_FATAL = 6, /* Fatal logging, used to abort program: exit(EXIT_FAILURE) */
    LOG_NONE = 7 /* Disable logging */
} TraceLogLevel;

/* Keyboard keys (US keyboard layout) */
typedef enum {
    KEY_NULL = 0, /* Key: NULL, used for no key pressed */
    KEY_APOSTROPHE = 39, /* Key: ' */
    KEY_COMMA = 44, /* Key: , */
    KEY_MINUS = 45, /* Key: - */
    KEY_PERIOD = 46, /* Key: . */
    KEY_SLASH = 47, /* Key: / */
    KEY_ZERO = 48, /* Key: 0 */
    KEY_ONE = 49, /* Key: 1 */
    KEY_TWO = 50, /* Key: 2 */
    KEY_THREE = 51, /* Key: 3 */
    KEY_FOUR = 52, /* Key: 4 */
    KEY_FIVE = 53, /* Key: 5 */
    KEY_SIX = 54, /* Key: 6 */
    KEY_SEVEN = 55, /* Key: 7 */
    KEY_EIGHT = 56, /* Key: 8 */
    KEY_NINE = 57, /* Key: 9 */
    KEY_SEMICOLON = 59, /* Key: ; */
    KEY_EQUAL = 61, /* Key: = */
    KEY_A = 65, /* Key: A | a */
    KEY_B = 66, /* Key: B | b */
    KEY_C = 67, /* Key: C | c */
    KEY_D = 68, /* Key: D | d */
    KEY_E = 69, /* Key: E | e */
    KEY_F = 70, /* Key: F | f */
    KEY_G = 71, /* Key: G | g */
    KEY_H = 72, /* Key: H | h */
    KEY_I = 73, /* Key: I | i */
    KEY_J = 74, /* Key: J | j */
    KEY_K = 75, /* Key: K | k */
    KEY_L = 76, /* Key: L | l */
    KEY_M = 77, /* Key: M | m */
    KEY_N = 78, /* Key: N | n */
    KEY_O = 79, /* Key: O | o */
    KEY_P = 80, /* Key: P | p */
    KEY_Q = 81, /* Key: Q | q */
    KEY_R = 82, /* Key: R | r */
    KEY_S = 83, /* Key: S | s */
    KEY_T = 84, /* Key: T | t */
    KEY_U = 85, /* Key: U | u */
    KEY_V = 86, /* Key: V | v */
    KEY_W = 87, /* Key: W | w */
    KEY_X = 88, /* Key: X | x */
    KEY_Y = 89, /* Key: Y | y */
    KEY_Z = 90, /* Key: Z | z */
    KEY_LEFT_BRACKET = 91, /* Key: [ */
    KEY_BACKSLASH = 92, /* Key: '\' */
    KEY_RIGHT_BRACKET = 93, /* Key: ] */
    KEY_GRAVE = 96, /* Key: ` */
    KEY_SPACE = 32, /* Key: Space */
    KEY_ESCAPE = 256, /* Key: Esc */
    KEY_ENTER = 257, /* Key: Enter */
    KEY_TAB = 258, /* Key: Tab */
    KEY_BACKSPACE = 259, /* Key: Backspace */
    KEY_INSERT = 260, /* Key: Ins */
    KEY_DELETE = 261, /* Key: Del */
    KEY_RIGHT = 262, /* Key: Cursor right */
    KEY_LEFT = 263, /* Key: Cursor left */
    KEY_DOWN = 264, /* Key: Cursor down */
    KEY_UP = 265, /* Key: Cursor up */
    KEY_PAGE_UP = 266, /* Key: Page up */
    KEY_PAGE_DOWN = 267, /* Key: Page down */
    KEY_HOME = 268, /* Key: Home */
    KEY_END = 269, /* Key: End */
    KEY_CAPS_LOCK = 280, /* Key: Caps lock */
    KEY_SCROLL_LOCK = 281, /* Key: Scroll down */
    KEY_NUM_LOCK = 282, /* Key: Num lock */
    KEY_PRINT_SCREEN = 283, /* Key: Print screen */
    KEY_PAUSE = 284, /* Key: Pause */
    KEY_F1 = 290, /* Key: F1 */
    KEY_F2 = 291, /* Key: F2 */
    KEY_F3 = 292, /* Key: F3 */
    KEY_F4 = 293, /* Key: F4 */
    KEY_F5 = 294, /* Key: F5 */
    KEY_F6 = 295, /* Key: F6 */
    KEY_F7 = 296, /* Key: F7 */
    KEY_F8 = 297, /* Key: F8 */
    KEY_F9 = 298, /* Key: F9 */
    KEY_F10 = 299, /* Key: F10 */
    KEY_F11 = 300, /* Key: F11 */
    KEY_F12 = 301, /* Key: F12 */
    KEY_LEFT_SHIFT = 340, /* Key: Shift left */
    KEY_LEFT_CONTROL = 341, /* Key: Control left */
    KEY_LEFT_ALT = 342, /* Key: Alt left */
    KEY_LEFT_SUPER = 343, /* Key: Super left */
    KEY_RIGHT_SHIFT = 344, /* Key: Shift right */
    KEY_RIGHT_CONTROL = 345, /* Key: Control right */
    KEY_RIGHT_ALT = 346, /* Key: Alt right */
    KEY_RIGHT_SUPER = 347, /* Key: Super right */
    KEY_KB_MENU = 348, /* Key: KB menu */
    KEY_KP_0 = 320, /* Key: Keypad 0 */
    KEY_KP_1 = 321, /* Key: Keypad 1 */
    KEY_KP_2 = 322, /* Key: Keypad 2 */
    KEY_KP_3 = 323, /* Key: Keypad 3 */
    KEY_KP_4 = 324, /* Key: Keypad 4 */
    KEY_KP_5 = 325, /* Key: Keypad 5 */
    KEY_KP_6 = 326, /* Key: Keypad 6 */
    KEY_KP_7 = 327, /* Key: Keypad 7 */
    KEY_KP_8 = 328, /* Key: Keypad 8 */
    KEY_KP_9 = 329, /* Key: Keypad 9 */
    KEY_KP_DECIMAL = 330, /* Key: Keypad . */
    KEY_KP_DIVIDE = 331, /* Key: Keypad / */
    KEY_KP_MULTIPLY = 332, /* Key: Keypad * */
    KEY_KP_SUBTRACT = 333, /* Key: Keypad - */
    KEY_KP_ADD = 334, /* Key: Keypad + */
    KEY_KP_ENTER = 335, /* Key: Keypad Enter */
    KEY_KP_EQUAL = 336, /* Key: Keypad = */
    KEY_BACK = 4, /* Key: Android back button */
    KEY_MENU = 5, /* Key: Android menu button */
    KEY_VOLUME_UP = 24, /* Key: Android volume up button */
    KEY_VOLUME_DOWN = 25 /* Key: Android volume down button */
} KeyboardKey;

/* Mouse buttons */
typedef enum {
    MOUSE_BUTTON_LEFT = 0, /* Mouse button left */
    MOUSE_BUTTON_RIGHT = 1, /* Mouse button right */
    MOUSE_BUTTON_MIDDLE = 2, /* Mouse button middle (pressed wheel) */
    MOUSE_BUTTON_SIDE = 3, /* Mouse button side (advanced mouse device) */
    MOUSE_BUTTON_EXTRA = 4, /* Mouse button extra (advanced mouse device) */
    MOUSE_BUTTON_FORWARD = 5, /* Mouse button forward (advanced mouse device) */
    MOUSE_BUTTON_BACK = 6 /* Mouse button back (advanced mouse device) */
} MouseButton;

/* Mouse cursor */
typedef enum {
    MOUSE_CURSOR_DEFAULT = 0, /* Default pointer shape */
    MOUSE_CURSOR_ARROW = 1, /* Arrow shape */
    MOUSE_CURSOR_IBEAM = 2, /* Text writing cursor shape */
    MOUSE_CURSOR_CROSSHAIR = 3, /* Cross shape */
    MOUSE_CURSOR_POINTING_HAND = 4, /* Pointing hand cursor */
    MOUSE_CURSOR_RESIZE_EW = 5, /* Horizontal resize/move arrow shape */
    MOUSE_CURSOR_RESIZE_NS = 6, /* Vertical resize/move arrow shape */
    MOUSE_CURSOR_RESIZE_NWSE = 7, /* Top-left to bottom-right diagonal resize/move arrow shape */
    MOUSE_CURSOR_RESIZE_NESW = 8, /* The top-right to bottom-left diagonal resize/move arrow shape */
    MOUSE_CURSOR_RESIZE_ALL = 9, /* The omnidirectional resize/move cursor shape */
    MOUSE_CURSOR_NOT_ALLOWED = 10 /* The operation-not-allowed shape */
} MouseCursor;

/* Gamepad buttons */
typedef enum {
    GAMEPAD_BUTTON_UNKNOWN = 0, /* Unknown button, for error checking */
    GAMEPAD_BUTTON_LEFT_FACE_UP = 1, /* Gamepad left DPAD up button */
    GAMEPAD_BUTTON_LEFT_FACE_RIGHT = 2, /* Gamepad left DPAD right button */
    GAMEPAD_BUTTON_LEFT_FACE_DOWN = 3, /* Gamepad left DPAD down button */
    GAMEPAD_BUTTON_LEFT_FACE_LEFT = 4, /* Gamepad left DPAD left button */
    GAMEPAD_BUTTON_RIGHT_FACE_UP = 5, /* Gamepad right button up (i.e. PS3: Triangle, Xbox: Y) */
    GAMEPAD_BUTTON_RIGHT_FACE_RIGHT = 6, /* Gamepad right button right (i.e. PS3: Circle, Xbox: B) */
    GAMEPAD_BUTTON_RIGHT_FACE_DOWN = 7, /* Gamepad right button down (i.e. PS3: Cross, Xbox: A) */
    GAMEPAD_BUTTON_RIGHT_FACE_LEFT = 8, /* Gamepad right button left (i.e. PS3: Square, Xbox: X) */
    GAMEPAD_BUTTON_LEFT_TRIGGER_1 = 9, /* Gamepad top/back trigger left (first), it could be a trailing button */
    GAMEPAD_BUTTON_LEFT_TRIGGER_2 = 10, /* Gamepad top/back trigger left (second), it could be a trailing button */
    GAMEPAD_BUTTON_RIGHT_TRIGGER_1 = 11, /* Gamepad top/back trigger right (first), it could be a trailing button */
    GAMEPAD_BUTTON_RIGHT_TRIGGER_2 = 12, /* Gamepad top/back trigger right (second), it could be a trailing button */
    GAMEPAD_BUTTON_MIDDLE_LEFT = 13, /* Gamepad center buttons, left one (i.e. PS3: Select) */
    GAMEPAD_BUTTON_MIDDLE = 14, /* Gamepad center buttons, middle one (i.e. PS3: PS, Xbox: XBOX) */
    GAMEPAD_BUTTON_MIDDLE_RIGHT = 15, /* Gamepad center buttons, right one (i.e. PS3: Start) */
    GAMEPAD_BUTTON_LEFT_THUMB = 16, /* Gamepad joystick pressed button left */
    GAMEPAD_BUTTON_RIGHT_THUMB = 17 /* Gamepad joystick pressed button right */
} GamepadButton;

/* Gamepad axes */
typedef enum {
    GAMEPAD_AXIS_LEFT_X = 0, /* Gamepad left stick X axis */
    GAMEPAD_AXIS_LEFT_Y = 1, /* Gamepad left stick Y axis */
    GAMEPAD_AXIS_RIGHT_X = 2, /* Gamepad right stick X axis */
    GAMEPAD_AXIS_RIGHT_Y = 3, /* Gamepad right stick Y axis */
    GAMEPAD_AXIS_LEFT_TRIGGER = 4, /* Gamepad back trigger left, pressure level: [1..-1] */
    GAMEPAD_AXIS_RIGHT_TRIGGER = 5 /* Gamepad back trigger right, pressure level: [1..-1] */
} GamepadAxis;

/* Material map index */
typedef enum {
    MATERIAL_MAP_ALBEDO = 0, /* Albedo material (same as: MATERIAL_MAP_DIFFUSE) */
    MATERIAL_MAP_METALNESS = 1, /* Metalness material (same as: MATERIAL_MAP_SPECULAR) */
    MATERIAL_MAP_NORMAL = 2, /* Normal material */
    MATERIAL_MAP_ROUGHNESS = 3, /* Roughness material */
    MATERIAL_MAP_OCCLUSION = 4, /* Ambient occlusion material */
    MATERIAL_MAP_EMISSION = 5, /* Emission material */
    MATERIAL_MAP_HEIGHT = 6, /* Heightmap material */
    MATERIAL_MAP_CUBEMAP = 7, /* Cubemap material (NOTE: Uses GL_TEXTURE_CUBE_MAP) */
    MATERIAL_MAP_IRRADIANCE = 8, /* Irradiance material (NOTE: Uses GL_TEXTURE_CUBE_MAP) */
    MATERIAL_MAP_PREFILTER = 9, /* Prefilter material (NOTE: Uses GL_TEXTURE_CUBE_MAP) */
    MATERIAL_MAP_BRDF = 10 /* Brdf material */
} MaterialMapIndex;

/* Shader location index */
typedef enum {
    SHADER_LOC_VERTEX_POSITION = 0, /* Shader location: vertex attribute: position */
    SHADER_LOC_VERTEX_TEXCOORD01 = 1, /* Shader location: vertex attribute: texcoord01 */
    SHADER_LOC_VERTEX_TEXCOORD02 = 2, /* Shader location: vertex attribute: texcoord02 */
    SHADER_LOC_VERTEX_NORMAL = 3, /* Shader location: vertex attribute: normal */
    SHADER_LOC_VERTEX_TANGENT = 4, /* Shader location: vertex attribute: tangent */
    SHADER_LOC_VERTEX_COLOR = 5, /* Shader location: vertex attribute: color */
    SHADER_LOC_MATRIX_MVP = 6, /* Shader location: matrix uniform: model-view-projection */
    SHADER_LOC_MATRIX_VIEW = 7, /* Shader location: matrix uniform: view (camera transform) */
    SHADER_LOC_MATRIX_PROJECTION = 8, /* Shader location: matrix uniform: projection */
    SHADER_LOC_MATRIX_MODEL = 9, /* Shader location: matrix uniform: model (transform) */
    SHADER_LOC_MATRIX_NORMAL = 10, /* Shader location: matrix uniform: normal */
    SHADER_LOC_VECTOR_VIEW = 11, /* Shader location: vector uniform: view */
    SHADER_LOC_COLOR_DIFFUSE = 12, /* Shader location: vector uniform: diffuse color */
    SHADER_LOC_COLOR_SPECULAR = 13, /* Shader location: vector uniform: specular color */
    SHADER_LOC_COLOR_AMBIENT = 14, /* Shader location: vector uniform: ambient color */
    SHADER_LOC_MAP_ALBEDO = 15, /* Shader location: sampler2d texture: albedo (same as: SHADER_LOC_MAP_DIFFUSE) */
    SHADER_LOC_MAP_METALNESS = 16, /* Shader location: sampler2d texture: metalness (same as: SHADER_LOC_MAP_SPECULAR) */
    SHADER_LOC_MAP_NORMAL = 17, /* Shader location: sampler2d texture: normal */
    SHADER_LOC_MAP_ROUGHNESS = 18, /* Shader location: sampler2d texture: roughness */
    SHADER_LOC_MAP_OCCLUSION = 19, /* Shader location: sampler2d texture: occlusion */
    SHADER_LOC_MAP_EMISSION = 20, /* Shader location: sampler2d texture: emission */
    SHADER_LOC_MAP_HEIGHT = 21, /* Shader location: sampler2d texture: heightmap */
    SHADER_LOC_MAP_CUBEMAP = 22, /* Shader location: samplerCube texture: cubemap */
    SHADER_LOC_MAP_IRRADIANCE = 23, /* Shader location: samplerCube texture: irradiance */
    SHADER_LOC_MAP_PREFILTER = 24, /* Shader location: samplerCube texture: prefilter */
    SHADER_LOC_MAP_BRDF = 25, /* Shader location: sampler2d texture: brdf */
    SHADER_LOC_VERTEX_BONEIDS = 26, /* Shader location: vertex attribute: bone indices */
    SHADER_LOC_VERTEX_BONEWEIGHTS = 27, /* Shader location: vertex attribute: bone weights */
    SHADER_LOC_MATRIX_BONETRANSFORMS = 28, /* Shader location: matrix attribute: bone transforms (animation) */
    SHADER_LOC_VERTEX_INSTANCETRANSFORM = 29 /* Shader location: vertex attribute: instance transforms */
} ShaderLocationIndex;

/* Shader uniform data type */
typedef enum {
    SHADER_UNIFORM_FLOAT = 0, /* Shader uniform type: float */
    SHADER_UNIFORM_VEC2 = 1, /* Shader uniform type: vec2 (2 float) */
    SHADER_UNIFORM_VEC3 = 2, /* Shader uniform type: vec3 (3 float) */
    SHADER_UNIFORM_VEC4 = 3, /* Shader uniform type: vec4 (4 float) */
    SHADER_UNIFORM_INT = 4, /* Shader uniform type: int */
    SHADER_UNIFORM_IVEC2 = 5, /* Shader uniform type: ivec2 (2 int) */
    SHADER_UNIFORM_IVEC3 = 6, /* Shader uniform type: ivec3 (3 int) */
    SHADER_UNIFORM_IVEC4 = 7, /* Shader uniform type: ivec4 (4 int) */
    SHADER_UNIFORM_UINT = 8, /* Shader uniform type: unsigned int */
    SHADER_UNIFORM_UIVEC2 = 9, /* Shader uniform type: uivec2 (2 unsigned int) */
    SHADER_UNIFORM_UIVEC3 = 10, /* Shader uniform type: uivec3 (3 unsigned int) */
    SHADER_UNIFORM_UIVEC4 = 11, /* Shader uniform type: uivec4 (4 unsigned int) */
    SHADER_UNIFORM_SAMPLER2D = 12 /* Shader uniform type: sampler2d */
} ShaderUniformDataType;

/* Shader attribute data types */
typedef enum {
    SHADER_ATTRIB_FLOAT = 0, /* Shader attribute type: float */
    SHADER_ATTRIB_VEC2 = 1, /* Shader attribute type: vec2 (2 float) */
    SHADER_ATTRIB_VEC3 = 2, /* Shader attribute type: vec3 (3 float) */
    SHADER_ATTRIB_VEC4 = 3 /* Shader attribute type: vec4 (4 float) */
} ShaderAttributeDataType;

/* Pixel formats */
typedef enum {
    PIXELFORMAT_UNCOMPRESSED_GRAYSCALE = 1, /* 8 bit per pixel (no alpha) */
    PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA = 2, /* 8*2 bpp (2 channels) */
    PIXELFORMAT_UNCOMPRESSED_R5G6B5 = 3, /* 16 bpp */
    PIXELFORMAT_UNCOMPRESSED_R8G8B8 = 4, /* 24 bpp */
    PIXELFORMAT_UNCOMPRESSED_R5G5B5A1 = 5, /* 16 bpp (1 bit alpha) */
    PIXELFORMAT_UNCOMPRESSED_R4G4B4A4 = 6, /* 16 bpp (4 bit alpha) */
    PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 = 7, /* 32 bpp */
    PIXELFORMAT_UNCOMPRESSED_R32 = 8, /* 32 bpp (1 channel - float) */
    PIXELFORMAT_UNCOMPRESSED_R32G32B32 = 9, /* 32*3 bpp (3 channels - float) */
    PIXELFORMAT_UNCOMPRESSED_R32G32B32A32 = 10, /* 32*4 bpp (4 channels - float) */
    PIXELFORMAT_UNCOMPRESSED_R16 = 11, /* 16 bpp (1 channel - half float) */
    PIXELFORMAT_UNCOMPRESSED_R16G16B16 = 12, /* 16*3 bpp (3 channels - half float) */
    PIXELFORMAT_UNCOMPRESSED_R16G16B16A16 = 13, /* 16*4 bpp (4 channels - half float) */
    PIXELFORMAT_COMPRESSED_DXT1_RGB = 14, /* 4 bpp (no alpha) */
    PIXELFORMAT_COMPRESSED_DXT1_RGBA = 15, /* 4 bpp (1 bit alpha) */
    PIXELFORMAT_COMPRESSED_DXT3_RGBA = 16, /* 8 bpp */
    PIXELFORMAT_COMPRESSED_DXT5_RGBA = 17, /* 8 bpp */
    PIXELFORMAT_COMPRESSED_ETC1_RGB = 18, /* 4 bpp */
    PIXELFORMAT_COMPRESSED_ETC2_RGB = 19, /* 4 bpp */
    PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA = 20, /* 8 bpp */
    PIXELFORMAT_COMPRESSED_PVRT_RGB = 21, /* 4 bpp */
    PIXELFORMAT_COMPRESSED_PVRT_RGBA = 22, /* 4 bpp */
    PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA = 23, /* 8 bpp */
    PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA = 24 /* 2 bpp */
} PixelFormat;

/* Texture parameters: filter mode */
typedef enum {
    TEXTURE_FILTER_POINT = 0, /* No filter, pixel approximation */
    TEXTURE_FILTER_BILINEAR = 1, /* Linear filtering */
    TEXTURE_FILTER_TRILINEAR = 2, /* Trilinear filtering (linear with mipmaps) */
    TEXTURE_FILTER_ANISOTROPIC_4X = 3, /* Anisotropic filtering 4x */
    TEXTURE_FILTER_ANISOTROPIC_8X = 4, /* Anisotropic filtering 8x */
    TEXTURE_FILTER_ANISOTROPIC_16X = 5 /* Anisotropic filtering 16x */
} TextureFilter;

/* Texture parameters: wrap mode */
typedef enum {
    TEXTURE_WRAP_REPEAT = 0, /* Repeats texture in tiled mode */
    TEXTURE_WRAP_CLAMP = 1, /* Clamps texture to edge pixel in tiled mode */
    TEXTURE_WRAP_MIRROR_REPEAT = 2, /* Mirrors and repeats the texture in tiled mode */
    TEXTURE_WRAP_MIRROR_CLAMP = 3 /* Mirrors and clamps to border the texture in tiled mode */
} TextureWrap;

/* Cubemap layouts */
typedef enum {
    CUBEMAP_LAYOUT_AUTO_DETECT = 0, /* Automatically detect layout type */
    CUBEMAP_LAYOUT_LINE_VERTICAL = 1, /* Layout is defined by a vertical line with faces */
    CUBEMAP_LAYOUT_LINE_HORIZONTAL = 2, /* Layout is defined by a horizontal line with faces */
    CUBEMAP_LAYOUT_CROSS_THREE_BY_FOUR = 3, /* Layout is defined by a 3x4 cross with cubemap faces */
    CUBEMAP_LAYOUT_CROSS_FOUR_BY_THREE = 4, /* Layout is defined by a 4x3 cross with cubemap faces */
    CUBEMAP_LAYOUT_PANORAMA = 5 /* Layout is defined by a 2:1 equirectangular panorama image */
} CubemapLayout;

/* Font type, defines generation method */
typedef enum {
    FONT_DEFAULT = 0, /* Default font generation, anti-aliased */
    FONT_BITMAP = 1, /* Bitmap font generation, no anti-aliasing */
    FONT_SDF = 2 /* SDF font generation, requires external shader */
} FontType;

/* Color blending modes (pre-defined) */
typedef enum {
    BLEND_ALPHA = 0, /* Blend textures considering alpha (default) */
    BLEND_ADDITIVE = 1, /* Blend textures adding colors */
    BLEND_MULTIPLIED = 2, /* Blend textures multiplying colors */
    BLEND_ADD_COLORS = 3, /* Blend textures adding colors (alternative) */
    BLEND_SUBTRACT_COLORS = 4, /* Blend textures subtracting colors (alternative) */
    BLEND_ALPHA_PREMULTIPLY = 5, /* Blend premultiplied textures considering alpha */
    BLEND_CUSTOM = 6, /* Blend textures using custom src/dst factors (use rlSetBlendFactors()) */
    BLEND_CUSTOM_SEPARATE = 7 /* Blend textures using custom rgb/alpha separate src/dst factors (use rlSetBlendFactorsSeparate()) */
} BlendMode;

/* Gesture */
typedef enum {
    GESTURE_NONE = 0, /* No gesture */
    GESTURE_TAP = 1, /* Tap gesture */
    GESTURE_DOUBLETAP = 2, /* Double tap gesture */
    GESTURE_HOLD = 4, /* Hold gesture */
    GESTURE_DRAG = 8, /* Drag gesture */
    GESTURE_SWIPE_RIGHT = 16, /* Swipe right gesture */
    GESTURE_SWIPE_LEFT = 32, /* Swipe left gesture */
    GESTURE_SWIPE_UP = 64, /* Swipe up gesture */
    GESTURE_SWIPE_DOWN = 128, /* Swipe down gesture */
    GESTURE_PINCH_IN = 256, /* Pinch in gesture */
    GESTURE_PINCH_OUT = 512 /* Pinch out gesture */
} Gesture;

/* Camera system modes */
typedef enum {
    CAMERA_CUSTOM = 0, /* Camera custom, controlled by user (UpdateCamera() does nothing) */
    CAMERA_FREE = 1, /* Camera free mode */
    CAMERA_ORBITAL = 2, /* Camera orbital, around target, zoom supported */
    CAMERA_FIRST_PERSON = 3, /* Camera first person */
    CAMERA_THIRD_PERSON = 4 /* Camera third person */
} CameraMode;

/* Camera projection */
typedef enum {
    CAMERA_PERSPECTIVE = 0, /* Perspective projection */
    CAMERA_ORTHOGRAPHIC = 1 /* Orthographic projection */
} CameraProjection;

/* N-patch layout */
typedef enum {
    NPATCH_NINE_PATCH = 0, /* Npatch layout: 3x3 tiles */
    NPATCH_THREE_PATCH_VERTICAL = 1, /* Npatch layout: 1x3 tiles */
    NPATCH_THREE_PATCH_HORIZONTAL = 2 /* Npatch layout: 3x1 tiles */
} NPatchLayout;

/* Structure forward declarations */

typedef struct Vector2 Vector2;
typedef struct Vector3 Vector3;
typedef struct Vector4 Vector4;
typedef struct Matrix Matrix;
typedef struct Color Color;
typedef struct Rectangle Rectangle;
typedef struct Image Image;
typedef struct Texture Texture;
typedef struct RenderTexture RenderTexture;
typedef struct NPatchInfo NPatchInfo;
typedef struct GlyphInfo GlyphInfo;
typedef struct Font Font;
typedef struct Camera3D Camera3D;
typedef struct Camera2D Camera2D;
typedef struct Mesh Mesh;
typedef struct Shader Shader;
typedef struct MaterialMap MaterialMap;
typedef struct Material Material;
typedef struct Transform Transform;
typedef struct BoneInfo BoneInfo;
typedef struct ModelSkeleton ModelSkeleton;
typedef struct Model Model;
typedef struct ModelAnimation ModelAnimation;
typedef struct Ray Ray;
typedef struct RayCollision RayCollision;
typedef struct BoundingBox BoundingBox;
typedef struct Wave Wave;
typedef struct AudioStream AudioStream;
typedef struct Sound Sound;
typedef struct Music Music;
typedef struct VrDeviceInfo VrDeviceInfo;
typedef struct VrStereoConfig VrStereoConfig;
typedef struct FilePathList FilePathList;
typedef struct AutomationEvent AutomationEvent;
typedef struct AutomationEventList AutomationEventList;

/* Callbacks */

/* Logging: Redirect trace log messages */
typedef void (*TraceLogCallback)(int logLevel, const char* text, va_list args);

/* FileIO: Load binary data */
typedef unsigned char* (*LoadFileDataCallback)(const char* fileName, int* dataSize);

/* FileIO: Save binary data */
typedef bool (*SaveFileDataCallback)(const char* fileName, const void* data, int dataSize);

/* FileIO: Load text data */
typedef char* (*LoadFileTextCallback)(const char* fileName);

/* FileIO: Save text data */
typedef bool (*SaveFileTextCallback)(const char* fileName, const char* text);

typedef void (*AudioCallback)(void* bufferData, unsigned int frames);

/* Struct definitions */

/* Vector2, 2 components */
struct Vector2 {
    float x; /* Vector x component */
    float y; /* Vector y component */
};

/* Vector3, 3 components */
struct Vector3 {
    float x; /* Vector x component */
    float y; /* Vector y component */
    float z; /* Vector z component */
};

/* Vector4, 4 components */
struct Vector4 {
    float x; /* Vector x component */
    float y; /* Vector y component */
    float z; /* Vector z component */
    float w; /* Vector w component */
};

/* Matrix, 4x4 components, column major, OpenGL style, right-handed */
struct Matrix {
    float m0; /* Matrix first row (4 components) */
    float m4; /* Matrix first row (4 components) */
    float m8; /* Matrix first row (4 components) */
    float m12; /* Matrix first row (4 components) */
    float m1; /* Matrix second row (4 components) */
    float m5; /* Matrix second row (4 components) */
    float m9; /* Matrix second row (4 components) */
    float m13; /* Matrix second row (4 components) */
    float m2; /* Matrix third row (4 components) */
    float m6; /* Matrix third row (4 components) */
    float m10; /* Matrix third row (4 components) */
    float m14; /* Matrix third row (4 components) */
    float m3; /* Matrix fourth row (4 components) */
    float m7; /* Matrix fourth row (4 components) */
    float m11; /* Matrix fourth row (4 components) */
    float m15; /* Matrix fourth row (4 components) */
};

/* Color, 4 components, R8G8B8A8 (32bit) */
struct Color {
    unsigned char r; /* Color red value */
    unsigned char g; /* Color green value */
    unsigned char b; /* Color blue value */
    unsigned char a; /* Color alpha value */
};

/* Rectangle, 4 components */
struct Rectangle {
    float x; /* Rectangle top-left corner position x */
    float y; /* Rectangle top-left corner position y */
    float width; /* Rectangle width */
    float height; /* Rectangle height */
};

/* Image, pixel data stored in CPU memory (RAM) */
struct Image {
    void* data; /* Image raw data */
    int width; /* Image base width */
    int height; /* Image base height */
    int mipmaps; /* Mipmap levels, 1 by default */
    int format; /* Data format (PixelFormat type) */
};

/* Texture, tex data stored in GPU memory (VRAM) */
struct Texture {
    unsigned int id; /* OpenGL texture id */
    int width; /* Texture base width */
    int height; /* Texture base height */
    int mipmaps; /* Mipmap levels, 1 by default */
    int format; /* Data format (PixelFormat type) */
};

/* RenderTexture, fbo for texture rendering */
struct RenderTexture {
    unsigned int id; /* OpenGL framebuffer object id */
    Texture texture; /* Color buffer attachment texture */
    Texture depth; /* Depth buffer attachment texture */
};

/* NPatchInfo, n-patch layout info */
struct NPatchInfo {
    Rectangle source; /* Texture source rectangle */
    int left; /* Left border offset */
    int top; /* Top border offset */
    int right; /* Right border offset */
    int bottom; /* Bottom border offset */
    int layout; /* Layout of the n-patch: 3x3, 1x3 or 3x1 */
};

/* GlyphInfo, font characters glyphs info */
struct GlyphInfo {
    int value; /* Character value (Unicode) */
    int offsetX; /* Character offset X when drawing */
    int offsetY; /* Character offset Y when drawing */
    int advanceX; /* Character advance position X */
    Image image; /* Character image data */
};

/* Font, font texture and GlyphInfo array data */
struct Font {
    int baseSize; /* Base size (default chars height) */
    int glyphCount; /* Number of glyph characters */
    int glyphPadding; /* Padding around the glyph characters */
    Texture texture; /* Texture atlas containing the glyphs */
    Rectangle* recs; /* Rectangles in texture for the glyphs */
    GlyphInfo* glyphs; /* Glyphs info data */
};

/* Camera, defines position/orientation in 3d space */
struct Camera3D {
    Vector3 position; /* Camera position */
    Vector3 target; /* Camera target it looks-at */
    Vector3 up; /* Camera up vector (rotation over its axis) */
    float fovy; /* Camera field-of-view aperture in Y (degrees) in perspective, used as near plane height in world units in orthographic */
    int projection; /* Camera projection: CAMERA_PERSPECTIVE or CAMERA_ORTHOGRAPHIC */
};

/* Camera2D, defines position/orientation in 2d space */
struct Camera2D {
    Vector2 offset; /* Camera offset (screen space offset from window origin, unscaled by DPI, real pixel size) */
    Vector2 target; /* Camera target (world space target point that is mapped to screen space offset) */
    float rotation; /* Camera rotation in degrees (pivots around target) */
    float zoom; /* Camera zoom (scaling around target), must not be set to 0, set to 1.0f for no scale */
};

/* Mesh, vertex data and vao/vbo */
struct Mesh {
    int vertexCount; /* Number of vertices stored in arrays */
    int triangleCount; /* Number of triangles stored (indexed or not) */
    float* vertices; /* Vertex position (XYZ - 3 components per vertex) (shader-location = 0) */
    float* texcoords; /* Vertex texture coordinates (UV - 2 components per vertex) (shader-location = 1) */
    float* texcoords2; /* Vertex texture second coordinates (UV - 2 components per vertex) (shader-location = 5) */
    float* normals; /* Vertex normals (XYZ - 3 components per vertex) (shader-location = 2) */
    float* tangents; /* Vertex tangents (XYZW - 4 components per vertex) (shader-location = 4) */
    unsigned char* colors; /* Vertex colors (RGBA - 4 components per vertex) (shader-location = 3) */
    unsigned short* indices; /* Vertex indices (in case vertex data comes indexed) */
    int boneCount; /* Number of bones (MAX: 256 bones) */
    unsigned char* boneIndices; /* Vertex bone indices, up to 4 bones influence by vertex (skinning) (shader-location = 6) */
    float* boneWeights; /* Vertex bone weight, up to 4 bones influence by vertex (skinning) (shader-location = 7) */
    float* animVertices; /* Animated vertex positions (after bones transformations) */
    float* animNormals; /* Animated normals (after bones transformations) */
    unsigned int vaoId; /* OpenGL Vertex Array Object id */
    unsigned int* vboId; /* OpenGL Vertex Buffer Objects id (default vertex data) */
};

/* Shader */
struct Shader {
    unsigned int id; /* Shader program id */
    int* locs; /* Shader locations array (RL_MAX_SHADER_LOCATIONS) */
};

/* MaterialMap */
struct MaterialMap {
    Texture texture; /* Material map texture */
    Color color; /* Material map color */
    float value; /* Material map value */
};

/* Material, includes shader and maps */
struct Material {
    Shader shader; /* Material shader */
    MaterialMap* maps; /* Material maps array (MAX_MATERIAL_MAPS) */
    float params[4]; /* Material generic parameters (if required) */
};

/* Transform, vertex transformation data */
struct Transform {
    Vector3 translation; /* Translation */
    Vector4 rotation; /* Rotation */
    Vector3 scale; /* Scale */
};

/* Bone, skeletal animation bone */
struct BoneInfo {
    char name[32]; /* Bone name */
    int parent; /* Bone parent */
};

/* Skeleton, animation bones hierarchy */
struct ModelSkeleton {
    unsigned int boneCount; /* Number of bones */
    BoneInfo* bones; /* Bones information (skeleton) */
    Transform* bindPose; /* Bones base transformation (Transform[]) */
};

/* Model, meshes, materials and animation data */
struct Model {
    Matrix transform; /* Local transform matrix */
    int meshCount; /* Number of meshes */
    int materialCount; /* Number of materials */
    Mesh* meshes; /* Meshes array */
    Material* materials; /* Materials array */
    int* meshMaterial; /* Mesh material number */
    ModelSkeleton skeleton; /* Skeleton for animation */
    Transform* currentPose; /* Current animation pose (Transform[]) */
    Matrix* boneMatrices; /* Bones animated transformation matrices */
};

/* ModelAnimation, contains a full animation sequence */
struct ModelAnimation {
    char name[32]; /* Animation name */
    unsigned int boneCount; /* Number of bones (per pose) */
    int keyframeCount; /* Number of animation key frames */
    Transform** keyframePoses; /* Animation sequence keyframe poses [keyframe][pose] */
};

/* Ray, ray for raycasting */
struct Ray {
    Vector3 position; /* Ray position (origin) */
    Vector3 direction; /* Ray direction (normalized) */
};

/* RayCollision, ray hit information */
struct RayCollision {
    bool hit; /* Did the ray hit something? */
    float distance; /* Distance to the nearest hit */
    Vector3 point; /* Point of the nearest hit */
    Vector3 normal; /* Surface normal of hit */
};

/* BoundingBox */
struct BoundingBox {
    Vector3 min; /* Minimum vertex box-corner */
    Vector3 max; /* Maximum vertex box-corner */
};

/* Wave, audio wave data */
struct Wave {
    unsigned int frameCount; /* Total number of frames (considering channels) */
    unsigned int sampleRate; /* Frequency (samples per second) */
    unsigned int sampleSize; /* Bit depth (bits per sample): 8, 16, 32 (24 not supported) */
    unsigned int channels; /* Number of channels (1-mono, 2-stereo, ...) */
    void* data; /* Buffer data pointer */
};

/* AudioStream, custom audio stream */
struct AudioStream {
    rAudioBuffer* buffer; /* Pointer to internal data used by the audio system */
    rAudioProcessor* processor; /* Pointer to internal data processor, useful for audio effects */
    unsigned int sampleRate; /* Frequency (samples per second) */
    unsigned int sampleSize; /* Bit depth (bits per sample): 8, 16, 32 (24 not supported) */
    unsigned int channels; /* Number of channels (1-mono, 2-stereo, ...) */
};

/* Sound */
struct Sound {
    AudioStream stream; /* Audio stream */
    unsigned int frameCount; /* Total number of frames (considering channels) */
};

/* Music, audio stream, anything longer than ~10 seconds should be streamed */
struct Music {
    AudioStream stream; /* Audio stream */
    unsigned int frameCount; /* Total number of frames (considering channels) */
    bool looping; /* Music looping enable */
    int ctxType; /* Type of music context (audio filetype) */
    void* ctxData; /* Audio context data, depends on type */
};

/* VrDeviceInfo, Head-Mounted-Display device parameters */
struct VrDeviceInfo {
    int hResolution; /* Horizontal resolution in pixels */
    int vResolution; /* Vertical resolution in pixels */
    float hScreenSize; /* Horizontal size in meters */
    float vScreenSize; /* Vertical size in meters */
    float eyeToScreenDistance; /* Distance between eye and display in meters */
    float lensSeparationDistance; /* Lens separation distance in meters */
    float interpupillaryDistance; /* IPD (distance between pupils) in meters */
    float lensDistortionValues[4]; /* Lens distortion constant parameters */
    float chromaAbCorrection[4]; /* Chromatic aberration correction parameters */
};

/* VrStereoConfig, VR stereo rendering configuration for simulator */
struct VrStereoConfig {
    Matrix projection[2]; /* VR projection matrices (per eye) */
    Matrix viewOffset[2]; /* VR view offset matrices (per eye) */
    float leftLensCenter[2]; /* VR left lens center */
    float rightLensCenter[2]; /* VR right lens center */
    float leftScreenCenter[2]; /* VR left screen center */
    float rightScreenCenter[2]; /* VR right screen center */
    float scale[2]; /* VR distortion scale */
    float scaleIn[2]; /* VR distortion scale in */
};

/* File path list */
struct FilePathList {
    unsigned int count; /* Filepaths entries count */
    char** paths; /* Filepaths entries */
};

/* Automation event */
struct AutomationEvent {
    unsigned int frame; /* Event frame */
    unsigned int type; /* Event type (AutomationEventType) */
    int params[4]; /* Event parameters (if required) */
};

/* Automation event list */
struct AutomationEventList {
    unsigned int capacity; /* Events max entries (MAX_AUTOMATION_EVENTS) */
    unsigned int count; /* Events entries count */
    AutomationEvent* events; /* Events entries */
};

/* Type aliases */

typedef Vector4 Quaternion;
typedef Texture Texture2D;
typedef Texture TextureCubemap;
typedef RenderTexture RenderTexture2D;
typedef Camera3D Camera;
typedef Transform* ModelAnimPose;

/* API */

/* Initialize window and OpenGL context */
void InitWindow(int width, int height, const char* title);
/* Close window and unload OpenGL context */
void CloseWindow(void);
/* Check if application should close (KEY_ESCAPE pressed or windows close icon clicked) */
bool WindowShouldClose(void);
/* Check if window has been initialized successfully */
bool IsWindowReady(void);
/* Check if window is currently fullscreen */
bool IsWindowFullscreen(void);
/* Check if window is currently hidden */
bool IsWindowHidden(void);
/* Check if window is currently minimized */
bool IsWindowMinimized(void);
/* Check if window is currently maximized */
bool IsWindowMaximized(void);
/* Check if window is currently focused */
bool IsWindowFocused(void);
/* Check if window has been resized last frame */
bool IsWindowResized(void);
/* Check if one specific window flag is enabled */
bool IsWindowState(unsigned int flag);
/* Set window configuration state using flags */
void SetWindowState(unsigned int flags);
/* Clear window configuration state flags */
void ClearWindowState(unsigned int flags);
/* Toggle window state: fullscreen/windowed, resizes monitor to match window resolution */
void ToggleFullscreen(void);
/* Toggle window state: borderless windowed, resizes window to match monitor resolution */
void ToggleBorderlessWindowed(void);
/* Set window state: maximized, if resizable */
void MaximizeWindow(void);
/* Set window state: minimized, if resizable */
void MinimizeWindow(void);
/* Restore window from being minimized/maximized */
void RestoreWindow(void);
/* Set icon for window (single image, RGBA 32bit) */
void SetWindowIcon(Image image);
/* Set icon for window (multiple images, RGBA 32bit) */
void SetWindowIcons(Image* images, int count);
/* Set title for window */
void SetWindowTitle(const char* title);
/* Set window position on screen */
void SetWindowPosition(int x, int y);
/* Set monitor for the current window */
void SetWindowMonitor(int monitor);
/* Set window minimum dimensions (for FLAG_WINDOW_RESIZABLE) */
void SetWindowMinSize(int width, int height);
/* Set window maximum dimensions (for FLAG_WINDOW_RESIZABLE) */
void SetWindowMaxSize(int width, int height);
/* Set window dimensions */
void SetWindowSize(int width, int height);
/* Set window opacity [0.0f..1.0f] */
void SetWindowOpacity(float opacity);
/* Set window focused */
void SetWindowFocused(void);
/* Get native window handle */
void* GetWindowHandle(void);
/* Get current screen width */
int GetScreenWidth(void);
/* Get current screen height */
int GetScreenHeight(void);
/* Get current render width (it considers HiDPI) */
int GetRenderWidth(void);
/* Get current render height (it considers HiDPI) */
int GetRenderHeight(void);
/* Get number of connected monitors */
int GetMonitorCount(void);
/* Get current monitor where window is placed */
int GetCurrentMonitor(void);
/* Get specified monitor position */
Vector2 GetMonitorPosition(int monitor);
/* Get specified monitor width (current video mode used by monitor) */
int GetMonitorWidth(int monitor);
/* Get specified monitor height (current video mode used by monitor) */
int GetMonitorHeight(int monitor);
/* Get specified monitor physical width in millimetres */
int GetMonitorPhysicalWidth(int monitor);
/* Get specified monitor physical height in millimetres */
int GetMonitorPhysicalHeight(int monitor);
/* Get specified monitor refresh rate */
int GetMonitorRefreshRate(int monitor);
/* Get window position XY on monitor */
Vector2 GetWindowPosition(void);
/* Get window scale DPI factor */
Vector2 GetWindowScaleDPI(void);
/* Get the human-readable, UTF-8 encoded name of the specified monitor */
const char* GetMonitorName(int monitor);
/* Set clipboard text content */
void SetClipboardText(const char* text);
/* Get clipboard text content */
const char* GetClipboardText(void);
/* Set clipboard image content */
bool SetClipboardImage(Image image);
/* Get clipboard image content */
Image GetClipboardImage(void);
/* Enable waiting for events on EndDrawing(), no automatic event polling */
void EnableEventWaiting(void);
/* Disable waiting for events on EndDrawing(), automatic events polling */
void DisableEventWaiting(void);
/* Show cursor */
void ShowCursor(void);
/* Hide cursor */
void HideCursor(void);
/* Check if cursor is not visible */
bool IsCursorHidden(void);
/* Enable cursor (unlock cursor) */
void EnableCursor(void);
/* Disable cursor (lock cursor) */
void DisableCursor(void);
/* Check if cursor is on the screen */
bool IsCursorOnScreen(void);
/* Clear background (framebuffer) to color */
void ClearBackground(Color color);
/* Begin canvas (framebuffer) drawing */
void BeginDrawing(void);
/* End canvas (framebuffer) drawing and swap buffers (double buffering) */
void EndDrawing(void);
/* Begin 2D mode with custom camera (2D) */
void BeginMode2D(Camera2D camera);
/* End 2D mode with custom camera */
void EndMode2D(void);
/* Begin 3D mode with custom camera (3D) */
void BeginMode3D(Camera3D camera);
/* End 3D mode and returns to default 2D orthographic mode */
void EndMode3D(void);
/* Begin drawing to render texture */
void BeginTextureMode(RenderTexture target);
/* End drawing to render texture */
void EndTextureMode(void);
/* Begin custom shader drawing */
void BeginShaderMode(Shader shader);
/* End custom shader drawing (use default shader) */
void EndShaderMode(void);
/* Begin blending mode (alpha, additive, multiplied, subtract, custom) */
void BeginBlendMode(int mode);
/* End blending mode (reset to default: alpha blending) */
void EndBlendMode(void);
/* Begin scissor mode (define screen area for following drawing) */
void BeginScissorMode(int x, int y, int width, int height);
/* End scissor mode */
void EndScissorMode(void);
/* Begin stereo rendering (requires VR simulator) */
void BeginVrStereoMode(VrStereoConfig config);
/* End stereo rendering (requires VR simulator) */
void EndVrStereoMode(void);
/* Load VR stereo config for VR simulator device parameters */
VrStereoConfig LoadVrStereoConfig(VrDeviceInfo device);
/* Unload VR stereo config */
void UnloadVrStereoConfig(VrStereoConfig config);
/* Load shader from files and bind default locations */
Shader LoadShader(const char* vsFileName, const char* fsFileName);
/* Load shader from code strings and bind default locations */
Shader LoadShaderFromMemory(const char* vsCode, const char* fsCode);
/* Check if shader is valid (loaded on GPU) */
bool IsShaderValid(Shader shader);
/* Get shader uniform location */
int GetShaderLocation(Shader shader, const char* uniformName);
/* Get shader attribute location */
int GetShaderLocationAttrib(Shader shader, const char* attribName);
/* Set shader uniform value */
void SetShaderValue(Shader shader, int locIndex, const void* value, int uniformType);
/* Set shader uniform value vector */
void SetShaderValueV(Shader shader, int locIndex, const void* value, int uniformType, int count);
/* Set shader uniform value (matrix 4x4) */
void SetShaderValueMatrix(Shader shader, int locIndex, Matrix mat);
/* Set shader uniform value and bind the texture (sampler2d) */
void SetShaderValueTexture(Shader shader, int locIndex, Texture texture);
/* Unload shader from GPU memory (VRAM) */
void UnloadShader(Shader shader);
/* Get a ray trace from screen position (i.e mouse) */
Ray GetScreenToWorldRay(Vector2 position, Camera3D camera);
/* Get a ray trace from screen position (i.e mouse) in a viewport */
Ray GetScreenToWorldRayEx(Vector2 position, Camera3D camera, int width, int height);
/* Get screen space position for a 3d world space position */
Vector2 GetWorldToScreen(Vector3 position, Camera3D camera);
/* Get sized screen space position for a 3d world space position */
Vector2 GetWorldToScreenEx(Vector3 position, Camera3D camera, int width, int height);
/* Get screen space position for a 2d camera world space position */
Vector2 GetWorldToScreen2D(Vector2 position, Camera2D camera);
/* Get world space position for a 2d camera screen space position */
Vector2 GetScreenToWorld2D(Vector2 position, Camera2D camera);
/* Get camera transform matrix (view matrix) */
Matrix GetCameraMatrix(Camera3D camera);
/* Get camera 2d transform matrix */
Matrix GetCameraMatrix2D(Camera2D camera);
/* Set target FPS (maximum) */
void SetTargetFPS(int fps);
/* Get time in seconds for last frame drawn (delta time) */
float GetFrameTime(void);
/* Get elapsed time in seconds since InitWindow() */
double GetTime(void);
/* Get current FPS */
int GetFPS(void);
/* Swap back buffer with front buffer (screen drawing) */
void SwapScreenBuffer(void);
/* Register all input events */
void PollInputEvents(void);
/* Wait for some time (halt program execution) */
void WaitTime(double seconds);
/* Set the seed for the random number generator */
void SetRandomSeed(unsigned int seed);
/* Get a random value between min and max (both included) */
int GetRandomValue(int min, int max);
/* Load random values sequence, no values repeated */
int* LoadRandomSequence(unsigned int count, int min, int max);
/* Unload random values sequence */
void UnloadRandomSequence(int* sequence);
/* Takes a screenshot of current screen (filename extension defines format) */
void TakeScreenshot(const char* fileName);
/* Set init configuration flags (view FLAGS) */
void SetConfigFlags(unsigned int flags);
/* Open URL with default system browser (if available) */
void OpenURL(const char* url);
/* Set the current threshold (minimum) log level */
void SetTraceLogLevel(int logLevel);
/* Show trace log messages (LOG_DEBUG, LOG_INFO, LOG_WARNING, LOG_ERROR...) */
void TraceLog(int logLevel, const char* text, ...);
/* Set custom trace log */
void SetTraceLogCallback(TraceLogCallback callback);
/* Internal memory allocator */
void* MemAlloc(unsigned int size);
/* Internal memory reallocator */
void* MemRealloc(void* ptr, unsigned int size);
/* Internal memory free */
void MemFree(void* ptr);
/* Load file data as byte array (read) */
unsigned char* LoadFileData(const char* fileName, int* dataSize);
/* Unload file data allocated by LoadFileData() */
void UnloadFileData(unsigned char* data);
/* Save data to file from byte array (write), returns true on success */
bool SaveFileData(const char* fileName, const void* data, int dataSize);
/* Export data to code (.h), returns true on success */
bool ExportDataAsCode(const unsigned char* data, int dataSize, const char* fileName);
/* Load text data from file (read), returns a '\0' terminated string */
char* LoadFileText(const char* fileName);
/* Unload file text data allocated by LoadFileText() */
void UnloadFileText(char* text);
/* Save text data to file (write), string must be '\0' terminated, returns true on success */
bool SaveFileText(const char* fileName, const char* text);
/* Set custom file binary data loader */
void SetLoadFileDataCallback(LoadFileDataCallback callback);
/* Set custom file binary data saver */
void SetSaveFileDataCallback(SaveFileDataCallback callback);
/* Set custom file text data loader */
void SetLoadFileTextCallback(LoadFileTextCallback callback);
/* Set custom file text data saver */
void SetSaveFileTextCallback(SaveFileTextCallback callback);
/* Rename file (if exists), returns 0 on success */
int FileRename(const char* fileName, const char* fileRename);
/* Remove file (if exists), returns 0 on success */
int FileRemove(const char* fileName);
/* Copy file from one path to another, dstPath created if it doesn't exist, returns 0 on success */
int FileCopy(const char* srcPath, const char* dstPath);
/* Move file from one directory to another, dstPath created if it doesn't exist, returns 0 on success */
int FileMove(const char* srcPath, const char* dstPath);
/* Replace text in an existing file, returns 0 on success */
int FileTextReplace(const char* fileName, const char* search, const char* replacement);
/* Find text in existing file, returns -1 if index not found or index otherwise */
int FileTextFindIndex(const char* fileName, const char* search);
/* Check if file exists */
bool FileExists(const char* fileName);
/* Check if directory path exists */
bool DirectoryExists(const char* dirPath);
/* Check file extension (recommended include point: .png, .wav) */
bool IsFileExtension(const char* fileName, const char* ext);
/* Check if file path (file or directory) is hidden by OS */
bool IsFileHidden(const char* filePath);
/* Get file length in bytes (NOTE: GetFileSize() conflicts with windows.h) */
int GetFileLength(const char* fileName);
/* Get file modification time (last write time) */
long GetFileModTime(const char* fileName);
/* Get pointer to extension for a filename string (includes dot: '.png') */
const char* GetFileExtension(const char* fileName);
/* Get pointer to filename for a path string */
const char* GetFileName(const char* filePath);
/* Get filename string without extension (uses static string) */
const char* GetFileNameWithoutExt(const char* filePath);
/* Get full path for a provided fileName with path (uses static string) */
const char* GetDirectoryPath(const char* filePath);
/* Get previous directory path for a provided path (uses static string) */
const char* GetPrevDirectoryPath(const char* dirPath);
/* Get current working directory (uses static string) */
const char* GetWorkingDirectory(void);
/* Get the directory of the running application (uses static string) */
const char* GetApplicationDirectory(void);
/* Create directories (including full path requested), returns 0 on success */
int MakeDirectory(const char* dirPath);
/* Change working directory, returns 0 on success */
int ChangeDirectory(const char* dirPath);
/* Check if provided path points to a file */
bool IsPathFile(const char* path);
/* Check if provided path points to a directory */
bool IsPathDirectory(const char* path);
/* Check if provided path is an absolute path */
bool IsPathAbsolute(const char* path);
/* Check if fileName is valid for the platform/OS */
bool IsFileNameValid(const char* fileName);
/* Load directory filepaths, files and directories, no subdirs scan */
FilePathList LoadDirectoryFiles(const char* dirPath);
/* Load directory filepaths with extension filtering and subdir scan; some filters available: '*.*','FILES*','DIRS*' */
FilePathList LoadDirectoryFilesEx(const char* basePath, const char* filter, bool scanSubdirs);
/* Unload filepaths */
void UnloadDirectoryFiles(FilePathList files);
/* Check if file has been dropped into window */
bool IsFileDropped(void);
/* Load dropped filepaths */
FilePathList LoadDroppedFiles(void);
/* Unload dropped filepaths */
void UnloadDroppedFiles(FilePathList files);
/* Get the file count in a directory */
unsigned int GetDirectoryFileCount(const char* dirPath);
/* Get the file count in a directory with extension filtering and recursive directory scan. Use 'DIR' in the filter string to include directories in the result */
unsigned int GetDirectoryFileCountEx(const char* basePath, const char* filter, bool scanSubdirs);
/* Compress data (DEFLATE algorithm), memory must be MemFree() */
unsigned char* CompressData(const unsigned char* data, int dataSize, int* compDataSize);
/* Decompress data (DEFLATE algorithm), memory must be MemFree() */
unsigned char* DecompressData(const unsigned char* compData, int compDataSize, int* dataSize);
/* Encode data to Base64 string (includes NULL terminator), memory must be MemFree() */
char* EncodeDataBase64(const unsigned char* data, int dataSize, int* outputSize);
/* Decode Base64 string (expected NULL terminated), memory must be MemFree() */
unsigned char* DecodeDataBase64(const char* text, int* outputSize);
/* Compute CRC32 hash code */
unsigned int ComputeCRC32(const unsigned char* data, int dataSize);
/* Compute MD5 hash code, returns static int[4] (16 bytes) */
unsigned int* ComputeMD5(const unsigned char* data, int dataSize);
/* Compute SHA1 hash code, returns static int[5] (20 bytes) */
unsigned int* ComputeSHA1(const unsigned char* data, int dataSize);
/* Compute SHA256 hash code, returns static int[8] (32 bytes) */
unsigned int* ComputeSHA256(const unsigned char* data, int dataSize);
/* Load automation events list from file, NULL for empty list, capacity = MAX_AUTOMATION_EVENTS */
AutomationEventList LoadAutomationEventList(const char* fileName);
/* Unload automation events list from file */
void UnloadAutomationEventList(AutomationEventList list);
/* Export automation events list as text file */
bool ExportAutomationEventList(AutomationEventList list, const char* fileName);
/* Set automation event list to record to */
void SetAutomationEventList(AutomationEventList* list);
/* Set automation event internal base frame to start recording */
void SetAutomationEventBaseFrame(int frame);
/* Start recording automation events (AutomationEventList must be set) */
void StartAutomationEventRecording(void);
/* Stop recording automation events */
void StopAutomationEventRecording(void);
/* Play a recorded automation event */
void PlayAutomationEvent(AutomationEvent event);
/* Check if key has been pressed once */
bool IsKeyPressed(int key);
/* Check if key has been pressed again */
bool IsKeyPressedRepeat(int key);
/* Check if key is being pressed */
bool IsKeyDown(int key);
/* Check if key has been released once */
bool IsKeyReleased(int key);
/* Check if key is NOT being pressed */
bool IsKeyUp(int key);
/* Get key pressed (keycode), call it multiple times for keys queued, returns 0 when the queue is empty */
int GetKeyPressed(void);
/* Get char pressed (unicode), call it multiple times for chars queued, returns 0 when the queue is empty */
int GetCharPressed(void);
/* Get name of a QWERTY key on the current keyboard layout (eg returns string 'q' for KEY_A on an AZERTY keyboard) */
const char* GetKeyName(int key);
/* Set a custom key to exit program (default is ESC) */
void SetExitKey(int key);
/* Check if gamepad is available */
bool IsGamepadAvailable(int gamepad);
/* Get gamepad internal name id */
const char* GetGamepadName(int gamepad);
/* Check if gamepad button has been pressed once */
bool IsGamepadButtonPressed(int gamepad, int button);
/* Check if gamepad button is being pressed */
bool IsGamepadButtonDown(int gamepad, int button);
/* Check if gamepad button has been released once */
bool IsGamepadButtonReleased(int gamepad, int button);
/* Check if gamepad button is NOT being pressed */
bool IsGamepadButtonUp(int gamepad, int button);
/* Get the last gamepad button pressed */
int GetGamepadButtonPressed(void);
/* Get axis count for a gamepad */
int GetGamepadAxisCount(int gamepad);
/* Get movement value for a gamepad axis */
float GetGamepadAxisMovement(int gamepad, int axis);
/* Set internal gamepad mappings (SDL_GameControllerDB) */
int SetGamepadMappings(const char* mappings);
/* Set gamepad vibration for both motors (duration in seconds) */
void SetGamepadVibration(int gamepad, float leftMotor, float rightMotor, float duration);
/* Check if mouse button has been pressed once */
bool IsMouseButtonPressed(int button);
/* Check if mouse button is being pressed */
bool IsMouseButtonDown(int button);
/* Check if mouse button has been released once */
bool IsMouseButtonReleased(int button);
/* Check if mouse button is NOT being pressed */
bool IsMouseButtonUp(int button);
/* Get mouse position X */
int GetMouseX(void);
/* Get mouse position Y */
int GetMouseY(void);
/* Get mouse position XY */
Vector2 GetMousePosition(void);
/* Get mouse delta between frames */
Vector2 GetMouseDelta(void);
/* Set mouse position XY */
void SetMousePosition(int x, int y);
/* Set mouse offset */
void SetMouseOffset(int offsetX, int offsetY);
/* Set mouse scaling */
void SetMouseScale(float scaleX, float scaleY);
/* Get mouse wheel movement for X or Y, whichever is larger */
float GetMouseWheelMove(void);
/* Get mouse wheel movement for both X and Y */
Vector2 GetMouseWheelMoveV(void);
/* Set mouse cursor */
void SetMouseCursor(int cursor);
/* Get touch position X for touch point 0 (relative to screen size) */
int GetTouchX(void);
/* Get touch position Y for touch point 0 (relative to screen size) */
int GetTouchY(void);
/* Get touch position XY for a touch point index (relative to screen size) */
Vector2 GetTouchPosition(int index);
/* Get touch point identifier for provided index */
int GetTouchPointId(int index);
/* Get number of touch points */
int GetTouchPointCount(void);
/* Enable a set of gestures using flags */
void SetGesturesEnabled(unsigned int flags);
/* Check if gesture has been detected */
bool IsGestureDetected(unsigned int gesture);
/* Get latest detected gesture */
int GetGestureDetected(void);
/* Get gesture hold time in seconds */
float GetGestureHoldDuration(void);
/* Get gesture drag vector */
Vector2 GetGestureDragVector(void);
/* Get gesture drag angle */
float GetGestureDragAngle(void);
/* Get gesture pinch delta */
Vector2 GetGesturePinchVector(void);
/* Get gesture pinch angle */
float GetGesturePinchAngle(void);
/* Update camera position for selected mode */
void UpdateCamera(Camera3D* camera, int mode);
/* Update camera movement/rotation */
void UpdateCameraPro(Camera3D* camera, Vector3 movement, Vector3 rotation, float zoom);
/* Set texture and rectangle to be used on shapes drawing */
void SetShapesTexture(Texture texture, Rectangle rec);
/* Get texture that is used for shapes drawing */
Texture GetShapesTexture(void);
/* Get texture source rectangle that is used for shapes drawing */
Rectangle GetShapesTextureRectangle(void);
/* Draw a pixel using geometry [Can be slow, use with care] */
void DrawPixel(int posX, int posY, Color color);
/* Draw a pixel using geometry (Vector version) [Can be slow, use with care] */
void DrawPixelV(Vector2 position, Color color);
/* Draw a line */
void DrawLine(int startPosX, int startPosY, int endPosX, int endPosY, Color color);
/* Draw a line (using gl lines) */
void DrawLineV(Vector2 startPos, Vector2 endPos, Color color);
/* Draw a line (using triangles/quads) */
void DrawLineEx(Vector2 startPos, Vector2 endPos, float thick, Color color);
/* Draw lines sequence (using gl lines) */
void DrawLineStrip(const Vector2* points, int pointCount, Color color);
/* Draw line segment cubic-bezier in-out interpolation */
void DrawLineBezier(Vector2 startPos, Vector2 endPos, float thick, Color color);
/* Draw a dashed line */
void DrawLineDashed(Vector2 startPos, Vector2 endPos, int dashSize, int spaceSize, Color color);
/* Draw a color-filled triangle, counter-clockwise vertex order */
void DrawTriangle(Vector2 v1, Vector2 v2, Vector2 v3, Color color);
/* Draw triangle with interpolated colors, counter-clockwise vertex/color order */
void DrawTriangleGradient(Vector2 v1, Vector2 v2, Vector2 v3, Color c1, Color c2, Color c3);
/* Draw triangle outline, counter-clockwise vertex order */
void DrawTriangleLines(Vector2 v1, Vector2 v2, Vector2 v3, Color color);
/* Draw triangle outline with line thickness, counter-clockwise vertex order */
void DrawTriangleLinesEx(Vector2 v1, Vector2 v2, Vector2 v3, float thick, Color color);
/* Draw a triangle fan defined by points (first vertex is the center) */
void DrawTriangleFan(const Vector2* points, int pointCount, Color color);
/* Draw a triangle strip defined by points */
void DrawTriangleStrip(const Vector2* points, int pointCount, Color color);
/* Draw a color-filled rectangle */
void DrawRectangle(int posX, int posY, int width, int height, Color color);
/* Draw a color-filled rectangle (Vector version) */
void DrawRectangleV(Vector2 position, Vector2 size, Color color);
/* Draw a color-filled rectangle */
void DrawRectangleRec(Rectangle rec, Color color);
/* Draw a color-filled rectangle with pro parameters */
void DrawRectanglePro(Rectangle rec, Vector2 origin, float rotation, Color color);
/* Draw a vertical-gradient-filled rectangle */
void DrawRectangleGradientV(int posX, int posY, int width, int height, Color top, Color bottom);
/* Draw a horizontal-gradient-filled rectangle */
void DrawRectangleGradientH(int posX, int posY, int width, int height, Color left, Color right);
/* Draw a gradient-filled rectangle with custom vertex colors, counter-clockwise color order */
void DrawRectangleGradientEx(Rectangle rec, Color col1, Color col2, Color col3, Color col4);
/* Draw rectangle outline */
void DrawRectangleLines(int posX, int posY, int width, int height, Color color);
/* Draw rectangle outline with line thickness */
void DrawRectangleLinesEx(Rectangle rec, float thick, Color color);
/* Draw rectangle with rounded edges */
void DrawRectangleRounded(Rectangle rec, float roundness, int segments, Color color);
/* Draw rectangle lines with rounded edges */
void DrawRectangleRoundedLines(Rectangle rec, float roundness, int segments, Color color);
/* Draw rectangle lines with rounded edges outline and line thickness */
void DrawRectangleRoundedLinesEx(Rectangle rec, float roundness, int segments, float thick, Color color);
/* Draw a polygon of n sides */
void DrawPoly(Vector2 center, int sides, float radius, float rotation, Color color);
/* Draw a polygon outline of n sides */
void DrawPolyLines(Vector2 center, int sides, float radius, float rotation, Color color);
/* Draw a polygon outline of n sides with line thickness */
void DrawPolyLinesEx(Vector2 center, int sides, float radius, float rotation, float thick, Color color);
/* Draw a color-filled circle */
void DrawCircle(int centerX, int centerY, float radius, Color color);
/* Draw a color-filled circle (Vector version) */
void DrawCircleV(Vector2 center, float radius, Color color);
/* Draw a gradient-filled circle */
void DrawCircleGradient(Vector2 center, float radius, Color inner, Color outer);
/* Draw a piece of a circle */
void DrawCircleSector(Vector2 center, float radius, float startAngle, float endAngle, int segments, Color color);
/* Draw circle sector outline */
void DrawCircleSectorLines(Vector2 center, float radius, float startAngle, float endAngle, int segments, Color color);
/* Draw circle sector outline with thickness */
void DrawCircleSectorLinesEx(Vector2 center, float radius, float startAngle, float endAngle, int segments, float thick, Color color);
/* Draw circle outline */
void DrawCircleLines(int centerX, int centerY, float radius, Color color);
/* Draw circle outline (Vector version) */
void DrawCircleLinesV(Vector2 center, float radius, Color color);
/* Draw circle outline with line thickness */
void DrawCircleLinesEx(Vector2 center, float radius, float thick, Color color);
/* Draw ellipse */
void DrawEllipse(int centerX, int centerY, float radiusH, float radiusV, Color color);
/* Draw ellipse (Vector version) */
void DrawEllipseV(Vector2 center, float radiusH, float radiusV, Color color);
/* Draw ellipse outline */
void DrawEllipseLines(int centerX, int centerY, float radiusH, float radiusV, Color color);
/* Draw ellipse outline (Vector version) */
void DrawEllipseLinesV(Vector2 center, float radiusH, float radiusV, Color color);
/* Draw ellipse outline with line thickness */
void DrawEllipseLinesEx(Vector2 center, float radiusH, float radiusV, float thick, Color color);
/* Draw ring */
void DrawRing(Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, Color color);
/* Draw ring outline */
void DrawRingLines(Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, Color color);
/* Draw ring outline with line thickness */
void DrawRingLinesEx(Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, float thick, Color color);
/* Draw spline: Linear, minimum 2 points */
void DrawSplineLinear(const Vector2* points, int pointCount, float thick, Color color);
/* Draw spline: B-Spline, minimum 4 points */
void DrawSplineBasis(const Vector2* points, int pointCount, float thick, Color color);
/* Draw spline: Catmull-Rom, minimum 4 points */
void DrawSplineCatmullRom(const Vector2* points, int pointCount, float thick, Color color);
/* Draw spline: Quadratic Bezier, minimum 3 points (1 control point): [p1, c2, p3, c4...] */
void DrawSplineBezierQuadratic(const Vector2* points, int pointCount, float thick, Color color);
/* Draw spline: Cubic Bezier, minimum 4 points (2 control points): [p1, c2, c3, p4, c5, c6...] */
void DrawSplineBezierCubic(const Vector2* points, int pointCount, float thick, Color color);
/* Draw spline segment: Linear, 2 points */
void DrawSplineSegmentLinear(Vector2 p1, Vector2 p2, float thick, Color color);
/* Draw spline segment: B-Spline, 4 points */
void DrawSplineSegmentBasis(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float thick, Color color);
/* Draw spline segment: Catmull-Rom, 4 points */
void DrawSplineSegmentCatmullRom(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float thick, Color color);
/* Draw spline segment: Quadratic Bezier, 2 points, 1 control point */
void DrawSplineSegmentBezierQuadratic(Vector2 p1, Vector2 c2, Vector2 p3, float thick, Color color);
/* Draw spline segment: Cubic Bezier, 2 points, 2 control points */
void DrawSplineSegmentBezierCubic(Vector2 p1, Vector2 c2, Vector2 c3, Vector2 p4, float thick, Color color);
/* Get (evaluate) spline point: Linear */
Vector2 GetSplinePointLinear(Vector2 startPos, Vector2 endPos, float t);
/* Get (evaluate) spline point: B-Spline */
Vector2 GetSplinePointBasis(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t);
/* Get (evaluate) spline point: Catmull-Rom */
Vector2 GetSplinePointCatmullRom(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t);
/* Get (evaluate) spline point: Quadratic Bezier */
Vector2 GetSplinePointBezierQuadratic(Vector2 p1, Vector2 c2, Vector2 p3, float t);
/* Get (evaluate) spline point: Cubic Bezier */
Vector2 GetSplinePointBezierCubic(Vector2 p1, Vector2 c2, Vector2 c3, Vector2 p4, float t);
/* Check collision between two rectangles */
bool CheckCollisionRecs(Rectangle rec1, Rectangle rec2);
/* Check collision between two circles */
bool CheckCollisionCircles(Vector2 center1, float radius1, Vector2 center2, float radius2);
/* Check collision between circle and rectangle */
bool CheckCollisionCircleRec(Vector2 center, float radius, Rectangle rec);
/* Check if circle collides with a line created between two points [p1] and [p2] */
bool CheckCollisionCircleLine(Vector2 center, float radius, Vector2 p1, Vector2 p2);
/* Check if point is inside rectangle */
bool CheckCollisionPointRec(Vector2 point, Rectangle rec);
/* Check if point is inside circle */
bool CheckCollisionPointCircle(Vector2 point, Vector2 center, float radius);
/* Check if point is inside a triangle */
bool CheckCollisionPointTriangle(Vector2 point, Vector2 p1, Vector2 p2, Vector2 p3);
/* Check if point belongs to line created between two points [p1] and [p2] with defined margin in pixels [threshold] */
bool CheckCollisionPointLine(Vector2 point, Vector2 p1, Vector2 p2, int threshold);
/* Check if point is within a polygon described by array of vertices */
bool CheckCollisionPointPoly(Vector2 point, const Vector2* points, int pointCount);
/* Check the collision between two lines defined by two points each, returns collision point by reference */
bool CheckCollisionLines(Vector2 startPos1, Vector2 endPos1, Vector2 startPos2, Vector2 endPos2, Vector2* collisionPoint);
/* Get collision rectangle for two rectangles collision */
Rectangle GetCollisionRec(Rectangle rec1, Rectangle rec2);
/* Load image from file into CPU memory (RAM) */
Image LoadImage(const char* fileName);
/* Load image from RAW file data */
Image LoadImageRaw(const char* fileName, int width, int height, int format, int headerSize);
/* Load image sequence from file (frames appended to image.data) */
Image LoadImageAnim(const char* fileName, int* frames);
/* Load image sequence from memory buffer */
Image LoadImageAnimFromMemory(const char* fileType, const unsigned char* fileData, int dataSize, int* frames);
/* Load image from memory buffer, fileType refers to extension: i.e. '.png' */
Image LoadImageFromMemory(const char* fileType, const unsigned char* fileData, int dataSize);
/* Load image from GPU texture data */
Image LoadImageFromTexture(Texture texture);
/* Load image from screen buffer (screenshot) */
Image LoadImageFromScreen(void);
/* Check if an image is valid (data and parameters) */
bool IsImageValid(Image image);
/* Unload image from CPU memory (RAM) */
void UnloadImage(Image image);
/* Export image data to file, returns true on success */
bool ExportImage(Image image, const char* fileName);
/* Export image to memory buffer, memory must be MemFree() */
unsigned char* ExportImageToMemory(Image image, const char* fileType, int* fileSize);
/* Export image as code file defining an array of bytes, returns true on success */
bool ExportImageAsCode(Image image, const char* fileName);
/* Generate image: plain color */
Image GenImageColor(int width, int height, Color color);
/* Generate image: linear gradient, direction in degrees [0..360], 0=Vertical gradient */
Image GenImageGradientLinear(int width, int height, int direction, Color start, Color end);
/* Generate image: radial gradient */
Image GenImageGradientRadial(int width, int height, float density, Color inner, Color outer);
/* Generate image: square gradient */
Image GenImageGradientSquare(int width, int height, float density, Color inner, Color outer);
/* Generate image: checked */
Image GenImageChecked(int width, int height, int checksX, int checksY, Color col1, Color col2);
/* Generate image: white noise */
Image GenImageWhiteNoise(int width, int height, float factor);
/* Generate image: perlin noise */
Image GenImagePerlinNoise(int width, int height, int offsetX, int offsetY, float scale);
/* Generate image: cellular algorithm, bigger tileSize means bigger cells */
Image GenImageCellular(int width, int height, int tileSize);
/* Generate image: grayscale image from text data */
Image GenImageText(int width, int height, const char* text);
/* Create an image duplicate (useful for transformations) */
Image ImageCopy(Image image);
/* Create an image from another image piece */
Image ImageFromImage(Image image, Rectangle rec);
/* Create an image from a selected channel of another image (GRAYSCALE) */
Image ImageFromChannel(Image image, int selectedChannel);
/* Create an image from text (default font) */
Image ImageText(const char* text, int fontSize, Color color);
/* Create an image from text (custom sprite font) */
Image ImageTextEx(Font font, const char* text, float fontSize, float spacing, Color tint);
/* Convert image data to desired format */
void ImageFormat(Image* image, int newFormat);
/* Convert image to POT (power-of-two) */
void ImageToPOT(Image* image, Color fill);
/* Crop an image to a defined rectangle */
void ImageCrop(Image* image, Rectangle crop);
/* Crop image depending on alpha value */
void ImageAlphaCrop(Image* image, float threshold);
/* Clear alpha channel to desired color */
void ImageAlphaClear(Image* image, Color color, float threshold);
/* Apply alpha mask to image */
void ImageAlphaMask(Image* image, Image alphaMask);
/* Premultiply alpha channel */
void ImageAlphaPremultiply(Image* image);
/* Apply Gaussian blur using a box blur approximation */
void ImageBlurGaussian(Image* image, int blurSize);
/* Apply custom square convolution kernel to image */
void ImageKernelConvolution(Image* image, const float* kernel, int kernelSize);
/* Resize image (Bicubic scaling algorithm) */
void ImageResize(Image* image, int newWidth, int newHeight);
/* Resize image (Nearest-Neighbor scaling algorithm) */
void ImageResizeNN(Image* image, int newWidth, int newHeight);
/* Resize canvas and fill with color */
void ImageResizeCanvas(Image* image, int newWidth, int newHeight, int offsetX, int offsetY, Color fill);
/* Compute all mipmap levels for a provided image */
void ImageMipmaps(Image* image);
/* Dither image data to 16bpp or lower (Floyd-Steinberg dithering) */
void ImageDither(Image* image, int rBpp, int gBpp, int bBpp, int aBpp);
/* Flip image vertically */
void ImageFlipVertical(Image* image);
/* Flip image horizontally */
void ImageFlipHorizontal(Image* image);
/* Rotate image by input angle in degrees (-359 to 359) */
void ImageRotate(Image* image, int degrees);
/* Rotate image clockwise 90deg */
void ImageRotateCW(Image* image);
/* Rotate image counter-clockwise 90deg */
void ImageRotateCCW(Image* image);
/* Modify image color: tint */
void ImageColorTint(Image* image, Color color);
/* Modify image color: invert */
void ImageColorInvert(Image* image);
/* Modify image color: grayscale */
void ImageColorGrayscale(Image* image);
/* Modify image color: contrast (-100 to 100) */
void ImageColorContrast(Image* image, int contrast);
/* Modify image color: brightness (-255 to 255) */
void ImageColorBrightness(Image* image, int brightness);
/* Modify image color: replace color */
void ImageColorReplace(Image* image, Color color, Color replace);
/* Load color data from image as a Color array (RGBA - 32bit) */
Color* LoadImageColors(Image image);
/* Load colors palette from image as a Color array (RGBA - 32bit) */
Color* LoadImagePalette(Image image, int maxPaletteSize, int* colorCount);
/* Unload color data loaded with LoadImageColors() */
void UnloadImageColors(Color* colors);
/* Unload colors palette loaded with LoadImagePalette() */
void UnloadImagePalette(Color* colors);
/* Get image alpha border rectangle */
Rectangle GetImageAlphaBorder(Image image, float threshold);
/* Get image pixel color at (x, y) position */
Color GetImageColor(Image image, int x, int y);
/* Clear image background with provided color */
void ImageClearBackground(Image* dst, Color color);
/* Draw pixel within an image */
void ImageDrawPixel(Image* dst, int posX, int posY, Color color);
/* Draw pixel within an image (Vector version) */
void ImageDrawPixelV(Image* dst, Vector2 position, Color color);
/* Draw line within an image */
void ImageDrawLine(Image* dst, int startPosX, int startPosY, int endPosX, int endPosY, Color color);
/* Draw line within an image (Vector version) */
void ImageDrawLineV(Image* dst, Vector2 start, Vector2 end, Color color);
/* Draw a line defining thickness within an image */
void ImageDrawLineEx(Image* dst, Vector2 start, Vector2 end, int thick, Color color);
/* Draw a lines sequence within an image */
void ImageDrawLineStrip(Image* dst, const Vector2* points, int pointCount, Color color);
/* Draw triangle within an image */
void ImageDrawTriangle(Image* dst, Vector2 v1, Vector2 v2, Vector2 v3, Color color);
/* Draw triangle with interpolated colors within an image */
void ImageDrawTriangleGradient(Image* dst, Vector2 v1, Vector2 v2, Vector2 v3, Color c1, Color c2, Color c3);
/* Draw triangle outline within an image */
void ImageDrawTriangleLines(Image* dst, Vector2 v1, Vector2 v2, Vector2 v3, Color color);
/* Draw a triangle fan defined by points within an image (first vertex is the center) */
void ImageDrawTriangleFan(Image* dst, const Vector2* points, int pointCount, Color color);
/* Draw a triangle strip defined by points within an image */
void ImageDrawTriangleStrip(Image* dst, const Vector2* points, int pointCount, Color color);
/* Draw rectangle within an image */
void ImageDrawRectangle(Image* dst, int posX, int posY, int width, int height, Color color);
/* Draw rectangle within an image (Vector version) */
void ImageDrawRectangleV(Image* dst, Vector2 position, Vector2 size, Color color);
/* Draw rectangle within an image */
void ImageDrawRectangleRec(Image* dst, Rectangle rec, Color color);
/* Draw a color-filled rectangle with pro parameters within and image */
void ImageDrawRectanglePro(Image* dst, Rectangle rec, Vector2 origin, float rotation, Color color);
/* Draw rectangle lines within an image */
void ImageDrawRectangleLines(Image* dst, int posX, int posY, int width, int height, Color color);
/* Draw rectangle lines within an image with line thickness */
void ImageDrawRectangleLinesEx(Image* dst, Rectangle rec, int thick, Color color);
/* Draw rectangle with gradient colors within an image, counter-clockwise color order */
void ImageDrawRectangleGradientEx(Image* dst, Rectangle rec, Color col1, Color col2, Color col3, Color col4);
/* Draw a filled circle within an image */
void ImageDrawCircle(Image* dst, int centerX, int centerY, int radius, Color color);
/* Draw a filled circle within an image (Vector version) */
void ImageDrawCircleV(Image* dst, Vector2 center, int radius, Color color);
/* Draw circle outline within an image */
void ImageDrawCircleLines(Image* dst, int centerX, int centerY, int radius, Color color);
/* Draw circle outline within an image (Vector version) */
void ImageDrawCircleLinesV(Image* dst, Vector2 center, int radius, Color color);
/* Draw a gradient-filled circle within an image */
void ImageDrawCircleGradient(Image* dst, Vector2 center, float radius, Color inner, Color outer);
/* Draw an image within an image */
void ImageDrawImage(Image* dst, Image src, int posX, int posY, Color tint);
/* Draw an image with scaling and rotation within an image */
void ImageDrawImageEx(Image* dst, Image src, Vector2 position, float rotation, float scale, Color tint);
/* Draw a part of an image defined by a rectangle within an image */
void ImageDrawImageRec(Image* dst, Image src, Rectangle srcRec, Vector2 position, Color tint);
/* Draw a part of an image defined by a rectangle into destination rectangle, with scaling and rotation, within an image */
void ImageDrawImagePro(Image* dst, Image src, Rectangle srcRec, Rectangle dstRec, Vector2 origin, float rotation, Color tint);
/* Draw text (using default font) within an image (destination) */
void ImageDrawText(Image* dst, const char* text, int posX, int posY, int fontSize, Color color);
/* Draw text (custom sprite font) within an image (destination) */
void ImageDrawTextEx(Image* dst, Font font, const char* text, Vector2 position, float fontSize, float spacing, Color tint);
/* Draw text using Font and pro parameters (rotation) */
void ImageDrawTextPro(Image* dst, Font font, const char* text, Vector2 position, Vector2 origin, float rotation, float fontSize, float spacing, Color tint);
/* Load texture from file into GPU memory (VRAM) */
Texture LoadTexture(const char* fileName);
/* Load texture from image data */
Texture LoadTextureFromImage(Image image);
/* Load cubemap from image, multiple image cubemap layouts supported */
Texture LoadTextureCubemap(Image image, int layout);
/* Load texture for rendering (framebuffer) */
RenderTexture LoadRenderTexture(int width, int height);
/* Load texture for rendering (framebuffer), with specific format */
RenderTexture LoadRenderTextureEx(int width, int height, int format);
/* Check if texture is valid (loaded in GPU) */
bool IsTextureValid(Texture texture);
/* Unload texture from GPU memory (VRAM) */
void UnloadTexture(Texture texture);
/* Check if render texture is valid (loaded in GPU) */
bool IsRenderTextureValid(RenderTexture target);
/* Unload render texture from GPU memory (VRAM) */
void UnloadRenderTexture(RenderTexture target);
/* Update GPU texture with new data (pixels should be able to fill texture) */
void UpdateTexture(Texture texture, const void* pixels);
/* Update GPU texture rectangle with new data (pixels and rec should fit in texture) */
void UpdateTextureRec(Texture texture, Rectangle rec, const void* pixels);
/* Generate GPU mipmaps for a texture */
void GenTextureMipmaps(Texture* texture);
/* Set texture scaling filter mode */
void SetTextureFilter(Texture texture, int filter);
/* Set texture wrapping mode */
void SetTextureWrap(Texture texture, int wrap);
/* Draw a Texture2D */
void DrawTexture(Texture texture, int posX, int posY, Color tint);
/* Draw a Texture2D with position defined as Vector2 */
void DrawTextureV(Texture texture, Vector2 position, Color tint);
/* Draw a Texture2D with rotation and scale */
void DrawTextureEx(Texture texture, Vector2 position, float rotation, float scale, Color tint);
/* Draw a part of a texture defined by a rectangle */
void DrawTextureRec(Texture texture, Rectangle rec, Vector2 position, Color tint);
/* Draw a part of a texture defined by a source rectangle to destination rectangle, with scaling and rotation */
void DrawTexturePro(Texture texture, Rectangle srcrec, Rectangle dstrec, Vector2 origin, float rotation, Color tint);
/* Draw a texture (or part of it) that stretches or shrinks nicely */
void DrawTextureNPatch(Texture texture, NPatchInfo nPatchInfo, Rectangle dstrec, Vector2 origin, float rotation, Color tint);
/* Check if two colors are equal */
bool ColorIsEqual(Color col1, Color col2);
/* Get color with alpha applied, alpha goes from 0.0f to 1.0f */
Color Fade(Color color, float alpha);
/* Get hexadecimal value for a Color (0xRRGGBBAA) */
int ColorToInt(Color color);
/* Get Color normalized as float [0..1] */
Vector4 ColorNormalize(Color color);
/* Get Color from normalized values [0..1] */
Color ColorFromNormalized(Vector4 normalized);
/* Get HSV values for a Color, hue [0..360], saturation/value [0..1] */
Vector3 ColorToHSV(Color color);
/* Get a Color from HSV values, hue [0..360], saturation/value [0..1] */
Color ColorFromHSV(float hue, float saturation, float value);
/* Get color multiplied with another color */
Color ColorTint(Color color, Color tint);
/* Get color with brightness correction, brightness factor goes from -1.0f to 1.0f */
Color ColorBrightness(Color color, float factor);
/* Get color with contrast correction, contrast values between -1.0f and 1.0f */
Color ColorContrast(Color color, float contrast);
/* Get color with alpha applied, alpha goes from 0.0f to 1.0f */
Color ColorAlpha(Color color, float alpha);
/* Get src alpha-blended into dst color with tint */
Color ColorAlphaBlend(Color dst, Color src, Color tint);
/* Get color lerp interpolation between two colors, factor [0.0f..1.0f] */
Color ColorLerp(Color color1, Color color2, float factor);
/* Get Color structure from hexadecimal value */
Color GetColor(unsigned int hexValue);
/* Get Color from a source pixel pointer of certain format */
Color GetPixelColor(const void* srcPtr, int format);
/* Set color formatted into destination pixel pointer */
void SetPixelColor(void* dstPtr, Color color, int format);
/* Get pixel data size in bytes for certain format */
int GetPixelDataSize(int width, int height, int format);
/* Get the default Font */
Font GetFontDefault(void);
/* Load font from file into GPU memory (VRAM) */
Font LoadFont(const char* fileName);
/* Load font from file with defined codepoints and generation size, use NULL for codepoints and 0 for codepointCount to load the default character set, font size is provided in pixels height */
Font LoadFontEx(const char* fileName, int fontSize, const int* codepoints, int codepointCount);
/* Load font from Image (XNA style) */
Font LoadFontFromImage(Image image, Color key, int firstChar);
/* Load font from memory buffer, fileType refers to extension: i.e. '.ttf' */
Font LoadFontFromMemory(const char* fileType, const unsigned char* fileData, int dataSize, int fontSize, const int* codepoints, int codepointCount);
/* Check if font is valid (font data loaded, WARNING: GPU texture not checked) */
bool IsFontValid(Font font);
/* Load font data for further use */
GlyphInfo* LoadFontData(const unsigned char* fileData, int dataSize, int fontSize, const int* codepoints, int codepointCount, int type, int* glyphCount);
/* Generate image font atlas using chars info */
Image GenImageFontAtlas(const GlyphInfo* glyphs, Rectangle** glyphRecs, int glyphCount, int fontSize, int padding, int packMethod);
/* Unload font chars info data (RAM) */
void UnloadFontData(GlyphInfo* glyphs, int glyphCount);
/* Unload font from GPU memory (VRAM) */
void UnloadFont(Font font);
/* Export font as code file, returns true on success */
bool ExportFontAsCode(Font font, const char* fileName);
/* Draw current FPS */
void DrawFPS(int posX, int posY);
/* Draw text (using default font) */
void DrawText(const char* text, int posX, int posY, int fontSize, Color color);
/* Draw text using font and additional parameters */
void DrawTextEx(Font font, const char* text, Vector2 position, float fontSize, float spacing, Color tint);
/* Draw text using Font and pro parameters (rotation) */
void DrawTextPro(Font font, const char* text, Vector2 position, Vector2 origin, float rotation, float fontSize, float spacing, Color tint);
/* Draw one character (codepoint) */
void DrawTextCodepoint(Font font, int codepoint, Vector2 position, float fontSize, Color tint);
/* Draw multiple characters (codepoint) */
void DrawTextCodepoints(Font font, const int* codepoints, int codepointCount, Vector2 position, float fontSize, float spacing, Color tint);
/* Set vertical line spacing when drawing with line-breaks */
void SetTextLineSpacing(int spacing);
/* Measure string width for default font */
int MeasureText(const char* text, int fontSize);
/* Measure string size for Font */
Vector2 MeasureTextEx(Font font, const char* text, float fontSize, float spacing);
/* Measure string size for an existing array of codepoints for Font */
Vector2 MeasureTextCodepoints(Font font, const int* codepoints, int length, float fontSize, float spacing);
/* Get glyph index position in font for a codepoint (unicode character), fallback to '?' if not found */
int GetGlyphIndex(Font font, int codepoint);
/* Get glyph font info data for a codepoint (unicode character), fallback to '?' if not found */
GlyphInfo GetGlyphInfo(Font font, int codepoint);
/* Get glyph rectangle in font atlas for a codepoint (unicode character), fallback to '?' if not found */
Rectangle GetGlyphAtlasRec(Font font, int codepoint);
/* Load UTF-8 text encoded from codepoints array */
char* LoadUTF8(const int* codepoints, int length);
/* Unload UTF-8 text encoded from codepoints array */
void UnloadUTF8(char* text);
/* Load all codepoints from a UTF-8 text string, codepoints count returned by parameter */
int* LoadCodepoints(const char* text, int* count);
/* Unload codepoints data from memory */
void UnloadCodepoints(int* codepoints);
/* Get total number of codepoints in a UTF-8 encoded string */
int GetCodepointCount(const char* text);
/* Get next codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure */
int GetCodepoint(const char* text, int* codepointSize);
/* Get next codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure */
int GetCodepointNext(const char* text, int* codepointSize);
/* Get previous codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure */
int GetCodepointPrevious(const char* text, int* codepointSize);
/* Encode one codepoint into UTF-8 byte array (array length returned as parameter) */
const char* CodepointToUTF8(int codepoint, int* utf8Size);
/* Load text as separate lines ('\n') */
char** LoadTextLines(const char* text, int* count);
/* Unload text lines */
void UnloadTextLines(char** text, int lineCount);
/* Copy one string to another, returns bytes copied */
int TextCopy(char* dst, const char* src);
/* Check if two text strings are equal */
bool TextIsEqual(const char* text1, const char* text2);
/* Get text length, checks for '\0' ending */
unsigned int TextLength(const char* text);
/* Text formatting with variables (sprintf() style) */
const char* TextFormat(const char* text, ...);
/* Get a piece of a text string */
const char* TextSubtext(const char* text, int position, int length);
/* Remove text spaces, concat words */
const char* TextRemoveSpaces(const char* text);
/* Get text between two strings */
char* GetTextBetween(const char* text, const char* begin, const char* end);
/* Replace text string with new string */
char* TextReplace(const char* text, const char* search, const char* replacement);
/* Replace text string with new string, memory must be MemFree() */
char* TextReplaceAlloc(const char* text, const char* search, const char* replacement);
/* Replace text between two specific strings */
char* TextReplaceBetween(const char* text, const char* begin, const char* end, const char* replacement);
/* Replace text between two specific strings, memory must be MemFree() */
char* TextReplaceBetweenAlloc(const char* text, const char* begin, const char* end, const char* replacement);
/* Insert text in a defined byte position */
char* TextInsert(const char* text, const char* insert, int position);
/* Insert text in a defined byte position, memory must be MemFree() */
char* TextInsertAlloc(const char* text, const char* insert, int position);
/* Join text strings with delimiter */
char* TextJoin(char** textList, int count, const char* delimiter);
/* Split text into multiple strings, using MAX_TEXTSPLIT_COUNT static strings */
char** TextSplit(const char* text, char delimiter, int* count);
/* Append text at specific position and move cursor */
void TextAppend(char* text, const char* append, int* position);
/* Find first text occurrence within a string, -1 if not found */
int TextFindIndex(const char* text, const char* search);
/* Get upper case version of provided string */
char* TextToUpper(const char* text);
/* Get lower case version of provided string */
char* TextToLower(const char* text);
/* Get Pascal case notation version of provided string */
char* TextToPascal(const char* text);
/* Get Snake case notation version of provided string */
char* TextToSnake(const char* text);
/* Get Camel case notation version of provided string */
char* TextToCamel(const char* text);
/* Get integer value from text */
int TextToInteger(const char* text);
/* Get float value from text */
float TextToFloat(const char* text);
/* Draw a line in 3D world space */
void DrawLine3D(Vector3 startPos, Vector3 endPos, Color color);
/* Draw a point in 3D space, actually a small line */
void DrawPoint3D(Vector3 position, Color color);
/* Draw a circle in 3D world space */
void DrawCircle3D(Vector3 center, float radius, Vector3 rotationAxis, float rotationAngle, Color color);
/* Draw a color-filled triangle, counter-clockwise vertex order */
void DrawTriangle3D(Vector3 v1, Vector3 v2, Vector3 v3, Color color);
/* Draw a triangle strip defined by points */
void DrawTriangleStrip3D(const Vector3* points, int pointCount, Color color);
/* Draw cube */
void DrawCube(Vector3 position, float width, float height, float length, Color color);
/* Draw cube (Vector version) */
void DrawCubeV(Vector3 position, Vector3 size, Color color);
/* Draw cube wires */
void DrawCubeWires(Vector3 position, float width, float height, float length, Color color);
/* Draw cube wires (Vector version) */
void DrawCubeWiresV(Vector3 position, Vector3 size, Color color);
/* Draw sphere */
void DrawSphere(Vector3 centerPos, float radius, Color color);
/* Draw sphere with defined rings and slices */
void DrawSphereEx(Vector3 centerPos, float radius, int rings, int slices, Color color);
/* Draw sphere wires */
void DrawSphereWires(Vector3 centerPos, float radius, int rings, int slices, Color color);
/* Draw a cylinder/cone */
void DrawCylinder(Vector3 position, float radiusTop, float radiusBottom, float height, int sides, Color color);
/* Draw a cylinder with base at startPos and top at endPos */
void DrawCylinderEx(Vector3 startPos, Vector3 endPos, float startRadius, float endRadius, int sides, Color color);
/* Draw a cylinder/cone wires */
void DrawCylinderWires(Vector3 position, float radiusTop, float radiusBottom, float height, int sides, Color color);
/* Draw a cylinder wires with base at startPos and top at endPos */
void DrawCylinderWiresEx(Vector3 startPos, Vector3 endPos, float startRadius, float endRadius, int sides, Color color);
/* Draw a capsule with the center of its sphere caps at startPos and endPos */
void DrawCapsule(Vector3 startPos, Vector3 endPos, float radius, int rings, int slices, Color color);
/* Draw capsule wireframe with the center of its sphere caps at startPos and endPos */
void DrawCapsuleWires(Vector3 startPos, Vector3 endPos, float radius, int rings, int slices, Color color);
/* Draw a plane XZ */
void DrawPlane(Vector3 centerPos, Vector2 size, Color color);
/* Draw a ray line */
void DrawRay(Ray ray, Color color);
/* Draw a grid (centered at (0, 0, 0)) */
void DrawGrid(int slices, float spacing);
/* Load model from files (meshes and materials) */
Model LoadModel(const char* fileName);
/* Load model from generated mesh (default material) */
Model LoadModelFromMesh(Mesh mesh);
/* Check if model is valid (loaded in GPU, VAO/VBOs) */
bool IsModelValid(Model model);
/* Unload model (including meshes) from memory (RAM and/or VRAM) */
void UnloadModel(Model model);
/* Compute model bounding box limits (considers all meshes) */
BoundingBox GetModelBoundingBox(Model model);
/* Draw a model (with texture if set) */
void DrawModel(Model model, Vector3 position, float scale, Color tint);
/* Draw a model with custom transform */
void DrawModelEx(Model model, Vector3 position, Vector3 rotationAxis, float rotationAngle, Vector3 scale, Color tint);
/* Draw a model wires (with texture if set) */
void DrawModelWires(Model model, Vector3 position, float scale, Color tint);
/* Draw a model wires with custom transform */
void DrawModelWiresEx(Model model, Vector3 position, Vector3 rotationAxis, float rotationAngle, Vector3 scale, Color tint);
/* Draw bounding box (wires) */
void DrawBoundingBox(BoundingBox box, Color color);
/* Draw a billboard texture */
void DrawBillboard(Camera3D camera, Texture texture, Vector3 position, float scale, Color tint);
/* Draw a billboard texture defined by rectangle */
void DrawBillboardRec(Camera3D camera, Texture texture, Rectangle rec, Vector3 position, Vector2 size, Color tint);
/* Draw a billboard texture defined by source rectangle with scaling and rotation */
void DrawBillboardPro(Camera3D camera, Texture texture, Rectangle rec, Vector3 position, Vector3 up, Vector2 size, Vector2 origin, float rotation, Color tint);
/* Upload mesh vertex data in GPU and provide VAO/VBO ids */
void UploadMesh(Mesh* mesh, bool dynamic);
/* Update mesh vertex data in GPU for a specific buffer index */
void UpdateMeshBuffer(Mesh mesh, int index, const void* data, int dataSize, int offset);
/* Unload mesh data from CPU and GPU */
void UnloadMesh(Mesh mesh);
/* Draw a 3d mesh with material and transform */
void DrawMesh(Mesh mesh, Material material, Matrix transform);
/* Draw multiple mesh instances with material and different transforms */
void DrawMeshInstanced(Mesh mesh, Material material, const Matrix* transforms, int instances);
/* Compute mesh bounding box limits */
BoundingBox GetMeshBoundingBox(Mesh mesh);
/* Compute mesh tangents */
void GenMeshTangents(Mesh* mesh);
/* Export mesh data to file, returns true on success */
bool ExportMesh(Mesh mesh, const char* fileName);
/* Export mesh as code file (.h) defining multiple arrays of vertex attributes */
bool ExportMeshAsCode(Mesh mesh, const char* fileName);
/* Generate polygonal mesh */
Mesh GenMeshPoly(int sides, float radius);
/* Generate plane mesh (with subdivisions) */
Mesh GenMeshPlane(float width, float length, int resX, int resZ);
/* Generate cuboid mesh */
Mesh GenMeshCube(float width, float height, float length);
/* Generate sphere mesh (standard sphere) */
Mesh GenMeshSphere(float radius, int rings, int slices);
/* Generate half-sphere mesh (no bottom cap) */
Mesh GenMeshHemiSphere(float radius, int rings, int slices);
/* Generate cylinder mesh */
Mesh GenMeshCylinder(float radius, float height, int slices);
/* Generate cone/pyramid mesh */
Mesh GenMeshCone(float radius, float height, int slices);
/* Generate torus mesh */
Mesh GenMeshTorus(float radius, float size, int radSeg, int sides);
/* Generate trefoil knot mesh */
Mesh GenMeshKnot(float radius, float size, int radSeg, int sides);
/* Generate heightmap mesh from image data */
Mesh GenMeshHeightmap(Image heightmap, Vector3 size);
/* Generate cubes-based map mesh from image data */
Mesh GenMeshCubicmap(Image cubicmap, Vector3 cubeSize);
/* Load materials from model file */
Material* LoadMaterials(const char* fileName, int* materialCount);
/* Load default material (Supports: DIFFUSE, SPECULAR, NORMAL maps) */
Material LoadMaterialDefault(void);
/* Check if material is valid (shader assigned, map textures loaded in GPU) */
bool IsMaterialValid(Material material);
/* Unload material from GPU memory (VRAM) */
void UnloadMaterial(Material material);
/* Set texture for a material map type (MATERIAL_MAP_DIFFUSE, MATERIAL_MAP_SPECULAR...) */
void SetMaterialTexture(Material* material, int mapType, Texture texture);
/* Set material for a mesh */
void SetModelMeshMaterial(Model* model, int meshId, int materialId);
/* Load model animations from file */
ModelAnimation* LoadModelAnimations(const char* fileName, int* animCount);
/* Update model animation pose (vertex buffers and bone matrices) */
void UpdateModelAnimation(Model model, ModelAnimation anim, float frame);
/* Update model animation pose, blending two animations */
void UpdateModelAnimationEx(Model model, ModelAnimation animA, float frameA, ModelAnimation animB, float frameB, float blend);
/* Unload animation array data */
void UnloadModelAnimations(ModelAnimation* animations, int animCount);
/* Check model animation skeleton match */
bool IsModelAnimationValid(Model model, ModelAnimation anim);
/* Check collision between two spheres */
bool CheckCollisionSpheres(Vector3 center1, float radius1, Vector3 center2, float radius2);
/* Check collision between two bounding boxes */
bool CheckCollisionBoxes(BoundingBox box1, BoundingBox box2);
/* Check collision between box and sphere */
bool CheckCollisionBoxSphere(BoundingBox box, Vector3 center, float radius);
/* Get collision info between ray and sphere */
RayCollision GetRayCollisionSphere(Ray ray, Vector3 center, float radius);
/* Get collision info between ray and box */
RayCollision GetRayCollisionBox(Ray ray, BoundingBox box);
/* Get collision info between ray and mesh */
RayCollision GetRayCollisionMesh(Ray ray, Mesh mesh, Matrix transform);
/* Get collision info between ray and triangle */
RayCollision GetRayCollisionTriangle(Ray ray, Vector3 p1, Vector3 p2, Vector3 p3);
/* Get collision info between ray and quad */
RayCollision GetRayCollisionQuad(Ray ray, Vector3 p1, Vector3 p2, Vector3 p3, Vector3 p4);
/* Initialize audio device and context */
void InitAudioDevice(void);
/* Close the audio device and context */
void CloseAudioDevice(void);
/* Check if audio device has been initialized successfully */
bool IsAudioDeviceReady(void);
/* Set master volume (listener) */
void SetMasterVolume(float volume);
/* Get master volume (listener) */
float GetMasterVolume(void);
/* Load wave data from file */
Wave LoadWave(const char* fileName);
/* Load wave from memory buffer, fileType refers to extension: i.e. '.wav' */
Wave LoadWaveFromMemory(const char* fileType, const unsigned char* fileData, int dataSize);
/* Check if wave data is valid (data loaded and parameters) */
bool IsWaveValid(Wave wave);
/* Load sound from file */
Sound LoadSound(const char* fileName);
/* Load sound from wave data */
Sound LoadSoundFromWave(Wave wave);
/* Load sound alias, new sound that shares the same sample data as the source sound, does not own the sound data */
Sound LoadSoundAlias(Sound source);
/* Check if sound is valid (data loaded and buffers initialized) */
bool IsSoundValid(Sound sound);
/* Update sound buffer with new data (default data format: 32 bit float, stereo) */
void UpdateSound(Sound sound, const void* data, int frameCount);
/* Unload wave data */
void UnloadWave(Wave wave);
/* Unload sound */
void UnloadSound(Sound sound);
/* Unload sound alias (does not deallocate sample data) */
void UnloadSoundAlias(Sound alias);
/* Export wave data to file, returns true on success */
bool ExportWave(Wave wave, const char* fileName);
/* Export wave sample data to code (.h), returns true on success */
bool ExportWaveAsCode(Wave wave, const char* fileName);
/* Play a sound */
void PlaySound(Sound sound);
/* Stop playing a sound */
void StopSound(Sound sound);
/* Pause a sound */
void PauseSound(Sound sound);
/* Resume a paused sound */
void ResumeSound(Sound sound);
/* Check if sound is currently playing */
bool IsSoundPlaying(Sound sound);
/* Set volume for a sound (1.0 is max level) */
void SetSoundVolume(Sound sound, float volume);
/* Set pitch for a sound (1.0 is base level) */
void SetSoundPitch(Sound sound, float pitch);
/* Set pan for a sound (-1.0 left, 0.0 center, 1.0 right) */
void SetSoundPan(Sound sound, float pan);
/* Copy a wave to a new wave */
Wave WaveCopy(Wave wave);
/* Crop a wave to defined frames range */
void WaveCrop(Wave* wave, int initFrame, int finalFrame);
/* Convert wave data to desired format */
void WaveFormat(Wave* wave, int sampleRate, int sampleSize, int channels);
/* Load samples data from wave as a 32bit float data array */
float* LoadWaveSamples(Wave wave);
/* Unload samples data loaded with LoadWaveSamples() */
void UnloadWaveSamples(float* samples);
/* Load music stream from file */
Music LoadMusicStream(const char* fileName);
/* Load music stream from data */
Music LoadMusicStreamFromMemory(const char* fileType, const unsigned char* data, int dataSize);
/* Check if music stream is valid (context and buffers initialized) */
bool IsMusicValid(Music music);
/* Unload music stream */
void UnloadMusicStream(Music music);
/* Start music playing */
void PlayMusicStream(Music music);
/* Check if music is playing */
bool IsMusicStreamPlaying(Music music);
/* Update buffers for music streaming */
void UpdateMusicStream(Music music);
/* Stop music playing */
void StopMusicStream(Music music);
/* Pause music playing */
void PauseMusicStream(Music music);
/* Resume playing paused music */
void ResumeMusicStream(Music music);
/* Seek music to a position (in seconds) */
void SeekMusicStream(Music music, float position);
/* Set volume for music (1.0 is max level) */
void SetMusicVolume(Music music, float volume);
/* Set pitch for music (1.0 is base level) */
void SetMusicPitch(Music music, float pitch);
/* Set pan for music (-1.0 left, 0.0 center, 1.0 right) */
void SetMusicPan(Music music, float pan);
/* Get music time length (in seconds) */
float GetMusicTimeLength(Music music);
/* Get current music time played (in seconds) */
float GetMusicTimePlayed(Music music);
/* Load audio stream (to stream raw audio pcm data) */
AudioStream LoadAudioStream(unsigned int sampleRate, unsigned int sampleSize, unsigned int channels);
/* Check if an audio stream is valid (buffers initialized) */
bool IsAudioStreamValid(AudioStream stream);
/* Unload audio stream and free memory */
void UnloadAudioStream(AudioStream stream);
/* Update audio stream buffers with data */
void UpdateAudioStream(AudioStream stream, const void* data, int frameCount);
/* Check if any audio stream buffers requires refill */
bool IsAudioStreamProcessed(AudioStream stream);
/* Play audio stream */
void PlayAudioStream(AudioStream stream);
/* Pause audio stream */
void PauseAudioStream(AudioStream stream);
/* Resume audio stream */
void ResumeAudioStream(AudioStream stream);
/* Check if audio stream is playing */
bool IsAudioStreamPlaying(AudioStream stream);
/* Stop audio stream */
void StopAudioStream(AudioStream stream);
/* Set volume for audio stream (1.0 is max level) */
void SetAudioStreamVolume(AudioStream stream, float volume);
/* Set pitch for audio stream (1.0 is base level) */
void SetAudioStreamPitch(AudioStream stream, float pitch);
/* Set pan for audio stream (-1.0 left, 0.0 center, 1.0 right) */
void SetAudioStreamPan(AudioStream stream, float pan);
/* Default size for new audio streams */
void SetAudioStreamBufferSizeDefault(int size);
/* Audio thread callback to request new data */
void SetAudioStreamCallback(AudioStream stream, AudioCallback callback);
/* Attach audio stream processor to stream, receives frames x 2 samples as 'float' (stereo) */
void AttachAudioStreamProcessor(AudioStream stream, AudioCallback processor);
/* Detach audio stream processor from stream */
void DetachAudioStreamProcessor(AudioStream stream, AudioCallback processor);
/* Attach audio stream processor to the entire audio pipeline, receives frames x 2 samples as 'float' (stereo) */
void AttachAudioMixedProcessor(AudioCallback processor);
/* Detach audio stream processor from the entire audio pipeline */
void DetachAudioMixedProcessor(AudioCallback processor);


]]

local raylib = {}

-- ========================================================
-- FFI helpers
-- ========================================================

function raylib.new(ctype, ...)
    return ffi.new(ctype, ...)
end

rawset(raylib, 'Color', function(r, g, b, a)
    return raylib.new('Color', {
        r or 0,
        g or 0,
        b or 0,
        a or 255
    })
end)

-- Struct constructors (ffi.metatype)
do
    local ok_Vector2, mt_Vector2 = pcall(ffi.metatype, "Vector2", {})
    if ok_Vector2 then rawset(raylib, 'Vector2', mt_Vector2) end
    local ok_Vector3, mt_Vector3 = pcall(ffi.metatype, "Vector3", {})
    if ok_Vector3 then rawset(raylib, 'Vector3', mt_Vector3) end
    local ok_Vector4, mt_Vector4 = pcall(ffi.metatype, "Vector4", {})
    if ok_Vector4 then rawset(raylib, 'Vector4', mt_Vector4) end
    local ok_Quaternion, mt_Quaternion = pcall(ffi.metatype, "Quaternion", {})
    if ok_Quaternion then rawset(raylib, 'Quaternion', mt_Quaternion) end
    local ok_Rectangle, mt_Rectangle = pcall(ffi.metatype, "Rectangle", {})
    if ok_Rectangle then rawset(raylib, 'Rectangle', mt_Rectangle) end
    local ok_Camera2D, mt_Camera2D = pcall(ffi.metatype, "Camera2D", {})
    if ok_Camera2D then rawset(raylib, 'Camera2D', mt_Camera2D) end
    local ok_Camera3D, mt_Camera3D = pcall(ffi.metatype, "Camera3D", {})
    if ok_Camera3D then rawset(raylib, 'Camera3D', mt_Camera3D) end
    local ok_Camera, mt_Camera = pcall(ffi.metatype, "Camera", {})
    if ok_Camera then rawset(raylib, 'Camera', mt_Camera) end
    local ok_Ray, mt_Ray = pcall(ffi.metatype, "Ray", {})
    if ok_Ray then rawset(raylib, 'Ray', mt_Ray) end
    local ok_BoundingBox, mt_BoundingBox = pcall(ffi.metatype, "BoundingBox", {})
    if ok_BoundingBox then rawset(raylib, 'BoundingBox', mt_BoundingBox) end
    local ok_Transform, mt_Transform = pcall(ffi.metatype, "Transform", {})
    if ok_Transform then rawset(raylib, 'Transform', mt_Transform) end
    local ok_Matrix, mt_Matrix = pcall(ffi.metatype, "Matrix", {})
    if ok_Matrix then rawset(raylib, 'Matrix', mt_Matrix) end
end

-- ========================================================
-- Enum constants
-- ========================================================

raylib.FLAG_VSYNC_HINT = ffi.C.FLAG_VSYNC_HINT
raylib.FLAG_FULLSCREEN_MODE = ffi.C.FLAG_FULLSCREEN_MODE
raylib.FLAG_WINDOW_RESIZABLE = ffi.C.FLAG_WINDOW_RESIZABLE
raylib.FLAG_WINDOW_UNDECORATED = ffi.C.FLAG_WINDOW_UNDECORATED
raylib.FLAG_WINDOW_HIDDEN = ffi.C.FLAG_WINDOW_HIDDEN
raylib.FLAG_WINDOW_MINIMIZED = ffi.C.FLAG_WINDOW_MINIMIZED
raylib.FLAG_WINDOW_MAXIMIZED = ffi.C.FLAG_WINDOW_MAXIMIZED
raylib.FLAG_WINDOW_UNFOCUSED = ffi.C.FLAG_WINDOW_UNFOCUSED
raylib.FLAG_WINDOW_TOPMOST = ffi.C.FLAG_WINDOW_TOPMOST
raylib.FLAG_WINDOW_ALWAYS_RUN = ffi.C.FLAG_WINDOW_ALWAYS_RUN
raylib.FLAG_WINDOW_TRANSPARENT = ffi.C.FLAG_WINDOW_TRANSPARENT
raylib.FLAG_WINDOW_HIGHDPI = ffi.C.FLAG_WINDOW_HIGHDPI
raylib.FLAG_WINDOW_MOUSE_PASSTHROUGH = ffi.C.FLAG_WINDOW_MOUSE_PASSTHROUGH
raylib.FLAG_BORDERLESS_WINDOWED_MODE = ffi.C.FLAG_BORDERLESS_WINDOWED_MODE
raylib.FLAG_MSAA_4X_HINT = ffi.C.FLAG_MSAA_4X_HINT
raylib.FLAG_INTERLACED_HINT = ffi.C.FLAG_INTERLACED_HINT
raylib.LOG_ALL = ffi.C.LOG_ALL
raylib.LOG_TRACE = ffi.C.LOG_TRACE
raylib.LOG_DEBUG = ffi.C.LOG_DEBUG
raylib.LOG_INFO = ffi.C.LOG_INFO
raylib.LOG_WARNING = ffi.C.LOG_WARNING
raylib.LOG_ERROR = ffi.C.LOG_ERROR
raylib.LOG_FATAL = ffi.C.LOG_FATAL
raylib.LOG_NONE = ffi.C.LOG_NONE
raylib.KEY_NULL = ffi.C.KEY_NULL
raylib.KEY_APOSTROPHE = ffi.C.KEY_APOSTROPHE
raylib.KEY_COMMA = ffi.C.KEY_COMMA
raylib.KEY_MINUS = ffi.C.KEY_MINUS
raylib.KEY_PERIOD = ffi.C.KEY_PERIOD
raylib.KEY_SLASH = ffi.C.KEY_SLASH
raylib.KEY_ZERO = ffi.C.KEY_ZERO
raylib.KEY_ONE = ffi.C.KEY_ONE
raylib.KEY_TWO = ffi.C.KEY_TWO
raylib.KEY_THREE = ffi.C.KEY_THREE
raylib.KEY_FOUR = ffi.C.KEY_FOUR
raylib.KEY_FIVE = ffi.C.KEY_FIVE
raylib.KEY_SIX = ffi.C.KEY_SIX
raylib.KEY_SEVEN = ffi.C.KEY_SEVEN
raylib.KEY_EIGHT = ffi.C.KEY_EIGHT
raylib.KEY_NINE = ffi.C.KEY_NINE
raylib.KEY_SEMICOLON = ffi.C.KEY_SEMICOLON
raylib.KEY_EQUAL = ffi.C.KEY_EQUAL
raylib.KEY_A = ffi.C.KEY_A
raylib.KEY_B = ffi.C.KEY_B
raylib.KEY_C = ffi.C.KEY_C
raylib.KEY_D = ffi.C.KEY_D
raylib.KEY_E = ffi.C.KEY_E
raylib.KEY_F = ffi.C.KEY_F
raylib.KEY_G = ffi.C.KEY_G
raylib.KEY_H = ffi.C.KEY_H
raylib.KEY_I = ffi.C.KEY_I
raylib.KEY_J = ffi.C.KEY_J
raylib.KEY_K = ffi.C.KEY_K
raylib.KEY_L = ffi.C.KEY_L
raylib.KEY_M = ffi.C.KEY_M
raylib.KEY_N = ffi.C.KEY_N
raylib.KEY_O = ffi.C.KEY_O
raylib.KEY_P = ffi.C.KEY_P
raylib.KEY_Q = ffi.C.KEY_Q
raylib.KEY_R = ffi.C.KEY_R
raylib.KEY_S = ffi.C.KEY_S
raylib.KEY_T = ffi.C.KEY_T
raylib.KEY_U = ffi.C.KEY_U
raylib.KEY_V = ffi.C.KEY_V
raylib.KEY_W = ffi.C.KEY_W
raylib.KEY_X = ffi.C.KEY_X
raylib.KEY_Y = ffi.C.KEY_Y
raylib.KEY_Z = ffi.C.KEY_Z
raylib.KEY_LEFT_BRACKET = ffi.C.KEY_LEFT_BRACKET
raylib.KEY_BACKSLASH = ffi.C.KEY_BACKSLASH
raylib.KEY_RIGHT_BRACKET = ffi.C.KEY_RIGHT_BRACKET
raylib.KEY_GRAVE = ffi.C.KEY_GRAVE
raylib.KEY_SPACE = ffi.C.KEY_SPACE
raylib.KEY_ESCAPE = ffi.C.KEY_ESCAPE
raylib.KEY_ENTER = ffi.C.KEY_ENTER
raylib.KEY_TAB = ffi.C.KEY_TAB
raylib.KEY_BACKSPACE = ffi.C.KEY_BACKSPACE
raylib.KEY_INSERT = ffi.C.KEY_INSERT
raylib.KEY_DELETE = ffi.C.KEY_DELETE
raylib.KEY_RIGHT = ffi.C.KEY_RIGHT
raylib.KEY_LEFT = ffi.C.KEY_LEFT
raylib.KEY_DOWN = ffi.C.KEY_DOWN
raylib.KEY_UP = ffi.C.KEY_UP
raylib.KEY_PAGE_UP = ffi.C.KEY_PAGE_UP
raylib.KEY_PAGE_DOWN = ffi.C.KEY_PAGE_DOWN
raylib.KEY_HOME = ffi.C.KEY_HOME
raylib.KEY_END = ffi.C.KEY_END
raylib.KEY_CAPS_LOCK = ffi.C.KEY_CAPS_LOCK
raylib.KEY_SCROLL_LOCK = ffi.C.KEY_SCROLL_LOCK
raylib.KEY_NUM_LOCK = ffi.C.KEY_NUM_LOCK
raylib.KEY_PRINT_SCREEN = ffi.C.KEY_PRINT_SCREEN
raylib.KEY_PAUSE = ffi.C.KEY_PAUSE
raylib.KEY_F1 = ffi.C.KEY_F1
raylib.KEY_F2 = ffi.C.KEY_F2
raylib.KEY_F3 = ffi.C.KEY_F3
raylib.KEY_F4 = ffi.C.KEY_F4
raylib.KEY_F5 = ffi.C.KEY_F5
raylib.KEY_F6 = ffi.C.KEY_F6
raylib.KEY_F7 = ffi.C.KEY_F7
raylib.KEY_F8 = ffi.C.KEY_F8
raylib.KEY_F9 = ffi.C.KEY_F9
raylib.KEY_F10 = ffi.C.KEY_F10
raylib.KEY_F11 = ffi.C.KEY_F11
raylib.KEY_F12 = ffi.C.KEY_F12
raylib.KEY_LEFT_SHIFT = ffi.C.KEY_LEFT_SHIFT
raylib.KEY_LEFT_CONTROL = ffi.C.KEY_LEFT_CONTROL
raylib.KEY_LEFT_ALT = ffi.C.KEY_LEFT_ALT
raylib.KEY_LEFT_SUPER = ffi.C.KEY_LEFT_SUPER
raylib.KEY_RIGHT_SHIFT = ffi.C.KEY_RIGHT_SHIFT
raylib.KEY_RIGHT_CONTROL = ffi.C.KEY_RIGHT_CONTROL
raylib.KEY_RIGHT_ALT = ffi.C.KEY_RIGHT_ALT
raylib.KEY_RIGHT_SUPER = ffi.C.KEY_RIGHT_SUPER
raylib.KEY_KB_MENU = ffi.C.KEY_KB_MENU
raylib.KEY_KP_0 = ffi.C.KEY_KP_0
raylib.KEY_KP_1 = ffi.C.KEY_KP_1
raylib.KEY_KP_2 = ffi.C.KEY_KP_2
raylib.KEY_KP_3 = ffi.C.KEY_KP_3
raylib.KEY_KP_4 = ffi.C.KEY_KP_4
raylib.KEY_KP_5 = ffi.C.KEY_KP_5
raylib.KEY_KP_6 = ffi.C.KEY_KP_6
raylib.KEY_KP_7 = ffi.C.KEY_KP_7
raylib.KEY_KP_8 = ffi.C.KEY_KP_8
raylib.KEY_KP_9 = ffi.C.KEY_KP_9
raylib.KEY_KP_DECIMAL = ffi.C.KEY_KP_DECIMAL
raylib.KEY_KP_DIVIDE = ffi.C.KEY_KP_DIVIDE
raylib.KEY_KP_MULTIPLY = ffi.C.KEY_KP_MULTIPLY
raylib.KEY_KP_SUBTRACT = ffi.C.KEY_KP_SUBTRACT
raylib.KEY_KP_ADD = ffi.C.KEY_KP_ADD
raylib.KEY_KP_ENTER = ffi.C.KEY_KP_ENTER
raylib.KEY_KP_EQUAL = ffi.C.KEY_KP_EQUAL
raylib.KEY_BACK = ffi.C.KEY_BACK
raylib.KEY_MENU = ffi.C.KEY_MENU
raylib.KEY_VOLUME_UP = ffi.C.KEY_VOLUME_UP
raylib.KEY_VOLUME_DOWN = ffi.C.KEY_VOLUME_DOWN
raylib.MOUSE_BUTTON_LEFT = ffi.C.MOUSE_BUTTON_LEFT
raylib.MOUSE_BUTTON_RIGHT = ffi.C.MOUSE_BUTTON_RIGHT
raylib.MOUSE_BUTTON_MIDDLE = ffi.C.MOUSE_BUTTON_MIDDLE
raylib.MOUSE_BUTTON_SIDE = ffi.C.MOUSE_BUTTON_SIDE
raylib.MOUSE_BUTTON_EXTRA = ffi.C.MOUSE_BUTTON_EXTRA
raylib.MOUSE_BUTTON_FORWARD = ffi.C.MOUSE_BUTTON_FORWARD
raylib.MOUSE_BUTTON_BACK = ffi.C.MOUSE_BUTTON_BACK
raylib.MOUSE_CURSOR_DEFAULT = ffi.C.MOUSE_CURSOR_DEFAULT
raylib.MOUSE_CURSOR_ARROW = ffi.C.MOUSE_CURSOR_ARROW
raylib.MOUSE_CURSOR_IBEAM = ffi.C.MOUSE_CURSOR_IBEAM
raylib.MOUSE_CURSOR_CROSSHAIR = ffi.C.MOUSE_CURSOR_CROSSHAIR
raylib.MOUSE_CURSOR_POINTING_HAND = ffi.C.MOUSE_CURSOR_POINTING_HAND
raylib.MOUSE_CURSOR_RESIZE_EW = ffi.C.MOUSE_CURSOR_RESIZE_EW
raylib.MOUSE_CURSOR_RESIZE_NS = ffi.C.MOUSE_CURSOR_RESIZE_NS
raylib.MOUSE_CURSOR_RESIZE_NWSE = ffi.C.MOUSE_CURSOR_RESIZE_NWSE
raylib.MOUSE_CURSOR_RESIZE_NESW = ffi.C.MOUSE_CURSOR_RESIZE_NESW
raylib.MOUSE_CURSOR_RESIZE_ALL = ffi.C.MOUSE_CURSOR_RESIZE_ALL
raylib.MOUSE_CURSOR_NOT_ALLOWED = ffi.C.MOUSE_CURSOR_NOT_ALLOWED
raylib.GAMEPAD_BUTTON_UNKNOWN = ffi.C.GAMEPAD_BUTTON_UNKNOWN
raylib.GAMEPAD_BUTTON_LEFT_FACE_UP = ffi.C.GAMEPAD_BUTTON_LEFT_FACE_UP
raylib.GAMEPAD_BUTTON_LEFT_FACE_RIGHT = ffi.C.GAMEPAD_BUTTON_LEFT_FACE_RIGHT
raylib.GAMEPAD_BUTTON_LEFT_FACE_DOWN = ffi.C.GAMEPAD_BUTTON_LEFT_FACE_DOWN
raylib.GAMEPAD_BUTTON_LEFT_FACE_LEFT = ffi.C.GAMEPAD_BUTTON_LEFT_FACE_LEFT
raylib.GAMEPAD_BUTTON_RIGHT_FACE_UP = ffi.C.GAMEPAD_BUTTON_RIGHT_FACE_UP
raylib.GAMEPAD_BUTTON_RIGHT_FACE_RIGHT = ffi.C.GAMEPAD_BUTTON_RIGHT_FACE_RIGHT
raylib.GAMEPAD_BUTTON_RIGHT_FACE_DOWN = ffi.C.GAMEPAD_BUTTON_RIGHT_FACE_DOWN
raylib.GAMEPAD_BUTTON_RIGHT_FACE_LEFT = ffi.C.GAMEPAD_BUTTON_RIGHT_FACE_LEFT
raylib.GAMEPAD_BUTTON_LEFT_TRIGGER_1 = ffi.C.GAMEPAD_BUTTON_LEFT_TRIGGER_1
raylib.GAMEPAD_BUTTON_LEFT_TRIGGER_2 = ffi.C.GAMEPAD_BUTTON_LEFT_TRIGGER_2
raylib.GAMEPAD_BUTTON_RIGHT_TRIGGER_1 = ffi.C.GAMEPAD_BUTTON_RIGHT_TRIGGER_1
raylib.GAMEPAD_BUTTON_RIGHT_TRIGGER_2 = ffi.C.GAMEPAD_BUTTON_RIGHT_TRIGGER_2
raylib.GAMEPAD_BUTTON_MIDDLE_LEFT = ffi.C.GAMEPAD_BUTTON_MIDDLE_LEFT
raylib.GAMEPAD_BUTTON_MIDDLE = ffi.C.GAMEPAD_BUTTON_MIDDLE
raylib.GAMEPAD_BUTTON_MIDDLE_RIGHT = ffi.C.GAMEPAD_BUTTON_MIDDLE_RIGHT
raylib.GAMEPAD_BUTTON_LEFT_THUMB = ffi.C.GAMEPAD_BUTTON_LEFT_THUMB
raylib.GAMEPAD_BUTTON_RIGHT_THUMB = ffi.C.GAMEPAD_BUTTON_RIGHT_THUMB
raylib.GAMEPAD_AXIS_LEFT_X = ffi.C.GAMEPAD_AXIS_LEFT_X
raylib.GAMEPAD_AXIS_LEFT_Y = ffi.C.GAMEPAD_AXIS_LEFT_Y
raylib.GAMEPAD_AXIS_RIGHT_X = ffi.C.GAMEPAD_AXIS_RIGHT_X
raylib.GAMEPAD_AXIS_RIGHT_Y = ffi.C.GAMEPAD_AXIS_RIGHT_Y
raylib.GAMEPAD_AXIS_LEFT_TRIGGER = ffi.C.GAMEPAD_AXIS_LEFT_TRIGGER
raylib.GAMEPAD_AXIS_RIGHT_TRIGGER = ffi.C.GAMEPAD_AXIS_RIGHT_TRIGGER
raylib.MATERIAL_MAP_ALBEDO = ffi.C.MATERIAL_MAP_ALBEDO
raylib.MATERIAL_MAP_METALNESS = ffi.C.MATERIAL_MAP_METALNESS
raylib.MATERIAL_MAP_NORMAL = ffi.C.MATERIAL_MAP_NORMAL
raylib.MATERIAL_MAP_ROUGHNESS = ffi.C.MATERIAL_MAP_ROUGHNESS
raylib.MATERIAL_MAP_OCCLUSION = ffi.C.MATERIAL_MAP_OCCLUSION
raylib.MATERIAL_MAP_EMISSION = ffi.C.MATERIAL_MAP_EMISSION
raylib.MATERIAL_MAP_HEIGHT = ffi.C.MATERIAL_MAP_HEIGHT
raylib.MATERIAL_MAP_CUBEMAP = ffi.C.MATERIAL_MAP_CUBEMAP
raylib.MATERIAL_MAP_IRRADIANCE = ffi.C.MATERIAL_MAP_IRRADIANCE
raylib.MATERIAL_MAP_PREFILTER = ffi.C.MATERIAL_MAP_PREFILTER
raylib.MATERIAL_MAP_BRDF = ffi.C.MATERIAL_MAP_BRDF
raylib.SHADER_LOC_VERTEX_POSITION = ffi.C.SHADER_LOC_VERTEX_POSITION
raylib.SHADER_LOC_VERTEX_TEXCOORD01 = ffi.C.SHADER_LOC_VERTEX_TEXCOORD01
raylib.SHADER_LOC_VERTEX_TEXCOORD02 = ffi.C.SHADER_LOC_VERTEX_TEXCOORD02
raylib.SHADER_LOC_VERTEX_NORMAL = ffi.C.SHADER_LOC_VERTEX_NORMAL
raylib.SHADER_LOC_VERTEX_TANGENT = ffi.C.SHADER_LOC_VERTEX_TANGENT
raylib.SHADER_LOC_VERTEX_COLOR = ffi.C.SHADER_LOC_VERTEX_COLOR
raylib.SHADER_LOC_MATRIX_MVP = ffi.C.SHADER_LOC_MATRIX_MVP
raylib.SHADER_LOC_MATRIX_VIEW = ffi.C.SHADER_LOC_MATRIX_VIEW
raylib.SHADER_LOC_MATRIX_PROJECTION = ffi.C.SHADER_LOC_MATRIX_PROJECTION
raylib.SHADER_LOC_MATRIX_MODEL = ffi.C.SHADER_LOC_MATRIX_MODEL
raylib.SHADER_LOC_MATRIX_NORMAL = ffi.C.SHADER_LOC_MATRIX_NORMAL
raylib.SHADER_LOC_VECTOR_VIEW = ffi.C.SHADER_LOC_VECTOR_VIEW
raylib.SHADER_LOC_COLOR_DIFFUSE = ffi.C.SHADER_LOC_COLOR_DIFFUSE
raylib.SHADER_LOC_COLOR_SPECULAR = ffi.C.SHADER_LOC_COLOR_SPECULAR
raylib.SHADER_LOC_COLOR_AMBIENT = ffi.C.SHADER_LOC_COLOR_AMBIENT
raylib.SHADER_LOC_MAP_ALBEDO = ffi.C.SHADER_LOC_MAP_ALBEDO
raylib.SHADER_LOC_MAP_METALNESS = ffi.C.SHADER_LOC_MAP_METALNESS
raylib.SHADER_LOC_MAP_NORMAL = ffi.C.SHADER_LOC_MAP_NORMAL
raylib.SHADER_LOC_MAP_ROUGHNESS = ffi.C.SHADER_LOC_MAP_ROUGHNESS
raylib.SHADER_LOC_MAP_OCCLUSION = ffi.C.SHADER_LOC_MAP_OCCLUSION
raylib.SHADER_LOC_MAP_EMISSION = ffi.C.SHADER_LOC_MAP_EMISSION
raylib.SHADER_LOC_MAP_HEIGHT = ffi.C.SHADER_LOC_MAP_HEIGHT
raylib.SHADER_LOC_MAP_CUBEMAP = ffi.C.SHADER_LOC_MAP_CUBEMAP
raylib.SHADER_LOC_MAP_IRRADIANCE = ffi.C.SHADER_LOC_MAP_IRRADIANCE
raylib.SHADER_LOC_MAP_PREFILTER = ffi.C.SHADER_LOC_MAP_PREFILTER
raylib.SHADER_LOC_MAP_BRDF = ffi.C.SHADER_LOC_MAP_BRDF
raylib.SHADER_LOC_VERTEX_BONEIDS = ffi.C.SHADER_LOC_VERTEX_BONEIDS
raylib.SHADER_LOC_VERTEX_BONEWEIGHTS = ffi.C.SHADER_LOC_VERTEX_BONEWEIGHTS
raylib.SHADER_LOC_MATRIX_BONETRANSFORMS = ffi.C.SHADER_LOC_MATRIX_BONETRANSFORMS
raylib.SHADER_LOC_VERTEX_INSTANCETRANSFORM = ffi.C.SHADER_LOC_VERTEX_INSTANCETRANSFORM
raylib.SHADER_UNIFORM_FLOAT = ffi.C.SHADER_UNIFORM_FLOAT
raylib.SHADER_UNIFORM_VEC2 = ffi.C.SHADER_UNIFORM_VEC2
raylib.SHADER_UNIFORM_VEC3 = ffi.C.SHADER_UNIFORM_VEC3
raylib.SHADER_UNIFORM_VEC4 = ffi.C.SHADER_UNIFORM_VEC4
raylib.SHADER_UNIFORM_INT = ffi.C.SHADER_UNIFORM_INT
raylib.SHADER_UNIFORM_IVEC2 = ffi.C.SHADER_UNIFORM_IVEC2
raylib.SHADER_UNIFORM_IVEC3 = ffi.C.SHADER_UNIFORM_IVEC3
raylib.SHADER_UNIFORM_IVEC4 = ffi.C.SHADER_UNIFORM_IVEC4
raylib.SHADER_UNIFORM_UINT = ffi.C.SHADER_UNIFORM_UINT
raylib.SHADER_UNIFORM_UIVEC2 = ffi.C.SHADER_UNIFORM_UIVEC2
raylib.SHADER_UNIFORM_UIVEC3 = ffi.C.SHADER_UNIFORM_UIVEC3
raylib.SHADER_UNIFORM_UIVEC4 = ffi.C.SHADER_UNIFORM_UIVEC4
raylib.SHADER_UNIFORM_SAMPLER2D = ffi.C.SHADER_UNIFORM_SAMPLER2D
raylib.SHADER_ATTRIB_FLOAT = ffi.C.SHADER_ATTRIB_FLOAT
raylib.SHADER_ATTRIB_VEC2 = ffi.C.SHADER_ATTRIB_VEC2
raylib.SHADER_ATTRIB_VEC3 = ffi.C.SHADER_ATTRIB_VEC3
raylib.SHADER_ATTRIB_VEC4 = ffi.C.SHADER_ATTRIB_VEC4
raylib.PIXELFORMAT_UNCOMPRESSED_GRAYSCALE = ffi.C.PIXELFORMAT_UNCOMPRESSED_GRAYSCALE
raylib.PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA = ffi.C.PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA
raylib.PIXELFORMAT_UNCOMPRESSED_R5G6B5 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R5G6B5
raylib.PIXELFORMAT_UNCOMPRESSED_R8G8B8 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R8G8B8
raylib.PIXELFORMAT_UNCOMPRESSED_R5G5B5A1 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R5G5B5A1
raylib.PIXELFORMAT_UNCOMPRESSED_R4G4B4A4 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R4G4B4A4
raylib.PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R8G8B8A8
raylib.PIXELFORMAT_UNCOMPRESSED_R32 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R32
raylib.PIXELFORMAT_UNCOMPRESSED_R32G32B32 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R32G32B32
raylib.PIXELFORMAT_UNCOMPRESSED_R32G32B32A32 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R32G32B32A32
raylib.PIXELFORMAT_UNCOMPRESSED_R16 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R16
raylib.PIXELFORMAT_UNCOMPRESSED_R16G16B16 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R16G16B16
raylib.PIXELFORMAT_UNCOMPRESSED_R16G16B16A16 = ffi.C.PIXELFORMAT_UNCOMPRESSED_R16G16B16A16
raylib.PIXELFORMAT_COMPRESSED_DXT1_RGB = ffi.C.PIXELFORMAT_COMPRESSED_DXT1_RGB
raylib.PIXELFORMAT_COMPRESSED_DXT1_RGBA = ffi.C.PIXELFORMAT_COMPRESSED_DXT1_RGBA
raylib.PIXELFORMAT_COMPRESSED_DXT3_RGBA = ffi.C.PIXELFORMAT_COMPRESSED_DXT3_RGBA
raylib.PIXELFORMAT_COMPRESSED_DXT5_RGBA = ffi.C.PIXELFORMAT_COMPRESSED_DXT5_RGBA
raylib.PIXELFORMAT_COMPRESSED_ETC1_RGB = ffi.C.PIXELFORMAT_COMPRESSED_ETC1_RGB
raylib.PIXELFORMAT_COMPRESSED_ETC2_RGB = ffi.C.PIXELFORMAT_COMPRESSED_ETC2_RGB
raylib.PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA = ffi.C.PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA
raylib.PIXELFORMAT_COMPRESSED_PVRT_RGB = ffi.C.PIXELFORMAT_COMPRESSED_PVRT_RGB
raylib.PIXELFORMAT_COMPRESSED_PVRT_RGBA = ffi.C.PIXELFORMAT_COMPRESSED_PVRT_RGBA
raylib.PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA = ffi.C.PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA
raylib.PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA = ffi.C.PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA
raylib.TEXTURE_FILTER_POINT = ffi.C.TEXTURE_FILTER_POINT
raylib.TEXTURE_FILTER_BILINEAR = ffi.C.TEXTURE_FILTER_BILINEAR
raylib.TEXTURE_FILTER_TRILINEAR = ffi.C.TEXTURE_FILTER_TRILINEAR
raylib.TEXTURE_FILTER_ANISOTROPIC_4X = ffi.C.TEXTURE_FILTER_ANISOTROPIC_4X
raylib.TEXTURE_FILTER_ANISOTROPIC_8X = ffi.C.TEXTURE_FILTER_ANISOTROPIC_8X
raylib.TEXTURE_FILTER_ANISOTROPIC_16X = ffi.C.TEXTURE_FILTER_ANISOTROPIC_16X
raylib.TEXTURE_WRAP_REPEAT = ffi.C.TEXTURE_WRAP_REPEAT
raylib.TEXTURE_WRAP_CLAMP = ffi.C.TEXTURE_WRAP_CLAMP
raylib.TEXTURE_WRAP_MIRROR_REPEAT = ffi.C.TEXTURE_WRAP_MIRROR_REPEAT
raylib.TEXTURE_WRAP_MIRROR_CLAMP = ffi.C.TEXTURE_WRAP_MIRROR_CLAMP
raylib.CUBEMAP_LAYOUT_AUTO_DETECT = ffi.C.CUBEMAP_LAYOUT_AUTO_DETECT
raylib.CUBEMAP_LAYOUT_LINE_VERTICAL = ffi.C.CUBEMAP_LAYOUT_LINE_VERTICAL
raylib.CUBEMAP_LAYOUT_LINE_HORIZONTAL = ffi.C.CUBEMAP_LAYOUT_LINE_HORIZONTAL
raylib.CUBEMAP_LAYOUT_CROSS_THREE_BY_FOUR = ffi.C.CUBEMAP_LAYOUT_CROSS_THREE_BY_FOUR
raylib.CUBEMAP_LAYOUT_CROSS_FOUR_BY_THREE = ffi.C.CUBEMAP_LAYOUT_CROSS_FOUR_BY_THREE
raylib.CUBEMAP_LAYOUT_PANORAMA = ffi.C.CUBEMAP_LAYOUT_PANORAMA
raylib.FONT_DEFAULT = ffi.C.FONT_DEFAULT
raylib.FONT_BITMAP = ffi.C.FONT_BITMAP
raylib.FONT_SDF = ffi.C.FONT_SDF
raylib.BLEND_ALPHA = ffi.C.BLEND_ALPHA
raylib.BLEND_ADDITIVE = ffi.C.BLEND_ADDITIVE
raylib.BLEND_MULTIPLIED = ffi.C.BLEND_MULTIPLIED
raylib.BLEND_ADD_COLORS = ffi.C.BLEND_ADD_COLORS
raylib.BLEND_SUBTRACT_COLORS = ffi.C.BLEND_SUBTRACT_COLORS
raylib.BLEND_ALPHA_PREMULTIPLY = ffi.C.BLEND_ALPHA_PREMULTIPLY
raylib.BLEND_CUSTOM = ffi.C.BLEND_CUSTOM
raylib.BLEND_CUSTOM_SEPARATE = ffi.C.BLEND_CUSTOM_SEPARATE
raylib.GESTURE_NONE = ffi.C.GESTURE_NONE
raylib.GESTURE_TAP = ffi.C.GESTURE_TAP
raylib.GESTURE_DOUBLETAP = ffi.C.GESTURE_DOUBLETAP
raylib.GESTURE_HOLD = ffi.C.GESTURE_HOLD
raylib.GESTURE_DRAG = ffi.C.GESTURE_DRAG
raylib.GESTURE_SWIPE_RIGHT = ffi.C.GESTURE_SWIPE_RIGHT
raylib.GESTURE_SWIPE_LEFT = ffi.C.GESTURE_SWIPE_LEFT
raylib.GESTURE_SWIPE_UP = ffi.C.GESTURE_SWIPE_UP
raylib.GESTURE_SWIPE_DOWN = ffi.C.GESTURE_SWIPE_DOWN
raylib.GESTURE_PINCH_IN = ffi.C.GESTURE_PINCH_IN
raylib.GESTURE_PINCH_OUT = ffi.C.GESTURE_PINCH_OUT
raylib.CAMERA_CUSTOM = ffi.C.CAMERA_CUSTOM
raylib.CAMERA_FREE = ffi.C.CAMERA_FREE
raylib.CAMERA_ORBITAL = ffi.C.CAMERA_ORBITAL
raylib.CAMERA_FIRST_PERSON = ffi.C.CAMERA_FIRST_PERSON
raylib.CAMERA_THIRD_PERSON = ffi.C.CAMERA_THIRD_PERSON
raylib.CAMERA_PERSPECTIVE = ffi.C.CAMERA_PERSPECTIVE
raylib.CAMERA_ORTHOGRAPHIC = ffi.C.CAMERA_ORTHOGRAPHIC
raylib.NPATCH_NINE_PATCH = ffi.C.NPATCH_NINE_PATCH
raylib.NPATCH_THREE_PATCH_VERTICAL = ffi.C.NPATCH_THREE_PATCH_VERTICAL
raylib.NPATCH_THREE_PATCH_HORIZONTAL = ffi.C.NPATCH_THREE_PATCH_HORIZONTAL

-- ========================================================
-- Constants / defines
-- ========================================================

raylib.RAYLIB_VERSION_MAJOR = 6
raylib.RAYLIB_VERSION_MINOR = 5
raylib.RAYLIB_VERSION_PATCH = 0
raylib.RAYLIB_VERSION = "6.5-dev"
raylib.PI = 3.141592653589793
raylib.DEG2RAD = raylib.PI / 180.0
raylib.RAD2DEG = 180.0 / raylib.PI
raylib.LIGHTGRAY = raylib.Color(200, 200, 200, 255)
raylib.GRAY = raylib.Color(130, 130, 130, 255)
raylib.DARKGRAY = raylib.Color(80, 80, 80, 255)
raylib.YELLOW = raylib.Color(253, 249, 0, 255)
raylib.GOLD = raylib.Color(255, 203, 0, 255)
raylib.ORANGE = raylib.Color(255, 161, 0, 255)
raylib.PINK = raylib.Color(255, 109, 194, 255)
raylib.RED = raylib.Color(230, 41, 55, 255)
raylib.MAROON = raylib.Color(190, 33, 55, 255)
raylib.GREEN = raylib.Color(0, 228, 48, 255)
raylib.LIME = raylib.Color(0, 158, 47, 255)
raylib.DARKGREEN = raylib.Color(0, 117, 44, 255)
raylib.SKYBLUE = raylib.Color(102, 191, 255, 255)
raylib.BLUE = raylib.Color(0, 121, 241, 255)
raylib.DARKBLUE = raylib.Color(0, 82, 172, 255)
raylib.PURPLE = raylib.Color(200, 122, 255, 255)
raylib.VIOLET = raylib.Color(135, 60, 190, 255)
raylib.DARKPURPLE = raylib.Color(112, 31, 126, 255)
raylib.BEIGE = raylib.Color(211, 176, 131, 255)
raylib.BROWN = raylib.Color(127, 106, 79, 255)
raylib.DARKBROWN = raylib.Color(76, 63, 47, 255)
raylib.WHITE = raylib.Color(255, 255, 255, 255)
raylib.BLACK = raylib.Color(0, 0, 0, 255)
raylib.BLANK = raylib.Color(0, 0, 0, 0)
raylib.MAGENTA = raylib.Color(255, 0, 255, 255)
raylib.RAYWHITE = raylib.Color(245, 245, 245, 255)
raylib.MOUSE_LEFT_BUTTON = raylib.MOUSE_BUTTON_LEFT
raylib.MOUSE_RIGHT_BUTTON = raylib.MOUSE_BUTTON_RIGHT
raylib.MOUSE_MIDDLE_BUTTON = raylib.MOUSE_BUTTON_MIDDLE
raylib.MATERIAL_MAP_DIFFUSE = raylib.MATERIAL_MAP_ALBEDO
raylib.MATERIAL_MAP_SPECULAR = raylib.MATERIAL_MAP_METALNESS
raylib.SHADER_LOC_MAP_DIFFUSE = raylib.SHADER_LOC_MAP_ALBEDO
raylib.SHADER_LOC_MAP_SPECULAR = raylib.SHADER_LOC_MAP_METALNESS

-- ========================================================
-- Automatic Lua <-> C conversion helpers
-- ========================================================

local function _isc(v) return type(v) == 'cdata' end

-- Keep Lua callback functions alive while C holds their
-- trampoline pointers.
local _cb_keep = {}

local function _cb(ct, v)
    if type(v) == 'function' then
        local p = ffi.cast(ct, v)
        _cb_keep[#_cb_keep + 1] = v
        return p
    end
    return v
end

local function _f(t, k, i, d)
    local v = t[k]
    if v == nil then v = t[i] end
    if v == nil then v = d end
    return v
end

local function _cstr(p)
    if p == nil or p == ffi.NULL then return nil end
    if type(p) == 'string' then return p end
    return ffi.string(p)
end

-- Writable char* buffer (string/number/cdata -> char[])
local function _pchar(v, hint)
    if _isc(v) then return v end
    local n = hint
    if type(n) ~= 'number' or n <= 0 then n = 256 end
    if type(v) == 'string' and #v + 1 > n then n = #v + 1 end
    if type(v) == 'number' and v > 0 then n = v end
    local o = ffi.new('char[?]', n)
    if type(v) == 'string' and #v > 0 then
        ffi.copy(o, v, #v)
    end
    return o
end

-- char** input (Lua array of strings -> const char*[])
local function _pstrv(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local n = #v
    local o = ffi.new('const char *[?]', n)
    for i = 1, n do o[i-1] = v[i] end
    return o
end

-- unsigned char* / byte buffers (Lua string or number array)
local function _pbytes(v)
    if v == nil or _isc(v) then return v end
    if type(v) == 'string' then
        local o = ffi.new('unsigned char[?]', #v)
        if #v > 0 then ffi.copy(o, v, #v) end
        return o
    end
    if type(v) == 'table' then
        local n = #v
        local o = ffi.new('unsigned char[?]', n)
        for i = 1, n do o[i-1] = v[i] end
        return o
    end
    return v
end

local function _bbytes(p, v)
    if p == nil or type(v) ~= 'table' then return end
    for i = 1, #v do v[i] = tonumber(p[i-1]) end
end

-- void* input (Lua string or number array)
local function _pvoid(v)
    if v == nil or _isc(v) then return v end
    if type(v) == 'string' then
        local o = ffi.new('char[?]', #v + 1)
        if #v > 0 then ffi.copy(o, v, #v) end
        return o
    end
    if type(v) == 'table' then
        local n = #v
        local o = ffi.new('unsigned char[?]', n)
        for i = 1, n do o[i-1] = v[i] end
        return o
    end
    return v
end

local function _bvoid(p, v)
    if p == nil or type(v) ~= 'table' then return end
    for i = 1, #v do v[i] = tonumber(p[i-1]) end
end

-- Varargs: Lua numbers are passed as double by the FFI, but
-- printf-style formats such as %d expect int.  Parse the
-- format string and cast each argument to the right C type.
local function _varargs(fmt, ...)
    local n = select('#', ...)
    if n == 0 then return end
    if type(fmt) ~= 'string' then return ... end
    local args = {...}
    local out = {}
    local ai = 1
    local i = 1
    local len = #fmt
    while i <= len do
        if fmt:sub(i, i) == '%' then
            i = i + 1
            if fmt:sub(i, i) == '%' then
                i = i + 1
            else
                while i <= len do
                    local f = fmt:sub(i, i)
                    if f:match('[%-%+% #0-9%.%*]') then
                        i = i + 1
                    else
                        break
                    end
                end
                local lm = ''
                local lc = fmt:sub(i, i)
                if lc == 'h' or lc == 'l' then
                    lm = lc
                    i = i + 1
                    if fmt:sub(i, i) == lc then
                        lm = lm .. lc
                        i = i + 1
                    end
                elseif lc == 'z' or lc == 'j' or lc == 't'
                    or lc == 'L' then
                    lm = lc
                    i = i + 1
                end
                local spec = fmt:sub(i, i)
                i = i + 1
                local v = args[ai]
                ai = ai + 1
                if spec == 'd' or spec == 'i' or spec == 'o'
                    or spec == 'u' or spec == 'x'
                    or spec == 'X' or spec == 'c' then
                    if type(v) == 'number' then
                        if lm == 'll' then
                            v = ffi.new('long long', v)
                        elseif lm == 'l' then
                            v = ffi.new('long', v)
                        elseif lm == 'z' then
                            v = ffi.new('size_t', v)
                        elseif lm == 'h' then
                            v = ffi.new('short', v)
                        else
                            v = ffi.new('int', v)
                        end
                    end
                elseif spec == 'f' or spec == 'F'
                    or spec == 'e' or spec == 'E'
                    or spec == 'g' or spec == 'G'
                    or spec == 'a' or spec == 'A' then
                    if type(v) == 'number' then v = v + 0.0 end
                elseif spec == 's' then
                    if type(v) == 'number' then
                        v = tostring(v)
                    end
                end
                out[#out + 1] = v
            end
        else
            i = i + 1
        end
    end
    while ai <= n do
        out[#out + 1] = args[ai]
        ai = ai + 1
    end
    return unpack(out, 1, #out)
end

-- Struct conversion helpers (table <-> cdata, by value and by pointer)
local _sv_AudioStream, _sp_AudioStream, _cp_AudioStream, _sb_AudioStream
local _sv_AutomationEvent, _sp_AutomationEvent, _cp_AutomationEvent, _sb_AutomationEvent
local _sv_AutomationEventList, _sp_AutomationEventList, _cp_AutomationEventList, _sb_AutomationEventList
local _sv_BoneInfo, _sp_BoneInfo, _cp_BoneInfo, _sb_BoneInfo
local _sv_BoundingBox, _sp_BoundingBox, _cp_BoundingBox, _sb_BoundingBox
local _sv_Camera, _sp_Camera, _cp_Camera, _sb_Camera
local _sv_Camera2D, _sp_Camera2D, _cp_Camera2D, _sb_Camera2D
local _sv_Camera3D, _sp_Camera3D, _cp_Camera3D, _sb_Camera3D
local _sv_Color, _sp_Color, _cp_Color, _sb_Color
local _sv_FilePathList, _sp_FilePathList, _cp_FilePathList, _sb_FilePathList
local _sv_Font, _sp_Font, _cp_Font, _sb_Font
local _sv_GlyphInfo, _sp_GlyphInfo, _cp_GlyphInfo, _sb_GlyphInfo
local _sv_Image, _sp_Image, _cp_Image, _sb_Image
local _sv_Material, _sp_Material, _cp_Material, _sb_Material
local _sv_MaterialMap, _sp_MaterialMap, _cp_MaterialMap, _sb_MaterialMap
local _sv_Matrix, _sp_Matrix, _cp_Matrix, _sb_Matrix
local _sv_Mesh, _sp_Mesh, _cp_Mesh, _sb_Mesh
local _sv_Model, _sp_Model, _cp_Model, _sb_Model
local _sv_ModelAnimation, _sp_ModelAnimation, _cp_ModelAnimation, _sb_ModelAnimation
local _sv_ModelSkeleton, _sp_ModelSkeleton, _cp_ModelSkeleton, _sb_ModelSkeleton
local _sv_Music, _sp_Music, _cp_Music, _sb_Music
local _sv_NPatchInfo, _sp_NPatchInfo, _cp_NPatchInfo, _sb_NPatchInfo
local _sv_Ray, _sp_Ray, _cp_Ray, _sb_Ray
local _sv_RayCollision, _sp_RayCollision, _cp_RayCollision, _sb_RayCollision
local _sv_Rectangle, _sp_Rectangle, _cp_Rectangle, _sb_Rectangle
local _sv_RenderTexture2D, _sp_RenderTexture2D, _cp_RenderTexture2D, _sb_RenderTexture2D
local _sv_Shader, _sp_Shader, _cp_Shader, _sb_Shader
local _sv_Sound, _sp_Sound, _cp_Sound, _sb_Sound
local _sv_Texture, _sp_Texture, _cp_Texture, _sb_Texture
local _sv_Texture2D, _sp_Texture2D, _cp_Texture2D, _sb_Texture2D
local _sv_TextureCubemap, _sp_TextureCubemap, _cp_TextureCubemap, _sb_TextureCubemap
local _sv_Vector2, _sp_Vector2, _cp_Vector2, _sb_Vector2
local _sv_Vector3, _sp_Vector3, _cp_Vector3, _sb_Vector3
local _sv_Vector4, _sp_Vector4, _cp_Vector4, _sb_Vector4
local _sv_VrDeviceInfo, _sp_VrDeviceInfo, _cp_VrDeviceInfo, _sb_VrDeviceInfo
local _sv_VrStereoConfig, _sp_VrStereoConfig, _cp_VrStereoConfig, _sb_VrStereoConfig
local _sv_Wave, _sp_Wave, _cp_Wave, _sb_Wave

_sv_AudioStream = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('AudioStream')
    if _isc(v.buffer) then o.buffer = v.buffer end
    if _isc(v.processor) then o.processor = v.processor end
    o.sampleRate = _f(v, 'sampleRate', 3, 0)
    o.sampleSize = _f(v, 'sampleSize', 4, 0)
    o.channels = _f(v, 'channels', 5, 0)
    return o
end

_sp_AudioStream = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('AudioStream[?]', n)
        for i = 1, n do o[i-1] = _sv_AudioStream(v[i]) end
        return o
    end
    local o = ffi.new('AudioStream[1]')
    o[0] = _sv_AudioStream(v)
    return o
end

_cp_AudioStream = function(q, t)
    t.sampleRate = q.sampleRate
    if t[3] ~= nil then t[3] = q.sampleRate end
    t.sampleSize = q.sampleSize
    if t[4] ~= nil then t[4] = q.sampleSize end
    t.channels = q.channels
    if t[5] ~= nil then t[5] = q.channels end
end

_sb_AudioStream = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_AudioStream(p[i-1], v[i])
        end
        return
    end
    _cp_AudioStream(p[0], v)
end

_sv_AutomationEvent = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('AutomationEvent')
    o.frame = _f(v, 'frame', 1, 0)
    o.type = _f(v, 'type', 2, 0)
    do local a = v.params; if type(a) == 'table' then for i = 1, 4 do o.params[i-1] = a[i] or 0 end end end
    return o
end

_sp_AutomationEvent = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('AutomationEvent[?]', n)
        for i = 1, n do o[i-1] = _sv_AutomationEvent(v[i]) end
        return o
    end
    local o = ffi.new('AutomationEvent[1]')
    o[0] = _sv_AutomationEvent(v)
    return o
end

_cp_AutomationEvent = function(q, t)
    t.frame = q.frame
    if t[1] ~= nil then t[1] = q.frame end
    t.type = q.type
    if t[2] ~= nil then t[2] = q.type end
    if type(t.params) == 'table' then for i = 1, 4 do t.params[i] = q.params[i-1] end end
end

_sb_AutomationEvent = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_AutomationEvent(p[i-1], v[i])
        end
        return
    end
    _cp_AutomationEvent(p[0], v)
end

_sv_AutomationEventList = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('AutomationEventList')
    o.capacity = _f(v, 'capacity', 1, 0)
    o.count = _f(v, 'count', 2, 0)
    if _isc(v.events) then o.events = v.events end
    return o
end

_sp_AutomationEventList = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('AutomationEventList[?]', n)
        for i = 1, n do o[i-1] = _sv_AutomationEventList(v[i]) end
        return o
    end
    local o = ffi.new('AutomationEventList[1]')
    o[0] = _sv_AutomationEventList(v)
    return o
end

_cp_AutomationEventList = function(q, t)
    t.capacity = q.capacity
    if t[1] ~= nil then t[1] = q.capacity end
    t.count = q.count
    if t[2] ~= nil then t[2] = q.count end
end

_sb_AutomationEventList = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_AutomationEventList(p[i-1], v[i])
        end
        return
    end
    _cp_AutomationEventList(p[0], v)
end

_sv_BoneInfo = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('BoneInfo')
    if type(v.name) == 'string' then ffi.copy(o.name, v.name, math.min(#v.name, 31)) end
    o.parent = _f(v, 'parent', 2, 0)
    return o
end

_sp_BoneInfo = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('BoneInfo[?]', n)
        for i = 1, n do o[i-1] = _sv_BoneInfo(v[i]) end
        return o
    end
    local o = ffi.new('BoneInfo[1]')
    o[0] = _sv_BoneInfo(v)
    return o
end

_cp_BoneInfo = function(q, t)
    t.parent = q.parent
    if t[2] ~= nil then t[2] = q.parent end
end

_sb_BoneInfo = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_BoneInfo(p[i-1], v[i])
        end
        return
    end
    _cp_BoneInfo(p[0], v)
end

_sv_BoundingBox = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('BoundingBox')
    if v.min ~= nil then o.min = _sv_Vector3(v.min) end
    if v.max ~= nil then o.max = _sv_Vector3(v.max) end
    return o
end

_sp_BoundingBox = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('BoundingBox[?]', n)
        for i = 1, n do o[i-1] = _sv_BoundingBox(v[i]) end
        return o
    end
    local o = ffi.new('BoundingBox[1]')
    o[0] = _sv_BoundingBox(v)
    return o
end

_cp_BoundingBox = function(q, t)
    if type(t.min) == 'table' then _cp_Vector3(q.min, t.min) end
    if type(t.max) == 'table' then _cp_Vector3(q.max, t.max) end
end

_sb_BoundingBox = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_BoundingBox(p[i-1], v[i])
        end
        return
    end
    _cp_BoundingBox(p[0], v)
end

_sv_Camera = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Camera')
    if v.position ~= nil then o.position = _sv_Vector3(v.position) end
    if v.target ~= nil then o.target = _sv_Vector3(v.target) end
    if v.up ~= nil then o.up = _sv_Vector3(v.up) end
    o.fovy = _f(v, 'fovy', 4, 0)
    o.projection = _f(v, 'projection', 5, 0)
    return o
end

_sp_Camera = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Camera[?]', n)
        for i = 1, n do o[i-1] = _sv_Camera(v[i]) end
        return o
    end
    local o = ffi.new('Camera[1]')
    o[0] = _sv_Camera(v)
    return o
end

_cp_Camera = function(q, t)
    if type(t.position) == 'table' then _cp_Vector3(q.position, t.position) end
    if type(t.target) == 'table' then _cp_Vector3(q.target, t.target) end
    if type(t.up) == 'table' then _cp_Vector3(q.up, t.up) end
    t.fovy = q.fovy
    if t[4] ~= nil then t[4] = q.fovy end
    t.projection = q.projection
    if t[5] ~= nil then t[5] = q.projection end
end

_sb_Camera = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Camera(p[i-1], v[i])
        end
        return
    end
    _cp_Camera(p[0], v)
end

_sv_Camera2D = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Camera2D')
    if v.offset ~= nil then o.offset = _sv_Vector2(v.offset) end
    if v.target ~= nil then o.target = _sv_Vector2(v.target) end
    o.rotation = _f(v, 'rotation', 3, 0)
    o.zoom = _f(v, 'zoom', 4, 0)
    return o
end

_sp_Camera2D = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Camera2D[?]', n)
        for i = 1, n do o[i-1] = _sv_Camera2D(v[i]) end
        return o
    end
    local o = ffi.new('Camera2D[1]')
    o[0] = _sv_Camera2D(v)
    return o
end

_cp_Camera2D = function(q, t)
    if type(t.offset) == 'table' then _cp_Vector2(q.offset, t.offset) end
    if type(t.target) == 'table' then _cp_Vector2(q.target, t.target) end
    t.rotation = q.rotation
    if t[3] ~= nil then t[3] = q.rotation end
    t.zoom = q.zoom
    if t[4] ~= nil then t[4] = q.zoom end
end

_sb_Camera2D = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Camera2D(p[i-1], v[i])
        end
        return
    end
    _cp_Camera2D(p[0], v)
end

_sv_Camera3D = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Camera3D')
    if v.position ~= nil then o.position = _sv_Vector3(v.position) end
    if v.target ~= nil then o.target = _sv_Vector3(v.target) end
    if v.up ~= nil then o.up = _sv_Vector3(v.up) end
    o.fovy = _f(v, 'fovy', 4, 0)
    o.projection = _f(v, 'projection', 5, 0)
    return o
end

_sp_Camera3D = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Camera3D[?]', n)
        for i = 1, n do o[i-1] = _sv_Camera3D(v[i]) end
        return o
    end
    local o = ffi.new('Camera3D[1]')
    o[0] = _sv_Camera3D(v)
    return o
end

_cp_Camera3D = function(q, t)
    if type(t.position) == 'table' then _cp_Vector3(q.position, t.position) end
    if type(t.target) == 'table' then _cp_Vector3(q.target, t.target) end
    if type(t.up) == 'table' then _cp_Vector3(q.up, t.up) end
    t.fovy = q.fovy
    if t[4] ~= nil then t[4] = q.fovy end
    t.projection = q.projection
    if t[5] ~= nil then t[5] = q.projection end
end

_sb_Camera3D = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Camera3D(p[i-1], v[i])
        end
        return
    end
    _cp_Camera3D(p[0], v)
end

_sv_Color = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Color')
    o.r = _f(v, 'r', 1, 0)
    o.g = _f(v, 'g', 2, 0)
    o.b = _f(v, 'b', 3, 0)
    o.a = _f(v, 'a', 4, 0)
    return o
end

_sp_Color = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Color[?]', n)
        for i = 1, n do o[i-1] = _sv_Color(v[i]) end
        return o
    end
    local o = ffi.new('Color[1]')
    o[0] = _sv_Color(v)
    return o
end

_cp_Color = function(q, t)
    t.r = q.r
    if t[1] ~= nil then t[1] = q.r end
    t.g = q.g
    if t[2] ~= nil then t[2] = q.g end
    t.b = q.b
    if t[3] ~= nil then t[3] = q.b end
    t.a = q.a
    if t[4] ~= nil then t[4] = q.a end
end

_sb_Color = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Color(p[i-1], v[i])
        end
        return
    end
    _cp_Color(p[0], v)
end

_sv_FilePathList = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('FilePathList')
    o.count = _f(v, 'count', 1, 0)
    if _isc(v.paths) then o.paths = v.paths end
    return o
end

_sp_FilePathList = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('FilePathList[?]', n)
        for i = 1, n do o[i-1] = _sv_FilePathList(v[i]) end
        return o
    end
    local o = ffi.new('FilePathList[1]')
    o[0] = _sv_FilePathList(v)
    return o
end

_cp_FilePathList = function(q, t)
    t.count = q.count
    if t[1] ~= nil then t[1] = q.count end
end

_sb_FilePathList = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_FilePathList(p[i-1], v[i])
        end
        return
    end
    _cp_FilePathList(p[0], v)
end

_sv_Font = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Font')
    o.baseSize = _f(v, 'baseSize', 1, 0)
    o.glyphCount = _f(v, 'glyphCount', 2, 0)
    o.glyphPadding = _f(v, 'glyphPadding', 3, 0)
    if v.texture ~= nil then o.texture = _sv_Texture2D(v.texture) end
    if _isc(v.recs) then o.recs = v.recs end
    if _isc(v.glyphs) then o.glyphs = v.glyphs end
    return o
end

_sp_Font = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Font[?]', n)
        for i = 1, n do o[i-1] = _sv_Font(v[i]) end
        return o
    end
    local o = ffi.new('Font[1]')
    o[0] = _sv_Font(v)
    return o
end

_cp_Font = function(q, t)
    t.baseSize = q.baseSize
    if t[1] ~= nil then t[1] = q.baseSize end
    t.glyphCount = q.glyphCount
    if t[2] ~= nil then t[2] = q.glyphCount end
    t.glyphPadding = q.glyphPadding
    if t[3] ~= nil then t[3] = q.glyphPadding end
    if type(t.texture) == 'table' then _cp_Texture2D(q.texture, t.texture) end
end

_sb_Font = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Font(p[i-1], v[i])
        end
        return
    end
    _cp_Font(p[0], v)
end

_sv_GlyphInfo = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('GlyphInfo')
    o.value = _f(v, 'value', 1, 0)
    o.offsetX = _f(v, 'offsetX', 2, 0)
    o.offsetY = _f(v, 'offsetY', 3, 0)
    o.advanceX = _f(v, 'advanceX', 4, 0)
    if v.image ~= nil then o.image = _sv_Image(v.image) end
    return o
end

_sp_GlyphInfo = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('GlyphInfo[?]', n)
        for i = 1, n do o[i-1] = _sv_GlyphInfo(v[i]) end
        return o
    end
    local o = ffi.new('GlyphInfo[1]')
    o[0] = _sv_GlyphInfo(v)
    return o
end

_cp_GlyphInfo = function(q, t)
    t.value = q.value
    if t[1] ~= nil then t[1] = q.value end
    t.offsetX = q.offsetX
    if t[2] ~= nil then t[2] = q.offsetX end
    t.offsetY = q.offsetY
    if t[3] ~= nil then t[3] = q.offsetY end
    t.advanceX = q.advanceX
    if t[4] ~= nil then t[4] = q.advanceX end
    if type(t.image) == 'table' then _cp_Image(q.image, t.image) end
end

_sb_GlyphInfo = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_GlyphInfo(p[i-1], v[i])
        end
        return
    end
    _cp_GlyphInfo(p[0], v)
end

_sv_Image = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Image')
    if _isc(v.data) then o.data = v.data end
    o.width = _f(v, 'width', 2, 0)
    o.height = _f(v, 'height', 3, 0)
    o.mipmaps = _f(v, 'mipmaps', 4, 0)
    o.format = _f(v, 'format', 5, 0)
    return o
end

_sp_Image = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Image[?]', n)
        for i = 1, n do o[i-1] = _sv_Image(v[i]) end
        return o
    end
    local o = ffi.new('Image[1]')
    o[0] = _sv_Image(v)
    return o
end

_cp_Image = function(q, t)
    t.width = q.width
    if t[2] ~= nil then t[2] = q.width end
    t.height = q.height
    if t[3] ~= nil then t[3] = q.height end
    t.mipmaps = q.mipmaps
    if t[4] ~= nil then t[4] = q.mipmaps end
    t.format = q.format
    if t[5] ~= nil then t[5] = q.format end
end

_sb_Image = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Image(p[i-1], v[i])
        end
        return
    end
    _cp_Image(p[0], v)
end

_sv_Material = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Material')
    if v.shader ~= nil then o.shader = _sv_Shader(v.shader) end
    if _isc(v.maps) then o.maps = v.maps end
    do local a = v.params; if type(a) == 'table' then for i = 1, 4 do o.params[i-1] = a[i] or 0 end end end
    return o
end

_sp_Material = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Material[?]', n)
        for i = 1, n do o[i-1] = _sv_Material(v[i]) end
        return o
    end
    local o = ffi.new('Material[1]')
    o[0] = _sv_Material(v)
    return o
end

_cp_Material = function(q, t)
    if type(t.shader) == 'table' then _cp_Shader(q.shader, t.shader) end
    if type(t.params) == 'table' then for i = 1, 4 do t.params[i] = q.params[i-1] end end
end

_sb_Material = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Material(p[i-1], v[i])
        end
        return
    end
    _cp_Material(p[0], v)
end

_sv_MaterialMap = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('MaterialMap')
    if v.texture ~= nil then o.texture = _sv_Texture2D(v.texture) end
    if v.color ~= nil then o.color = _sv_Color(v.color) end
    o.value = _f(v, 'value', 3, 0)
    return o
end

_sp_MaterialMap = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('MaterialMap[?]', n)
        for i = 1, n do o[i-1] = _sv_MaterialMap(v[i]) end
        return o
    end
    local o = ffi.new('MaterialMap[1]')
    o[0] = _sv_MaterialMap(v)
    return o
end

_cp_MaterialMap = function(q, t)
    if type(t.texture) == 'table' then _cp_Texture2D(q.texture, t.texture) end
    if type(t.color) == 'table' then _cp_Color(q.color, t.color) end
    t.value = q.value
    if t[3] ~= nil then t[3] = q.value end
end

_sb_MaterialMap = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_MaterialMap(p[i-1], v[i])
        end
        return
    end
    _cp_MaterialMap(p[0], v)
end

_sv_Matrix = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Matrix')
    o.m0 = _f(v, 'm0', 1, 0)
    o.m4 = _f(v, 'm4', 2, 0)
    o.m8 = _f(v, 'm8', 3, 0)
    o.m12 = _f(v, 'm12', 4, 0)
    o.m1 = _f(v, 'm1', 5, 0)
    o.m5 = _f(v, 'm5', 6, 0)
    o.m9 = _f(v, 'm9', 7, 0)
    o.m13 = _f(v, 'm13', 8, 0)
    o.m2 = _f(v, 'm2', 9, 0)
    o.m6 = _f(v, 'm6', 10, 0)
    o.m10 = _f(v, 'm10', 11, 0)
    o.m14 = _f(v, 'm14', 12, 0)
    o.m3 = _f(v, 'm3', 13, 0)
    o.m7 = _f(v, 'm7', 14, 0)
    o.m11 = _f(v, 'm11', 15, 0)
    o.m15 = _f(v, 'm15', 16, 0)
    return o
end

_sp_Matrix = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Matrix[?]', n)
        for i = 1, n do o[i-1] = _sv_Matrix(v[i]) end
        return o
    end
    local o = ffi.new('Matrix[1]')
    o[0] = _sv_Matrix(v)
    return o
end

_cp_Matrix = function(q, t)
    t.m0 = q.m0
    if t[1] ~= nil then t[1] = q.m0 end
    t.m4 = q.m4
    if t[2] ~= nil then t[2] = q.m4 end
    t.m8 = q.m8
    if t[3] ~= nil then t[3] = q.m8 end
    t.m12 = q.m12
    if t[4] ~= nil then t[4] = q.m12 end
    t.m1 = q.m1
    if t[5] ~= nil then t[5] = q.m1 end
    t.m5 = q.m5
    if t[6] ~= nil then t[6] = q.m5 end
    t.m9 = q.m9
    if t[7] ~= nil then t[7] = q.m9 end
    t.m13 = q.m13
    if t[8] ~= nil then t[8] = q.m13 end
    t.m2 = q.m2
    if t[9] ~= nil then t[9] = q.m2 end
    t.m6 = q.m6
    if t[10] ~= nil then t[10] = q.m6 end
    t.m10 = q.m10
    if t[11] ~= nil then t[11] = q.m10 end
    t.m14 = q.m14
    if t[12] ~= nil then t[12] = q.m14 end
    t.m3 = q.m3
    if t[13] ~= nil then t[13] = q.m3 end
    t.m7 = q.m7
    if t[14] ~= nil then t[14] = q.m7 end
    t.m11 = q.m11
    if t[15] ~= nil then t[15] = q.m11 end
    t.m15 = q.m15
    if t[16] ~= nil then t[16] = q.m15 end
end

_sb_Matrix = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Matrix(p[i-1], v[i])
        end
        return
    end
    _cp_Matrix(p[0], v)
end

_sv_Mesh = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Mesh')
    o.vertexCount = _f(v, 'vertexCount', 1, 0)
    o.triangleCount = _f(v, 'triangleCount', 2, 0)
    if _isc(v.vertices) then o.vertices = v.vertices end
    if _isc(v.texcoords) then o.texcoords = v.texcoords end
    if _isc(v.texcoords2) then o.texcoords2 = v.texcoords2 end
    if _isc(v.normals) then o.normals = v.normals end
    if _isc(v.tangents) then o.tangents = v.tangents end
    if _isc(v.colors) then o.colors = v.colors end
    if _isc(v.indices) then o.indices = v.indices end
    o.boneCount = _f(v, 'boneCount', 10, 0)
    if _isc(v.boneIndices) then o.boneIndices = v.boneIndices end
    if _isc(v.boneWeights) then o.boneWeights = v.boneWeights end
    if _isc(v.animVertices) then o.animVertices = v.animVertices end
    if _isc(v.animNormals) then o.animNormals = v.animNormals end
    o.vaoId = _f(v, 'vaoId', 15, 0)
    if _isc(v.vboId) then o.vboId = v.vboId end
    return o
end

_sp_Mesh = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Mesh[?]', n)
        for i = 1, n do o[i-1] = _sv_Mesh(v[i]) end
        return o
    end
    local o = ffi.new('Mesh[1]')
    o[0] = _sv_Mesh(v)
    return o
end

_cp_Mesh = function(q, t)
    t.vertexCount = q.vertexCount
    if t[1] ~= nil then t[1] = q.vertexCount end
    t.triangleCount = q.triangleCount
    if t[2] ~= nil then t[2] = q.triangleCount end
    t.boneCount = q.boneCount
    if t[10] ~= nil then t[10] = q.boneCount end
    t.vaoId = q.vaoId
    if t[15] ~= nil then t[15] = q.vaoId end
end

_sb_Mesh = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Mesh(p[i-1], v[i])
        end
        return
    end
    _cp_Mesh(p[0], v)
end

_sv_Model = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Model')
    if v.transform ~= nil then o.transform = _sv_Matrix(v.transform) end
    o.meshCount = _f(v, 'meshCount', 2, 0)
    o.materialCount = _f(v, 'materialCount', 3, 0)
    if _isc(v.meshes) then o.meshes = v.meshes end
    if _isc(v.materials) then o.materials = v.materials end
    if _isc(v.meshMaterial) then o.meshMaterial = v.meshMaterial end
    if v.skeleton ~= nil then o.skeleton = _sv_ModelSkeleton(v.skeleton) end
    o.currentPose = _f(v, 'currentPose', 8, 0)
    if _isc(v.boneMatrices) then o.boneMatrices = v.boneMatrices end
    return o
end

_sp_Model = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Model[?]', n)
        for i = 1, n do o[i-1] = _sv_Model(v[i]) end
        return o
    end
    local o = ffi.new('Model[1]')
    o[0] = _sv_Model(v)
    return o
end

_cp_Model = function(q, t)
    if type(t.transform) == 'table' then _cp_Matrix(q.transform, t.transform) end
    t.meshCount = q.meshCount
    if t[2] ~= nil then t[2] = q.meshCount end
    t.materialCount = q.materialCount
    if t[3] ~= nil then t[3] = q.materialCount end
    if type(t.skeleton) == 'table' then _cp_ModelSkeleton(q.skeleton, t.skeleton) end
    t.currentPose = q.currentPose
    if t[8] ~= nil then t[8] = q.currentPose end
end

_sb_Model = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Model(p[i-1], v[i])
        end
        return
    end
    _cp_Model(p[0], v)
end

_sv_ModelAnimation = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('ModelAnimation')
    if type(v.name) == 'string' then ffi.copy(o.name, v.name, math.min(#v.name, 31)) end
    o.boneCount = _f(v, 'boneCount', 2, 0)
    o.keyframeCount = _f(v, 'keyframeCount', 3, 0)
    if _isc(v.keyframePoses) then o.keyframePoses = v.keyframePoses end
    return o
end

_sp_ModelAnimation = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('ModelAnimation[?]', n)
        for i = 1, n do o[i-1] = _sv_ModelAnimation(v[i]) end
        return o
    end
    local o = ffi.new('ModelAnimation[1]')
    o[0] = _sv_ModelAnimation(v)
    return o
end

_cp_ModelAnimation = function(q, t)
    t.boneCount = q.boneCount
    if t[2] ~= nil then t[2] = q.boneCount end
    t.keyframeCount = q.keyframeCount
    if t[3] ~= nil then t[3] = q.keyframeCount end
end

_sb_ModelAnimation = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_ModelAnimation(p[i-1], v[i])
        end
        return
    end
    _cp_ModelAnimation(p[0], v)
end

_sv_ModelSkeleton = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('ModelSkeleton')
    o.boneCount = _f(v, 'boneCount', 1, 0)
    if _isc(v.bones) then o.bones = v.bones end
    o.bindPose = _f(v, 'bindPose', 3, 0)
    return o
end

_sp_ModelSkeleton = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('ModelSkeleton[?]', n)
        for i = 1, n do o[i-1] = _sv_ModelSkeleton(v[i]) end
        return o
    end
    local o = ffi.new('ModelSkeleton[1]')
    o[0] = _sv_ModelSkeleton(v)
    return o
end

_cp_ModelSkeleton = function(q, t)
    t.boneCount = q.boneCount
    if t[1] ~= nil then t[1] = q.boneCount end
    t.bindPose = q.bindPose
    if t[3] ~= nil then t[3] = q.bindPose end
end

_sb_ModelSkeleton = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_ModelSkeleton(p[i-1], v[i])
        end
        return
    end
    _cp_ModelSkeleton(p[0], v)
end

_sv_Music = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Music')
    if v.stream ~= nil then o.stream = _sv_AudioStream(v.stream) end
    o.frameCount = _f(v, 'frameCount', 2, 0)
    o.looping = _f(v, 'looping', 3, false)
    o.ctxType = _f(v, 'ctxType', 4, 0)
    if _isc(v.ctxData) then o.ctxData = v.ctxData end
    return o
end

_sp_Music = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Music[?]', n)
        for i = 1, n do o[i-1] = _sv_Music(v[i]) end
        return o
    end
    local o = ffi.new('Music[1]')
    o[0] = _sv_Music(v)
    return o
end

_cp_Music = function(q, t)
    if type(t.stream) == 'table' then _cp_AudioStream(q.stream, t.stream) end
    t.frameCount = q.frameCount
    if t[2] ~= nil then t[2] = q.frameCount end
    t.looping = q.looping
    if t[3] ~= nil then t[3] = q.looping end
    t.ctxType = q.ctxType
    if t[4] ~= nil then t[4] = q.ctxType end
end

_sb_Music = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Music(p[i-1], v[i])
        end
        return
    end
    _cp_Music(p[0], v)
end

_sv_NPatchInfo = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('NPatchInfo')
    if v.source ~= nil then o.source = _sv_Rectangle(v.source) end
    o.left = _f(v, 'left', 2, 0)
    o.top = _f(v, 'top', 3, 0)
    o.right = _f(v, 'right', 4, 0)
    o.bottom = _f(v, 'bottom', 5, 0)
    o.layout = _f(v, 'layout', 6, 0)
    return o
end

_sp_NPatchInfo = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('NPatchInfo[?]', n)
        for i = 1, n do o[i-1] = _sv_NPatchInfo(v[i]) end
        return o
    end
    local o = ffi.new('NPatchInfo[1]')
    o[0] = _sv_NPatchInfo(v)
    return o
end

_cp_NPatchInfo = function(q, t)
    if type(t.source) == 'table' then _cp_Rectangle(q.source, t.source) end
    t.left = q.left
    if t[2] ~= nil then t[2] = q.left end
    t.top = q.top
    if t[3] ~= nil then t[3] = q.top end
    t.right = q.right
    if t[4] ~= nil then t[4] = q.right end
    t.bottom = q.bottom
    if t[5] ~= nil then t[5] = q.bottom end
    t.layout = q.layout
    if t[6] ~= nil then t[6] = q.layout end
end

_sb_NPatchInfo = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_NPatchInfo(p[i-1], v[i])
        end
        return
    end
    _cp_NPatchInfo(p[0], v)
end

_sv_Ray = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Ray')
    if v.position ~= nil then o.position = _sv_Vector3(v.position) end
    if v.direction ~= nil then o.direction = _sv_Vector3(v.direction) end
    return o
end

_sp_Ray = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Ray[?]', n)
        for i = 1, n do o[i-1] = _sv_Ray(v[i]) end
        return o
    end
    local o = ffi.new('Ray[1]')
    o[0] = _sv_Ray(v)
    return o
end

_cp_Ray = function(q, t)
    if type(t.position) == 'table' then _cp_Vector3(q.position, t.position) end
    if type(t.direction) == 'table' then _cp_Vector3(q.direction, t.direction) end
end

_sb_Ray = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Ray(p[i-1], v[i])
        end
        return
    end
    _cp_Ray(p[0], v)
end

_sv_RayCollision = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('RayCollision')
    o.hit = _f(v, 'hit', 1, false)
    o.distance = _f(v, 'distance', 2, 0)
    if v.point ~= nil then o.point = _sv_Vector3(v.point) end
    if v.normal ~= nil then o.normal = _sv_Vector3(v.normal) end
    return o
end

_sp_RayCollision = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('RayCollision[?]', n)
        for i = 1, n do o[i-1] = _sv_RayCollision(v[i]) end
        return o
    end
    local o = ffi.new('RayCollision[1]')
    o[0] = _sv_RayCollision(v)
    return o
end

_cp_RayCollision = function(q, t)
    t.hit = q.hit
    if t[1] ~= nil then t[1] = q.hit end
    t.distance = q.distance
    if t[2] ~= nil then t[2] = q.distance end
    if type(t.point) == 'table' then _cp_Vector3(q.point, t.point) end
    if type(t.normal) == 'table' then _cp_Vector3(q.normal, t.normal) end
end

_sb_RayCollision = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_RayCollision(p[i-1], v[i])
        end
        return
    end
    _cp_RayCollision(p[0], v)
end

_sv_Rectangle = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Rectangle')
    o.x = _f(v, 'x', 1, 0)
    o.y = _f(v, 'y', 2, 0)
    o.width = _f(v, 'width', 3, 0)
    o.height = _f(v, 'height', 4, 0)
    return o
end

_sp_Rectangle = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Rectangle[?]', n)
        for i = 1, n do o[i-1] = _sv_Rectangle(v[i]) end
        return o
    end
    local o = ffi.new('Rectangle[1]')
    o[0] = _sv_Rectangle(v)
    return o
end

_cp_Rectangle = function(q, t)
    t.x = q.x
    if t[1] ~= nil then t[1] = q.x end
    t.y = q.y
    if t[2] ~= nil then t[2] = q.y end
    t.width = q.width
    if t[3] ~= nil then t[3] = q.width end
    t.height = q.height
    if t[4] ~= nil then t[4] = q.height end
end

_sb_Rectangle = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Rectangle(p[i-1], v[i])
        end
        return
    end
    _cp_Rectangle(p[0], v)
end

_sv_RenderTexture2D = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('RenderTexture2D')
    o.id = _f(v, 'id', 1, 0)
    if v.texture ~= nil then o.texture = _sv_Texture(v.texture) end
    if v.depth ~= nil then o.depth = _sv_Texture(v.depth) end
    return o
end

_sp_RenderTexture2D = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('RenderTexture2D[?]', n)
        for i = 1, n do o[i-1] = _sv_RenderTexture2D(v[i]) end
        return o
    end
    local o = ffi.new('RenderTexture2D[1]')
    o[0] = _sv_RenderTexture2D(v)
    return o
end

_cp_RenderTexture2D = function(q, t)
    t.id = q.id
    if t[1] ~= nil then t[1] = q.id end
    if type(t.texture) == 'table' then _cp_Texture(q.texture, t.texture) end
    if type(t.depth) == 'table' then _cp_Texture(q.depth, t.depth) end
end

_sb_RenderTexture2D = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_RenderTexture2D(p[i-1], v[i])
        end
        return
    end
    _cp_RenderTexture2D(p[0], v)
end

_sv_Shader = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Shader')
    o.id = _f(v, 'id', 1, 0)
    if _isc(v.locs) then o.locs = v.locs end
    return o
end

_sp_Shader = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Shader[?]', n)
        for i = 1, n do o[i-1] = _sv_Shader(v[i]) end
        return o
    end
    local o = ffi.new('Shader[1]')
    o[0] = _sv_Shader(v)
    return o
end

_cp_Shader = function(q, t)
    t.id = q.id
    if t[1] ~= nil then t[1] = q.id end
end

_sb_Shader = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Shader(p[i-1], v[i])
        end
        return
    end
    _cp_Shader(p[0], v)
end

_sv_Sound = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Sound')
    if v.stream ~= nil then o.stream = _sv_AudioStream(v.stream) end
    o.frameCount = _f(v, 'frameCount', 2, 0)
    return o
end

_sp_Sound = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Sound[?]', n)
        for i = 1, n do o[i-1] = _sv_Sound(v[i]) end
        return o
    end
    local o = ffi.new('Sound[1]')
    o[0] = _sv_Sound(v)
    return o
end

_cp_Sound = function(q, t)
    if type(t.stream) == 'table' then _cp_AudioStream(q.stream, t.stream) end
    t.frameCount = q.frameCount
    if t[2] ~= nil then t[2] = q.frameCount end
end

_sb_Sound = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Sound(p[i-1], v[i])
        end
        return
    end
    _cp_Sound(p[0], v)
end

_sv_Texture = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Texture')
    o.id = _f(v, 'id', 1, 0)
    o.width = _f(v, 'width', 2, 0)
    o.height = _f(v, 'height', 3, 0)
    o.mipmaps = _f(v, 'mipmaps', 4, 0)
    o.format = _f(v, 'format', 5, 0)
    return o
end

_sp_Texture = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Texture[?]', n)
        for i = 1, n do o[i-1] = _sv_Texture(v[i]) end
        return o
    end
    local o = ffi.new('Texture[1]')
    o[0] = _sv_Texture(v)
    return o
end

_cp_Texture = function(q, t)
    t.id = q.id
    if t[1] ~= nil then t[1] = q.id end
    t.width = q.width
    if t[2] ~= nil then t[2] = q.width end
    t.height = q.height
    if t[3] ~= nil then t[3] = q.height end
    t.mipmaps = q.mipmaps
    if t[4] ~= nil then t[4] = q.mipmaps end
    t.format = q.format
    if t[5] ~= nil then t[5] = q.format end
end

_sb_Texture = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Texture(p[i-1], v[i])
        end
        return
    end
    _cp_Texture(p[0], v)
end

_sv_Texture2D = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Texture2D')
    o.id = _f(v, 'id', 1, 0)
    o.width = _f(v, 'width', 2, 0)
    o.height = _f(v, 'height', 3, 0)
    o.mipmaps = _f(v, 'mipmaps', 4, 0)
    o.format = _f(v, 'format', 5, 0)
    return o
end

_sp_Texture2D = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Texture2D[?]', n)
        for i = 1, n do o[i-1] = _sv_Texture2D(v[i]) end
        return o
    end
    local o = ffi.new('Texture2D[1]')
    o[0] = _sv_Texture2D(v)
    return o
end

_cp_Texture2D = function(q, t)
    t.id = q.id
    if t[1] ~= nil then t[1] = q.id end
    t.width = q.width
    if t[2] ~= nil then t[2] = q.width end
    t.height = q.height
    if t[3] ~= nil then t[3] = q.height end
    t.mipmaps = q.mipmaps
    if t[4] ~= nil then t[4] = q.mipmaps end
    t.format = q.format
    if t[5] ~= nil then t[5] = q.format end
end

_sb_Texture2D = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Texture2D(p[i-1], v[i])
        end
        return
    end
    _cp_Texture2D(p[0], v)
end

_sv_TextureCubemap = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('TextureCubemap')
    o.id = _f(v, 'id', 1, 0)
    o.width = _f(v, 'width', 2, 0)
    o.height = _f(v, 'height', 3, 0)
    o.mipmaps = _f(v, 'mipmaps', 4, 0)
    o.format = _f(v, 'format', 5, 0)
    return o
end

_sp_TextureCubemap = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('TextureCubemap[?]', n)
        for i = 1, n do o[i-1] = _sv_TextureCubemap(v[i]) end
        return o
    end
    local o = ffi.new('TextureCubemap[1]')
    o[0] = _sv_TextureCubemap(v)
    return o
end

_cp_TextureCubemap = function(q, t)
    t.id = q.id
    if t[1] ~= nil then t[1] = q.id end
    t.width = q.width
    if t[2] ~= nil then t[2] = q.width end
    t.height = q.height
    if t[3] ~= nil then t[3] = q.height end
    t.mipmaps = q.mipmaps
    if t[4] ~= nil then t[4] = q.mipmaps end
    t.format = q.format
    if t[5] ~= nil then t[5] = q.format end
end

_sb_TextureCubemap = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_TextureCubemap(p[i-1], v[i])
        end
        return
    end
    _cp_TextureCubemap(p[0], v)
end

_sv_Vector2 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Vector2')
    o.x = _f(v, 'x', 1, 0)
    o.y = _f(v, 'y', 2, 0)
    return o
end

_sp_Vector2 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Vector2[?]', n)
        for i = 1, n do o[i-1] = _sv_Vector2(v[i]) end
        return o
    end
    local o = ffi.new('Vector2[1]')
    o[0] = _sv_Vector2(v)
    return o
end

_cp_Vector2 = function(q, t)
    t.x = q.x
    if t[1] ~= nil then t[1] = q.x end
    t.y = q.y
    if t[2] ~= nil then t[2] = q.y end
end

_sb_Vector2 = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Vector2(p[i-1], v[i])
        end
        return
    end
    _cp_Vector2(p[0], v)
end

_sv_Vector3 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Vector3')
    o.x = _f(v, 'x', 1, 0)
    o.y = _f(v, 'y', 2, 0)
    o.z = _f(v, 'z', 3, 0)
    return o
end

_sp_Vector3 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Vector3[?]', n)
        for i = 1, n do o[i-1] = _sv_Vector3(v[i]) end
        return o
    end
    local o = ffi.new('Vector3[1]')
    o[0] = _sv_Vector3(v)
    return o
end

_cp_Vector3 = function(q, t)
    t.x = q.x
    if t[1] ~= nil then t[1] = q.x end
    t.y = q.y
    if t[2] ~= nil then t[2] = q.y end
    t.z = q.z
    if t[3] ~= nil then t[3] = q.z end
end

_sb_Vector3 = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Vector3(p[i-1], v[i])
        end
        return
    end
    _cp_Vector3(p[0], v)
end

_sv_Vector4 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Vector4')
    o.x = _f(v, 'x', 1, 0)
    o.y = _f(v, 'y', 2, 0)
    o.z = _f(v, 'z', 3, 0)
    o.w = _f(v, 'w', 4, 0)
    return o
end

_sp_Vector4 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Vector4[?]', n)
        for i = 1, n do o[i-1] = _sv_Vector4(v[i]) end
        return o
    end
    local o = ffi.new('Vector4[1]')
    o[0] = _sv_Vector4(v)
    return o
end

_cp_Vector4 = function(q, t)
    t.x = q.x
    if t[1] ~= nil then t[1] = q.x end
    t.y = q.y
    if t[2] ~= nil then t[2] = q.y end
    t.z = q.z
    if t[3] ~= nil then t[3] = q.z end
    t.w = q.w
    if t[4] ~= nil then t[4] = q.w end
end

_sb_Vector4 = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Vector4(p[i-1], v[i])
        end
        return
    end
    _cp_Vector4(p[0], v)
end

_sv_VrDeviceInfo = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('VrDeviceInfo')
    o.hResolution = _f(v, 'hResolution', 1, 0)
    o.vResolution = _f(v, 'vResolution', 2, 0)
    o.hScreenSize = _f(v, 'hScreenSize', 3, 0)
    o.vScreenSize = _f(v, 'vScreenSize', 4, 0)
    o.eyeToScreenDistance = _f(v, 'eyeToScreenDistance', 5, 0)
    o.lensSeparationDistance = _f(v, 'lensSeparationDistance', 6, 0)
    o.interpupillaryDistance = _f(v, 'interpupillaryDistance', 7, 0)
    do local a = v.lensDistortionValues; if type(a) == 'table' then for i = 1, 4 do o.lensDistortionValues[i-1] = a[i] or 0 end end end
    do local a = v.chromaAbCorrection; if type(a) == 'table' then for i = 1, 4 do o.chromaAbCorrection[i-1] = a[i] or 0 end end end
    return o
end

_sp_VrDeviceInfo = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('VrDeviceInfo[?]', n)
        for i = 1, n do o[i-1] = _sv_VrDeviceInfo(v[i]) end
        return o
    end
    local o = ffi.new('VrDeviceInfo[1]')
    o[0] = _sv_VrDeviceInfo(v)
    return o
end

_cp_VrDeviceInfo = function(q, t)
    t.hResolution = q.hResolution
    if t[1] ~= nil then t[1] = q.hResolution end
    t.vResolution = q.vResolution
    if t[2] ~= nil then t[2] = q.vResolution end
    t.hScreenSize = q.hScreenSize
    if t[3] ~= nil then t[3] = q.hScreenSize end
    t.vScreenSize = q.vScreenSize
    if t[4] ~= nil then t[4] = q.vScreenSize end
    t.eyeToScreenDistance = q.eyeToScreenDistance
    if t[5] ~= nil then t[5] = q.eyeToScreenDistance end
    t.lensSeparationDistance = q.lensSeparationDistance
    if t[6] ~= nil then t[6] = q.lensSeparationDistance end
    t.interpupillaryDistance = q.interpupillaryDistance
    if t[7] ~= nil then t[7] = q.interpupillaryDistance end
    if type(t.lensDistortionValues) == 'table' then for i = 1, 4 do t.lensDistortionValues[i] = q.lensDistortionValues[i-1] end end
    if type(t.chromaAbCorrection) == 'table' then for i = 1, 4 do t.chromaAbCorrection[i] = q.chromaAbCorrection[i-1] end end
end

_sb_VrDeviceInfo = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_VrDeviceInfo(p[i-1], v[i])
        end
        return
    end
    _cp_VrDeviceInfo(p[0], v)
end

_sv_VrStereoConfig = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('VrStereoConfig')
    do local a = v.projection; if type(a) == 'table' then for i = 1, 2 do if a[i] ~= nil then o.projection[i-1] = _sv_Matrix(a[i]) end end end end
    do local a = v.viewOffset; if type(a) == 'table' then for i = 1, 2 do if a[i] ~= nil then o.viewOffset[i-1] = _sv_Matrix(a[i]) end end end end
    do local a = v.leftLensCenter; if type(a) == 'table' then for i = 1, 2 do o.leftLensCenter[i-1] = a[i] or 0 end end end
    do local a = v.rightLensCenter; if type(a) == 'table' then for i = 1, 2 do o.rightLensCenter[i-1] = a[i] or 0 end end end
    do local a = v.leftScreenCenter; if type(a) == 'table' then for i = 1, 2 do o.leftScreenCenter[i-1] = a[i] or 0 end end end
    do local a = v.rightScreenCenter; if type(a) == 'table' then for i = 1, 2 do o.rightScreenCenter[i-1] = a[i] or 0 end end end
    do local a = v.scale; if type(a) == 'table' then for i = 1, 2 do o.scale[i-1] = a[i] or 0 end end end
    do local a = v.scaleIn; if type(a) == 'table' then for i = 1, 2 do o.scaleIn[i-1] = a[i] or 0 end end end
    return o
end

_sp_VrStereoConfig = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('VrStereoConfig[?]', n)
        for i = 1, n do o[i-1] = _sv_VrStereoConfig(v[i]) end
        return o
    end
    local o = ffi.new('VrStereoConfig[1]')
    o[0] = _sv_VrStereoConfig(v)
    return o
end

_cp_VrStereoConfig = function(q, t)
    if type(t.projection) == 'table' then for i = 1, 2 do if t.projection[i] ~= nil then _cp_Matrix(q.projection[i-1], t.projection[i]) end end end
    if type(t.viewOffset) == 'table' then for i = 1, 2 do if t.viewOffset[i] ~= nil then _cp_Matrix(q.viewOffset[i-1], t.viewOffset[i]) end end end
    if type(t.leftLensCenter) == 'table' then for i = 1, 2 do t.leftLensCenter[i] = q.leftLensCenter[i-1] end end
    if type(t.rightLensCenter) == 'table' then for i = 1, 2 do t.rightLensCenter[i] = q.rightLensCenter[i-1] end end
    if type(t.leftScreenCenter) == 'table' then for i = 1, 2 do t.leftScreenCenter[i] = q.leftScreenCenter[i-1] end end
    if type(t.rightScreenCenter) == 'table' then for i = 1, 2 do t.rightScreenCenter[i] = q.rightScreenCenter[i-1] end end
    if type(t.scale) == 'table' then for i = 1, 2 do t.scale[i] = q.scale[i-1] end end
    if type(t.scaleIn) == 'table' then for i = 1, 2 do t.scaleIn[i] = q.scaleIn[i-1] end end
end

_sb_VrStereoConfig = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_VrStereoConfig(p[i-1], v[i])
        end
        return
    end
    _cp_VrStereoConfig(p[0], v)
end

_sv_Wave = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Wave')
    o.frameCount = _f(v, 'frameCount', 1, 0)
    o.sampleRate = _f(v, 'sampleRate', 2, 0)
    o.sampleSize = _f(v, 'sampleSize', 3, 0)
    o.channels = _f(v, 'channels', 4, 0)
    if _isc(v.data) then o.data = v.data end
    return o
end

_sp_Wave = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Wave[?]', n)
        for i = 1, n do o[i-1] = _sv_Wave(v[i]) end
        return o
    end
    local o = ffi.new('Wave[1]')
    o[0] = _sv_Wave(v)
    return o
end

_cp_Wave = function(q, t)
    t.frameCount = q.frameCount
    if t[1] ~= nil then t[1] = q.frameCount end
    t.sampleRate = q.sampleRate
    if t[2] ~= nil then t[2] = q.sampleRate end
    t.sampleSize = q.sampleSize
    if t[3] ~= nil then t[3] = q.sampleSize end
    t.channels = q.channels
    if t[4] ~= nil then t[4] = q.channels end
end

_sb_Wave = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Wave(p[i-1], v[i])
        end
        return
    end
    _cp_Wave(p[0], v)
end

local function _p_float(v, out)
    if v == nil then
        if out then return ffi.new('float[1]') end
        return nil
    end
    if _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local n = #v
    if n > 1 then
        local o = ffi.new('float[?]', n)
        for i = 1, n do o[i-1] = v[i] end
        return o
    end
    local o = ffi.new('float[1]')
    o[0] = v[1] or 0
    return o
end

local function _b_float(p, v)
    if p == nil or type(v) ~= 'table' then return end
    local n = #v
    if n > 1 then
        for i = 1, n do v[i] = tonumber(p[i-1]) end
    else
        v[1] = tonumber(p[0])
    end
end

local function _p_int(v, out)
    if v == nil then
        if out then return ffi.new('int[1]') end
        return nil
    end
    if _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local n = #v
    if n > 1 then
        local o = ffi.new('int[?]', n)
        for i = 1, n do o[i-1] = v[i] end
        return o
    end
    local o = ffi.new('int[1]')
    o[0] = v[1] or 0
    return o
end

local function _b_int(p, v)
    if p == nil or type(v) ~= 'table' then return end
    local n = #v
    if n > 1 then
        for i = 1, n do v[i] = tonumber(p[i-1]) end
    else
        v[1] = tonumber(p[0])
    end
end

-- ========================================================
-- Binding functions (explicit table fields)
-- ========================================================

-- LoadFileText: owned char* -> Lua string
rawset(raylib, 'LoadFileText', function(path)
    local p = ffi.C.LoadFileText(path)
    if p == nil or p == ffi.NULL then return nil end
    local s = ffi.string(p)
    ffi.C.UnloadFileText(p)
    return s
end)

-- LoadFileData: owned buffer -> Lua string (+ size)
rawset(raylib, 'LoadFileData', function(path)
    local size = ffi.new('int[1]', 0)
    local p = ffi.C.LoadFileData(path, size)
    if p == nil or p == ffi.NULL then return nil, 0 end
    local n = tonumber(size[0]) or 0
    local s = (n > 0) and ffi.string(p, n) or ''
    ffi.C.UnloadFileData(p)
    return s, n
end)

-- TextFormat: printf-style varargs with automatic casts
rawset(raylib, 'TextFormat', function(fmt, ...)
    return _cstr(ffi.C.TextFormat(fmt, _varargs(fmt, ...)))
end)

-- TraceLog: printf-style varargs with automatic casts
rawset(raylib, 'TraceLog', function(level, fmt, ...)
    ffi.C.TraceLog(level, fmt, _varargs(fmt, ...))
end)

rawset(raylib, 'InitWindow', function(a1, a2, a3)
    ffi.C.InitWindow(a1, a2, a3)
end)

rawset(raylib, 'CloseWindow', function()
    ffi.C.CloseWindow()
end)

rawset(raylib, 'WindowShouldClose', function()
    return ffi.C.WindowShouldClose()
end)

rawset(raylib, 'IsWindowReady', function()
    return ffi.C.IsWindowReady()
end)

rawset(raylib, 'IsWindowFullscreen', function()
    return ffi.C.IsWindowFullscreen()
end)

rawset(raylib, 'IsWindowHidden', function()
    return ffi.C.IsWindowHidden()
end)

rawset(raylib, 'IsWindowMinimized', function()
    return ffi.C.IsWindowMinimized()
end)

rawset(raylib, 'IsWindowMaximized', function()
    return ffi.C.IsWindowMaximized()
end)

rawset(raylib, 'IsWindowFocused', function()
    return ffi.C.IsWindowFocused()
end)

rawset(raylib, 'IsWindowResized', function()
    return ffi.C.IsWindowResized()
end)

rawset(raylib, 'IsWindowState', function(a1)
    return ffi.C.IsWindowState(a1)
end)

rawset(raylib, 'SetWindowState', function(a1)
    ffi.C.SetWindowState(a1)
end)

rawset(raylib, 'ClearWindowState', function(a1)
    ffi.C.ClearWindowState(a1)
end)

rawset(raylib, 'ToggleFullscreen', function()
    ffi.C.ToggleFullscreen()
end)

rawset(raylib, 'ToggleBorderlessWindowed', function()
    ffi.C.ToggleBorderlessWindowed()
end)

rawset(raylib, 'MaximizeWindow', function()
    ffi.C.MaximizeWindow()
end)

rawset(raylib, 'MinimizeWindow', function()
    ffi.C.MinimizeWindow()
end)

rawset(raylib, 'RestoreWindow', function()
    ffi.C.RestoreWindow()
end)

rawset(raylib, 'SetWindowIcon', function(a1)
    local _a1 = _sv_Image(a1)
    ffi.C.SetWindowIcon(_a1)
end)

rawset(raylib, 'SetWindowIcons', function(a1, a2)
    local _a1 = _sp_Image(a1)
    ffi.C.SetWindowIcons(_a1, a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'SetWindowTitle', function(a1)
    ffi.C.SetWindowTitle(a1)
end)

rawset(raylib, 'SetWindowPosition', function(a1, a2)
    ffi.C.SetWindowPosition(a1, a2)
end)

rawset(raylib, 'SetWindowMonitor', function(a1)
    ffi.C.SetWindowMonitor(a1)
end)

rawset(raylib, 'SetWindowMinSize', function(a1, a2)
    ffi.C.SetWindowMinSize(a1, a2)
end)

rawset(raylib, 'SetWindowMaxSize', function(a1, a2)
    ffi.C.SetWindowMaxSize(a1, a2)
end)

rawset(raylib, 'SetWindowSize', function(a1, a2)
    ffi.C.SetWindowSize(a1, a2)
end)

rawset(raylib, 'SetWindowOpacity', function(a1)
    ffi.C.SetWindowOpacity(a1)
end)

rawset(raylib, 'SetWindowFocused', function()
    ffi.C.SetWindowFocused()
end)

rawset(raylib, 'GetWindowHandle', function()
    return ffi.C.GetWindowHandle()
end)

rawset(raylib, 'GetScreenWidth', function()
    return ffi.C.GetScreenWidth()
end)

rawset(raylib, 'GetScreenHeight', function()
    return ffi.C.GetScreenHeight()
end)

rawset(raylib, 'GetRenderWidth', function()
    return ffi.C.GetRenderWidth()
end)

rawset(raylib, 'GetRenderHeight', function()
    return ffi.C.GetRenderHeight()
end)

rawset(raylib, 'GetMonitorCount', function()
    return ffi.C.GetMonitorCount()
end)

rawset(raylib, 'GetCurrentMonitor', function()
    return ffi.C.GetCurrentMonitor()
end)

rawset(raylib, 'GetMonitorPosition', function(a1)
    return ffi.C.GetMonitorPosition(a1)
end)

rawset(raylib, 'GetMonitorWidth', function(a1)
    return ffi.C.GetMonitorWidth(a1)
end)

rawset(raylib, 'GetMonitorHeight', function(a1)
    return ffi.C.GetMonitorHeight(a1)
end)

rawset(raylib, 'GetMonitorPhysicalWidth', function(a1)
    return ffi.C.GetMonitorPhysicalWidth(a1)
end)

rawset(raylib, 'GetMonitorPhysicalHeight', function(a1)
    return ffi.C.GetMonitorPhysicalHeight(a1)
end)

rawset(raylib, 'GetMonitorRefreshRate', function(a1)
    return ffi.C.GetMonitorRefreshRate(a1)
end)

rawset(raylib, 'GetWindowPosition', function()
    return ffi.C.GetWindowPosition()
end)

rawset(raylib, 'GetWindowScaleDPI', function()
    return ffi.C.GetWindowScaleDPI()
end)

rawset(raylib, 'GetMonitorName', function(a1)
    return _cstr(ffi.C.GetMonitorName(a1))
end)

rawset(raylib, 'SetClipboardText', function(a1)
    ffi.C.SetClipboardText(a1)
end)

rawset(raylib, 'GetClipboardText', function()
    return _cstr(ffi.C.GetClipboardText())
end)

rawset(raylib, 'SetClipboardImage', function(a1)
    local _a1 = _sv_Image(a1)
    return ffi.C.SetClipboardImage(_a1)
end)

rawset(raylib, 'GetClipboardImage', function()
    return ffi.C.GetClipboardImage()
end)

rawset(raylib, 'EnableEventWaiting', function()
    ffi.C.EnableEventWaiting()
end)

rawset(raylib, 'DisableEventWaiting', function()
    ffi.C.DisableEventWaiting()
end)

rawset(raylib, 'ShowCursor', function()
    ffi.C.ShowCursor()
end)

rawset(raylib, 'HideCursor', function()
    ffi.C.HideCursor()
end)

rawset(raylib, 'IsCursorHidden', function()
    return ffi.C.IsCursorHidden()
end)

rawset(raylib, 'EnableCursor', function()
    ffi.C.EnableCursor()
end)

rawset(raylib, 'DisableCursor', function()
    ffi.C.DisableCursor()
end)

rawset(raylib, 'IsCursorOnScreen', function()
    return ffi.C.IsCursorOnScreen()
end)

rawset(raylib, 'ClearBackground', function(a1)
    local _a1 = _sv_Color(a1)
    ffi.C.ClearBackground(_a1)
end)

rawset(raylib, 'BeginDrawing', function()
    ffi.C.BeginDrawing()
end)

rawset(raylib, 'EndDrawing', function()
    ffi.C.EndDrawing()
end)

rawset(raylib, 'BeginMode2D', function(a1)
    local _a1 = _sv_Camera2D(a1)
    ffi.C.BeginMode2D(_a1)
end)

rawset(raylib, 'EndMode2D', function()
    ffi.C.EndMode2D()
end)

rawset(raylib, 'BeginMode3D', function(a1)
    local _a1 = _sv_Camera3D(a1)
    ffi.C.BeginMode3D(_a1)
end)

rawset(raylib, 'EndMode3D', function()
    ffi.C.EndMode3D()
end)

rawset(raylib, 'BeginTextureMode', function(a1)
    local _a1 = _sv_RenderTexture2D(a1)
    ffi.C.BeginTextureMode(_a1)
end)

rawset(raylib, 'EndTextureMode', function()
    ffi.C.EndTextureMode()
end)

rawset(raylib, 'BeginShaderMode', function(a1)
    local _a1 = _sv_Shader(a1)
    ffi.C.BeginShaderMode(_a1)
end)

rawset(raylib, 'EndShaderMode', function()
    ffi.C.EndShaderMode()
end)

rawset(raylib, 'BeginBlendMode', function(a1)
    ffi.C.BeginBlendMode(a1)
end)

rawset(raylib, 'EndBlendMode', function()
    ffi.C.EndBlendMode()
end)

rawset(raylib, 'BeginScissorMode', function(a1, a2, a3, a4)
    ffi.C.BeginScissorMode(a1, a2, a3, a4)
end)

rawset(raylib, 'EndScissorMode', function()
    ffi.C.EndScissorMode()
end)

rawset(raylib, 'BeginVrStereoMode', function(a1)
    local _a1 = _sv_VrStereoConfig(a1)
    ffi.C.BeginVrStereoMode(_a1)
end)

rawset(raylib, 'EndVrStereoMode', function()
    ffi.C.EndVrStereoMode()
end)

rawset(raylib, 'LoadVrStereoConfig', function(a1)
    local _a1 = _sv_VrDeviceInfo(a1)
    return ffi.C.LoadVrStereoConfig(_a1)
end)

rawset(raylib, 'UnloadVrStereoConfig', function(a1)
    local _a1 = _sv_VrStereoConfig(a1)
    ffi.C.UnloadVrStereoConfig(_a1)
end)

rawset(raylib, 'LoadShader', function(a1, a2)
    return ffi.C.LoadShader(a1, a2)
end)

rawset(raylib, 'LoadShaderFromMemory', function(a1, a2)
    return ffi.C.LoadShaderFromMemory(a1, a2)
end)

rawset(raylib, 'IsShaderValid', function(a1)
    local _a1 = _sv_Shader(a1)
    return ffi.C.IsShaderValid(_a1)
end)

rawset(raylib, 'GetShaderLocation', function(a1, a2)
    local _a1 = _sv_Shader(a1)
    return ffi.C.GetShaderLocation(_a1, a2)
end)

rawset(raylib, 'GetShaderLocationAttrib', function(a1, a2)
    local _a1 = _sv_Shader(a1)
    return ffi.C.GetShaderLocationAttrib(_a1, a2)
end)

rawset(raylib, 'SetShaderValue', function(a1, a2, a3, a4)
    local _a1 = _sv_Shader(a1)
    local _a3 = _pvoid(a3)
    ffi.C.SetShaderValue(_a1, a2, _a3, a4)
end)

rawset(raylib, 'SetShaderValueV', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Shader(a1)
    local _a3 = _pvoid(a3)
    ffi.C.SetShaderValueV(_a1, a2, _a3, a4, a5)
end)

rawset(raylib, 'SetShaderValueMatrix', function(a1, a2, a3)
    local _a1 = _sv_Shader(a1)
    local _a3 = _sv_Matrix(a3)
    ffi.C.SetShaderValueMatrix(_a1, a2, _a3)
end)

rawset(raylib, 'SetShaderValueTexture', function(a1, a2, a3)
    local _a1 = _sv_Shader(a1)
    local _a3 = _sv_Texture2D(a3)
    ffi.C.SetShaderValueTexture(_a1, a2, _a3)
end)

rawset(raylib, 'UnloadShader', function(a1)
    local _a1 = _sv_Shader(a1)
    ffi.C.UnloadShader(_a1)
end)

rawset(raylib, 'GetScreenToWorldRay', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Camera(a2)
    return ffi.C.GetScreenToWorldRay(_a1, _a2)
end)

rawset(raylib, 'GetScreenToWorldRayEx', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Camera(a2)
    return ffi.C.GetScreenToWorldRayEx(_a1, _a2, a3, a4)
end)

rawset(raylib, 'GetWorldToScreen', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Camera(a2)
    return ffi.C.GetWorldToScreen(_a1, _a2)
end)

rawset(raylib, 'GetWorldToScreenEx', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Camera(a2)
    return ffi.C.GetWorldToScreenEx(_a1, _a2, a3, a4)
end)

rawset(raylib, 'GetWorldToScreen2D', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Camera2D(a2)
    return ffi.C.GetWorldToScreen2D(_a1, _a2)
end)

rawset(raylib, 'GetScreenToWorld2D', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Camera2D(a2)
    return ffi.C.GetScreenToWorld2D(_a1, _a2)
end)

rawset(raylib, 'GetCameraMatrix', function(a1)
    local _a1 = _sv_Camera(a1)
    return ffi.C.GetCameraMatrix(_a1)
end)

rawset(raylib, 'GetCameraMatrix2D', function(a1)
    local _a1 = _sv_Camera2D(a1)
    return ffi.C.GetCameraMatrix2D(_a1)
end)

rawset(raylib, 'SetTargetFPS', function(a1)
    ffi.C.SetTargetFPS(a1)
end)

rawset(raylib, 'GetFrameTime', function()
    return ffi.C.GetFrameTime()
end)

rawset(raylib, 'GetTime', function()
    return ffi.C.GetTime()
end)

rawset(raylib, 'GetFPS', function()
    return ffi.C.GetFPS()
end)

rawset(raylib, 'SwapScreenBuffer', function()
    ffi.C.SwapScreenBuffer()
end)

rawset(raylib, 'PollInputEvents', function()
    ffi.C.PollInputEvents()
end)

rawset(raylib, 'WaitTime', function(a1)
    ffi.C.WaitTime(a1)
end)

rawset(raylib, 'SetRandomSeed', function(a1)
    ffi.C.SetRandomSeed(a1)
end)

rawset(raylib, 'GetRandomValue', function(a1, a2)
    return ffi.C.GetRandomValue(a1, a2)
end)

rawset(raylib, 'LoadRandomSequence', function(a1, a2, a3)
    return ffi.C.LoadRandomSequence(a1, a2, a3)
end)

rawset(raylib, 'UnloadRandomSequence', function(a1)
    local _a1 = _p_int(a1, true)
    ffi.C.UnloadRandomSequence(_a1)
    _b_int(_a1, a1)
end)

rawset(raylib, 'TakeScreenshot', function(a1)
    ffi.C.TakeScreenshot(a1)
end)

rawset(raylib, 'SetConfigFlags', function(a1)
    ffi.C.SetConfigFlags(a1)
end)

rawset(raylib, 'OpenURL', function(a1)
    ffi.C.OpenURL(a1)
end)

rawset(raylib, 'SetTraceLogLevel', function(a1)
    ffi.C.SetTraceLogLevel(a1)
end)

rawset(raylib, 'SetTraceLogCallback', function(a1)
    local _a1 = _cb('TraceLogCallback', a1)
    ffi.C.SetTraceLogCallback(_a1)
end)

rawset(raylib, 'MemAlloc', function(a1)
    return ffi.C.MemAlloc(a1)
end)

rawset(raylib, 'MemRealloc', function(a1, a2)
    local _a1 = _pvoid(a1)
    local _r = ffi.C.MemRealloc(_a1, a2)
    _bvoid(_a1, a1)
    return _r
end)

rawset(raylib, 'MemFree', function(a1)
    local _a1 = _pvoid(a1)
    ffi.C.MemFree(_a1)
    _bvoid(_a1, a1)
end)

rawset(raylib, 'UnloadFileData', function(a1)
    local _a1 = _pbytes(a1)
    ffi.C.UnloadFileData(_a1)
    _bbytes(_a1, a1)
end)

rawset(raylib, 'SaveFileData', function(a1, a2, a3)
    local _a2 = _pvoid(a2)
    return ffi.C.SaveFileData(a1, _a2, a3)
end)

rawset(raylib, 'ExportDataAsCode', function(a1, a2, a3)
    local _a1 = _pbytes(a1)
    return ffi.C.ExportDataAsCode(_a1, a2, a3)
end)

rawset(raylib, 'UnloadFileText', function(a1)
    local _a1 = _pchar(a1, nil)
    local _o1 = (type(a1) ~= 'cdata')
    ffi.C.UnloadFileText(_a1)
    local _x_a1 = _o1 and _cstr(_a1) or nil
    return _x_a1
end)

rawset(raylib, 'SaveFileText', function(a1, a2)
    return ffi.C.SaveFileText(a1, a2)
end)

rawset(raylib, 'SetLoadFileDataCallback', function(a1)
    local _a1 = _cb('LoadFileDataCallback', a1)
    ffi.C.SetLoadFileDataCallback(_a1)
end)

rawset(raylib, 'SetSaveFileDataCallback', function(a1)
    local _a1 = _cb('SaveFileDataCallback', a1)
    ffi.C.SetSaveFileDataCallback(_a1)
end)

rawset(raylib, 'SetLoadFileTextCallback', function(a1)
    local _a1 = _cb('LoadFileTextCallback', a1)
    ffi.C.SetLoadFileTextCallback(_a1)
end)

rawset(raylib, 'SetSaveFileTextCallback', function(a1)
    local _a1 = _cb('SaveFileTextCallback', a1)
    ffi.C.SetSaveFileTextCallback(_a1)
end)

rawset(raylib, 'FileRename', function(a1, a2)
    return ffi.C.FileRename(a1, a2)
end)

rawset(raylib, 'FileRemove', function(a1)
    return ffi.C.FileRemove(a1)
end)

rawset(raylib, 'FileCopy', function(a1, a2)
    return ffi.C.FileCopy(a1, a2)
end)

rawset(raylib, 'FileMove', function(a1, a2)
    return ffi.C.FileMove(a1, a2)
end)

rawset(raylib, 'FileTextReplace', function(a1, a2, a3)
    return ffi.C.FileTextReplace(a1, a2, a3)
end)

rawset(raylib, 'FileTextFindIndex', function(a1, a2)
    return ffi.C.FileTextFindIndex(a1, a2)
end)

rawset(raylib, 'FileExists', function(a1)
    return ffi.C.FileExists(a1)
end)

rawset(raylib, 'DirectoryExists', function(a1)
    return ffi.C.DirectoryExists(a1)
end)

rawset(raylib, 'IsFileExtension', function(a1, a2)
    return ffi.C.IsFileExtension(a1, a2)
end)

rawset(raylib, 'IsFileHidden', function(a1)
    return ffi.C.IsFileHidden(a1)
end)

rawset(raylib, 'GetFileLength', function(a1)
    return ffi.C.GetFileLength(a1)
end)

rawset(raylib, 'GetFileModTime', function(a1)
    return tonumber(ffi.C.GetFileModTime(a1))
end)

rawset(raylib, 'GetFileExtension', function(a1)
    return _cstr(ffi.C.GetFileExtension(a1))
end)

rawset(raylib, 'GetFileName', function(a1)
    return _cstr(ffi.C.GetFileName(a1))
end)

rawset(raylib, 'GetFileNameWithoutExt', function(a1)
    return _cstr(ffi.C.GetFileNameWithoutExt(a1))
end)

rawset(raylib, 'GetDirectoryPath', function(a1)
    return _cstr(ffi.C.GetDirectoryPath(a1))
end)

rawset(raylib, 'GetPrevDirectoryPath', function(a1)
    return _cstr(ffi.C.GetPrevDirectoryPath(a1))
end)

rawset(raylib, 'GetWorkingDirectory', function()
    return _cstr(ffi.C.GetWorkingDirectory())
end)

rawset(raylib, 'GetApplicationDirectory', function()
    return _cstr(ffi.C.GetApplicationDirectory())
end)

rawset(raylib, 'MakeDirectory', function(a1)
    return ffi.C.MakeDirectory(a1)
end)

rawset(raylib, 'ChangeDirectory', function(a1)
    return ffi.C.ChangeDirectory(a1)
end)

rawset(raylib, 'IsPathFile', function(a1)
    return ffi.C.IsPathFile(a1)
end)

rawset(raylib, 'IsPathDirectory', function(a1)
    return ffi.C.IsPathDirectory(a1)
end)

rawset(raylib, 'IsPathAbsolute', function(a1)
    return ffi.C.IsPathAbsolute(a1)
end)

rawset(raylib, 'IsFileNameValid', function(a1)
    return ffi.C.IsFileNameValid(a1)
end)

rawset(raylib, 'LoadDirectoryFiles', function(a1)
    return ffi.C.LoadDirectoryFiles(a1)
end)

rawset(raylib, 'LoadDirectoryFilesEx', function(a1, a2, a3)
    return ffi.C.LoadDirectoryFilesEx(a1, a2, a3)
end)

rawset(raylib, 'UnloadDirectoryFiles', function(a1)
    local _a1 = _sv_FilePathList(a1)
    ffi.C.UnloadDirectoryFiles(_a1)
end)

rawset(raylib, 'IsFileDropped', function()
    return ffi.C.IsFileDropped()
end)

rawset(raylib, 'LoadDroppedFiles', function()
    return ffi.C.LoadDroppedFiles()
end)

rawset(raylib, 'UnloadDroppedFiles', function(a1)
    local _a1 = _sv_FilePathList(a1)
    ffi.C.UnloadDroppedFiles(_a1)
end)

rawset(raylib, 'GetDirectoryFileCount', function(a1)
    return ffi.C.GetDirectoryFileCount(a1)
end)

rawset(raylib, 'GetDirectoryFileCountEx', function(a1, a2, a3)
    return ffi.C.GetDirectoryFileCountEx(a1, a2, a3)
end)

rawset(raylib, 'CompressData', function(a1, a2, a3)
    local _a1 = _pbytes(a1)
    local _a3 = _p_int(a3, true)
    local _r = ffi.C.CompressData(_a1, a2, _a3)
    _b_int(_a3, a3)
    return _r
end)

rawset(raylib, 'DecompressData', function(a1, a2, a3)
    local _a1 = _pbytes(a1)
    local _a3 = _p_int(a3, true)
    local _r = ffi.C.DecompressData(_a1, a2, _a3)
    _b_int(_a3, a3)
    return _r
end)

rawset(raylib, 'EncodeDataBase64', function(a1, a2, a3)
    local _a1 = _pbytes(a1)
    local _a3 = _p_int(a3, true)
    local _p = ffi.C.EncodeDataBase64(_a1, a2, _a3)
    _b_int(_a3, a3)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'DecodeDataBase64', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.DecodeDataBase64(a1, _a2)
    _b_int(_a2, a2)
    return _r
end)

rawset(raylib, 'ComputeCRC32', function(a1, a2)
    local _a1 = _pbytes(a1)
    return ffi.C.ComputeCRC32(_a1, a2)
end)

rawset(raylib, 'ComputeMD5', function(a1, a2)
    local _a1 = _pbytes(a1)
    return ffi.C.ComputeMD5(_a1, a2)
end)

rawset(raylib, 'ComputeSHA1', function(a1, a2)
    local _a1 = _pbytes(a1)
    return ffi.C.ComputeSHA1(_a1, a2)
end)

rawset(raylib, 'ComputeSHA256', function(a1, a2)
    local _a1 = _pbytes(a1)
    return ffi.C.ComputeSHA256(_a1, a2)
end)

rawset(raylib, 'LoadAutomationEventList', function(a1)
    return ffi.C.LoadAutomationEventList(a1)
end)

rawset(raylib, 'UnloadAutomationEventList', function(a1)
    local _a1 = _sv_AutomationEventList(a1)
    ffi.C.UnloadAutomationEventList(_a1)
end)

rawset(raylib, 'ExportAutomationEventList', function(a1, a2)
    local _a1 = _sv_AutomationEventList(a1)
    return ffi.C.ExportAutomationEventList(_a1, a2)
end)

rawset(raylib, 'SetAutomationEventList', function(a1)
    local _a1 = _sp_AutomationEventList(a1)
    ffi.C.SetAutomationEventList(_a1)
    _sb_AutomationEventList(_a1, a1)
end)

rawset(raylib, 'SetAutomationEventBaseFrame', function(a1)
    ffi.C.SetAutomationEventBaseFrame(a1)
end)

rawset(raylib, 'StartAutomationEventRecording', function()
    ffi.C.StartAutomationEventRecording()
end)

rawset(raylib, 'StopAutomationEventRecording', function()
    ffi.C.StopAutomationEventRecording()
end)

rawset(raylib, 'PlayAutomationEvent', function(a1)
    local _a1 = _sv_AutomationEvent(a1)
    ffi.C.PlayAutomationEvent(_a1)
end)

rawset(raylib, 'IsKeyPressed', function(a1)
    return ffi.C.IsKeyPressed(a1)
end)

rawset(raylib, 'IsKeyPressedRepeat', function(a1)
    return ffi.C.IsKeyPressedRepeat(a1)
end)

rawset(raylib, 'IsKeyDown', function(a1)
    return ffi.C.IsKeyDown(a1)
end)

rawset(raylib, 'IsKeyReleased', function(a1)
    return ffi.C.IsKeyReleased(a1)
end)

rawset(raylib, 'IsKeyUp', function(a1)
    return ffi.C.IsKeyUp(a1)
end)

rawset(raylib, 'GetKeyPressed', function()
    return ffi.C.GetKeyPressed()
end)

rawset(raylib, 'GetCharPressed', function()
    return ffi.C.GetCharPressed()
end)

rawset(raylib, 'GetKeyName', function(a1)
    return _cstr(ffi.C.GetKeyName(a1))
end)

rawset(raylib, 'SetExitKey', function(a1)
    ffi.C.SetExitKey(a1)
end)

rawset(raylib, 'IsGamepadAvailable', function(a1)
    return ffi.C.IsGamepadAvailable(a1)
end)

rawset(raylib, 'GetGamepadName', function(a1)
    return _cstr(ffi.C.GetGamepadName(a1))
end)

rawset(raylib, 'IsGamepadButtonPressed', function(a1, a2)
    return ffi.C.IsGamepadButtonPressed(a1, a2)
end)

rawset(raylib, 'IsGamepadButtonDown', function(a1, a2)
    return ffi.C.IsGamepadButtonDown(a1, a2)
end)

rawset(raylib, 'IsGamepadButtonReleased', function(a1, a2)
    return ffi.C.IsGamepadButtonReleased(a1, a2)
end)

rawset(raylib, 'IsGamepadButtonUp', function(a1, a2)
    return ffi.C.IsGamepadButtonUp(a1, a2)
end)

rawset(raylib, 'GetGamepadButtonPressed', function()
    return ffi.C.GetGamepadButtonPressed()
end)

rawset(raylib, 'GetGamepadAxisCount', function(a1)
    return ffi.C.GetGamepadAxisCount(a1)
end)

rawset(raylib, 'GetGamepadAxisMovement', function(a1, a2)
    return ffi.C.GetGamepadAxisMovement(a1, a2)
end)

rawset(raylib, 'SetGamepadMappings', function(a1)
    return ffi.C.SetGamepadMappings(a1)
end)

rawset(raylib, 'SetGamepadVibration', function(a1, a2, a3, a4)
    ffi.C.SetGamepadVibration(a1, a2, a3, a4)
end)

rawset(raylib, 'IsMouseButtonPressed', function(a1)
    return ffi.C.IsMouseButtonPressed(a1)
end)

rawset(raylib, 'IsMouseButtonDown', function(a1)
    return ffi.C.IsMouseButtonDown(a1)
end)

rawset(raylib, 'IsMouseButtonReleased', function(a1)
    return ffi.C.IsMouseButtonReleased(a1)
end)

rawset(raylib, 'IsMouseButtonUp', function(a1)
    return ffi.C.IsMouseButtonUp(a1)
end)

rawset(raylib, 'GetMouseX', function()
    return ffi.C.GetMouseX()
end)

rawset(raylib, 'GetMouseY', function()
    return ffi.C.GetMouseY()
end)

rawset(raylib, 'GetMousePosition', function()
    return ffi.C.GetMousePosition()
end)

rawset(raylib, 'GetMouseDelta', function()
    return ffi.C.GetMouseDelta()
end)

rawset(raylib, 'SetMousePosition', function(a1, a2)
    ffi.C.SetMousePosition(a1, a2)
end)

rawset(raylib, 'SetMouseOffset', function(a1, a2)
    ffi.C.SetMouseOffset(a1, a2)
end)

rawset(raylib, 'SetMouseScale', function(a1, a2)
    ffi.C.SetMouseScale(a1, a2)
end)

rawset(raylib, 'GetMouseWheelMove', function()
    return ffi.C.GetMouseWheelMove()
end)

rawset(raylib, 'GetMouseWheelMoveV', function()
    return ffi.C.GetMouseWheelMoveV()
end)

rawset(raylib, 'SetMouseCursor', function(a1)
    ffi.C.SetMouseCursor(a1)
end)

rawset(raylib, 'GetTouchX', function()
    return ffi.C.GetTouchX()
end)

rawset(raylib, 'GetTouchY', function()
    return ffi.C.GetTouchY()
end)

rawset(raylib, 'GetTouchPosition', function(a1)
    return ffi.C.GetTouchPosition(a1)
end)

rawset(raylib, 'GetTouchPointId', function(a1)
    return ffi.C.GetTouchPointId(a1)
end)

rawset(raylib, 'GetTouchPointCount', function()
    return ffi.C.GetTouchPointCount()
end)

rawset(raylib, 'SetGesturesEnabled', function(a1)
    ffi.C.SetGesturesEnabled(a1)
end)

rawset(raylib, 'IsGestureDetected', function(a1)
    return ffi.C.IsGestureDetected(a1)
end)

rawset(raylib, 'GetGestureDetected', function()
    return ffi.C.GetGestureDetected()
end)

rawset(raylib, 'GetGestureHoldDuration', function()
    return ffi.C.GetGestureHoldDuration()
end)

rawset(raylib, 'GetGestureDragVector', function()
    return ffi.C.GetGestureDragVector()
end)

rawset(raylib, 'GetGestureDragAngle', function()
    return ffi.C.GetGestureDragAngle()
end)

rawset(raylib, 'GetGesturePinchVector', function()
    return ffi.C.GetGesturePinchVector()
end)

rawset(raylib, 'GetGesturePinchAngle', function()
    return ffi.C.GetGesturePinchAngle()
end)

rawset(raylib, 'UpdateCamera', function(a1, a2)
    local _a1 = _sp_Camera(a1)
    ffi.C.UpdateCamera(_a1, a2)
    _sb_Camera(_a1, a1)
end)

rawset(raylib, 'UpdateCameraPro', function(a1, a2, a3, a4)
    local _a1 = _sp_Camera(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    ffi.C.UpdateCameraPro(_a1, _a2, _a3, a4)
    _sb_Camera(_a1, a1)
end)

rawset(raylib, 'SetShapesTexture', function(a1, a2)
    local _a1 = _sv_Texture2D(a1)
    local _a2 = _sv_Rectangle(a2)
    ffi.C.SetShapesTexture(_a1, _a2)
end)

rawset(raylib, 'GetShapesTexture', function()
    return ffi.C.GetShapesTexture()
end)

rawset(raylib, 'GetShapesTextureRectangle', function()
    return ffi.C.GetShapesTextureRectangle()
end)

rawset(raylib, 'DrawPixel', function(a1, a2, a3)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawPixel(a1, a2, _a3)
end)

rawset(raylib, 'DrawPixelV', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.DrawPixelV(_a1, _a2)
end)

rawset(raylib, 'DrawLine', function(a1, a2, a3, a4, a5)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawLine(a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawLineV', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawLineV(_a1, _a2, _a3)
end)

rawset(raylib, 'DrawLineEx', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawLineEx(_a1, _a2, a3, _a4)
end)

rawset(raylib, 'DrawLineStrip', function(a1, a2, a3)
    local _a1 = _sp_Vector2(a1)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawLineStrip(_a1, a2, _a3)
end)

rawset(raylib, 'DrawLineBezier', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawLineBezier(_a1, _a2, a3, _a4)
end)

rawset(raylib, 'DrawLineDashed', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawLineDashed(_a1, _a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawTriangle', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawTriangle(_a1, _a2, _a3, _a4)
end)

rawset(raylib, 'DrawTriangleGradient', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Color(a4)
    local _a5 = _sv_Color(a5)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawTriangleGradient(_a1, _a2, _a3, _a4, _a5, _a6)
end)

rawset(raylib, 'DrawTriangleLines', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawTriangleLines(_a1, _a2, _a3, _a4)
end)

rawset(raylib, 'DrawTriangleLinesEx', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawTriangleLinesEx(_a1, _a2, _a3, a4, _a5)
end)

rawset(raylib, 'DrawTriangleFan', function(a1, a2, a3)
    local _a1 = _sp_Vector2(a1)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawTriangleFan(_a1, a2, _a3)
end)

rawset(raylib, 'DrawTriangleStrip', function(a1, a2, a3)
    local _a1 = _sp_Vector2(a1)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawTriangleStrip(_a1, a2, _a3)
end)

rawset(raylib, 'DrawRectangle', function(a1, a2, a3, a4, a5)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawRectangle(a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawRectangleV', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawRectangleV(_a1, _a2, _a3)
end)

rawset(raylib, 'DrawRectangleRec', function(a1, a2)
    local _a1 = _sv_Rectangle(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.DrawRectangleRec(_a1, _a2)
end)

rawset(raylib, 'DrawRectanglePro', function(a1, a2, a3, a4)
    local _a1 = _sv_Rectangle(a1)
    local _a2 = _sv_Vector2(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawRectanglePro(_a1, _a2, a3, _a4)
end)

rawset(raylib, 'DrawRectangleGradientV', function(a1, a2, a3, a4, a5, a6)
    local _a5 = _sv_Color(a5)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawRectangleGradientV(a1, a2, a3, a4, _a5, _a6)
end)

rawset(raylib, 'DrawRectangleGradientH', function(a1, a2, a3, a4, a5, a6)
    local _a5 = _sv_Color(a5)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawRectangleGradientH(a1, a2, a3, a4, _a5, _a6)
end)

rawset(raylib, 'DrawRectangleGradientEx', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Rectangle(a1)
    local _a2 = _sv_Color(a2)
    local _a3 = _sv_Color(a3)
    local _a4 = _sv_Color(a4)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawRectangleGradientEx(_a1, _a2, _a3, _a4, _a5)
end)

rawset(raylib, 'DrawRectangleLines', function(a1, a2, a3, a4, a5)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawRectangleLines(a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawRectangleLinesEx', function(a1, a2, a3)
    local _a1 = _sv_Rectangle(a1)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawRectangleLinesEx(_a1, a2, _a3)
end)

rawset(raylib, 'DrawRectangleRounded', function(a1, a2, a3, a4)
    local _a1 = _sv_Rectangle(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawRectangleRounded(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawRectangleRoundedLines', function(a1, a2, a3, a4)
    local _a1 = _sv_Rectangle(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawRectangleRoundedLines(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawRectangleRoundedLinesEx', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Rectangle(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawRectangleRoundedLinesEx(_a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawPoly', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawPoly(_a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawPolyLines', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawPolyLines(_a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawPolyLinesEx', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector2(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawPolyLinesEx(_a1, a2, a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawCircle', function(a1, a2, a3, a4)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawCircle(a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawCircleV', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawCircleV(_a1, a2, _a3)
end)

rawset(raylib, 'DrawCircleGradient', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a3 = _sv_Color(a3)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawCircleGradient(_a1, a2, _a3, _a4)
end)

rawset(raylib, 'DrawCircleSector', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector2(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawCircleSector(_a1, a2, a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawCircleSectorLines', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector2(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawCircleSectorLines(_a1, a2, a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawCircleSectorLinesEx', function(a1, a2, a3, a4, a5, a6, a7)
    local _a1 = _sv_Vector2(a1)
    local _a7 = _sv_Color(a7)
    ffi.C.DrawCircleSectorLinesEx(_a1, a2, a3, a4, a5, a6, _a7)
end)

rawset(raylib, 'DrawCircleLines', function(a1, a2, a3, a4)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawCircleLines(a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawCircleLinesV', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawCircleLinesV(_a1, a2, _a3)
end)

rawset(raylib, 'DrawCircleLinesEx', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawCircleLinesEx(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawEllipse', function(a1, a2, a3, a4, a5)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawEllipse(a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawEllipseV', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawEllipseV(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawEllipseLines', function(a1, a2, a3, a4, a5)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawEllipseLines(a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawEllipseLinesV', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawEllipseLinesV(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawEllipseLinesEx', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawEllipseLinesEx(_a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawRing', function(a1, a2, a3, a4, a5, a6, a7)
    local _a1 = _sv_Vector2(a1)
    local _a7 = _sv_Color(a7)
    ffi.C.DrawRing(_a1, a2, a3, a4, a5, a6, _a7)
end)

rawset(raylib, 'DrawRingLines', function(a1, a2, a3, a4, a5, a6, a7)
    local _a1 = _sv_Vector2(a1)
    local _a7 = _sv_Color(a7)
    ffi.C.DrawRingLines(_a1, a2, a3, a4, a5, a6, _a7)
end)

rawset(raylib, 'DrawRingLinesEx', function(a1, a2, a3, a4, a5, a6, a7, a8)
    local _a1 = _sv_Vector2(a1)
    local _a8 = _sv_Color(a8)
    ffi.C.DrawRingLinesEx(_a1, a2, a3, a4, a5, a6, a7, _a8)
end)

rawset(raylib, 'DrawSplineLinear', function(a1, a2, a3, a4)
    local _a1 = _sp_Vector2(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawSplineLinear(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawSplineBasis', function(a1, a2, a3, a4)
    local _a1 = _sp_Vector2(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawSplineBasis(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawSplineCatmullRom', function(a1, a2, a3, a4)
    local _a1 = _sp_Vector2(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawSplineCatmullRom(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawSplineBezierQuadratic', function(a1, a2, a3, a4)
    local _a1 = _sp_Vector2(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawSplineBezierQuadratic(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawSplineBezierCubic', function(a1, a2, a3, a4)
    local _a1 = _sp_Vector2(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawSplineBezierCubic(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawSplineSegmentLinear', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawSplineSegmentLinear(_a1, _a2, a3, _a4)
end)

rawset(raylib, 'DrawSplineSegmentBasis', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawSplineSegmentBasis(_a1, _a2, _a3, _a4, a5, _a6)
end)

rawset(raylib, 'DrawSplineSegmentCatmullRom', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawSplineSegmentCatmullRom(_a1, _a2, _a3, _a4, a5, _a6)
end)

rawset(raylib, 'DrawSplineSegmentBezierQuadratic', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawSplineSegmentBezierQuadratic(_a1, _a2, _a3, a4, _a5)
end)

rawset(raylib, 'DrawSplineSegmentBezierCubic', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawSplineSegmentBezierCubic(_a1, _a2, _a3, _a4, a5, _a6)
end)

rawset(raylib, 'GetSplinePointLinear', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.GetSplinePointLinear(_a1, _a2, a3)
end)

rawset(raylib, 'GetSplinePointBasis', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    return ffi.C.GetSplinePointBasis(_a1, _a2, _a3, _a4, a5)
end)

rawset(raylib, 'GetSplinePointCatmullRom', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    return ffi.C.GetSplinePointCatmullRom(_a1, _a2, _a3, _a4, a5)
end)

rawset(raylib, 'GetSplinePointBezierQuadratic', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    return ffi.C.GetSplinePointBezierQuadratic(_a1, _a2, _a3, a4)
end)

rawset(raylib, 'GetSplinePointBezierCubic', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    return ffi.C.GetSplinePointBezierCubic(_a1, _a2, _a3, _a4, a5)
end)

rawset(raylib, 'CheckCollisionRecs', function(a1, a2)
    local _a1 = _sv_Rectangle(a1)
    local _a2 = _sv_Rectangle(a2)
    return ffi.C.CheckCollisionRecs(_a1, _a2)
end)

rawset(raylib, 'CheckCollisionCircles', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a3 = _sv_Vector2(a3)
    return ffi.C.CheckCollisionCircles(_a1, a2, _a3, a4)
end)

rawset(raylib, 'CheckCollisionCircleRec', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a3 = _sv_Rectangle(a3)
    return ffi.C.CheckCollisionCircleRec(_a1, a2, _a3)
end)

rawset(raylib, 'CheckCollisionCircleLine', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    return ffi.C.CheckCollisionCircleLine(_a1, a2, _a3, _a4)
end)

rawset(raylib, 'CheckCollisionPointRec', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Rectangle(a2)
    return ffi.C.CheckCollisionPointRec(_a1, _a2)
end)

rawset(raylib, 'CheckCollisionPointCircle', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.CheckCollisionPointCircle(_a1, _a2, a3)
end)

rawset(raylib, 'CheckCollisionPointTriangle', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    return ffi.C.CheckCollisionPointTriangle(_a1, _a2, _a3, _a4)
end)

rawset(raylib, 'CheckCollisionPointLine', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    return ffi.C.CheckCollisionPointLine(_a1, _a2, _a3, a4)
end)

rawset(raylib, 'CheckCollisionPointPoly', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sp_Vector2(a2)
    return ffi.C.CheckCollisionPointPoly(_a1, _a2, a3)
end)

rawset(raylib, 'CheckCollisionLines', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    local _a5 = _sp_Vector2(a5)
    local _r = ffi.C.CheckCollisionLines(_a1, _a2, _a3, _a4, _a5)
    _sb_Vector2(_a5, a5)
    return _r
end)

rawset(raylib, 'GetCollisionRec', function(a1, a2)
    local _a1 = _sv_Rectangle(a1)
    local _a2 = _sv_Rectangle(a2)
    return ffi.C.GetCollisionRec(_a1, _a2)
end)

rawset(raylib, 'LoadImage', function(a1)
    return ffi.C.LoadImage(a1)
end)

rawset(raylib, 'LoadImageRaw', function(a1, a2, a3, a4, a5)
    return ffi.C.LoadImageRaw(a1, a2, a3, a4, a5)
end)

rawset(raylib, 'LoadImageAnim', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.LoadImageAnim(a1, _a2)
    _b_int(_a2, a2)
    return _r
end)

rawset(raylib, 'LoadImageAnimFromMemory', function(a1, a2, a3, a4)
    local _a2 = _pbytes(a2)
    local _a4 = _p_int(a4, true)
    local _r = ffi.C.LoadImageAnimFromMemory(a1, _a2, a3, _a4)
    _b_int(_a4, a4)
    return _r
end)

rawset(raylib, 'LoadImageFromMemory', function(a1, a2, a3)
    local _a2 = _pbytes(a2)
    return ffi.C.LoadImageFromMemory(a1, _a2, a3)
end)

rawset(raylib, 'LoadImageFromTexture', function(a1)
    local _a1 = _sv_Texture2D(a1)
    return ffi.C.LoadImageFromTexture(_a1)
end)

rawset(raylib, 'LoadImageFromScreen', function()
    return ffi.C.LoadImageFromScreen()
end)

rawset(raylib, 'IsImageValid', function(a1)
    local _a1 = _sv_Image(a1)
    return ffi.C.IsImageValid(_a1)
end)

rawset(raylib, 'UnloadImage', function(a1)
    local _a1 = _sv_Image(a1)
    ffi.C.UnloadImage(_a1)
end)

rawset(raylib, 'ExportImage', function(a1, a2)
    local _a1 = _sv_Image(a1)
    return ffi.C.ExportImage(_a1, a2)
end)

rawset(raylib, 'ExportImageToMemory', function(a1, a2, a3)
    local _a1 = _sv_Image(a1)
    local _a3 = _p_int(a3, true)
    local _r = ffi.C.ExportImageToMemory(_a1, a2, _a3)
    _b_int(_a3, a3)
    return _r
end)

rawset(raylib, 'ExportImageAsCode', function(a1, a2)
    local _a1 = _sv_Image(a1)
    return ffi.C.ExportImageAsCode(_a1, a2)
end)

rawset(raylib, 'GenImageColor', function(a1, a2, a3)
    local _a3 = _sv_Color(a3)
    return ffi.C.GenImageColor(a1, a2, _a3)
end)

rawset(raylib, 'GenImageGradientLinear', function(a1, a2, a3, a4, a5)
    local _a4 = _sv_Color(a4)
    local _a5 = _sv_Color(a5)
    return ffi.C.GenImageGradientLinear(a1, a2, a3, _a4, _a5)
end)

rawset(raylib, 'GenImageGradientRadial', function(a1, a2, a3, a4, a5)
    local _a4 = _sv_Color(a4)
    local _a5 = _sv_Color(a5)
    return ffi.C.GenImageGradientRadial(a1, a2, a3, _a4, _a5)
end)

rawset(raylib, 'GenImageGradientSquare', function(a1, a2, a3, a4, a5)
    local _a4 = _sv_Color(a4)
    local _a5 = _sv_Color(a5)
    return ffi.C.GenImageGradientSquare(a1, a2, a3, _a4, _a5)
end)

rawset(raylib, 'GenImageChecked', function(a1, a2, a3, a4, a5, a6)
    local _a5 = _sv_Color(a5)
    local _a6 = _sv_Color(a6)
    return ffi.C.GenImageChecked(a1, a2, a3, a4, _a5, _a6)
end)

rawset(raylib, 'GenImageWhiteNoise', function(a1, a2, a3)
    return ffi.C.GenImageWhiteNoise(a1, a2, a3)
end)

rawset(raylib, 'GenImagePerlinNoise', function(a1, a2, a3, a4, a5)
    return ffi.C.GenImagePerlinNoise(a1, a2, a3, a4, a5)
end)

rawset(raylib, 'GenImageCellular', function(a1, a2, a3)
    return ffi.C.GenImageCellular(a1, a2, a3)
end)

rawset(raylib, 'GenImageText', function(a1, a2, a3)
    return ffi.C.GenImageText(a1, a2, a3)
end)

rawset(raylib, 'ImageCopy', function(a1)
    local _a1 = _sv_Image(a1)
    return ffi.C.ImageCopy(_a1)
end)

rawset(raylib, 'ImageFromImage', function(a1, a2)
    local _a1 = _sv_Image(a1)
    local _a2 = _sv_Rectangle(a2)
    return ffi.C.ImageFromImage(_a1, _a2)
end)

rawset(raylib, 'ImageFromChannel', function(a1, a2)
    local _a1 = _sv_Image(a1)
    return ffi.C.ImageFromChannel(_a1, a2)
end)

rawset(raylib, 'ImageText', function(a1, a2, a3)
    local _a3 = _sv_Color(a3)
    return ffi.C.ImageText(a1, a2, _a3)
end)

rawset(raylib, 'ImageTextEx', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Font(a1)
    local _a5 = _sv_Color(a5)
    return ffi.C.ImageTextEx(_a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'ImageFormat', function(a1, a2)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageFormat(_a1, a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageToPOT', function(a1, a2)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.ImageToPOT(_a1, _a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageCrop', function(a1, a2)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Rectangle(a2)
    ffi.C.ImageCrop(_a1, _a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageAlphaCrop', function(a1, a2)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageAlphaCrop(_a1, a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageAlphaClear', function(a1, a2, a3)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.ImageAlphaClear(_a1, _a2, a3)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageAlphaMask', function(a1, a2)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Image(a2)
    ffi.C.ImageAlphaMask(_a1, _a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageAlphaPremultiply', function(a1)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageAlphaPremultiply(_a1)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageBlurGaussian', function(a1, a2)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageBlurGaussian(_a1, a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageKernelConvolution', function(a1, a2, a3)
    local _a1 = _sp_Image(a1)
    local _a2 = _p_float(a2)
    ffi.C.ImageKernelConvolution(_a1, _a2, a3)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageResize', function(a1, a2, a3)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageResize(_a1, a2, a3)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageResizeNN', function(a1, a2, a3)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageResizeNN(_a1, a2, a3)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageResizeCanvas', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sp_Image(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.ImageResizeCanvas(_a1, a2, a3, a4, a5, _a6)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageMipmaps', function(a1)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageMipmaps(_a1)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDither', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageDither(_a1, a2, a3, a4, a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageFlipVertical', function(a1)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageFlipVertical(_a1)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageFlipHorizontal', function(a1)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageFlipHorizontal(_a1)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageRotate', function(a1, a2)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageRotate(_a1, a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageRotateCW', function(a1)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageRotateCW(_a1)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageRotateCCW', function(a1)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageRotateCCW(_a1)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageColorTint', function(a1, a2)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.ImageColorTint(_a1, _a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageColorInvert', function(a1)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageColorInvert(_a1)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageColorGrayscale', function(a1)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageColorGrayscale(_a1)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageColorContrast', function(a1, a2)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageColorContrast(_a1, a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageColorBrightness', function(a1, a2)
    local _a1 = _sp_Image(a1)
    ffi.C.ImageColorBrightness(_a1, a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageColorReplace', function(a1, a2, a3)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Color(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.ImageColorReplace(_a1, _a2, _a3)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'LoadImageColors', function(a1)
    local _a1 = _sv_Image(a1)
    return ffi.C.LoadImageColors(_a1)
end)

rawset(raylib, 'LoadImagePalette', function(a1, a2, a3)
    local _a1 = _sv_Image(a1)
    local _a3 = _p_int(a3, true)
    local _r = ffi.C.LoadImagePalette(_a1, a2, _a3)
    _b_int(_a3, a3)
    return _r
end)

rawset(raylib, 'UnloadImageColors', function(a1)
    local _a1 = _sp_Color(a1)
    ffi.C.UnloadImageColors(_a1)
    _sb_Color(_a1, a1)
end)

rawset(raylib, 'UnloadImagePalette', function(a1)
    local _a1 = _sp_Color(a1)
    ffi.C.UnloadImagePalette(_a1)
    _sb_Color(_a1, a1)
end)

rawset(raylib, 'GetImageAlphaBorder', function(a1, a2)
    local _a1 = _sv_Image(a1)
    return ffi.C.GetImageAlphaBorder(_a1, a2)
end)

rawset(raylib, 'GetImageColor', function(a1, a2, a3)
    local _a1 = _sv_Image(a1)
    return ffi.C.GetImageColor(_a1, a2, a3)
end)

rawset(raylib, 'ImageClearBackground', function(a1, a2)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.ImageClearBackground(_a1, _a2)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawPixel', function(a1, a2, a3, a4)
    local _a1 = _sp_Image(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.ImageDrawPixel(_a1, a2, a3, _a4)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawPixelV', function(a1, a2, a3)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.ImageDrawPixelV(_a1, _a2, _a3)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawLine', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sp_Image(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.ImageDrawLine(_a1, a2, a3, a4, a5, _a6)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawLineV', function(a1, a2, a3, a4)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Color(a4)
    ffi.C.ImageDrawLineV(_a1, _a2, _a3, _a4)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawLineEx', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a5 = _sv_Color(a5)
    ffi.C.ImageDrawLineEx(_a1, _a2, _a3, a4, _a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawLineStrip', function(a1, a2, a3, a4)
    local _a1 = _sp_Image(a1)
    local _a2 = _sp_Vector2(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.ImageDrawLineStrip(_a1, _a2, a3, _a4)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawTriangle', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    local _a5 = _sv_Color(a5)
    ffi.C.ImageDrawTriangle(_a1, _a2, _a3, _a4, _a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawTriangleGradient', function(a1, a2, a3, a4, a5, a6, a7)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    local _a5 = _sv_Color(a5)
    local _a6 = _sv_Color(a6)
    local _a7 = _sv_Color(a7)
    ffi.C.ImageDrawTriangleGradient(_a1, _a2, _a3, _a4, _a5, _a6, _a7)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawTriangleLines', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    local _a5 = _sv_Color(a5)
    ffi.C.ImageDrawTriangleLines(_a1, _a2, _a3, _a4, _a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawTriangleFan', function(a1, a2, a3, a4)
    local _a1 = _sp_Image(a1)
    local _a2 = _sp_Vector2(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.ImageDrawTriangleFan(_a1, _a2, a3, _a4)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawTriangleStrip', function(a1, a2, a3, a4)
    local _a1 = _sp_Image(a1)
    local _a2 = _sp_Vector2(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.ImageDrawTriangleStrip(_a1, _a2, a3, _a4)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawRectangle', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sp_Image(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.ImageDrawRectangle(_a1, a2, a3, a4, a5, _a6)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawRectangleV', function(a1, a2, a3, a4)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Color(a4)
    ffi.C.ImageDrawRectangleV(_a1, _a2, _a3, _a4)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawRectangleRec', function(a1, a2, a3)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Rectangle(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.ImageDrawRectangleRec(_a1, _a2, _a3)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawRectanglePro', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Rectangle(a2)
    local _a3 = _sv_Vector2(a3)
    local _a5 = _sv_Color(a5)
    ffi.C.ImageDrawRectanglePro(_a1, _a2, _a3, a4, _a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawRectangleLines', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sp_Image(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.ImageDrawRectangleLines(_a1, a2, a3, a4, a5, _a6)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawRectangleLinesEx', function(a1, a2, a3, a4)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Rectangle(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.ImageDrawRectangleLinesEx(_a1, _a2, a3, _a4)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawRectangleGradientEx', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Rectangle(a2)
    local _a3 = _sv_Color(a3)
    local _a4 = _sv_Color(a4)
    local _a5 = _sv_Color(a5)
    local _a6 = _sv_Color(a6)
    ffi.C.ImageDrawRectangleGradientEx(_a1, _a2, _a3, _a4, _a5, _a6)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawCircle', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.ImageDrawCircle(_a1, a2, a3, a4, _a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawCircleV', function(a1, a2, a3, a4)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.ImageDrawCircleV(_a1, _a2, a3, _a4)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawCircleLines', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.ImageDrawCircleLines(_a1, a2, a3, a4, _a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawCircleLinesV', function(a1, a2, a3, a4)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.ImageDrawCircleLinesV(_a1, _a2, a3, _a4)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawCircleGradient', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Vector2(a2)
    local _a4 = _sv_Color(a4)
    local _a5 = _sv_Color(a5)
    ffi.C.ImageDrawCircleGradient(_a1, _a2, a3, _a4, _a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawImage', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Image(a2)
    local _a5 = _sv_Color(a5)
    ffi.C.ImageDrawImage(_a1, _a2, a3, a4, _a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawImageEx', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Image(a2)
    local _a3 = _sv_Vector2(a3)
    local _a6 = _sv_Color(a6)
    ffi.C.ImageDrawImageEx(_a1, _a2, _a3, a4, a5, _a6)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawImageRec', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Image(a2)
    local _a3 = _sv_Rectangle(a3)
    local _a4 = _sv_Vector2(a4)
    local _a5 = _sv_Color(a5)
    ffi.C.ImageDrawImageRec(_a1, _a2, _a3, _a4, _a5)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawImagePro', function(a1, a2, a3, a4, a5, a6, a7)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Image(a2)
    local _a3 = _sv_Rectangle(a3)
    local _a4 = _sv_Rectangle(a4)
    local _a5 = _sv_Vector2(a5)
    local _a7 = _sv_Color(a7)
    ffi.C.ImageDrawImagePro(_a1, _a2, _a3, _a4, _a5, a6, _a7)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawText', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sp_Image(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.ImageDrawText(_a1, a2, a3, a4, a5, _a6)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawTextEx', function(a1, a2, a3, a4, a5, a6, a7)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Font(a2)
    local _a4 = _sv_Vector2(a4)
    local _a7 = _sv_Color(a7)
    ffi.C.ImageDrawTextEx(_a1, _a2, a3, _a4, a5, a6, _a7)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'ImageDrawTextPro', function(a1, a2, a3, a4, a5, a6, a7, a8, a9)
    local _a1 = _sp_Image(a1)
    local _a2 = _sv_Font(a2)
    local _a4 = _sv_Vector2(a4)
    local _a5 = _sv_Vector2(a5)
    local _a9 = _sv_Color(a9)
    ffi.C.ImageDrawTextPro(_a1, _a2, a3, _a4, _a5, a6, a7, a8, _a9)
    _sb_Image(_a1, a1)
end)

rawset(raylib, 'LoadTexture', function(a1)
    return ffi.C.LoadTexture(a1)
end)

rawset(raylib, 'LoadTextureFromImage', function(a1)
    local _a1 = _sv_Image(a1)
    return ffi.C.LoadTextureFromImage(_a1)
end)

rawset(raylib, 'LoadTextureCubemap', function(a1, a2)
    local _a1 = _sv_Image(a1)
    return ffi.C.LoadTextureCubemap(_a1, a2)
end)

rawset(raylib, 'LoadRenderTexture', function(a1, a2)
    return ffi.C.LoadRenderTexture(a1, a2)
end)

rawset(raylib, 'LoadRenderTextureEx', function(a1, a2, a3)
    return ffi.C.LoadRenderTextureEx(a1, a2, a3)
end)

rawset(raylib, 'IsTextureValid', function(a1)
    local _a1 = _sv_Texture2D(a1)
    return ffi.C.IsTextureValid(_a1)
end)

rawset(raylib, 'UnloadTexture', function(a1)
    local _a1 = _sv_Texture2D(a1)
    ffi.C.UnloadTexture(_a1)
end)

rawset(raylib, 'IsRenderTextureValid', function(a1)
    local _a1 = _sv_RenderTexture2D(a1)
    return ffi.C.IsRenderTextureValid(_a1)
end)

rawset(raylib, 'UnloadRenderTexture', function(a1)
    local _a1 = _sv_RenderTexture2D(a1)
    ffi.C.UnloadRenderTexture(_a1)
end)

rawset(raylib, 'UpdateTexture', function(a1, a2)
    local _a1 = _sv_Texture2D(a1)
    local _a2 = _pvoid(a2)
    ffi.C.UpdateTexture(_a1, _a2)
end)

rawset(raylib, 'UpdateTextureRec', function(a1, a2, a3)
    local _a1 = _sv_Texture2D(a1)
    local _a2 = _sv_Rectangle(a2)
    local _a3 = _pvoid(a3)
    ffi.C.UpdateTextureRec(_a1, _a2, _a3)
end)

rawset(raylib, 'GenTextureMipmaps', function(a1)
    local _a1 = _sp_Texture2D(a1)
    ffi.C.GenTextureMipmaps(_a1)
    _sb_Texture2D(_a1, a1)
end)

rawset(raylib, 'SetTextureFilter', function(a1, a2)
    local _a1 = _sv_Texture2D(a1)
    ffi.C.SetTextureFilter(_a1, a2)
end)

rawset(raylib, 'SetTextureWrap', function(a1, a2)
    local _a1 = _sv_Texture2D(a1)
    ffi.C.SetTextureWrap(_a1, a2)
end)

rawset(raylib, 'DrawTexture', function(a1, a2, a3, a4)
    local _a1 = _sv_Texture2D(a1)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawTexture(_a1, a2, a3, _a4)
end)

rawset(raylib, 'DrawTextureV', function(a1, a2, a3)
    local _a1 = _sv_Texture2D(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawTextureV(_a1, _a2, _a3)
end)

rawset(raylib, 'DrawTextureEx', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Texture2D(a1)
    local _a2 = _sv_Vector2(a2)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawTextureEx(_a1, _a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawTextureRec', function(a1, a2, a3, a4)
    local _a1 = _sv_Texture2D(a1)
    local _a2 = _sv_Rectangle(a2)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawTextureRec(_a1, _a2, _a3, _a4)
end)

rawset(raylib, 'DrawTexturePro', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Texture2D(a1)
    local _a2 = _sv_Rectangle(a2)
    local _a3 = _sv_Rectangle(a3)
    local _a4 = _sv_Vector2(a4)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawTexturePro(_a1, _a2, _a3, _a4, a5, _a6)
end)

rawset(raylib, 'DrawTextureNPatch', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Texture2D(a1)
    local _a2 = _sv_NPatchInfo(a2)
    local _a3 = _sv_Rectangle(a3)
    local _a4 = _sv_Vector2(a4)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawTextureNPatch(_a1, _a2, _a3, _a4, a5, _a6)
end)

rawset(raylib, 'ColorIsEqual', function(a1, a2)
    local _a1 = _sv_Color(a1)
    local _a2 = _sv_Color(a2)
    return ffi.C.ColorIsEqual(_a1, _a2)
end)

rawset(raylib, 'Fade', function(a1, a2)
    local _a1 = _sv_Color(a1)
    return ffi.C.Fade(_a1, a2)
end)

rawset(raylib, 'ColorToInt', function(a1)
    local _a1 = _sv_Color(a1)
    return ffi.C.ColorToInt(_a1)
end)

rawset(raylib, 'ColorNormalize', function(a1)
    local _a1 = _sv_Color(a1)
    return ffi.C.ColorNormalize(_a1)
end)

rawset(raylib, 'ColorFromNormalized', function(a1)
    local _a1 = _sv_Vector4(a1)
    return ffi.C.ColorFromNormalized(_a1)
end)

rawset(raylib, 'ColorToHSV', function(a1)
    local _a1 = _sv_Color(a1)
    return ffi.C.ColorToHSV(_a1)
end)

rawset(raylib, 'ColorFromHSV', function(a1, a2, a3)
    return ffi.C.ColorFromHSV(a1, a2, a3)
end)

rawset(raylib, 'ColorTint', function(a1, a2)
    local _a1 = _sv_Color(a1)
    local _a2 = _sv_Color(a2)
    return ffi.C.ColorTint(_a1, _a2)
end)

rawset(raylib, 'ColorBrightness', function(a1, a2)
    local _a1 = _sv_Color(a1)
    return ffi.C.ColorBrightness(_a1, a2)
end)

rawset(raylib, 'ColorContrast', function(a1, a2)
    local _a1 = _sv_Color(a1)
    return ffi.C.ColorContrast(_a1, a2)
end)

rawset(raylib, 'ColorAlpha', function(a1, a2)
    local _a1 = _sv_Color(a1)
    return ffi.C.ColorAlpha(_a1, a2)
end)

rawset(raylib, 'ColorAlphaBlend', function(a1, a2, a3)
    local _a1 = _sv_Color(a1)
    local _a2 = _sv_Color(a2)
    local _a3 = _sv_Color(a3)
    return ffi.C.ColorAlphaBlend(_a1, _a2, _a3)
end)

rawset(raylib, 'ColorLerp', function(a1, a2, a3)
    local _a1 = _sv_Color(a1)
    local _a2 = _sv_Color(a2)
    return ffi.C.ColorLerp(_a1, _a2, a3)
end)

rawset(raylib, 'GetColor', function(a1)
    return ffi.C.GetColor(a1)
end)

rawset(raylib, 'GetPixelColor', function(a1, a2)
    local _a1 = _pvoid(a1)
    return ffi.C.GetPixelColor(_a1, a2)
end)

rawset(raylib, 'SetPixelColor', function(a1, a2, a3)
    local _a1 = _pvoid(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.SetPixelColor(_a1, _a2, a3)
    _bvoid(_a1, a1)
end)

rawset(raylib, 'GetPixelDataSize', function(a1, a2, a3)
    return ffi.C.GetPixelDataSize(a1, a2, a3)
end)

rawset(raylib, 'GetFontDefault', function()
    return ffi.C.GetFontDefault()
end)

rawset(raylib, 'LoadFont', function(a1)
    return ffi.C.LoadFont(a1)
end)

rawset(raylib, 'LoadFontEx', function(a1, a2, a3, a4)
    local _a3 = _p_int(a3)
    return ffi.C.LoadFontEx(a1, a2, _a3, a4)
end)

rawset(raylib, 'LoadFontFromImage', function(a1, a2, a3)
    local _a1 = _sv_Image(a1)
    local _a2 = _sv_Color(a2)
    return ffi.C.LoadFontFromImage(_a1, _a2, a3)
end)

rawset(raylib, 'LoadFontFromMemory', function(a1, a2, a3, a4, a5, a6)
    local _a2 = _pbytes(a2)
    local _a5 = _p_int(a5)
    return ffi.C.LoadFontFromMemory(a1, _a2, a3, a4, _a5, a6)
end)

rawset(raylib, 'IsFontValid', function(a1)
    local _a1 = _sv_Font(a1)
    return ffi.C.IsFontValid(_a1)
end)

rawset(raylib, 'LoadFontData', function(a1, a2, a3, a4, a5, a6, a7)
    local _a1 = _pbytes(a1)
    local _a4 = _p_int(a4)
    local _a7 = _p_int(a7, true)
    local _r = ffi.C.LoadFontData(_a1, a2, a3, _a4, a5, a6, _a7)
    _b_int(_a7, a7)
    return _r
end)

rawset(raylib, 'GenImageFontAtlas', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sp_GlyphInfo(a1)
    return ffi.C.GenImageFontAtlas(_a1, a2, a3, a4, a5, a6)
end)

rawset(raylib, 'UnloadFontData', function(a1, a2)
    local _a1 = _sp_GlyphInfo(a1)
    ffi.C.UnloadFontData(_a1, a2)
    _sb_GlyphInfo(_a1, a1)
end)

rawset(raylib, 'UnloadFont', function(a1)
    local _a1 = _sv_Font(a1)
    ffi.C.UnloadFont(_a1)
end)

rawset(raylib, 'ExportFontAsCode', function(a1, a2)
    local _a1 = _sv_Font(a1)
    return ffi.C.ExportFontAsCode(_a1, a2)
end)

rawset(raylib, 'DrawFPS', function(a1, a2)
    ffi.C.DrawFPS(a1, a2)
end)

rawset(raylib, 'DrawText', function(a1, a2, a3, a4, a5)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawText(a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawTextEx', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Font(a1)
    local _a3 = _sv_Vector2(a3)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawTextEx(_a1, a2, _a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawTextPro', function(a1, a2, a3, a4, a5, a6, a7, a8)
    local _a1 = _sv_Font(a1)
    local _a3 = _sv_Vector2(a3)
    local _a4 = _sv_Vector2(a4)
    local _a8 = _sv_Color(a8)
    ffi.C.DrawTextPro(_a1, a2, _a3, _a4, a5, a6, a7, _a8)
end)

rawset(raylib, 'DrawTextCodepoint', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Font(a1)
    local _a3 = _sv_Vector2(a3)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawTextCodepoint(_a1, a2, _a3, a4, _a5)
end)

rawset(raylib, 'DrawTextCodepoints', function(a1, a2, a3, a4, a5, a6, a7)
    local _a1 = _sv_Font(a1)
    local _a2 = _p_int(a2)
    local _a4 = _sv_Vector2(a4)
    local _a7 = _sv_Color(a7)
    ffi.C.DrawTextCodepoints(_a1, _a2, a3, _a4, a5, a6, _a7)
end)

rawset(raylib, 'SetTextLineSpacing', function(a1)
    ffi.C.SetTextLineSpacing(a1)
end)

rawset(raylib, 'MeasureText', function(a1, a2)
    return ffi.C.MeasureText(a1, a2)
end)

rawset(raylib, 'MeasureTextEx', function(a1, a2, a3, a4)
    local _a1 = _sv_Font(a1)
    return ffi.C.MeasureTextEx(_a1, a2, a3, a4)
end)

rawset(raylib, 'MeasureTextCodepoints', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Font(a1)
    local _a2 = _p_int(a2)
    return ffi.C.MeasureTextCodepoints(_a1, _a2, a3, a4, a5)
end)

rawset(raylib, 'GetGlyphIndex', function(a1, a2)
    local _a1 = _sv_Font(a1)
    return ffi.C.GetGlyphIndex(_a1, a2)
end)

rawset(raylib, 'GetGlyphInfo', function(a1, a2)
    local _a1 = _sv_Font(a1)
    return ffi.C.GetGlyphInfo(_a1, a2)
end)

rawset(raylib, 'GetGlyphAtlasRec', function(a1, a2)
    local _a1 = _sv_Font(a1)
    return ffi.C.GetGlyphAtlasRec(_a1, a2)
end)

rawset(raylib, 'LoadUTF8', function(a1, a2)
    local _a1 = _p_int(a1)
    local _p = ffi.C.LoadUTF8(_a1, a2)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.UnloadUTF8(_p)
    return _s
end)

rawset(raylib, 'UnloadUTF8', function(a1)
    local _a1 = _pchar(a1, nil)
    local _o1 = (type(a1) ~= 'cdata')
    ffi.C.UnloadUTF8(_a1)
    local _x_a1 = _o1 and _cstr(_a1) or nil
    return _x_a1
end)

rawset(raylib, 'LoadCodepoints', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.LoadCodepoints(a1, _a2)
    _b_int(_a2, a2)
    return _r
end)

rawset(raylib, 'UnloadCodepoints', function(a1)
    local _a1 = _p_int(a1, true)
    ffi.C.UnloadCodepoints(_a1)
    _b_int(_a1, a1)
end)

rawset(raylib, 'GetCodepointCount', function(a1)
    return ffi.C.GetCodepointCount(a1)
end)

rawset(raylib, 'GetCodepoint', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.GetCodepoint(a1, _a2)
    _b_int(_a2, a2)
    return _r
end)

rawset(raylib, 'GetCodepointNext', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.GetCodepointNext(a1, _a2)
    _b_int(_a2, a2)
    return _r
end)

rawset(raylib, 'GetCodepointPrevious', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.GetCodepointPrevious(a1, _a2)
    _b_int(_a2, a2)
    return _r
end)

rawset(raylib, 'CodepointToUTF8', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = _cstr(ffi.C.CodepointToUTF8(a1, _a2))
    _b_int(_a2, a2)
    return _r
end)

rawset(raylib, 'LoadTextLines', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.LoadTextLines(a1, _a2)
    _b_int(_a2, a2)
    if _r == nil or _r == ffi.NULL then return nil end
    local _n = tonumber(_a2[0]) or 0
    local _t = {}
    for i = 1, _n do
        local _s = _r[i-1]
        if _s ~= nil and _s ~= ffi.NULL then
            _t[i] = ffi.string(_s)
        end
    end
    ffi.C.UnloadTextLines(_r, _n)
    return _t
end)

rawset(raylib, 'UnloadTextLines', function(a1, a2)
    local _a1 = _pstrv(a1)
    ffi.C.UnloadTextLines(_a1, a2)
end)

rawset(raylib, 'TextCopy', function(a1, a2)
    local _a1 = _pchar(a1, nil)
    local _o1 = (type(a1) ~= 'cdata')
    local _r = ffi.C.TextCopy(_a1, a2)
    local _x_a1 = _o1 and _cstr(_a1) or nil
    return _r, _x_a1
end)

rawset(raylib, 'TextIsEqual', function(a1, a2)
    return ffi.C.TextIsEqual(a1, a2)
end)

rawset(raylib, 'TextLength', function(a1)
    return ffi.C.TextLength(a1)
end)

rawset(raylib, 'TextSubtext', function(a1, a2, a3)
    return _cstr(ffi.C.TextSubtext(a1, a2, a3))
end)

rawset(raylib, 'TextRemoveSpaces', function(a1)
    return _cstr(ffi.C.TextRemoveSpaces(a1))
end)

rawset(raylib, 'GetTextBetween', function(a1, a2, a3)
    local _p = ffi.C.GetTextBetween(a1, a2, a3)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextReplace', function(a1, a2, a3)
    local _p = ffi.C.TextReplace(a1, a2, a3)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextReplaceAlloc', function(a1, a2, a3)
    return _cstr(ffi.C.TextReplaceAlloc(a1, a2, a3))
end)

rawset(raylib, 'TextReplaceBetween', function(a1, a2, a3, a4)
    local _p = ffi.C.TextReplaceBetween(a1, a2, a3, a4)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextReplaceBetweenAlloc', function(a1, a2, a3, a4)
    return _cstr(ffi.C.TextReplaceBetweenAlloc(a1, a2, a3, a4))
end)

rawset(raylib, 'TextInsert', function(a1, a2, a3)
    local _p = ffi.C.TextInsert(a1, a2, a3)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextInsertAlloc', function(a1, a2, a3)
    return _cstr(ffi.C.TextInsertAlloc(a1, a2, a3))
end)

rawset(raylib, 'TextJoin', function(a1, a2, a3)
    local _a1 = _pstrv(a1)
    local _p = ffi.C.TextJoin(_a1, a2, a3)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextSplit', function(a1, a2, a3)
    local _a2 = (type(a2) == 'string') and string.byte(a2) or a2
    local _a3 = _p_int(a3, true)
    local _r = ffi.C.TextSplit(a1, _a2, _a3)
    _b_int(_a3, a3)
    if _r == nil or _r == ffi.NULL then return nil end
    local _n = tonumber(_a3[0]) or 0
    local _t = {}
    for i = 1, _n do
        local _s = _r[i-1]
        if _s ~= nil and _s ~= ffi.NULL then
            _t[i] = ffi.string(_s)
        end
    end
    return _t
end)

rawset(raylib, 'TextAppend', function(a1, a2, a3)
    local _a1 = _pchar(a1, nil)
    local _o1 = (type(a1) ~= 'cdata')
    local _a3 = _p_int(a3, true)
    ffi.C.TextAppend(_a1, a2, _a3)
    _b_int(_a3, a3)
    local _x_a1 = _o1 and _cstr(_a1) or nil
    return _x_a1
end)

rawset(raylib, 'TextFindIndex', function(a1, a2)
    return ffi.C.TextFindIndex(a1, a2)
end)

rawset(raylib, 'TextToUpper', function(a1)
    local _p = ffi.C.TextToUpper(a1)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextToLower', function(a1)
    local _p = ffi.C.TextToLower(a1)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextToPascal', function(a1)
    local _p = ffi.C.TextToPascal(a1)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextToSnake', function(a1)
    local _p = ffi.C.TextToSnake(a1)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextToCamel', function(a1)
    local _p = ffi.C.TextToCamel(a1)
    if _p == nil or _p == ffi.NULL then return nil end
    local _s = ffi.string(_p)
    ffi.C.MemFree(_p)
    return _s
end)

rawset(raylib, 'TextToInteger', function(a1)
    return ffi.C.TextToInteger(a1)
end)

rawset(raylib, 'TextToFloat', function(a1)
    return ffi.C.TextToFloat(a1)
end)

rawset(raylib, 'DrawLine3D', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawLine3D(_a1, _a2, _a3)
end)

rawset(raylib, 'DrawPoint3D', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.DrawPoint3D(_a1, _a2)
end)

rawset(raylib, 'DrawCircle3D', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector3(a1)
    local _a3 = _sv_Vector3(a3)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawCircle3D(_a1, a2, _a3, a4, _a5)
end)

rawset(raylib, 'DrawTriangle3D', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawTriangle3D(_a1, _a2, _a3, _a4)
end)

rawset(raylib, 'DrawTriangleStrip3D', function(a1, a2, a3)
    local _a1 = _sp_Vector3(a1)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawTriangleStrip3D(_a1, a2, _a3)
end)

rawset(raylib, 'DrawCube', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector3(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawCube(_a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawCubeV', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawCubeV(_a1, _a2, _a3)
end)

rawset(raylib, 'DrawCubeWires', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector3(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawCubeWires(_a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawCubeWiresV', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawCubeWiresV(_a1, _a2, _a3)
end)

rawset(raylib, 'DrawSphere', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawSphere(_a1, a2, _a3)
end)

rawset(raylib, 'DrawSphereEx', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector3(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawSphereEx(_a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawSphereWires', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector3(a1)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawSphereWires(_a1, a2, a3, a4, _a5)
end)

rawset(raylib, 'DrawCylinder', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector3(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawCylinder(_a1, a2, a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawCylinderEx', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawCylinderEx(_a1, _a2, a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawCylinderWires', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector3(a1)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawCylinderWires(_a1, a2, a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawCylinderWiresEx', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawCylinderWiresEx(_a1, _a2, a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawCapsule', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawCapsule(_a1, _a2, a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawCapsuleWires', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawCapsuleWires(_a1, _a2, a3, a4, a5, _a6)
end)

rawset(raylib, 'DrawPlane', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Color(a3)
    ffi.C.DrawPlane(_a1, _a2, _a3)
end)

rawset(raylib, 'DrawRay', function(a1, a2)
    local _a1 = _sv_Ray(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.DrawRay(_a1, _a2)
end)

rawset(raylib, 'DrawGrid', function(a1, a2)
    ffi.C.DrawGrid(a1, a2)
end)

rawset(raylib, 'LoadModel', function(a1)
    return ffi.C.LoadModel(a1)
end)

rawset(raylib, 'LoadModelFromMesh', function(a1)
    local _a1 = _sv_Mesh(a1)
    return ffi.C.LoadModelFromMesh(_a1)
end)

rawset(raylib, 'IsModelValid', function(a1)
    local _a1 = _sv_Model(a1)
    return ffi.C.IsModelValid(_a1)
end)

rawset(raylib, 'UnloadModel', function(a1)
    local _a1 = _sv_Model(a1)
    ffi.C.UnloadModel(_a1)
end)

rawset(raylib, 'GetModelBoundingBox', function(a1)
    local _a1 = _sv_Model(a1)
    return ffi.C.GetModelBoundingBox(_a1)
end)

rawset(raylib, 'DrawModel', function(a1, a2, a3, a4)
    local _a1 = _sv_Model(a1)
    local _a2 = _sv_Vector3(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawModel(_a1, _a2, a3, _a4)
end)

rawset(raylib, 'DrawModelEx', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Model(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    local _a5 = _sv_Vector3(a5)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawModelEx(_a1, _a2, _a3, a4, _a5, _a6)
end)

rawset(raylib, 'DrawModelWires', function(a1, a2, a3, a4)
    local _a1 = _sv_Model(a1)
    local _a2 = _sv_Vector3(a2)
    local _a4 = _sv_Color(a4)
    ffi.C.DrawModelWires(_a1, _a2, a3, _a4)
end)

rawset(raylib, 'DrawModelWiresEx', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Model(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    local _a5 = _sv_Vector3(a5)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawModelWiresEx(_a1, _a2, _a3, a4, _a5, _a6)
end)

rawset(raylib, 'DrawBoundingBox', function(a1, a2)
    local _a1 = _sv_BoundingBox(a1)
    local _a2 = _sv_Color(a2)
    ffi.C.DrawBoundingBox(_a1, _a2)
end)

rawset(raylib, 'DrawBillboard', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Camera(a1)
    local _a2 = _sv_Texture2D(a2)
    local _a3 = _sv_Vector3(a3)
    local _a5 = _sv_Color(a5)
    ffi.C.DrawBillboard(_a1, _a2, _a3, a4, _a5)
end)

rawset(raylib, 'DrawBillboardRec', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Camera(a1)
    local _a2 = _sv_Texture2D(a2)
    local _a3 = _sv_Rectangle(a3)
    local _a4 = _sv_Vector3(a4)
    local _a5 = _sv_Vector2(a5)
    local _a6 = _sv_Color(a6)
    ffi.C.DrawBillboardRec(_a1, _a2, _a3, _a4, _a5, _a6)
end)

rawset(raylib, 'DrawBillboardPro', function(a1, a2, a3, a4, a5, a6, a7, a8, a9)
    local _a1 = _sv_Camera(a1)
    local _a2 = _sv_Texture2D(a2)
    local _a3 = _sv_Rectangle(a3)
    local _a4 = _sv_Vector3(a4)
    local _a5 = _sv_Vector3(a5)
    local _a6 = _sv_Vector2(a6)
    local _a7 = _sv_Vector2(a7)
    local _a9 = _sv_Color(a9)
    ffi.C.DrawBillboardPro(_a1, _a2, _a3, _a4, _a5, _a6, _a7, a8, _a9)
end)

rawset(raylib, 'UploadMesh', function(a1, a2)
    local _a1 = _sp_Mesh(a1)
    ffi.C.UploadMesh(_a1, a2)
    _sb_Mesh(_a1, a1)
end)

rawset(raylib, 'UpdateMeshBuffer', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Mesh(a1)
    local _a3 = _pvoid(a3)
    ffi.C.UpdateMeshBuffer(_a1, a2, _a3, a4, a5)
end)

rawset(raylib, 'UnloadMesh', function(a1)
    local _a1 = _sv_Mesh(a1)
    ffi.C.UnloadMesh(_a1)
end)

rawset(raylib, 'DrawMesh', function(a1, a2, a3)
    local _a1 = _sv_Mesh(a1)
    local _a2 = _sv_Material(a2)
    local _a3 = _sv_Matrix(a3)
    ffi.C.DrawMesh(_a1, _a2, _a3)
end)

rawset(raylib, 'DrawMeshInstanced', function(a1, a2, a3, a4)
    local _a1 = _sv_Mesh(a1)
    local _a2 = _sv_Material(a2)
    local _a3 = _sp_Matrix(a3)
    ffi.C.DrawMeshInstanced(_a1, _a2, _a3, a4)
end)

rawset(raylib, 'GetMeshBoundingBox', function(a1)
    local _a1 = _sv_Mesh(a1)
    return ffi.C.GetMeshBoundingBox(_a1)
end)

rawset(raylib, 'GenMeshTangents', function(a1)
    local _a1 = _sp_Mesh(a1)
    ffi.C.GenMeshTangents(_a1)
    _sb_Mesh(_a1, a1)
end)

rawset(raylib, 'ExportMesh', function(a1, a2)
    local _a1 = _sv_Mesh(a1)
    return ffi.C.ExportMesh(_a1, a2)
end)

rawset(raylib, 'ExportMeshAsCode', function(a1, a2)
    local _a1 = _sv_Mesh(a1)
    return ffi.C.ExportMeshAsCode(_a1, a2)
end)

rawset(raylib, 'GenMeshPoly', function(a1, a2)
    return ffi.C.GenMeshPoly(a1, a2)
end)

rawset(raylib, 'GenMeshPlane', function(a1, a2, a3, a4)
    return ffi.C.GenMeshPlane(a1, a2, a3, a4)
end)

rawset(raylib, 'GenMeshCube', function(a1, a2, a3)
    return ffi.C.GenMeshCube(a1, a2, a3)
end)

rawset(raylib, 'GenMeshSphere', function(a1, a2, a3)
    return ffi.C.GenMeshSphere(a1, a2, a3)
end)

rawset(raylib, 'GenMeshHemiSphere', function(a1, a2, a3)
    return ffi.C.GenMeshHemiSphere(a1, a2, a3)
end)

rawset(raylib, 'GenMeshCylinder', function(a1, a2, a3)
    return ffi.C.GenMeshCylinder(a1, a2, a3)
end)

rawset(raylib, 'GenMeshCone', function(a1, a2, a3)
    return ffi.C.GenMeshCone(a1, a2, a3)
end)

rawset(raylib, 'GenMeshTorus', function(a1, a2, a3, a4)
    return ffi.C.GenMeshTorus(a1, a2, a3, a4)
end)

rawset(raylib, 'GenMeshKnot', function(a1, a2, a3, a4)
    return ffi.C.GenMeshKnot(a1, a2, a3, a4)
end)

rawset(raylib, 'GenMeshHeightmap', function(a1, a2)
    local _a1 = _sv_Image(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.GenMeshHeightmap(_a1, _a2)
end)

rawset(raylib, 'GenMeshCubicmap', function(a1, a2)
    local _a1 = _sv_Image(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.GenMeshCubicmap(_a1, _a2)
end)

rawset(raylib, 'LoadMaterials', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.LoadMaterials(a1, _a2)
    _b_int(_a2, a2)
    return _r
end)

rawset(raylib, 'LoadMaterialDefault', function()
    return ffi.C.LoadMaterialDefault()
end)

rawset(raylib, 'IsMaterialValid', function(a1)
    local _a1 = _sv_Material(a1)
    return ffi.C.IsMaterialValid(_a1)
end)

rawset(raylib, 'UnloadMaterial', function(a1)
    local _a1 = _sv_Material(a1)
    ffi.C.UnloadMaterial(_a1)
end)

rawset(raylib, 'SetMaterialTexture', function(a1, a2, a3)
    local _a1 = _sp_Material(a1)
    local _a3 = _sv_Texture2D(a3)
    ffi.C.SetMaterialTexture(_a1, a2, _a3)
    _sb_Material(_a1, a1)
end)

rawset(raylib, 'SetModelMeshMaterial', function(a1, a2, a3)
    local _a1 = _sp_Model(a1)
    ffi.C.SetModelMeshMaterial(_a1, a2, a3)
    _sb_Model(_a1, a1)
end)

rawset(raylib, 'LoadModelAnimations', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.LoadModelAnimations(a1, _a2)
    _b_int(_a2, a2)
    return _r
end)

rawset(raylib, 'UpdateModelAnimation', function(a1, a2, a3)
    local _a1 = _sv_Model(a1)
    local _a2 = _sv_ModelAnimation(a2)
    ffi.C.UpdateModelAnimation(_a1, _a2, a3)
end)

rawset(raylib, 'UpdateModelAnimationEx', function(a1, a2, a3, a4, a5, a6)
    local _a1 = _sv_Model(a1)
    local _a2 = _sv_ModelAnimation(a2)
    local _a4 = _sv_ModelAnimation(a4)
    ffi.C.UpdateModelAnimationEx(_a1, _a2, a3, _a4, a5, a6)
end)

rawset(raylib, 'UnloadModelAnimations', function(a1, a2)
    local _a1 = _sp_ModelAnimation(a1)
    ffi.C.UnloadModelAnimations(_a1, a2)
    _sb_ModelAnimation(_a1, a1)
end)

rawset(raylib, 'IsModelAnimationValid', function(a1, a2)
    local _a1 = _sv_Model(a1)
    local _a2 = _sv_ModelAnimation(a2)
    return ffi.C.IsModelAnimationValid(_a1, _a2)
end)

rawset(raylib, 'CheckCollisionSpheres', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector3(a1)
    local _a3 = _sv_Vector3(a3)
    return ffi.C.CheckCollisionSpheres(_a1, a2, _a3, a4)
end)

rawset(raylib, 'CheckCollisionBoxes', function(a1, a2)
    local _a1 = _sv_BoundingBox(a1)
    local _a2 = _sv_BoundingBox(a2)
    return ffi.C.CheckCollisionBoxes(_a1, _a2)
end)

rawset(raylib, 'CheckCollisionBoxSphere', function(a1, a2, a3)
    local _a1 = _sv_BoundingBox(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.CheckCollisionBoxSphere(_a1, _a2, a3)
end)

rawset(raylib, 'GetRayCollisionSphere', function(a1, a2, a3)
    local _a1 = _sv_Ray(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.GetRayCollisionSphere(_a1, _a2, a3)
end)

rawset(raylib, 'GetRayCollisionBox', function(a1, a2)
    local _a1 = _sv_Ray(a1)
    local _a2 = _sv_BoundingBox(a2)
    return ffi.C.GetRayCollisionBox(_a1, _a2)
end)

rawset(raylib, 'GetRayCollisionMesh', function(a1, a2, a3)
    local _a1 = _sv_Ray(a1)
    local _a2 = _sv_Mesh(a2)
    local _a3 = _sv_Matrix(a3)
    return ffi.C.GetRayCollisionMesh(_a1, _a2, _a3)
end)

rawset(raylib, 'GetRayCollisionTriangle', function(a1, a2, a3, a4)
    local _a1 = _sv_Ray(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    local _a4 = _sv_Vector3(a4)
    return ffi.C.GetRayCollisionTriangle(_a1, _a2, _a3, _a4)
end)

rawset(raylib, 'GetRayCollisionQuad', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Ray(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    local _a4 = _sv_Vector3(a4)
    local _a5 = _sv_Vector3(a5)
    return ffi.C.GetRayCollisionQuad(_a1, _a2, _a3, _a4, _a5)
end)

rawset(raylib, 'InitAudioDevice', function()
    ffi.C.InitAudioDevice()
end)

rawset(raylib, 'CloseAudioDevice', function()
    ffi.C.CloseAudioDevice()
end)

rawset(raylib, 'IsAudioDeviceReady', function()
    return ffi.C.IsAudioDeviceReady()
end)

rawset(raylib, 'SetMasterVolume', function(a1)
    ffi.C.SetMasterVolume(a1)
end)

rawset(raylib, 'GetMasterVolume', function()
    return ffi.C.GetMasterVolume()
end)

rawset(raylib, 'LoadWave', function(a1)
    return ffi.C.LoadWave(a1)
end)

rawset(raylib, 'LoadWaveFromMemory', function(a1, a2, a3)
    local _a2 = _pbytes(a2)
    return ffi.C.LoadWaveFromMemory(a1, _a2, a3)
end)

rawset(raylib, 'IsWaveValid', function(a1)
    local _a1 = _sv_Wave(a1)
    return ffi.C.IsWaveValid(_a1)
end)

rawset(raylib, 'LoadSound', function(a1)
    return ffi.C.LoadSound(a1)
end)

rawset(raylib, 'LoadSoundFromWave', function(a1)
    local _a1 = _sv_Wave(a1)
    return ffi.C.LoadSoundFromWave(_a1)
end)

rawset(raylib, 'LoadSoundAlias', function(a1)
    local _a1 = _sv_Sound(a1)
    return ffi.C.LoadSoundAlias(_a1)
end)

rawset(raylib, 'IsSoundValid', function(a1)
    local _a1 = _sv_Sound(a1)
    return ffi.C.IsSoundValid(_a1)
end)

rawset(raylib, 'UpdateSound', function(a1, a2, a3)
    local _a1 = _sv_Sound(a1)
    local _a2 = _pvoid(a2)
    ffi.C.UpdateSound(_a1, _a2, a3)
end)

rawset(raylib, 'UnloadWave', function(a1)
    local _a1 = _sv_Wave(a1)
    ffi.C.UnloadWave(_a1)
end)

rawset(raylib, 'UnloadSound', function(a1)
    local _a1 = _sv_Sound(a1)
    ffi.C.UnloadSound(_a1)
end)

rawset(raylib, 'UnloadSoundAlias', function(a1)
    local _a1 = _sv_Sound(a1)
    ffi.C.UnloadSoundAlias(_a1)
end)

rawset(raylib, 'ExportWave', function(a1, a2)
    local _a1 = _sv_Wave(a1)
    return ffi.C.ExportWave(_a1, a2)
end)

rawset(raylib, 'ExportWaveAsCode', function(a1, a2)
    local _a1 = _sv_Wave(a1)
    return ffi.C.ExportWaveAsCode(_a1, a2)
end)

rawset(raylib, 'PlaySound', function(a1)
    local _a1 = _sv_Sound(a1)
    ffi.C.PlaySound(_a1)
end)

rawset(raylib, 'StopSound', function(a1)
    local _a1 = _sv_Sound(a1)
    ffi.C.StopSound(_a1)
end)

rawset(raylib, 'PauseSound', function(a1)
    local _a1 = _sv_Sound(a1)
    ffi.C.PauseSound(_a1)
end)

rawset(raylib, 'ResumeSound', function(a1)
    local _a1 = _sv_Sound(a1)
    ffi.C.ResumeSound(_a1)
end)

rawset(raylib, 'IsSoundPlaying', function(a1)
    local _a1 = _sv_Sound(a1)
    return ffi.C.IsSoundPlaying(_a1)
end)

rawset(raylib, 'SetSoundVolume', function(a1, a2)
    local _a1 = _sv_Sound(a1)
    ffi.C.SetSoundVolume(_a1, a2)
end)

rawset(raylib, 'SetSoundPitch', function(a1, a2)
    local _a1 = _sv_Sound(a1)
    ffi.C.SetSoundPitch(_a1, a2)
end)

rawset(raylib, 'SetSoundPan', function(a1, a2)
    local _a1 = _sv_Sound(a1)
    ffi.C.SetSoundPan(_a1, a2)
end)

rawset(raylib, 'WaveCopy', function(a1)
    local _a1 = _sv_Wave(a1)
    return ffi.C.WaveCopy(_a1)
end)

rawset(raylib, 'WaveCrop', function(a1, a2, a3)
    local _a1 = _sp_Wave(a1)
    ffi.C.WaveCrop(_a1, a2, a3)
    _sb_Wave(_a1, a1)
end)

rawset(raylib, 'WaveFormat', function(a1, a2, a3, a4)
    local _a1 = _sp_Wave(a1)
    ffi.C.WaveFormat(_a1, a2, a3, a4)
    _sb_Wave(_a1, a1)
end)

rawset(raylib, 'LoadWaveSamples', function(a1)
    local _a1 = _sv_Wave(a1)
    return ffi.C.LoadWaveSamples(_a1)
end)

rawset(raylib, 'UnloadWaveSamples', function(a1)
    local _a1 = _p_float(a1, true)
    ffi.C.UnloadWaveSamples(_a1)
    _b_float(_a1, a1)
end)

rawset(raylib, 'LoadMusicStream', function(a1)
    return ffi.C.LoadMusicStream(a1)
end)

rawset(raylib, 'LoadMusicStreamFromMemory', function(a1, a2, a3)
    local _a2 = _pbytes(a2)
    return ffi.C.LoadMusicStreamFromMemory(a1, _a2, a3)
end)

rawset(raylib, 'IsMusicValid', function(a1)
    local _a1 = _sv_Music(a1)
    return ffi.C.IsMusicValid(_a1)
end)

rawset(raylib, 'UnloadMusicStream', function(a1)
    local _a1 = _sv_Music(a1)
    ffi.C.UnloadMusicStream(_a1)
end)

rawset(raylib, 'PlayMusicStream', function(a1)
    local _a1 = _sv_Music(a1)
    ffi.C.PlayMusicStream(_a1)
end)

rawset(raylib, 'IsMusicStreamPlaying', function(a1)
    local _a1 = _sv_Music(a1)
    return ffi.C.IsMusicStreamPlaying(_a1)
end)

rawset(raylib, 'UpdateMusicStream', function(a1)
    local _a1 = _sv_Music(a1)
    ffi.C.UpdateMusicStream(_a1)
end)

rawset(raylib, 'StopMusicStream', function(a1)
    local _a1 = _sv_Music(a1)
    ffi.C.StopMusicStream(_a1)
end)

rawset(raylib, 'PauseMusicStream', function(a1)
    local _a1 = _sv_Music(a1)
    ffi.C.PauseMusicStream(_a1)
end)

rawset(raylib, 'ResumeMusicStream', function(a1)
    local _a1 = _sv_Music(a1)
    ffi.C.ResumeMusicStream(_a1)
end)

rawset(raylib, 'SeekMusicStream', function(a1, a2)
    local _a1 = _sv_Music(a1)
    ffi.C.SeekMusicStream(_a1, a2)
end)

rawset(raylib, 'SetMusicVolume', function(a1, a2)
    local _a1 = _sv_Music(a1)
    ffi.C.SetMusicVolume(_a1, a2)
end)

rawset(raylib, 'SetMusicPitch', function(a1, a2)
    local _a1 = _sv_Music(a1)
    ffi.C.SetMusicPitch(_a1, a2)
end)

rawset(raylib, 'SetMusicPan', function(a1, a2)
    local _a1 = _sv_Music(a1)
    ffi.C.SetMusicPan(_a1, a2)
end)

rawset(raylib, 'GetMusicTimeLength', function(a1)
    local _a1 = _sv_Music(a1)
    return ffi.C.GetMusicTimeLength(_a1)
end)

rawset(raylib, 'GetMusicTimePlayed', function(a1)
    local _a1 = _sv_Music(a1)
    return ffi.C.GetMusicTimePlayed(_a1)
end)

rawset(raylib, 'LoadAudioStream', function(a1, a2, a3)
    return ffi.C.LoadAudioStream(a1, a2, a3)
end)

rawset(raylib, 'IsAudioStreamValid', function(a1)
    local _a1 = _sv_AudioStream(a1)
    return ffi.C.IsAudioStreamValid(_a1)
end)

rawset(raylib, 'UnloadAudioStream', function(a1)
    local _a1 = _sv_AudioStream(a1)
    ffi.C.UnloadAudioStream(_a1)
end)

rawset(raylib, 'UpdateAudioStream', function(a1, a2, a3)
    local _a1 = _sv_AudioStream(a1)
    local _a2 = _pvoid(a2)
    ffi.C.UpdateAudioStream(_a1, _a2, a3)
end)

rawset(raylib, 'IsAudioStreamProcessed', function(a1)
    local _a1 = _sv_AudioStream(a1)
    return ffi.C.IsAudioStreamProcessed(_a1)
end)

rawset(raylib, 'PlayAudioStream', function(a1)
    local _a1 = _sv_AudioStream(a1)
    ffi.C.PlayAudioStream(_a1)
end)

rawset(raylib, 'PauseAudioStream', function(a1)
    local _a1 = _sv_AudioStream(a1)
    ffi.C.PauseAudioStream(_a1)
end)

rawset(raylib, 'ResumeAudioStream', function(a1)
    local _a1 = _sv_AudioStream(a1)
    ffi.C.ResumeAudioStream(_a1)
end)

rawset(raylib, 'IsAudioStreamPlaying', function(a1)
    local _a1 = _sv_AudioStream(a1)
    return ffi.C.IsAudioStreamPlaying(_a1)
end)

rawset(raylib, 'StopAudioStream', function(a1)
    local _a1 = _sv_AudioStream(a1)
    ffi.C.StopAudioStream(_a1)
end)

rawset(raylib, 'SetAudioStreamVolume', function(a1, a2)
    local _a1 = _sv_AudioStream(a1)
    ffi.C.SetAudioStreamVolume(_a1, a2)
end)

rawset(raylib, 'SetAudioStreamPitch', function(a1, a2)
    local _a1 = _sv_AudioStream(a1)
    ffi.C.SetAudioStreamPitch(_a1, a2)
end)

rawset(raylib, 'SetAudioStreamPan', function(a1, a2)
    local _a1 = _sv_AudioStream(a1)
    ffi.C.SetAudioStreamPan(_a1, a2)
end)

rawset(raylib, 'SetAudioStreamBufferSizeDefault', function(a1)
    ffi.C.SetAudioStreamBufferSizeDefault(a1)
end)

rawset(raylib, 'SetAudioStreamCallback', function(a1, a2)
    local _a1 = _sv_AudioStream(a1)
    local _a2 = _cb('AudioCallback', a2)
    ffi.C.SetAudioStreamCallback(_a1, _a2)
end)

rawset(raylib, 'AttachAudioStreamProcessor', function(a1, a2)
    local _a1 = _sv_AudioStream(a1)
    local _a2 = _cb('AudioCallback', a2)
    ffi.C.AttachAudioStreamProcessor(_a1, _a2)
end)

rawset(raylib, 'DetachAudioStreamProcessor', function(a1, a2)
    local _a1 = _sv_AudioStream(a1)
    local _a2 = _cb('AudioCallback', a2)
    ffi.C.DetachAudioStreamProcessor(_a1, _a2)
end)

rawset(raylib, 'AttachAudioMixedProcessor', function(a1)
    local _a1 = _cb('AudioCallback', a1)
    ffi.C.AttachAudioMixedProcessor(_a1)
end)

rawset(raylib, 'DetachAudioMixedProcessor', function(a1)
    local _a1 = _cb('AudioCallback', a1)
    ffi.C.DetachAudioMixedProcessor(_a1)
end)

-- ========================================================
-- Readonly module table
-- ========================================================

setmetatable(raylib, {
    __newindex = function()
        error("raylib table is readonly", 2)
    end
})

return raylib
