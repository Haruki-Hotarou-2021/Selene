-- AUTO-GENERATED FILE.
-- Module: rlgl
-- Raylib version: 5.6-dev
-- Binding generator: 1.4.0
-- DO NOT EDIT MANUALLY.

local ffi = require("ffi")

-- Depends on raylib for shared types
local _raylib = require("raylib")

ffi.cdef[[





/* Enums */

/* OpenGL version */
typedef enum {
    RL_OPENGL_11_SOFTWARE = 0, /* Software rendering */
    RL_OPENGL_11 = 1, /* OpenGL 1.1 */
    RL_OPENGL_21 = 2, /* OpenGL 2.1 (GLSL 120) */
    RL_OPENGL_33 = 3, /* OpenGL 3.3 (GLSL 330) */
    RL_OPENGL_43 = 4, /* OpenGL 4.3 (using GLSL 330) */
    RL_OPENGL_ES_20 = 5, /* OpenGL ES 2.0 (GLSL 100) */
    RL_OPENGL_ES_30 = 6 /* OpenGL ES 3.0 (GLSL 300 es) */
} rlGlVersion;

/* Trace log level */
typedef enum {
    RL_LOG_ALL = 0, /* Display all logs */
    RL_LOG_TRACE = 1, /* Trace logging, intended for internal use only */
    RL_LOG_DEBUG = 2, /* Debug logging, used for internal debugging, it should be disabled on release builds */
    RL_LOG_INFO = 3, /* Info logging, used for program execution info */
    RL_LOG_WARNING = 4, /* Warning logging, used on recoverable failures */
    RL_LOG_ERROR = 5, /* Error logging, used on unrecoverable failures */
    RL_LOG_FATAL = 6, /* Fatal logging, used to abort program: exit(EXIT_FAILURE) */
    RL_LOG_NONE = 7 /* Disable logging */
} rlTraceLogLevel;

/* Texture pixel formats */
typedef enum {
    RL_PIXELFORMAT_UNCOMPRESSED_GRAYSCALE = 1, /* 8 bit per pixel (no alpha) */
    RL_PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA = 2, /* 8*2 bpp (2 channels) */
    RL_PIXELFORMAT_UNCOMPRESSED_R5G6B5 = 3, /* 16 bpp */
    RL_PIXELFORMAT_UNCOMPRESSED_R8G8B8 = 4, /* 24 bpp */
    RL_PIXELFORMAT_UNCOMPRESSED_R5G5B5A1 = 5, /* 16 bpp (1 bit alpha) */
    RL_PIXELFORMAT_UNCOMPRESSED_R4G4B4A4 = 6, /* 16 bpp (4 bit alpha) */
    RL_PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 = 7, /* 32 bpp */
    RL_PIXELFORMAT_UNCOMPRESSED_R32 = 8, /* 32 bpp (1 channel - float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R32G32B32 = 9, /* 32*3 bpp (3 channels - float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R32G32B32A32 = 10, /* 32*4 bpp (4 channels - float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R16 = 11, /* 16 bpp (1 channel - half float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16 = 12, /* 16*3 bpp (3 channels - half float) */
    RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16A16 = 13, /* 16*4 bpp (4 channels - half float) */
    RL_PIXELFORMAT_COMPRESSED_DXT1_RGB = 14, /* 4 bpp (no alpha) */
    RL_PIXELFORMAT_COMPRESSED_DXT1_RGBA = 15, /* 4 bpp (1 bit alpha) */
    RL_PIXELFORMAT_COMPRESSED_DXT3_RGBA = 16, /* 8 bpp */
    RL_PIXELFORMAT_COMPRESSED_DXT5_RGBA = 17, /* 8 bpp */
    RL_PIXELFORMAT_COMPRESSED_ETC1_RGB = 18, /* 4 bpp */
    RL_PIXELFORMAT_COMPRESSED_ETC2_RGB = 19, /* 4 bpp */
    RL_PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA = 20, /* 8 bpp */
    RL_PIXELFORMAT_COMPRESSED_PVRT_RGB = 21, /* 4 bpp */
    RL_PIXELFORMAT_COMPRESSED_PVRT_RGBA = 22, /* 4 bpp */
    RL_PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA = 23, /* 8 bpp */
    RL_PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA = 24 /* 2 bpp */
} rlPixelFormat;

/* Texture parameters: filter mode */
typedef enum {
    RL_TEXTURE_FILTER_POINT = 0, /* No filter, just pixel approximation */
    RL_TEXTURE_FILTER_BILINEAR = 1, /* Linear filtering */
    RL_TEXTURE_FILTER_TRILINEAR = 2, /* Trilinear filtering (linear with mipmaps) */
    RL_TEXTURE_FILTER_ANISOTROPIC_4X = 3, /* Anisotropic filtering 4x */
    RL_TEXTURE_FILTER_ANISOTROPIC_8X = 4, /* Anisotropic filtering 8x */
    RL_TEXTURE_FILTER_ANISOTROPIC_16X = 5 /* Anisotropic filtering 16x */
} rlTextureFilter;

/* Color blending modes (pre-defined) */
typedef enum {
    RL_BLEND_ALPHA = 0, /* Blend textures considering alpha (default) */
    RL_BLEND_ADDITIVE = 1, /* Blend textures adding colors */
    RL_BLEND_MULTIPLIED = 2, /* Blend textures multiplying colors */
    RL_BLEND_ADD_COLORS = 3, /* Blend textures adding colors (alternative) */
    RL_BLEND_SUBTRACT_COLORS = 4, /* Blend textures subtracting colors (alternative) */
    RL_BLEND_ALPHA_PREMULTIPLY = 5, /* Blend premultiplied textures considering alpha */
    RL_BLEND_CUSTOM = 6, /* Blend textures using custom src/dst factors (use rlSetBlendFactors()) */
    RL_BLEND_CUSTOM_SEPARATE = 7 /* Blend textures using custom src/dst factors (use rlSetBlendFactorsSeparate()) */
} rlBlendMode;

/* Shader location point type */
typedef enum {
    RL_SHADER_LOC_VERTEX_POSITION = 0, /* Shader location: vertex attribute: position */
    RL_SHADER_LOC_VERTEX_TEXCOORD01 = 1, /* Shader location: vertex attribute: texcoord01 */
    RL_SHADER_LOC_VERTEX_TEXCOORD02 = 2, /* Shader location: vertex attribute: texcoord02 */
    RL_SHADER_LOC_VERTEX_NORMAL = 3, /* Shader location: vertex attribute: normal */
    RL_SHADER_LOC_VERTEX_TANGENT = 4, /* Shader location: vertex attribute: tangent */
    RL_SHADER_LOC_VERTEX_COLOR = 5, /* Shader location: vertex attribute: color */
    RL_SHADER_LOC_MATRIX_MVP = 6, /* Shader location: matrix uniform: model-view-projection */
    RL_SHADER_LOC_MATRIX_VIEW = 7, /* Shader location: matrix uniform: view (camera transform) */
    RL_SHADER_LOC_MATRIX_PROJECTION = 8, /* Shader location: matrix uniform: projection */
    RL_SHADER_LOC_MATRIX_MODEL = 9, /* Shader location: matrix uniform: model (transform) */
    RL_SHADER_LOC_MATRIX_NORMAL = 10, /* Shader location: matrix uniform: normal */
    RL_SHADER_LOC_VECTOR_VIEW = 11, /* Shader location: vector uniform: view */
    RL_SHADER_LOC_COLOR_DIFFUSE = 12, /* Shader location: vector uniform: diffuse color */
    RL_SHADER_LOC_COLOR_SPECULAR = 13, /* Shader location: vector uniform: specular color */
    RL_SHADER_LOC_COLOR_AMBIENT = 14, /* Shader location: vector uniform: ambient color */
    RL_SHADER_LOC_MAP_ALBEDO = 15, /* Shader location: sampler2d texture: albedo (same as: RL_SHADER_LOC_MAP_DIFFUSE) */
    RL_SHADER_LOC_MAP_METALNESS = 16, /* Shader location: sampler2d texture: metalness (same as: RL_SHADER_LOC_MAP_SPECULAR) */
    RL_SHADER_LOC_MAP_NORMAL = 17, /* Shader location: sampler2d texture: normal */
    RL_SHADER_LOC_MAP_ROUGHNESS = 18, /* Shader location: sampler2d texture: roughness */
    RL_SHADER_LOC_MAP_OCCLUSION = 19, /* Shader location: sampler2d texture: occlusion */
    RL_SHADER_LOC_MAP_EMISSION = 20, /* Shader location: sampler2d texture: emission */
    RL_SHADER_LOC_MAP_HEIGHT = 21, /* Shader location: sampler2d texture: height */
    RL_SHADER_LOC_MAP_CUBEMAP = 22, /* Shader location: samplerCube texture: cubemap */
    RL_SHADER_LOC_MAP_IRRADIANCE = 23, /* Shader location: samplerCube texture: irradiance */
    RL_SHADER_LOC_MAP_PREFILTER = 24, /* Shader location: samplerCube texture: prefilter */
    RL_SHADER_LOC_MAP_BRDF = 25 /* Shader location: sampler2d texture: brdf */
} rlShaderLocationIndex;

/* Shader uniform data type */
typedef enum {
    RL_SHADER_UNIFORM_FLOAT = 0, /* Shader uniform type: float */
    RL_SHADER_UNIFORM_VEC2 = 1, /* Shader uniform type: vec2 (2 float) */
    RL_SHADER_UNIFORM_VEC3 = 2, /* Shader uniform type: vec3 (3 float) */
    RL_SHADER_UNIFORM_VEC4 = 3, /* Shader uniform type: vec4 (4 float) */
    RL_SHADER_UNIFORM_INT = 4, /* Shader uniform type: int */
    RL_SHADER_UNIFORM_IVEC2 = 5, /* Shader uniform type: ivec2 (2 int) */
    RL_SHADER_UNIFORM_IVEC3 = 6, /* Shader uniform type: ivec3 (3 int) */
    RL_SHADER_UNIFORM_IVEC4 = 7, /* Shader uniform type: ivec4 (4 int) */
    RL_SHADER_UNIFORM_UINT = 8, /* Shader uniform type: unsigned int */
    RL_SHADER_UNIFORM_UIVEC2 = 9, /* Shader uniform type: uivec2 (2 unsigned int) */
    RL_SHADER_UNIFORM_UIVEC3 = 10, /* Shader uniform type: uivec3 (3 unsigned int) */
    RL_SHADER_UNIFORM_UIVEC4 = 11, /* Shader uniform type: uivec4 (4 unsigned int) */
    RL_SHADER_UNIFORM_SAMPLER2D = 12 /* Shader uniform type: sampler2d */
} rlShaderUniformDataType;

/* Shader attribute data types */
typedef enum {
    RL_SHADER_ATTRIB_FLOAT = 0, /* Shader attribute type: float */
    RL_SHADER_ATTRIB_VEC2 = 1, /* Shader attribute type: vec2 (2 float) */
    RL_SHADER_ATTRIB_VEC3 = 2, /* Shader attribute type: vec3 (3 float) */
    RL_SHADER_ATTRIB_VEC4 = 3 /* Shader attribute type: vec4 (4 float) */
} rlShaderAttributeDataType;

/* Framebuffer attachment type */
typedef enum {
    RL_ATTACHMENT_COLOR_CHANNEL0 = 0, /* Framebuffer attachment type: color 0 */
    RL_ATTACHMENT_COLOR_CHANNEL1 = 1, /* Framebuffer attachment type: color 1 */
    RL_ATTACHMENT_COLOR_CHANNEL2 = 2, /* Framebuffer attachment type: color 2 */
    RL_ATTACHMENT_COLOR_CHANNEL3 = 3, /* Framebuffer attachment type: color 3 */
    RL_ATTACHMENT_COLOR_CHANNEL4 = 4, /* Framebuffer attachment type: color 4 */
    RL_ATTACHMENT_COLOR_CHANNEL5 = 5, /* Framebuffer attachment type: color 5 */
    RL_ATTACHMENT_COLOR_CHANNEL6 = 6, /* Framebuffer attachment type: color 6 */
    RL_ATTACHMENT_COLOR_CHANNEL7 = 7, /* Framebuffer attachment type: color 7 */
    RL_ATTACHMENT_DEPTH = 100, /* Framebuffer attachment type: depth */
    RL_ATTACHMENT_STENCIL = 200 /* Framebuffer attachment type: stencil */
} rlFramebufferAttachType;

/* Framebuffer texture attachment type */
typedef enum {
    RL_ATTACHMENT_CUBEMAP_POSITIVE_X = 0, /* Framebuffer texture attachment type: cubemap, +X side */
    RL_ATTACHMENT_CUBEMAP_NEGATIVE_X = 1, /* Framebuffer texture attachment type: cubemap, -X side */
    RL_ATTACHMENT_CUBEMAP_POSITIVE_Y = 2, /* Framebuffer texture attachment type: cubemap, +Y side */
    RL_ATTACHMENT_CUBEMAP_NEGATIVE_Y = 3, /* Framebuffer texture attachment type: cubemap, -Y side */
    RL_ATTACHMENT_CUBEMAP_POSITIVE_Z = 4, /* Framebuffer texture attachment type: cubemap, +Z side */
    RL_ATTACHMENT_CUBEMAP_NEGATIVE_Z = 5, /* Framebuffer texture attachment type: cubemap, -Z side */
    RL_ATTACHMENT_TEXTURE2D = 100, /* Framebuffer texture attachment type: texture2d */
    RL_ATTACHMENT_RENDERBUFFER = 200 /* Framebuffer texture attachment type: renderbuffer */
} rlFramebufferAttachTextureType;

/* Face culling mode */
typedef enum {
    RL_CULL_FACE_FRONT = 0,
    RL_CULL_FACE_BACK = 1
} rlCullMode;

/* Structure forward declarations */

typedef struct rlVertexBuffer rlVertexBuffer;
typedef struct rlDrawCall rlDrawCall;
typedef struct rlRenderBatch rlRenderBatch;

/* Callbacks */

/* OpenGL extension functions loader signature (same as GLADloadproc) */
typedef void* (*rlglLoadProc)(const char* name);

/* Struct definitions */

/* Dynamic vertex buffers (position + texcoords + colors + indices arrays) */
struct rlVertexBuffer {
    int elementCount; /* Number of elements in the buffer (QUADS) */
    float* vertices; /* Vertex position (XYZ - 3 components per vertex) (shader-location = 0) */
    float* texcoords; /* Vertex texture coordinates (UV - 2 components per vertex) (shader-location = 1) */
    float* normals; /* Vertex normal (XYZ - 3 components per vertex) (shader-location = 2) */
    unsigned char* colors; /* Vertex colors (RGBA - 4 components per vertex) (shader-location = 3) */
    unsigned short* indices; /* Vertex indices (in case vertex data comes indexed) (6 indices per quad) */
    unsigned int vaoId; /* OpenGL Vertex Array Object id */
    unsigned int vboId[5]; /* OpenGL Vertex Buffer Objects id (5 types of vertex data) */
};

/* of those state-change happens (this is done in core module) */
struct rlDrawCall {
    int mode; /* Drawing mode: LINES, TRIANGLES, QUADS */
    int vertexCount; /* Number of vertex of the draw */
    int vertexAlignment; /* Number of vertex required for index alignment (LINES, TRIANGLES) */
    unsigned int textureId; /* Texture id to be used on the draw -> Use to create new draw call if changes */
};

/* rlRenderBatch type */
struct rlRenderBatch {
    int bufferCount; /* Number of vertex buffers (multi-buffering support) */
    int currentBuffer; /* Current buffer tracking in case of multi-buffering */
    rlVertexBuffer* vertexBuffer; /* Dynamic buffer(s) for vertex data */
    rlDrawCall* draws; /* Draw calls array, depends on textureId */
    int drawCounter; /* Draw calls counter */
    float currentDepth; /* Current depth value for next draw */
};

/* API */

/* Choose the current matrix to be transformed */
void rlMatrixMode(int mode);
/* Push the current matrix to stack */
void rlPushMatrix(void);
/* Pop latest inserted matrix from stack */
void rlPopMatrix(void);
/* Reset current matrix to identity matrix */
void rlLoadIdentity(void);
/* Multiply the current matrix by a translation matrix */
void rlTranslatef(float x, float y, float z);
/* Multiply the current matrix by a rotation matrix */
void rlRotatef(float angle, float x, float y, float z);
/* Multiply the current matrix by a scaling matrix */
void rlScalef(float x, float y, float z);
/* Multiply the current matrix by another matrix */
void rlMultMatrixf(const float* matf);
void rlFrustum(double left, double right, double bottom, double top, double znear, double zfar);
void rlOrtho(double left, double right, double bottom, double top, double znear, double zfar);
/* Set the viewport area */
void rlViewport(int x, int y, int width, int height);
/* Set clip planes distances */
void rlSetClipPlanes(double nearPlane, double farPlane);
/* Get cull plane distance near */
double rlGetCullDistanceNear(void);
/* Get cull plane distance far */
double rlGetCullDistanceFar(void);
/* Initialize drawing mode (how to organize vertex) */
void rlBegin(int mode);
/* Finish vertex providing */
void rlEnd(void);
/* Define one vertex (position) - 2 int */
void rlVertex2i(int x, int y);
/* Define one vertex (position) - 2 float */
void rlVertex2f(float x, float y);
/* Define one vertex (position) - 3 float */
void rlVertex3f(float x, float y, float z);
/* Define one vertex (texture coordinate) - 2 float */
void rlTexCoord2f(float x, float y);
/* Define one vertex (normal) - 3 float */
void rlNormal3f(float x, float y, float z);
/* Define one vertex (color) - 4 byte */
void rlColor4ub(unsigned char r, unsigned char g, unsigned char b, unsigned char a);
/* Define one vertex (color) - 3 float */
void rlColor3f(float x, float y, float z);
/* Define one vertex (color) - 4 float */
void rlColor4f(float x, float y, float z, float w);
/* Enable vertex array (VAO, if supported) */
bool rlEnableVertexArray(unsigned int vaoId);
/* Disable vertex array (VAO, if supported) */
void rlDisableVertexArray(void);
/* Enable vertex buffer (VBO) */
void rlEnableVertexBuffer(unsigned int id);
/* Disable vertex buffer (VBO) */
void rlDisableVertexBuffer(void);
/* Enable vertex buffer element (VBO element) */
void rlEnableVertexBufferElement(unsigned int id);
/* Disable vertex buffer element (VBO element) */
void rlDisableVertexBufferElement(void);
/* Enable vertex attribute index */
void rlEnableVertexAttribute(unsigned int index);
/* Disable vertex attribute index */
void rlDisableVertexAttribute(unsigned int index);
/* Enable attribute state pointer */
void rlEnableStatePointer(int vertexAttribType, void* buffer);
/* Disable attribute state pointer */
void rlDisableStatePointer(int vertexAttribType);
/* Select and active a texture slot */
void rlActiveTextureSlot(int slot);
/* Enable texture */
void rlEnableTexture(unsigned int id);
/* Disable texture */
void rlDisableTexture(void);
/* Enable texture cubemap */
void rlEnableTextureCubemap(unsigned int id);
/* Disable texture cubemap */
void rlDisableTextureCubemap(void);
/* Set texture parameters (filter, wrap) */
void rlTextureParameters(unsigned int id, int param, int value);
/* Set cubemap parameters (filter, wrap) */
void rlCubemapParameters(unsigned int id, int param, int value);
/* Enable shader program */
void rlEnableShader(unsigned int id);
/* Disable shader program */
void rlDisableShader(void);
/* Enable render texture (fbo) */
void rlEnableFramebuffer(unsigned int id);
/* Disable render texture (fbo), return to default framebuffer */
void rlDisableFramebuffer(void);
/* Get the currently active render texture (fbo), 0 for default framebuffer */
unsigned int rlGetActiveFramebuffer(void);
/* Activate multiple draw color buffers */
void rlActiveDrawBuffers(int count);
/* Blit active framebuffer to main framebuffer */
void rlBlitFramebuffer(int srcX, int srcY, int srcWidth, int srcHeight, int dstX, int dstY, int dstWidth, int dstHeight, int bufferMask);
/* Bind framebuffer (FBO) */
void rlBindFramebuffer(unsigned int target, unsigned int framebuffer);
/* Enable color blending */
void rlEnableColorBlend(void);
/* Disable color blending */
void rlDisableColorBlend(void);
/* Enable depth test */
void rlEnableDepthTest(void);
/* Disable depth test */
void rlDisableDepthTest(void);
/* Enable depth write */
void rlEnableDepthMask(void);
/* Disable depth write */
void rlDisableDepthMask(void);
/* Enable backface culling */
void rlEnableBackfaceCulling(void);
/* Disable backface culling */
void rlDisableBackfaceCulling(void);
/* Color mask control */
void rlColorMask(bool r, bool g, bool b, bool a);
/* Set face culling mode */
void rlSetCullFace(int mode);
/* Enable scissor test */
void rlEnableScissorTest(void);
/* Disable scissor test */
void rlDisableScissorTest(void);
/* Scissor test */
void rlScissor(int x, int y, int width, int height);
/* Enable point mode */
void rlEnablePointMode(void);
/* Disable point mode */
void rlDisablePointMode(void);
/* Set the point drawing size */
void rlSetPointSize(float size);
/* Get the point drawing size */
float rlGetPointSize(void);
/* Enable wire mode */
void rlEnableWireMode(void);
/* Disable wire mode */
void rlDisableWireMode(void);
/* Set the line drawing width */
void rlSetLineWidth(float width);
/* Get the line drawing width */
float rlGetLineWidth(void);
/* Enable line aliasing */
void rlEnableSmoothLines(void);
/* Disable line aliasing */
void rlDisableSmoothLines(void);
/* Enable stereo rendering */
void rlEnableStereoRender(void);
/* Disable stereo rendering */
void rlDisableStereoRender(void);
/* Check if stereo render is enabled */
bool rlIsStereoRenderEnabled(void);
/* Clear color buffer with color */
void rlClearColor(unsigned char r, unsigned char g, unsigned char b, unsigned char a);
/* Clear used screen buffers (color and depth) */
void rlClearScreenBuffers(void);
/* Check and log OpenGL error codes */
void rlCheckErrors(void);
/* Set blending mode */
void rlSetBlendMode(int mode);
/* Set blending mode factor and equation (using OpenGL factors) */
void rlSetBlendFactors(int glSrcFactor, int glDstFactor, int glEquation);
/* Set blending mode factors and equations separately (using OpenGL factors) */
void rlSetBlendFactorsSeparate(int glSrcRGB, int glDstRGB, int glSrcAlpha, int glDstAlpha, int glEqRGB, int glEqAlpha);
/* Initialize rlgl (buffers, shaders, textures, states) */
void rlglInit(int width, int height);
/* De-initialize rlgl (buffers, shaders, textures) */
void rlglClose(void);
/* Load OpenGL extensions (loader function required) */
void rlLoadExtensions(void* loader);
/* Get OpenGL procedure address */
void* rlGetProcAddress(const char* procName);
/* Get current OpenGL version */
int rlGetVersion(void);
/* Set current framebuffer width */
void rlSetFramebufferWidth(int width);
/* Get default framebuffer width */
int rlGetFramebufferWidth(void);
/* Set current framebuffer height */
void rlSetFramebufferHeight(int height);
/* Get default framebuffer height */
int rlGetFramebufferHeight(void);
/* Get default texture id */
unsigned int rlGetTextureIdDefault(void);
/* Get default shader id */
unsigned int rlGetShaderIdDefault(void);
/* Get default shader locations */
int* rlGetShaderLocsDefault(void);
/* Load a render batch system */
rlRenderBatch rlLoadRenderBatch(int numBuffers, int bufferElements);
/* Unload render batch system */
void rlUnloadRenderBatch(rlRenderBatch batch);
/* Draw render batch data (Update->Draw->Reset) */
void rlDrawRenderBatch(rlRenderBatch* batch);
/* Set the active render batch for rlgl (NULL for default internal) */
void rlSetRenderBatchActive(rlRenderBatch* batch);
/* Update and draw internal render batch */
void rlDrawRenderBatchActive(void);
/* Check internal buffer overflow for a given number of vertex */
bool rlCheckRenderBatchLimit(int vCount);
/* Set current texture for render batch and check buffers limits */
void rlSetTexture(unsigned int id);
/* Load vertex array (vao) if supported */
unsigned int rlLoadVertexArray(void);
/* Load a vertex buffer object */
unsigned int rlLoadVertexBuffer(const void* buffer, int size, bool dynamic);
/* Load vertex buffer elements object */
unsigned int rlLoadVertexBufferElement(const void* buffer, int size, bool dynamic);
/* Update vertex buffer object data on GPU buffer */
void rlUpdateVertexBuffer(unsigned int bufferId, const void* data, int dataSize, int offset);
/* Update vertex buffer elements data on GPU buffer */
void rlUpdateVertexBufferElements(unsigned int id, const void* data, int dataSize, int offset);
/* Unload vertex array (vao) */
void rlUnloadVertexArray(unsigned int vaoId);
/* Unload vertex buffer object */
void rlUnloadVertexBuffer(unsigned int vboId);
/* Set vertex attribute data configuration */
void rlSetVertexAttribute(unsigned int index, int compSize, int type, bool normalized, int stride, int offset);
/* Set vertex attribute data divisor */
void rlSetVertexAttributeDivisor(unsigned int index, int divisor);
/* Set vertex attribute default value, when attribute to provided */
void rlSetVertexAttributeDefault(int locIndex, const void* value, int attribType, int count);
/* Draw vertex array (currently active vao) */
void rlDrawVertexArray(int offset, int count);
/* Draw vertex array elements */
void rlDrawVertexArrayElements(int offset, int count, const void* buffer);
/* Draw vertex array (currently active vao) with instancing */
void rlDrawVertexArrayInstanced(int offset, int count, int instances);
/* Draw vertex array elements with instancing */
void rlDrawVertexArrayElementsInstanced(int offset, int count, const void* buffer, int instances);
/* Load texture data */
unsigned int rlLoadTexture(const void* data, int width, int height, int format, int mipmapCount);
/* Load depth texture/renderbuffer (to be attached to fbo) */
unsigned int rlLoadTextureDepth(int width, int height, bool useRenderBuffer);
/* Load texture cubemap data */
unsigned int rlLoadTextureCubemap(const void* data, int size, int format, int mipmapCount);
/* Update texture with new data on GPU */
void rlUpdateTexture(unsigned int id, int offsetX, int offsetY, int width, int height, int format, const void* data);
/* Get OpenGL internal formats */
void rlGetGlTextureFormats(int format, unsigned int* glInternalFormat, unsigned int* glFormat, unsigned int* glType);
/* Get name string for pixel format */
const char* rlGetPixelFormatName(unsigned int format);
/* Unload texture from GPU memory */
void rlUnloadTexture(unsigned int id);
/* Generate mipmap data for selected texture */
void rlGenTextureMipmaps(unsigned int id, int width, int height, int format, int* mipmaps);
/* Read texture pixel data */
void* rlReadTexturePixels(unsigned int id, int width, int height, int format);
/* Read screen pixel data (color buffer) */
unsigned char* rlReadScreenPixels(int width, int height);
/* Load an empty framebuffer */
unsigned int rlLoadFramebuffer(void);
/* Attach texture/renderbuffer to a framebuffer */
void rlFramebufferAttach(unsigned int fboId, unsigned int texId, int attachType, int texType, int mipLevel);
/* Verify framebuffer is complete */
bool rlFramebufferComplete(unsigned int id);
/* Delete framebuffer from GPU */
void rlUnloadFramebuffer(unsigned int id);
/* Copy framebuffer pixel data to internal buffer */
void rlCopyFramebuffer(int x, int y, int width, int height, int format, void* pixels);
/* Resize internal framebuffer */
void rlResizeFramebuffer(int width, int height);
/* Load shader from code strings */
unsigned int rlLoadShaderCode(const char* vsCode, const char* fsCode);
/* Compile custom shader and return shader id (type: RL_VERTEX_SHADER, RL_FRAGMENT_SHADER, RL_COMPUTE_SHADER) */
unsigned int rlCompileShader(const char* shaderCode, int type);
/* Load custom shader program */
unsigned int rlLoadShaderProgram(unsigned int vShaderId, unsigned int fShaderId);
/* Unload shader program */
void rlUnloadShaderProgram(unsigned int id);
/* Get shader location uniform, requires shader program id */
int rlGetLocationUniform(unsigned int shaderId, const char* uniformName);
/* Get shader location attribute, requires shader program id */
int rlGetLocationAttrib(unsigned int shaderId, const char* attribName);
/* Set shader value uniform */
void rlSetUniform(int locIndex, const void* value, int uniformType, int count);
/* Set shader value matrix */
void rlSetUniformMatrix(int locIndex, Matrix mat);
/* Set shader value matrices */
void rlSetUniformMatrices(int locIndex, const Matrix* mat, int count);
/* Set shader value sampler */
void rlSetUniformSampler(int locIndex, unsigned int textureId);
/* Set shader currently active (id and locations) */
void rlSetShader(unsigned int id, int* locs);
/* Load compute shader program */
unsigned int rlLoadComputeShaderProgram(unsigned int shaderId);
/* Dispatch compute shader (equivalent to *draw* for graphics pipeline) */
void rlComputeShaderDispatch(unsigned int groupX, unsigned int groupY, unsigned int groupZ);
/* Load shader storage buffer object (SSBO) */
unsigned int rlLoadShaderBuffer(unsigned int size, const void* data, int usageHint);
/* Unload shader storage buffer object (SSBO) */
void rlUnloadShaderBuffer(unsigned int ssboId);
/* Update SSBO buffer data */
void rlUpdateShaderBuffer(unsigned int id, const void* data, unsigned int dataSize, unsigned int offset);
/* Bind SSBO buffer */
void rlBindShaderBuffer(unsigned int id, unsigned int index);
/* Read SSBO buffer data (GPU->CPU) */
void rlReadShaderBuffer(unsigned int id, void* dest, unsigned int count, unsigned int offset);
/* Copy SSBO data between buffers */
void rlCopyShaderBuffer(unsigned int destId, unsigned int srcId, unsigned int destOffset, unsigned int srcOffset, unsigned int count);
/* Get SSBO buffer size */
unsigned int rlGetShaderBufferSize(unsigned int id);
/* Bind image texture */
void rlBindImageTexture(unsigned int id, unsigned int index, int format, bool readonly);
/* Get internal modelview matrix */
Matrix rlGetMatrixModelview(void);
/* Get internal projection matrix */
Matrix rlGetMatrixProjection(void);
/* Get internal accumulated transform matrix */
Matrix rlGetMatrixTransform(void);
/* Get internal projection matrix for stereo render (selected eye) */
Matrix rlGetMatrixProjectionStereo(int eye);
/* Get internal view offset matrix for stereo render (selected eye) */
Matrix rlGetMatrixViewOffsetStereo(int eye);
/* Set a custom projection matrix (replaces internal projection matrix) */
void rlSetMatrixProjection(Matrix proj);
/* Set a custom modelview matrix (replaces internal modelview matrix) */
void rlSetMatrixModelview(Matrix view);
/* Set eyes projection matrices for stereo rendering */
void rlSetMatrixProjectionStereo(Matrix right, Matrix left);
/* Set eyes view offsets matrices for stereo rendering */
void rlSetMatrixViewOffsetStereo(Matrix right, Matrix left);
/* Load and draw a cube */
void rlLoadDrawCube(void);
/* Load and draw a quad */
void rlLoadDrawQuad(void);

]]

local rlgl = {}

-- ========================================================
-- FFI helpers
-- ========================================================

function rlgl.new(ctype, ...)
    return ffi.new(ctype, ...)
end

-- ========================================================
-- Enum constants
-- ========================================================

rlgl.RL_OPENGL_11_SOFTWARE = ffi.C.RL_OPENGL_11_SOFTWARE
rlgl.RL_OPENGL_11 = ffi.C.RL_OPENGL_11
rlgl.RL_OPENGL_21 = ffi.C.RL_OPENGL_21
rlgl.RL_OPENGL_33 = ffi.C.RL_OPENGL_33
rlgl.RL_OPENGL_43 = ffi.C.RL_OPENGL_43
rlgl.RL_OPENGL_ES_20 = ffi.C.RL_OPENGL_ES_20
rlgl.RL_OPENGL_ES_30 = ffi.C.RL_OPENGL_ES_30
rlgl.RL_LOG_ALL = ffi.C.RL_LOG_ALL
rlgl.RL_LOG_TRACE = ffi.C.RL_LOG_TRACE
rlgl.RL_LOG_DEBUG = ffi.C.RL_LOG_DEBUG
rlgl.RL_LOG_INFO = ffi.C.RL_LOG_INFO
rlgl.RL_LOG_WARNING = ffi.C.RL_LOG_WARNING
rlgl.RL_LOG_ERROR = ffi.C.RL_LOG_ERROR
rlgl.RL_LOG_FATAL = ffi.C.RL_LOG_FATAL
rlgl.RL_LOG_NONE = ffi.C.RL_LOG_NONE
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_GRAYSCALE = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_GRAYSCALE
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R5G6B5 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R5G6B5
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R8G8B8 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R8G8B8
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R5G5B5A1 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R5G5B5A1
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R4G4B4A4 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R4G4B4A4
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R8G8B8A8
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R32 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R32
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R32G32B32 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R32G32B32
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R32G32B32A32 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R32G32B32A32
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R16 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R16
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16
rlgl.RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16A16 = ffi.C.RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16A16
rlgl.RL_PIXELFORMAT_COMPRESSED_DXT1_RGB = ffi.C.RL_PIXELFORMAT_COMPRESSED_DXT1_RGB
rlgl.RL_PIXELFORMAT_COMPRESSED_DXT1_RGBA = ffi.C.RL_PIXELFORMAT_COMPRESSED_DXT1_RGBA
rlgl.RL_PIXELFORMAT_COMPRESSED_DXT3_RGBA = ffi.C.RL_PIXELFORMAT_COMPRESSED_DXT3_RGBA
rlgl.RL_PIXELFORMAT_COMPRESSED_DXT5_RGBA = ffi.C.RL_PIXELFORMAT_COMPRESSED_DXT5_RGBA
rlgl.RL_PIXELFORMAT_COMPRESSED_ETC1_RGB = ffi.C.RL_PIXELFORMAT_COMPRESSED_ETC1_RGB
rlgl.RL_PIXELFORMAT_COMPRESSED_ETC2_RGB = ffi.C.RL_PIXELFORMAT_COMPRESSED_ETC2_RGB
rlgl.RL_PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA = ffi.C.RL_PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA
rlgl.RL_PIXELFORMAT_COMPRESSED_PVRT_RGB = ffi.C.RL_PIXELFORMAT_COMPRESSED_PVRT_RGB
rlgl.RL_PIXELFORMAT_COMPRESSED_PVRT_RGBA = ffi.C.RL_PIXELFORMAT_COMPRESSED_PVRT_RGBA
rlgl.RL_PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA = ffi.C.RL_PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA
rlgl.RL_PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA = ffi.C.RL_PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA
rlgl.RL_TEXTURE_FILTER_POINT = ffi.C.RL_TEXTURE_FILTER_POINT
rlgl.RL_TEXTURE_FILTER_BILINEAR = ffi.C.RL_TEXTURE_FILTER_BILINEAR
rlgl.RL_TEXTURE_FILTER_TRILINEAR = ffi.C.RL_TEXTURE_FILTER_TRILINEAR
rlgl.RL_TEXTURE_FILTER_ANISOTROPIC_4X = ffi.C.RL_TEXTURE_FILTER_ANISOTROPIC_4X
rlgl.RL_TEXTURE_FILTER_ANISOTROPIC_8X = ffi.C.RL_TEXTURE_FILTER_ANISOTROPIC_8X
rlgl.RL_TEXTURE_FILTER_ANISOTROPIC_16X = ffi.C.RL_TEXTURE_FILTER_ANISOTROPIC_16X
rlgl.RL_BLEND_ALPHA = ffi.C.RL_BLEND_ALPHA
rlgl.RL_BLEND_ADDITIVE = ffi.C.RL_BLEND_ADDITIVE
rlgl.RL_BLEND_MULTIPLIED = ffi.C.RL_BLEND_MULTIPLIED
rlgl.RL_BLEND_ADD_COLORS = ffi.C.RL_BLEND_ADD_COLORS
rlgl.RL_BLEND_SUBTRACT_COLORS = ffi.C.RL_BLEND_SUBTRACT_COLORS
rlgl.RL_BLEND_ALPHA_PREMULTIPLY = ffi.C.RL_BLEND_ALPHA_PREMULTIPLY
rlgl.RL_BLEND_CUSTOM = ffi.C.RL_BLEND_CUSTOM
rlgl.RL_BLEND_CUSTOM_SEPARATE = ffi.C.RL_BLEND_CUSTOM_SEPARATE
rlgl.RL_SHADER_LOC_VERTEX_POSITION = ffi.C.RL_SHADER_LOC_VERTEX_POSITION
rlgl.RL_SHADER_LOC_VERTEX_TEXCOORD01 = ffi.C.RL_SHADER_LOC_VERTEX_TEXCOORD01
rlgl.RL_SHADER_LOC_VERTEX_TEXCOORD02 = ffi.C.RL_SHADER_LOC_VERTEX_TEXCOORD02
rlgl.RL_SHADER_LOC_VERTEX_NORMAL = ffi.C.RL_SHADER_LOC_VERTEX_NORMAL
rlgl.RL_SHADER_LOC_VERTEX_TANGENT = ffi.C.RL_SHADER_LOC_VERTEX_TANGENT
rlgl.RL_SHADER_LOC_VERTEX_COLOR = ffi.C.RL_SHADER_LOC_VERTEX_COLOR
rlgl.RL_SHADER_LOC_MATRIX_MVP = ffi.C.RL_SHADER_LOC_MATRIX_MVP
rlgl.RL_SHADER_LOC_MATRIX_VIEW = ffi.C.RL_SHADER_LOC_MATRIX_VIEW
rlgl.RL_SHADER_LOC_MATRIX_PROJECTION = ffi.C.RL_SHADER_LOC_MATRIX_PROJECTION
rlgl.RL_SHADER_LOC_MATRIX_MODEL = ffi.C.RL_SHADER_LOC_MATRIX_MODEL
rlgl.RL_SHADER_LOC_MATRIX_NORMAL = ffi.C.RL_SHADER_LOC_MATRIX_NORMAL
rlgl.RL_SHADER_LOC_VECTOR_VIEW = ffi.C.RL_SHADER_LOC_VECTOR_VIEW
rlgl.RL_SHADER_LOC_COLOR_DIFFUSE = ffi.C.RL_SHADER_LOC_COLOR_DIFFUSE
rlgl.RL_SHADER_LOC_COLOR_SPECULAR = ffi.C.RL_SHADER_LOC_COLOR_SPECULAR
rlgl.RL_SHADER_LOC_COLOR_AMBIENT = ffi.C.RL_SHADER_LOC_COLOR_AMBIENT
rlgl.RL_SHADER_LOC_MAP_ALBEDO = ffi.C.RL_SHADER_LOC_MAP_ALBEDO
rlgl.RL_SHADER_LOC_MAP_METALNESS = ffi.C.RL_SHADER_LOC_MAP_METALNESS
rlgl.RL_SHADER_LOC_MAP_NORMAL = ffi.C.RL_SHADER_LOC_MAP_NORMAL
rlgl.RL_SHADER_LOC_MAP_ROUGHNESS = ffi.C.RL_SHADER_LOC_MAP_ROUGHNESS
rlgl.RL_SHADER_LOC_MAP_OCCLUSION = ffi.C.RL_SHADER_LOC_MAP_OCCLUSION
rlgl.RL_SHADER_LOC_MAP_EMISSION = ffi.C.RL_SHADER_LOC_MAP_EMISSION
rlgl.RL_SHADER_LOC_MAP_HEIGHT = ffi.C.RL_SHADER_LOC_MAP_HEIGHT
rlgl.RL_SHADER_LOC_MAP_CUBEMAP = ffi.C.RL_SHADER_LOC_MAP_CUBEMAP
rlgl.RL_SHADER_LOC_MAP_IRRADIANCE = ffi.C.RL_SHADER_LOC_MAP_IRRADIANCE
rlgl.RL_SHADER_LOC_MAP_PREFILTER = ffi.C.RL_SHADER_LOC_MAP_PREFILTER
rlgl.RL_SHADER_LOC_MAP_BRDF = ffi.C.RL_SHADER_LOC_MAP_BRDF
rlgl.RL_SHADER_UNIFORM_FLOAT = ffi.C.RL_SHADER_UNIFORM_FLOAT
rlgl.RL_SHADER_UNIFORM_VEC2 = ffi.C.RL_SHADER_UNIFORM_VEC2
rlgl.RL_SHADER_UNIFORM_VEC3 = ffi.C.RL_SHADER_UNIFORM_VEC3
rlgl.RL_SHADER_UNIFORM_VEC4 = ffi.C.RL_SHADER_UNIFORM_VEC4
rlgl.RL_SHADER_UNIFORM_INT = ffi.C.RL_SHADER_UNIFORM_INT
rlgl.RL_SHADER_UNIFORM_IVEC2 = ffi.C.RL_SHADER_UNIFORM_IVEC2
rlgl.RL_SHADER_UNIFORM_IVEC3 = ffi.C.RL_SHADER_UNIFORM_IVEC3
rlgl.RL_SHADER_UNIFORM_IVEC4 = ffi.C.RL_SHADER_UNIFORM_IVEC4
rlgl.RL_SHADER_UNIFORM_UINT = ffi.C.RL_SHADER_UNIFORM_UINT
rlgl.RL_SHADER_UNIFORM_UIVEC2 = ffi.C.RL_SHADER_UNIFORM_UIVEC2
rlgl.RL_SHADER_UNIFORM_UIVEC3 = ffi.C.RL_SHADER_UNIFORM_UIVEC3
rlgl.RL_SHADER_UNIFORM_UIVEC4 = ffi.C.RL_SHADER_UNIFORM_UIVEC4
rlgl.RL_SHADER_UNIFORM_SAMPLER2D = ffi.C.RL_SHADER_UNIFORM_SAMPLER2D
rlgl.RL_SHADER_ATTRIB_FLOAT = ffi.C.RL_SHADER_ATTRIB_FLOAT
rlgl.RL_SHADER_ATTRIB_VEC2 = ffi.C.RL_SHADER_ATTRIB_VEC2
rlgl.RL_SHADER_ATTRIB_VEC3 = ffi.C.RL_SHADER_ATTRIB_VEC3
rlgl.RL_SHADER_ATTRIB_VEC4 = ffi.C.RL_SHADER_ATTRIB_VEC4
rlgl.RL_ATTACHMENT_COLOR_CHANNEL0 = ffi.C.RL_ATTACHMENT_COLOR_CHANNEL0
rlgl.RL_ATTACHMENT_COLOR_CHANNEL1 = ffi.C.RL_ATTACHMENT_COLOR_CHANNEL1
rlgl.RL_ATTACHMENT_COLOR_CHANNEL2 = ffi.C.RL_ATTACHMENT_COLOR_CHANNEL2
rlgl.RL_ATTACHMENT_COLOR_CHANNEL3 = ffi.C.RL_ATTACHMENT_COLOR_CHANNEL3
rlgl.RL_ATTACHMENT_COLOR_CHANNEL4 = ffi.C.RL_ATTACHMENT_COLOR_CHANNEL4
rlgl.RL_ATTACHMENT_COLOR_CHANNEL5 = ffi.C.RL_ATTACHMENT_COLOR_CHANNEL5
rlgl.RL_ATTACHMENT_COLOR_CHANNEL6 = ffi.C.RL_ATTACHMENT_COLOR_CHANNEL6
rlgl.RL_ATTACHMENT_COLOR_CHANNEL7 = ffi.C.RL_ATTACHMENT_COLOR_CHANNEL7
rlgl.RL_ATTACHMENT_DEPTH = ffi.C.RL_ATTACHMENT_DEPTH
rlgl.RL_ATTACHMENT_STENCIL = ffi.C.RL_ATTACHMENT_STENCIL
rlgl.RL_ATTACHMENT_CUBEMAP_POSITIVE_X = ffi.C.RL_ATTACHMENT_CUBEMAP_POSITIVE_X
rlgl.RL_ATTACHMENT_CUBEMAP_NEGATIVE_X = ffi.C.RL_ATTACHMENT_CUBEMAP_NEGATIVE_X
rlgl.RL_ATTACHMENT_CUBEMAP_POSITIVE_Y = ffi.C.RL_ATTACHMENT_CUBEMAP_POSITIVE_Y
rlgl.RL_ATTACHMENT_CUBEMAP_NEGATIVE_Y = ffi.C.RL_ATTACHMENT_CUBEMAP_NEGATIVE_Y
rlgl.RL_ATTACHMENT_CUBEMAP_POSITIVE_Z = ffi.C.RL_ATTACHMENT_CUBEMAP_POSITIVE_Z
rlgl.RL_ATTACHMENT_CUBEMAP_NEGATIVE_Z = ffi.C.RL_ATTACHMENT_CUBEMAP_NEGATIVE_Z
rlgl.RL_ATTACHMENT_TEXTURE2D = ffi.C.RL_ATTACHMENT_TEXTURE2D
rlgl.RL_ATTACHMENT_RENDERBUFFER = ffi.C.RL_ATTACHMENT_RENDERBUFFER
rlgl.RL_CULL_FACE_FRONT = ffi.C.RL_CULL_FACE_FRONT
rlgl.RL_CULL_FACE_BACK = ffi.C.RL_CULL_FACE_BACK

-- ========================================================
-- Constants / defines
-- ========================================================

rlgl.RLGL_VERSION = "5.0"
rlgl.RL_DEFAULT_BATCH_BUFFER_ELEMENTS = 8192
rlgl.RL_DEFAULT_BATCH_BUFFERS = 1
rlgl.RL_DEFAULT_BATCH_DRAWCALLS = 256
rlgl.RL_DEFAULT_BATCH_MAX_TEXTURE_UNITS = 4
rlgl.RL_MAX_MATRIX_STACK_SIZE = 32
rlgl.RL_MAX_SHADER_LOCATIONS = 32
rlgl.RL_CULL_DISTANCE_NEAR = 0.05
rlgl.RL_CULL_DISTANCE_FAR = 4000.0
rlgl.RL_TEXTURE_WRAP_S = 10242
rlgl.RL_TEXTURE_WRAP_T = 10243
rlgl.RL_TEXTURE_MAG_FILTER = 10240
rlgl.RL_TEXTURE_MIN_FILTER = 10241
rlgl.RL_TEXTURE_FILTER_NEAREST = 9728
rlgl.RL_TEXTURE_FILTER_LINEAR = 9729
rlgl.RL_TEXTURE_FILTER_MIP_NEAREST = 9984
rlgl.RL_TEXTURE_FILTER_NEAREST_MIP_LINEAR = 9986
rlgl.RL_TEXTURE_FILTER_LINEAR_MIP_NEAREST = 9985
rlgl.RL_TEXTURE_FILTER_MIP_LINEAR = 9987
rlgl.RL_TEXTURE_FILTER_ANISOTROPIC = 12288
rlgl.RL_TEXTURE_MIPMAP_BIAS_RATIO = 16384
rlgl.RL_TEXTURE_WRAP_REPEAT = 10497
rlgl.RL_TEXTURE_WRAP_CLAMP = 33071
rlgl.RL_TEXTURE_WRAP_MIRROR_REPEAT = 33648
rlgl.RL_TEXTURE_WRAP_MIRROR_CLAMP = 34626
rlgl.RL_MODELVIEW = 5888
rlgl.RL_PROJECTION = 5889
rlgl.RL_TEXTURE = 5890
rlgl.RL_LINES = 1
rlgl.RL_TRIANGLES = 4
rlgl.RL_QUADS = 7
rlgl.RL_UNSIGNED_BYTE = 5121
rlgl.RL_FLOAT = 5126
rlgl.RL_STREAM_DRAW = 35040
rlgl.RL_STREAM_READ = 35041
rlgl.RL_STREAM_COPY = 35042
rlgl.RL_STATIC_DRAW = 35044
rlgl.RL_STATIC_READ = 35045
rlgl.RL_STATIC_COPY = 35046
rlgl.RL_DYNAMIC_DRAW = 35048
rlgl.RL_DYNAMIC_READ = 35049
rlgl.RL_DYNAMIC_COPY = 35050
rlgl.RL_FRAGMENT_SHADER = 35632
rlgl.RL_VERTEX_SHADER = 35633
rlgl.RL_COMPUTE_SHADER = 37305
rlgl.RL_ZERO = 0
rlgl.RL_ONE = 1
rlgl.RL_SRC_COLOR = 768
rlgl.RL_ONE_MINUS_SRC_COLOR = 769
rlgl.RL_SRC_ALPHA = 770
rlgl.RL_ONE_MINUS_SRC_ALPHA = 771
rlgl.RL_DST_ALPHA = 772
rlgl.RL_ONE_MINUS_DST_ALPHA = 773
rlgl.RL_DST_COLOR = 774
rlgl.RL_ONE_MINUS_DST_COLOR = 775
rlgl.RL_SRC_ALPHA_SATURATE = 776
rlgl.RL_CONSTANT_COLOR = 32769
rlgl.RL_ONE_MINUS_CONSTANT_COLOR = 32770
rlgl.RL_CONSTANT_ALPHA = 32771
rlgl.RL_ONE_MINUS_CONSTANT_ALPHA = 32772
rlgl.RL_FUNC_ADD = 32774
rlgl.RL_MIN = 32775
rlgl.RL_MAX = 32776
rlgl.RL_FUNC_SUBTRACT = 32778
rlgl.RL_FUNC_REVERSE_SUBTRACT = 32779
rlgl.RL_BLEND_EQUATION = 32777
rlgl.RL_BLEND_EQUATION_RGB = 32777
rlgl.RL_BLEND_EQUATION_ALPHA = 34877
rlgl.RL_BLEND_DST_RGB = 32968
rlgl.RL_BLEND_SRC_RGB = 32969
rlgl.RL_BLEND_DST_ALPHA = 32970
rlgl.RL_BLEND_SRC_ALPHA = 32971
rlgl.RL_BLEND_COLOR = 32773
rlgl.RL_READ_FRAMEBUFFER = 36008
rlgl.RL_DRAW_FRAMEBUFFER = 36009
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_POSITION = 0
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_TEXCOORD = 1
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_NORMAL = 2
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_COLOR = 3
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_TANGENT = 4
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_TEXCOORD2 = 5
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_INDICES = 6
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_BONEIDS = 7
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_BONEWEIGHTS = 8
rlgl.RL_DEFAULT_SHADER_ATTRIB_LOCATION_INSTANCE_TX = 9
rlgl.PI = 3.141592653589793
rlgl.GL_SHADING_LANGUAGE_VERSION = 35724
rlgl.GL_COMPRESSED_RGB_S3TC_DXT1_EXT = 33776
rlgl.GL_COMPRESSED_RGBA_S3TC_DXT1_EXT = 33777
rlgl.GL_COMPRESSED_RGBA_S3TC_DXT3_EXT = 33778
rlgl.GL_COMPRESSED_RGBA_S3TC_DXT5_EXT = 33779
rlgl.GL_ETC1_RGB8_OES = 36196
rlgl.GL_COMPRESSED_RGB8_ETC2 = 37492
rlgl.GL_COMPRESSED_RGBA8_ETC2_EAC = 37496
rlgl.GL_COMPRESSED_RGB_PVRTC_4BPPV1_IMG = 35840
rlgl.GL_COMPRESSED_RGBA_PVRTC_4BPPV1_IMG = 35842
rlgl.GL_COMPRESSED_RGBA_ASTC_4x4_KHR = 37808
rlgl.GL_COMPRESSED_RGBA_ASTC_8x8_KHR = 37815
rlgl.GL_MAX_TEXTURE_MAX_ANISOTROPY_EXT = 34047
rlgl.GL_TEXTURE_MAX_ANISOTROPY_EXT = 34046
rlgl.GL_PROGRAM_POINT_SIZE = 34370
rlgl.GL_LINE_WIDTH = 2849
rlgl.GL_UNSIGNED_SHORT_5_6_5 = 33635
rlgl.GL_UNSIGNED_SHORT_5_5_5_1 = 32820
rlgl.GL_UNSIGNED_SHORT_4_4_4_4 = 32819
rlgl.GL_LUMINANCE = 6409
rlgl.GL_LUMINANCE_ALPHA = 6410
rlgl.RL_DEFAULT_SHADER_ATTRIB_NAME_POSITION = "vertexPosition"
rlgl.RL_DEFAULT_SHADER_ATTRIB_NAME_TEXCOORD = "vertexTexCoord"
rlgl.RL_DEFAULT_SHADER_ATTRIB_NAME_NORMAL = "vertexNormal"
rlgl.RL_DEFAULT_SHADER_ATTRIB_NAME_COLOR = "vertexColor"
rlgl.RL_DEFAULT_SHADER_ATTRIB_NAME_TANGENT = "vertexTangent"
rlgl.RL_DEFAULT_SHADER_ATTRIB_NAME_TEXCOORD2 = "vertexTexCoord2"
rlgl.RL_DEFAULT_SHADER_ATTRIB_NAME_BONEIDS = "vertexBoneIds"
rlgl.RL_DEFAULT_SHADER_ATTRIB_NAME_BONEWEIGHTS = "vertexBoneWeights"
rlgl.RL_DEFAULT_SHADER_ATTRIB_NAME_INSTANCE_TX = "instanceTransform"
rlgl.RL_DEFAULT_SHADER_UNIFORM_NAME_MVP = "mvp"
rlgl.RL_DEFAULT_SHADER_UNIFORM_NAME_VIEW = "matView"
rlgl.RL_DEFAULT_SHADER_UNIFORM_NAME_PROJECTION = "matProjection"
rlgl.RL_DEFAULT_SHADER_UNIFORM_NAME_MODEL = "matModel"
rlgl.RL_DEFAULT_SHADER_UNIFORM_NAME_NORMAL = "matNormal"
rlgl.RL_DEFAULT_SHADER_UNIFORM_NAME_COLOR = "colDiffuse"
rlgl.RL_DEFAULT_SHADER_UNIFORM_NAME_BONE_MATRICES = "boneMatrices"
rlgl.RL_DEFAULT_SHADER_SAMPLER2D_NAME_TEXTURE0 = "texture0"
rlgl.RL_DEFAULT_SHADER_SAMPLER2D_NAME_TEXTURE1 = "texture1"
rlgl.RL_DEFAULT_SHADER_SAMPLER2D_NAME_TEXTURE2 = "texture2"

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
local _sv_Matrix, _sp_Matrix, _cp_Matrix, _sb_Matrix
local _sv_rlDrawCall, _sp_rlDrawCall, _cp_rlDrawCall, _sb_rlDrawCall
local _sv_rlRenderBatch, _sp_rlRenderBatch, _cp_rlRenderBatch, _sb_rlRenderBatch
local _sv_rlVertexBuffer, _sp_rlVertexBuffer, _cp_rlVertexBuffer, _sb_rlVertexBuffer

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

_sv_rlDrawCall = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('rlDrawCall')
    o.mode = _f(v, 'mode', 1, 0)
    o.vertexCount = _f(v, 'vertexCount', 2, 0)
    o.vertexAlignment = _f(v, 'vertexAlignment', 3, 0)
    o.textureId = _f(v, 'textureId', 4, 0)
    return o
end

_sp_rlDrawCall = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('rlDrawCall[?]', n)
        for i = 1, n do o[i-1] = _sv_rlDrawCall(v[i]) end
        return o
    end
    local o = ffi.new('rlDrawCall[1]')
    o[0] = _sv_rlDrawCall(v)
    return o
end

_cp_rlDrawCall = function(q, t)
    t.mode = q.mode
    if t[1] ~= nil then t[1] = q.mode end
    t.vertexCount = q.vertexCount
    if t[2] ~= nil then t[2] = q.vertexCount end
    t.vertexAlignment = q.vertexAlignment
    if t[3] ~= nil then t[3] = q.vertexAlignment end
    t.textureId = q.textureId
    if t[4] ~= nil then t[4] = q.textureId end
end

_sb_rlDrawCall = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_rlDrawCall(p[i-1], v[i])
        end
        return
    end
    _cp_rlDrawCall(p[0], v)
end

_sv_rlRenderBatch = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('rlRenderBatch')
    o.bufferCount = _f(v, 'bufferCount', 1, 0)
    o.currentBuffer = _f(v, 'currentBuffer', 2, 0)
    if _isc(v.vertexBuffer) then o.vertexBuffer = v.vertexBuffer end
    if _isc(v.draws) then o.draws = v.draws end
    o.drawCounter = _f(v, 'drawCounter', 5, 0)
    o.currentDepth = _f(v, 'currentDepth', 6, 0)
    return o
end

_sp_rlRenderBatch = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('rlRenderBatch[?]', n)
        for i = 1, n do o[i-1] = _sv_rlRenderBatch(v[i]) end
        return o
    end
    local o = ffi.new('rlRenderBatch[1]')
    o[0] = _sv_rlRenderBatch(v)
    return o
end

_cp_rlRenderBatch = function(q, t)
    t.bufferCount = q.bufferCount
    if t[1] ~= nil then t[1] = q.bufferCount end
    t.currentBuffer = q.currentBuffer
    if t[2] ~= nil then t[2] = q.currentBuffer end
    t.drawCounter = q.drawCounter
    if t[5] ~= nil then t[5] = q.drawCounter end
    t.currentDepth = q.currentDepth
    if t[6] ~= nil then t[6] = q.currentDepth end
end

_sb_rlRenderBatch = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_rlRenderBatch(p[i-1], v[i])
        end
        return
    end
    _cp_rlRenderBatch(p[0], v)
end

_sv_rlVertexBuffer = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('rlVertexBuffer')
    o.elementCount = _f(v, 'elementCount', 1, 0)
    if _isc(v.vertices) then o.vertices = v.vertices end
    if _isc(v.texcoords) then o.texcoords = v.texcoords end
    if _isc(v.normals) then o.normals = v.normals end
    if _isc(v.colors) then o.colors = v.colors end
    if _isc(v.indices) then o.indices = v.indices end
    o.vaoId = _f(v, 'vaoId', 7, 0)
    do local a = v.vboId; if type(a) == 'table' then for i = 1, 5 do o.vboId[i-1] = a[i] or 0 end end end
    return o
end

_sp_rlVertexBuffer = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('rlVertexBuffer[?]', n)
        for i = 1, n do o[i-1] = _sv_rlVertexBuffer(v[i]) end
        return o
    end
    local o = ffi.new('rlVertexBuffer[1]')
    o[0] = _sv_rlVertexBuffer(v)
    return o
end

_cp_rlVertexBuffer = function(q, t)
    t.elementCount = q.elementCount
    if t[1] ~= nil then t[1] = q.elementCount end
    t.vaoId = q.vaoId
    if t[7] ~= nil then t[7] = q.vaoId end
    if type(t.vboId) == 'table' then for i = 1, 5 do t.vboId[i] = q.vboId[i-1] end end
end

_sb_rlVertexBuffer = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_rlVertexBuffer(p[i-1], v[i])
        end
        return
    end
    _cp_rlVertexBuffer(p[0], v)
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

local function _p_unsigned_int(v, out)
    if v == nil then
        if out then return ffi.new('unsigned int[1]') end
        return nil
    end
    if _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local n = #v
    if n > 1 then
        local o = ffi.new('unsigned int[?]', n)
        for i = 1, n do o[i-1] = v[i] end
        return o
    end
    local o = ffi.new('unsigned int[1]')
    o[0] = v[1] or 0
    return o
end

local function _b_unsigned_int(p, v)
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

rawset(rlgl, 'rlMatrixMode', function(a1)
    ffi.C.rlMatrixMode(a1)
end)

rawset(rlgl, 'rlPushMatrix', function()
    ffi.C.rlPushMatrix()
end)

rawset(rlgl, 'rlPopMatrix', function()
    ffi.C.rlPopMatrix()
end)

rawset(rlgl, 'rlLoadIdentity', function()
    ffi.C.rlLoadIdentity()
end)

rawset(rlgl, 'rlTranslatef', function(a1, a2, a3)
    ffi.C.rlTranslatef(a1, a2, a3)
end)

rawset(rlgl, 'rlRotatef', function(a1, a2, a3, a4)
    ffi.C.rlRotatef(a1, a2, a3, a4)
end)

rawset(rlgl, 'rlScalef', function(a1, a2, a3)
    ffi.C.rlScalef(a1, a2, a3)
end)

rawset(rlgl, 'rlMultMatrixf', function(a1)
    local _a1 = _p_float(a1)
    ffi.C.rlMultMatrixf(_a1)
end)

rawset(rlgl, 'rlFrustum', function(a1, a2, a3, a4, a5, a6)
    ffi.C.rlFrustum(a1, a2, a3, a4, a5, a6)
end)

rawset(rlgl, 'rlOrtho', function(a1, a2, a3, a4, a5, a6)
    ffi.C.rlOrtho(a1, a2, a3, a4, a5, a6)
end)

rawset(rlgl, 'rlViewport', function(a1, a2, a3, a4)
    ffi.C.rlViewport(a1, a2, a3, a4)
end)

rawset(rlgl, 'rlSetClipPlanes', function(a1, a2)
    ffi.C.rlSetClipPlanes(a1, a2)
end)

rawset(rlgl, 'rlGetCullDistanceNear', function()
    return ffi.C.rlGetCullDistanceNear()
end)

rawset(rlgl, 'rlGetCullDistanceFar', function()
    return ffi.C.rlGetCullDistanceFar()
end)

rawset(rlgl, 'rlBegin', function(a1)
    ffi.C.rlBegin(a1)
end)

rawset(rlgl, 'rlEnd', function()
    ffi.C.rlEnd()
end)

rawset(rlgl, 'rlVertex2i', function(a1, a2)
    ffi.C.rlVertex2i(a1, a2)
end)

rawset(rlgl, 'rlVertex2f', function(a1, a2)
    ffi.C.rlVertex2f(a1, a2)
end)

rawset(rlgl, 'rlVertex3f', function(a1, a2, a3)
    ffi.C.rlVertex3f(a1, a2, a3)
end)

rawset(rlgl, 'rlTexCoord2f', function(a1, a2)
    ffi.C.rlTexCoord2f(a1, a2)
end)

rawset(rlgl, 'rlNormal3f', function(a1, a2, a3)
    ffi.C.rlNormal3f(a1, a2, a3)
end)

rawset(rlgl, 'rlColor4ub', function(a1, a2, a3, a4)
    ffi.C.rlColor4ub(a1, a2, a3, a4)
end)

rawset(rlgl, 'rlColor3f', function(a1, a2, a3)
    ffi.C.rlColor3f(a1, a2, a3)
end)

rawset(rlgl, 'rlColor4f', function(a1, a2, a3, a4)
    ffi.C.rlColor4f(a1, a2, a3, a4)
end)

rawset(rlgl, 'rlEnableVertexArray', function(a1)
    return ffi.C.rlEnableVertexArray(a1)
end)

rawset(rlgl, 'rlDisableVertexArray', function()
    ffi.C.rlDisableVertexArray()
end)

rawset(rlgl, 'rlEnableVertexBuffer', function(a1)
    ffi.C.rlEnableVertexBuffer(a1)
end)

rawset(rlgl, 'rlDisableVertexBuffer', function()
    ffi.C.rlDisableVertexBuffer()
end)

rawset(rlgl, 'rlEnableVertexBufferElement', function(a1)
    ffi.C.rlEnableVertexBufferElement(a1)
end)

rawset(rlgl, 'rlDisableVertexBufferElement', function()
    ffi.C.rlDisableVertexBufferElement()
end)

rawset(rlgl, 'rlEnableVertexAttribute', function(a1)
    ffi.C.rlEnableVertexAttribute(a1)
end)

rawset(rlgl, 'rlDisableVertexAttribute', function(a1)
    ffi.C.rlDisableVertexAttribute(a1)
end)

rawset(rlgl, 'rlEnableStatePointer', function(a1, a2)
    local _a2 = _pvoid(a2)
    ffi.C.rlEnableStatePointer(a1, _a2)
    _bvoid(_a2, a2)
end)

rawset(rlgl, 'rlDisableStatePointer', function(a1)
    ffi.C.rlDisableStatePointer(a1)
end)

rawset(rlgl, 'rlActiveTextureSlot', function(a1)
    ffi.C.rlActiveTextureSlot(a1)
end)

rawset(rlgl, 'rlEnableTexture', function(a1)
    ffi.C.rlEnableTexture(a1)
end)

rawset(rlgl, 'rlDisableTexture', function()
    ffi.C.rlDisableTexture()
end)

rawset(rlgl, 'rlEnableTextureCubemap', function(a1)
    ffi.C.rlEnableTextureCubemap(a1)
end)

rawset(rlgl, 'rlDisableTextureCubemap', function()
    ffi.C.rlDisableTextureCubemap()
end)

rawset(rlgl, 'rlTextureParameters', function(a1, a2, a3)
    ffi.C.rlTextureParameters(a1, a2, a3)
end)

rawset(rlgl, 'rlCubemapParameters', function(a1, a2, a3)
    ffi.C.rlCubemapParameters(a1, a2, a3)
end)

rawset(rlgl, 'rlEnableShader', function(a1)
    ffi.C.rlEnableShader(a1)
end)

rawset(rlgl, 'rlDisableShader', function()
    ffi.C.rlDisableShader()
end)

rawset(rlgl, 'rlEnableFramebuffer', function(a1)
    ffi.C.rlEnableFramebuffer(a1)
end)

rawset(rlgl, 'rlDisableFramebuffer', function()
    ffi.C.rlDisableFramebuffer()
end)

rawset(rlgl, 'rlGetActiveFramebuffer', function()
    return ffi.C.rlGetActiveFramebuffer()
end)

rawset(rlgl, 'rlActiveDrawBuffers', function(a1)
    ffi.C.rlActiveDrawBuffers(a1)
end)

rawset(rlgl, 'rlBlitFramebuffer', function(a1, a2, a3, a4, a5, a6, a7, a8, a9)
    ffi.C.rlBlitFramebuffer(a1, a2, a3, a4, a5, a6, a7, a8, a9)
end)

rawset(rlgl, 'rlBindFramebuffer', function(a1, a2)
    ffi.C.rlBindFramebuffer(a1, a2)
end)

rawset(rlgl, 'rlEnableColorBlend', function()
    ffi.C.rlEnableColorBlend()
end)

rawset(rlgl, 'rlDisableColorBlend', function()
    ffi.C.rlDisableColorBlend()
end)

rawset(rlgl, 'rlEnableDepthTest', function()
    ffi.C.rlEnableDepthTest()
end)

rawset(rlgl, 'rlDisableDepthTest', function()
    ffi.C.rlDisableDepthTest()
end)

rawset(rlgl, 'rlEnableDepthMask', function()
    ffi.C.rlEnableDepthMask()
end)

rawset(rlgl, 'rlDisableDepthMask', function()
    ffi.C.rlDisableDepthMask()
end)

rawset(rlgl, 'rlEnableBackfaceCulling', function()
    ffi.C.rlEnableBackfaceCulling()
end)

rawset(rlgl, 'rlDisableBackfaceCulling', function()
    ffi.C.rlDisableBackfaceCulling()
end)

rawset(rlgl, 'rlColorMask', function(a1, a2, a3, a4)
    ffi.C.rlColorMask(a1, a2, a3, a4)
end)

rawset(rlgl, 'rlSetCullFace', function(a1)
    ffi.C.rlSetCullFace(a1)
end)

rawset(rlgl, 'rlEnableScissorTest', function()
    ffi.C.rlEnableScissorTest()
end)

rawset(rlgl, 'rlDisableScissorTest', function()
    ffi.C.rlDisableScissorTest()
end)

rawset(rlgl, 'rlScissor', function(a1, a2, a3, a4)
    ffi.C.rlScissor(a1, a2, a3, a4)
end)

rawset(rlgl, 'rlEnablePointMode', function()
    ffi.C.rlEnablePointMode()
end)

rawset(rlgl, 'rlDisablePointMode', function()
    ffi.C.rlDisablePointMode()
end)

rawset(rlgl, 'rlSetPointSize', function(a1)
    ffi.C.rlSetPointSize(a1)
end)

rawset(rlgl, 'rlGetPointSize', function()
    return ffi.C.rlGetPointSize()
end)

rawset(rlgl, 'rlEnableWireMode', function()
    ffi.C.rlEnableWireMode()
end)

rawset(rlgl, 'rlDisableWireMode', function()
    ffi.C.rlDisableWireMode()
end)

rawset(rlgl, 'rlSetLineWidth', function(a1)
    ffi.C.rlSetLineWidth(a1)
end)

rawset(rlgl, 'rlGetLineWidth', function()
    return ffi.C.rlGetLineWidth()
end)

rawset(rlgl, 'rlEnableSmoothLines', function()
    ffi.C.rlEnableSmoothLines()
end)

rawset(rlgl, 'rlDisableSmoothLines', function()
    ffi.C.rlDisableSmoothLines()
end)

rawset(rlgl, 'rlEnableStereoRender', function()
    ffi.C.rlEnableStereoRender()
end)

rawset(rlgl, 'rlDisableStereoRender', function()
    ffi.C.rlDisableStereoRender()
end)

rawset(rlgl, 'rlIsStereoRenderEnabled', function()
    return ffi.C.rlIsStereoRenderEnabled()
end)

rawset(rlgl, 'rlClearColor', function(a1, a2, a3, a4)
    ffi.C.rlClearColor(a1, a2, a3, a4)
end)

rawset(rlgl, 'rlClearScreenBuffers', function()
    ffi.C.rlClearScreenBuffers()
end)

rawset(rlgl, 'rlCheckErrors', function()
    ffi.C.rlCheckErrors()
end)

rawset(rlgl, 'rlSetBlendMode', function(a1)
    ffi.C.rlSetBlendMode(a1)
end)

rawset(rlgl, 'rlSetBlendFactors', function(a1, a2, a3)
    ffi.C.rlSetBlendFactors(a1, a2, a3)
end)

rawset(rlgl, 'rlSetBlendFactorsSeparate', function(a1, a2, a3, a4, a5, a6)
    ffi.C.rlSetBlendFactorsSeparate(a1, a2, a3, a4, a5, a6)
end)

rawset(rlgl, 'rlglInit', function(a1, a2)
    ffi.C.rlglInit(a1, a2)
end)

rawset(rlgl, 'rlglClose', function()
    ffi.C.rlglClose()
end)

rawset(rlgl, 'rlLoadExtensions', function(a1)
    local _a1 = _pvoid(a1)
    ffi.C.rlLoadExtensions(_a1)
    _bvoid(_a1, a1)
end)

rawset(rlgl, 'rlGetProcAddress', function(a1)
    return ffi.C.rlGetProcAddress(a1)
end)

rawset(rlgl, 'rlGetVersion', function()
    return ffi.C.rlGetVersion()
end)

rawset(rlgl, 'rlSetFramebufferWidth', function(a1)
    ffi.C.rlSetFramebufferWidth(a1)
end)

rawset(rlgl, 'rlGetFramebufferWidth', function()
    return ffi.C.rlGetFramebufferWidth()
end)

rawset(rlgl, 'rlSetFramebufferHeight', function(a1)
    ffi.C.rlSetFramebufferHeight(a1)
end)

rawset(rlgl, 'rlGetFramebufferHeight', function()
    return ffi.C.rlGetFramebufferHeight()
end)

rawset(rlgl, 'rlGetTextureIdDefault', function()
    return ffi.C.rlGetTextureIdDefault()
end)

rawset(rlgl, 'rlGetShaderIdDefault', function()
    return ffi.C.rlGetShaderIdDefault()
end)

rawset(rlgl, 'rlGetShaderLocsDefault', function()
    return ffi.C.rlGetShaderLocsDefault()
end)

rawset(rlgl, 'rlLoadRenderBatch', function(a1, a2)
    return ffi.C.rlLoadRenderBatch(a1, a2)
end)

rawset(rlgl, 'rlUnloadRenderBatch', function(a1)
    local _a1 = _sv_rlRenderBatch(a1)
    ffi.C.rlUnloadRenderBatch(_a1)
end)

rawset(rlgl, 'rlDrawRenderBatch', function(a1)
    local _a1 = _sp_rlRenderBatch(a1)
    ffi.C.rlDrawRenderBatch(_a1)
    _sb_rlRenderBatch(_a1, a1)
end)

rawset(rlgl, 'rlSetRenderBatchActive', function(a1)
    local _a1 = _sp_rlRenderBatch(a1)
    ffi.C.rlSetRenderBatchActive(_a1)
    _sb_rlRenderBatch(_a1, a1)
end)

rawset(rlgl, 'rlDrawRenderBatchActive', function()
    ffi.C.rlDrawRenderBatchActive()
end)

rawset(rlgl, 'rlCheckRenderBatchLimit', function(a1)
    return ffi.C.rlCheckRenderBatchLimit(a1)
end)

rawset(rlgl, 'rlSetTexture', function(a1)
    ffi.C.rlSetTexture(a1)
end)

rawset(rlgl, 'rlLoadVertexArray', function()
    return ffi.C.rlLoadVertexArray()
end)

rawset(rlgl, 'rlLoadVertexBuffer', function(a1, a2, a3)
    local _a1 = _pvoid(a1)
    return ffi.C.rlLoadVertexBuffer(_a1, a2, a3)
end)

rawset(rlgl, 'rlLoadVertexBufferElement', function(a1, a2, a3)
    local _a1 = _pvoid(a1)
    return ffi.C.rlLoadVertexBufferElement(_a1, a2, a3)
end)

rawset(rlgl, 'rlUpdateVertexBuffer', function(a1, a2, a3, a4)
    local _a2 = _pvoid(a2)
    ffi.C.rlUpdateVertexBuffer(a1, _a2, a3, a4)
end)

rawset(rlgl, 'rlUpdateVertexBufferElements', function(a1, a2, a3, a4)
    local _a2 = _pvoid(a2)
    ffi.C.rlUpdateVertexBufferElements(a1, _a2, a3, a4)
end)

rawset(rlgl, 'rlUnloadVertexArray', function(a1)
    ffi.C.rlUnloadVertexArray(a1)
end)

rawset(rlgl, 'rlUnloadVertexBuffer', function(a1)
    ffi.C.rlUnloadVertexBuffer(a1)
end)

rawset(rlgl, 'rlSetVertexAttribute', function(a1, a2, a3, a4, a5, a6)
    ffi.C.rlSetVertexAttribute(a1, a2, a3, a4, a5, a6)
end)

rawset(rlgl, 'rlSetVertexAttributeDivisor', function(a1, a2)
    ffi.C.rlSetVertexAttributeDivisor(a1, a2)
end)

rawset(rlgl, 'rlSetVertexAttributeDefault', function(a1, a2, a3, a4)
    local _a2 = _pvoid(a2)
    ffi.C.rlSetVertexAttributeDefault(a1, _a2, a3, a4)
end)

rawset(rlgl, 'rlDrawVertexArray', function(a1, a2)
    ffi.C.rlDrawVertexArray(a1, a2)
end)

rawset(rlgl, 'rlDrawVertexArrayElements', function(a1, a2, a3)
    local _a3 = _pvoid(a3)
    ffi.C.rlDrawVertexArrayElements(a1, a2, _a3)
end)

rawset(rlgl, 'rlDrawVertexArrayInstanced', function(a1, a2, a3)
    ffi.C.rlDrawVertexArrayInstanced(a1, a2, a3)
end)

rawset(rlgl, 'rlDrawVertexArrayElementsInstanced', function(a1, a2, a3, a4)
    local _a3 = _pvoid(a3)
    ffi.C.rlDrawVertexArrayElementsInstanced(a1, a2, _a3, a4)
end)

rawset(rlgl, 'rlLoadTexture', function(a1, a2, a3, a4, a5)
    local _a1 = _pvoid(a1)
    return ffi.C.rlLoadTexture(_a1, a2, a3, a4, a5)
end)

rawset(rlgl, 'rlLoadTextureDepth', function(a1, a2, a3)
    return ffi.C.rlLoadTextureDepth(a1, a2, a3)
end)

rawset(rlgl, 'rlLoadTextureCubemap', function(a1, a2, a3, a4)
    local _a1 = _pvoid(a1)
    return ffi.C.rlLoadTextureCubemap(_a1, a2, a3, a4)
end)

rawset(rlgl, 'rlUpdateTexture', function(a1, a2, a3, a4, a5, a6, a7)
    local _a7 = _pvoid(a7)
    ffi.C.rlUpdateTexture(a1, a2, a3, a4, a5, a6, _a7)
end)

rawset(rlgl, 'rlGetGlTextureFormats', function(a1, a2, a3, a4)
    local _a2 = _p_unsigned_int(a2, true)
    local _a3 = _p_unsigned_int(a3, true)
    local _a4 = _p_unsigned_int(a4, true)
    ffi.C.rlGetGlTextureFormats(a1, _a2, _a3, _a4)
    _b_unsigned_int(_a2, a2)
    _b_unsigned_int(_a3, a3)
    _b_unsigned_int(_a4, a4)
end)

rawset(rlgl, 'rlGetPixelFormatName', function(a1)
    return _cstr(ffi.C.rlGetPixelFormatName(a1))
end)

rawset(rlgl, 'rlUnloadTexture', function(a1)
    ffi.C.rlUnloadTexture(a1)
end)

rawset(rlgl, 'rlGenTextureMipmaps', function(a1, a2, a3, a4, a5)
    local _a5 = _p_int(a5, true)
    ffi.C.rlGenTextureMipmaps(a1, a2, a3, a4, _a5)
    _b_int(_a5, a5)
end)

rawset(rlgl, 'rlReadTexturePixels', function(a1, a2, a3, a4)
    return ffi.C.rlReadTexturePixels(a1, a2, a3, a4)
end)

rawset(rlgl, 'rlReadScreenPixels', function(a1, a2)
    return ffi.C.rlReadScreenPixels(a1, a2)
end)

rawset(rlgl, 'rlLoadFramebuffer', function()
    return ffi.C.rlLoadFramebuffer()
end)

rawset(rlgl, 'rlFramebufferAttach', function(a1, a2, a3, a4, a5)
    ffi.C.rlFramebufferAttach(a1, a2, a3, a4, a5)
end)

rawset(rlgl, 'rlFramebufferComplete', function(a1)
    return ffi.C.rlFramebufferComplete(a1)
end)

rawset(rlgl, 'rlUnloadFramebuffer', function(a1)
    ffi.C.rlUnloadFramebuffer(a1)
end)

rawset(rlgl, 'rlCopyFramebuffer', function(a1, a2, a3, a4, a5, a6)
    local _a6 = _pvoid(a6)
    ffi.C.rlCopyFramebuffer(a1, a2, a3, a4, a5, _a6)
    _bvoid(_a6, a6)
end)

rawset(rlgl, 'rlResizeFramebuffer', function(a1, a2)
    ffi.C.rlResizeFramebuffer(a1, a2)
end)

rawset(rlgl, 'rlLoadShaderCode', function(a1, a2)
    return ffi.C.rlLoadShaderCode(a1, a2)
end)

rawset(rlgl, 'rlCompileShader', function(a1, a2)
    return ffi.C.rlCompileShader(a1, a2)
end)

rawset(rlgl, 'rlLoadShaderProgram', function(a1, a2)
    return ffi.C.rlLoadShaderProgram(a1, a2)
end)

rawset(rlgl, 'rlUnloadShaderProgram', function(a1)
    ffi.C.rlUnloadShaderProgram(a1)
end)

rawset(rlgl, 'rlGetLocationUniform', function(a1, a2)
    return ffi.C.rlGetLocationUniform(a1, a2)
end)

rawset(rlgl, 'rlGetLocationAttrib', function(a1, a2)
    return ffi.C.rlGetLocationAttrib(a1, a2)
end)

rawset(rlgl, 'rlSetUniform', function(a1, a2, a3, a4)
    local _a2 = _pvoid(a2)
    ffi.C.rlSetUniform(a1, _a2, a3, a4)
end)

rawset(rlgl, 'rlSetUniformMatrix', function(a1, a2)
    local _a2 = _sv_Matrix(a2)
    ffi.C.rlSetUniformMatrix(a1, _a2)
end)

rawset(rlgl, 'rlSetUniformMatrices', function(a1, a2, a3)
    local _a2 = _sp_Matrix(a2)
    ffi.C.rlSetUniformMatrices(a1, _a2, a3)
end)

rawset(rlgl, 'rlSetUniformSampler', function(a1, a2)
    ffi.C.rlSetUniformSampler(a1, a2)
end)

rawset(rlgl, 'rlSetShader', function(a1, a2)
    local _a2 = _p_int(a2, true)
    ffi.C.rlSetShader(a1, _a2)
    _b_int(_a2, a2)
end)

rawset(rlgl, 'rlLoadComputeShaderProgram', function(a1)
    return ffi.C.rlLoadComputeShaderProgram(a1)
end)

rawset(rlgl, 'rlComputeShaderDispatch', function(a1, a2, a3)
    ffi.C.rlComputeShaderDispatch(a1, a2, a3)
end)

rawset(rlgl, 'rlLoadShaderBuffer', function(a1, a2, a3)
    local _a2 = _pvoid(a2)
    return ffi.C.rlLoadShaderBuffer(a1, _a2, a3)
end)

rawset(rlgl, 'rlUnloadShaderBuffer', function(a1)
    ffi.C.rlUnloadShaderBuffer(a1)
end)

rawset(rlgl, 'rlUpdateShaderBuffer', function(a1, a2, a3, a4)
    local _a2 = _pvoid(a2)
    ffi.C.rlUpdateShaderBuffer(a1, _a2, a3, a4)
end)

rawset(rlgl, 'rlBindShaderBuffer', function(a1, a2)
    ffi.C.rlBindShaderBuffer(a1, a2)
end)

rawset(rlgl, 'rlReadShaderBuffer', function(a1, a2, a3, a4)
    local _a2 = _pvoid(a2)
    ffi.C.rlReadShaderBuffer(a1, _a2, a3, a4)
    _bvoid(_a2, a2)
end)

rawset(rlgl, 'rlCopyShaderBuffer', function(a1, a2, a3, a4, a5)
    ffi.C.rlCopyShaderBuffer(a1, a2, a3, a4, a5)
end)

rawset(rlgl, 'rlGetShaderBufferSize', function(a1)
    return ffi.C.rlGetShaderBufferSize(a1)
end)

rawset(rlgl, 'rlBindImageTexture', function(a1, a2, a3, a4)
    ffi.C.rlBindImageTexture(a1, a2, a3, a4)
end)

rawset(rlgl, 'rlGetMatrixModelview', function()
    return ffi.C.rlGetMatrixModelview()
end)

rawset(rlgl, 'rlGetMatrixProjection', function()
    return ffi.C.rlGetMatrixProjection()
end)

rawset(rlgl, 'rlGetMatrixTransform', function()
    return ffi.C.rlGetMatrixTransform()
end)

rawset(rlgl, 'rlGetMatrixProjectionStereo', function(a1)
    return ffi.C.rlGetMatrixProjectionStereo(a1)
end)

rawset(rlgl, 'rlGetMatrixViewOffsetStereo', function(a1)
    return ffi.C.rlGetMatrixViewOffsetStereo(a1)
end)

rawset(rlgl, 'rlSetMatrixProjection', function(a1)
    local _a1 = _sv_Matrix(a1)
    ffi.C.rlSetMatrixProjection(_a1)
end)

rawset(rlgl, 'rlSetMatrixModelview', function(a1)
    local _a1 = _sv_Matrix(a1)
    ffi.C.rlSetMatrixModelview(_a1)
end)

rawset(rlgl, 'rlSetMatrixProjectionStereo', function(a1, a2)
    local _a1 = _sv_Matrix(a1)
    local _a2 = _sv_Matrix(a2)
    ffi.C.rlSetMatrixProjectionStereo(_a1, _a2)
end)

rawset(rlgl, 'rlSetMatrixViewOffsetStereo', function(a1, a2)
    local _a1 = _sv_Matrix(a1)
    local _a2 = _sv_Matrix(a2)
    ffi.C.rlSetMatrixViewOffsetStereo(_a1, _a2)
end)

rawset(rlgl, 'rlLoadDrawCube', function()
    ffi.C.rlLoadDrawCube()
end)

rawset(rlgl, 'rlLoadDrawQuad', function()
    ffi.C.rlLoadDrawQuad()
end)

-- ========================================================
-- Readonly module table
-- ========================================================

setmetatable(rlgl, {
    __newindex = function()
        error("rlgl table is readonly", 2)
    end
})

return rlgl
