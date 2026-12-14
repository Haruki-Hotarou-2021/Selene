# Apply Selene's Android window-resize implementation to the pinned Raylib source.
#
# Raylib keeps CORE and the Android EGL state in its platform backend, so the
# implementation must live in rcore_android.c. Keeping this patch here avoids
# carrying a modified Raylib submodule commit.

set(RAYLIB_ANDROID_SOURCE "${CMAKE_SOURCE_DIR}/deps/raylib/src/platforms/rcore_android.c")

if(NOT EXISTS "${RAYLIB_ANDROID_SOURCE}")
    message(FATAL_ERROR "Raylib Android backend not found: ${RAYLIB_ANDROID_SOURCE}")
endif()

file(READ "${RAYLIB_ANDROID_SOURCE}" RAYLIB_ANDROID_CONTENT)

# Raylib reports logical screen dimensions through GetScreenWidth/Height.
# The launcher also needs the actual Android ANativeWindow dimensions when it
# composites virtual-resolution games. Expose those through GetMonitorWidth/
# GetMonitorHeight on Android, whose upstream implementations are stubs.
macro(SELENE_PATCH_ANDROID_MONITOR_SURFACE_SIZE)
    if(NOT RAYLIB_ANDROID_CONTENT MATCHES "SELENE_ANDROID_MONITOR_SURFACE_SIZE")
        set(OLD_ANDROID_MONITOR_WIDTH [=[int GetMonitorWidth(int monitor)
{
    TRACELOG(LOG_WARNING, "GetMonitorWidth() not implemented on target platform");
    return 0;
}]=])
        set(NEW_ANDROID_MONITOR_WIDTH [=[int GetMonitorWidth(int monitor)
{
    // SELENE_ANDROID_MONITOR_SURFACE_SIZE
    (void)monitor;
    if ((platform.app != NULL) && (platform.app->window != NULL))
    {
        int width = ANativeWindow_getWidth(platform.app->window);
        if (width > 0) return width;
    }
    return CORE.Window.display.width;
}]=])

        set(OLD_ANDROID_MONITOR_HEIGHT [=[int GetMonitorHeight(int monitor)
{
    TRACELOG(LOG_WARNING, "GetMonitorHeight() not implemented on target platform");
    return 0;
}]=])
        set(NEW_ANDROID_MONITOR_HEIGHT [=[int GetMonitorHeight(int monitor)
{
    // SELENE_ANDROID_MONITOR_SURFACE_SIZE
    (void)monitor;
    if ((platform.app != NULL) && (platform.app->window != NULL))
    {
        int height = ANativeWindow_getHeight(platform.app->window);
        if (height > 0) return height;
    }
    return CORE.Window.display.height;
}]=])

        string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_ANDROID_MONITOR_WIDTH}" OLD_ANDROID_MONITOR_WIDTH_INDEX)
        string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_ANDROID_MONITOR_HEIGHT}" OLD_ANDROID_MONITOR_HEIGHT_INDEX)
        if(OLD_ANDROID_MONITOR_WIDTH_INDEX EQUAL -1 OR OLD_ANDROID_MONITOR_HEIGHT_INDEX EQUAL -1)
            message(FATAL_ERROR "Raylib Android monitor-size stubs did not match the pinned source")
        endif()

        string(REPLACE "${OLD_ANDROID_MONITOR_WIDTH}" "${NEW_ANDROID_MONITOR_WIDTH}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")
        string(REPLACE "${OLD_ANDROID_MONITOR_HEIGHT}" "${NEW_ANDROID_MONITOR_HEIGHT}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")
    endif()
endmacro()

if(RAYLIB_ANDROID_CONTENT MATCHES "SELENE_ANDROID_SET_WINDOW_SIZE")
    SELENE_PATCH_ANDROID_MONITOR_SURFACE_SIZE()
    file(WRITE "${RAYLIB_ANDROID_SOURCE}" "${RAYLIB_ANDROID_CONTENT}")
    message(STATUS "Raylib Android framebuffer, viewport and physical-surface patches already applied")
    return()
endif()

set(OLD_SET_WINDOW_SIZE "void SetWindowSize(int width, int height)
{
    TRACELOG(LOG_WARNING, \"SetWindowSize() not available on target platform\");
}")

set(NEW_SET_WINDOW_SIZE [=[
/*
 * SELENE: Refresh the logical framebuffer against the current Android
 * surface. Do not call ANativeWindow_setBuffersGeometry here: changing the
 * native buffer geometry does not resize the Activity surface and can leave
 * EGL's surface size out of sync with Raylib's viewport.
 */
static void SeleneRefreshAndroidFramebuffer(int logicalWidth, int logicalHeight, bool matchSurfaceSize)
{
    if (!CORE.Window.ready || (platform.app == NULL) || (platform.app->window == NULL)) return;

    int displayWidth = ANativeWindow_getWidth(platform.app->window);
    int displayHeight = ANativeWindow_getHeight(platform.app->window);
    if ((displayWidth <= 0) || (displayHeight <= 0)) return;

    rlDrawRenderBatchActive();

    CORE.Window.display.width = displayWidth;
    CORE.Window.display.height = displayHeight;

    // Orientation changes must also update the logical screen dimensions
    // when the game is using the full Android surface. Keeping the previous
    // landscape screen size here leaves GetScreenWidth/Height, the projection
    // and the default framebuffer at the old dimensions after rotation.
    if (matchSurfaceSize)
    {
        CORE.Window.screen.width = displayWidth;
        CORE.Window.screen.height = displayHeight;
    }
    else if ((logicalWidth > 0) && (logicalHeight > 0))
    {
        // An explicit SetWindowSize() request keeps its requested logical size.
        CORE.Window.screen.width = logicalWidth;
        CORE.Window.screen.height = logicalHeight;
    }

    // SetupFramebuffer only writes screenScale in its downscale branch.
    // Reset it first so repeated portrait/landscape transitions cannot retain
    // a scale matrix from an earlier orientation.
    CORE.Window.screenScale = MatrixIdentity();
    CORE.Window.renderOffset.x = 0;
    CORE.Window.renderOffset.y = 0;

    // Follow the same framebuffer initialization sequence used by
    // InitGraphicsDevice() during InitWindow(). SetupFramebuffer() calculates
    // screenScale and renderOffset from the requested logical screen size and
    // the current Android display size.
    SetupFramebuffer(displayWidth, displayHeight);

    // InitGraphicsDevice() finalizes the default render target this way after
    // SetupFramebuffer(): render/currentFbo use the requested screen size.
    // Reproduce that sequence here instead of keeping dimensions from the
    // previous orientation or from an earlier framebuffer configuration.
    CORE.Window.render.width = CORE.Window.screen.width;
    CORE.Window.render.height = CORE.Window.screen.height;
    CORE.Window.currentFbo.width = CORE.Window.render.width;
    CORE.Window.currentFbo.height = CORE.Window.render.height;

    if ((CORE.Window.render.width <= 0) || (CORE.Window.render.height <= 0)) return;

    // The ANativeWindow/EGL surface remains owned by Android. Reconfigure
    // Raylib's viewport and projection for the newly requested logical size.
    SetupViewport(CORE.Window.currentFbo.width, CORE.Window.currentFbo.height);

    CORE.Window.resizedLastFrame = true;

    TRACELOG(LOG_INFO,
        "WINDOW: Android framebuffer refreshed: display %ix%i, screen %ix%i, render %ix%i, offset %ix%i",
        displayWidth, displayHeight,
        CORE.Window.screen.width, CORE.Window.screen.height,
        CORE.Window.render.width, CORE.Window.render.height,
        CORE.Window.renderOffset.x, CORE.Window.renderOffset.y);
}

void SetWindowSize(int width, int height)
{
    if ((width <= 0) || (height <= 0))
    {
        TRACELOG(LOG_WARNING, "WINDOW: SetWindowSize() requires positive dimensions");
        return;
    }

    if (!CORE.Window.ready)
    {
        TRACELOG(LOG_WARNING, "WINDOW: SetWindowSize() called before window initialization");
        return;
    }

    SeleneRefreshAndroidFramebuffer(width, height, false);
    // SELENE_ANDROID_SET_WINDOW_SIZE
}
]=])

string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_SET_WINDOW_SIZE}" OLD_SET_WINDOW_SIZE_INDEX)
if(OLD_SET_WINDOW_SIZE_INDEX EQUAL -1)
    message(FATAL_ERROR "Raylib Android SetWindowSize implementation did not match the pinned source; refusing an unsafe patch")
endif()

string(REPLACE "${OLD_SET_WINDOW_SIZE}" "${NEW_SET_WINDOW_SIZE}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

# Recalculate dimensions after Android reports a configuration/orientation
# change. This runs on Raylib's event/render thread with its EGL context.
set(OLD_CONFIG_CHANGED "        case APP_CMD_CONFIG_CHANGED:
        {
            //AConfiguration_fromAssetManager(platform.app->config, platform.app->activity->assetManager);
            //print_cur_config(platform.app);

            // Check screen orientation here!
        } break;")
set(NEW_CONFIG_CHANGED "        case APP_CMD_CONFIG_CHANGED:
        case APP_CMD_WINDOW_RESIZED:
        case APP_CMD_CONTENT_RECT_CHANGED:
        {
            // Follow Android's new surface dimensions after rotation so the
            // logical screen, render target and viewport all switch orientation.
            SeleneRefreshAndroidFramebuffer(0, 0, true);
        } break;")

if(NOT RAYLIB_ANDROID_CONTENT MATCHES "case APP_CMD_CONFIG_CHANGED:")
    message(FATAL_ERROR "Raylib Android APP_CMD_CONFIG_CHANGED handler not found")
endif()


string(REPLACE "${OLD_CONFIG_CHANGED}" "${NEW_CONFIG_CHANGED}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

# A rotated Activity can destroy and recreate the ANativeWindow surface.
# Refresh only after the existing EGL context has been rebound.
set(OLD_CONTEXT_REBIND "                    platform.contextRebindRequired = false;
                }
                else")
set(NEW_CONTEXT_REBIND "                    platform.contextRebindRequired = false;

                    SeleneRefreshAndroidFramebuffer(0, 0, true);
                }
                else")

string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_CONTEXT_REBIND}" OLD_CONTEXT_REBIND_INDEX)
if(OLD_CONTEXT_REBIND_INDEX EQUAL -1)
    message(FATAL_ERROR "Raylib Android EGL context-rebind block not found")
endif()

string(REPLACE "${OLD_CONTEXT_REBIND}" "${NEW_CONTEXT_REBIND}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

# Raylib initially constrains Android's native buffer geometry to its logical
# render size. After rotation that makes ANativeWindow_getWidth/Height report
# the old buffer dimensions, not the newly available Activity surface size.
# Restore Android-managed sizing before recreating the EGL window surface.
set(OLD_REBIND_BUFFER_GEOMETRY "ANativeWindow_setBuffersGeometry(app->window,\n                        CORE.Window.render.width + CORE.Window.renderOffset.x,\n                        CORE.Window.render.height + CORE.Window.renderOffset.y,\n                        displayFormat);")
set(NEW_REBIND_BUFFER_GEOMETRY "ANativeWindow_setBuffersGeometry(app->window, 0, 0, displayFormat);")

string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_REBIND_BUFFER_GEOMETRY}" OLD_REBIND_BUFFER_GEOMETRY_INDEX)
if(OLD_REBIND_BUFFER_GEOMETRY_INDEX EQUAL -1)
    message(FATAL_ERROR "Raylib Android EGL rebind buffer-geometry block not found")
endif()

string(REPLACE "${OLD_REBIND_BUFFER_GEOMETRY}" "${NEW_REBIND_BUFFER_GEOMETRY}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

# Keep Android in control of the initial native surface dimensions too.
# Raylib's initialization path otherwise constrains the buffer to the logical
# render size and then resets render/currentFbo to screen size, producing a
# mismatched EGL surface and GL viewport on the very first launch.
set(OLD_INITIAL_BUFFER_GEOMETRY "ANativeWindow_setBuffersGeometry(platform.app->window, CORE.Window.render.width, CORE.Window.render.height, displayFormat);")
set(NEW_INITIAL_BUFFER_GEOMETRY "ANativeWindow_setBuffersGeometry(platform.app->window, 0, 0, displayFormat);")

string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_INITIAL_BUFFER_GEOMETRY}" OLD_INITIAL_BUFFER_GEOMETRY_INDEX)
if(OLD_INITIAL_BUFFER_GEOMETRY_INDEX EQUAL -1)
    message(FATAL_ERROR "Raylib Android initial buffer-geometry block not found")
endif()

string(REPLACE "${OLD_INITIAL_BUFFER_GEOMETRY}" "${NEW_INITIAL_BUFFER_GEOMETRY}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

# The first INIT_WINDOW path initializes rlgl and its default viewport after
# InitGraphicsDevice(). Re-apply the physical/logical framebuffer calculation
# only after the GL context and rlgl are fully ready.
set(OLD_INITIAL_VIEWPORT "                    SetupViewport(CORE.Window.currentFbo.width, CORE.Window.currentFbo.height);")
set(NEW_INITIAL_VIEWPORT "                    SetupViewport(CORE.Window.currentFbo.width, CORE.Window.currentFbo.height);\n\n                    SeleneRefreshAndroidFramebuffer(CORE.Window.screen.width, CORE.Window.screen.height, false);")

string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_INITIAL_VIEWPORT}" OLD_INITIAL_VIEWPORT_INDEX)
if(OLD_INITIAL_VIEWPORT_INDEX EQUAL -1)
    message(FATAL_ERROR "Raylib Android initial viewport setup block not found")
endif()

string(REPLACE "${OLD_INITIAL_VIEWPORT}" "${NEW_INITIAL_VIEWPORT}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

SELENE_PATCH_ANDROID_MONITOR_SURFACE_SIZE()

file(WRITE "${RAYLIB_ANDROID_SOURCE}" "${RAYLIB_ANDROID_CONTENT}")
message(STATUS "Applied Selene Android SetWindowSize, orientation-resize and physical-surface-size patches to Raylib")
