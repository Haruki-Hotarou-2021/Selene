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

if(RAYLIB_ANDROID_CONTENT MATCHES "SELENE_ANDROID_SET_WINDOW_SIZE")
    message(STATUS "Raylib Android SetWindowSize patch already applied")
    return()
endif()

set(OLD_SET_WINDOW_SIZE "void SetWindowSize(int width, int height)
{
    TRACELOG(LOG_WARNING, \"SetWindowSize() not available on target platform\");
}")

set(NEW_SET_WINDOW_SIZE "void SetWindowSize(int width, int height)
{
    // Android controls the physical display size. Raylib's SetWindowSize is
    // implemented here as a logical render-size change, fitted to the current
    // native surface while preserving the EGL context.
    if ((width <= 0) || (height <= 0))
    {
        TRACELOG(LOG_WARNING, \"WINDOW: SetWindowSize() requires positive dimensions\");
        return;
    }

    if (!CORE.Window.ready || (platform.app == NULL) || (platform.app->window == NULL))
    {
        TRACELOG(LOG_WARNING, \"WINDOW: SetWindowSize() called before Android window initialization\");
        return;
    }

    // Finish queued drawing before changing the default framebuffer viewport.
    rlDrawRenderBatchActive();

    EGLint displayFormat = 0;
    eglGetConfigAttrib(platform.device, platform.config, EGL_NATIVE_VISUAL_ID, &displayFormat);

    // Reset custom buffer geometry first so ANativeWindow reports the current
    // physical surface dimensions, including after an orientation change.
    if (ANativeWindow_setBuffersGeometry(platform.app->window, 0, 0, displayFormat) != 0)
    {
        TRACELOG(LOG_WARNING, \"WINDOW: Failed to reset Android surface buffer geometry\");
        return;
    }

    int displayWidth = ANativeWindow_getWidth(platform.app->window);
    int displayHeight = ANativeWindow_getHeight(platform.app->window);
    if ((displayWidth <= 0) || (displayHeight <= 0)) return;

    CORE.Window.display.width = displayWidth;
    CORE.Window.display.height = displayHeight;
    CORE.Window.screen.width = width;
    CORE.Window.screen.height = height;
    CORE.Window.renderOffset.x = 0;
    CORE.Window.renderOffset.y = 0;
    CORE.Window.screenScale = MatrixIdentity();

    // Recalculate the fitted render area, scaling matrix and letterbox offsets.
    SetupFramebuffer(displayWidth, displayHeight);

    if ((CORE.Window.render.width <= 0) || (CORE.Window.render.height <= 0))
    {
        TRACELOG(LOG_WARNING, \"WINDOW: Invalid Android render dimensions after resize\");
        return;
    }

    // Keep the native buffer aligned with Raylib's computed render dimensions.
    if (ANativeWindow_setBuffersGeometry(platform.app->window,
            CORE.Window.render.width, CORE.Window.render.height, displayFormat) != 0)
    {
        TRACELOG(LOG_WARNING, \"WINDOW: Failed to resize Android surface buffers\");
        return;
    }

    // The Android EGL window surface follows ANativeWindow buffer geometry.
    // Reapply Raylib's viewport/projection and restore the default framebuffer.
    if (!CORE.Window.usingFbo)
    {
        SetupViewport(CORE.Window.render.width, CORE.Window.render.height);
        CORE.Window.currentFbo.width = CORE.Window.render.width;
        CORE.Window.currentFbo.height = CORE.Window.render.height;
    }

    CORE.Window.resizedLastFrame = true;
    TRACELOG(LOG_INFO, \"WINDOW: Android logical size set to %ix%i (display %ix%i, render %ix%i)\",
        width, height, displayWidth, displayHeight, CORE.Window.render.width, CORE.Window.render.height);
    // SELENE_ANDROID_SET_WINDOW_SIZE
}");

if(NOT RAYLIB_ANDROID_CONTENT MATCHES "void SetWindowSize\\(int width, int height\\)[ \t\r\n]*\\{[ \t\r\n]*TRACELOG\\(LOG_WARNING, \\"SetWindowSize\\(\\) not available on target platform\\"\\);[ \t\r\n]*\\}")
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
        {
            // Preserve the current logical size while refitting it to the new
            // physical surface dimensions after rotation.
            if (CORE.Window.ready && (CORE.Window.screen.width > 0) && (CORE.Window.screen.height > 0))
            {
                SetWindowSize(CORE.Window.screen.width, CORE.Window.screen.height);
            }
        } break;")

if(NOT RAYLIB_ANDROID_CONTENT MATCHES "case APP_CMD_CONFIG_CHANGED:")
    message(FATAL_ERROR "Raylib Android APP_CMD_CONFIG_CHANGED handler not found")
endif()

string(REPLACE "${OLD_CONFIG_CHANGED}" "${NEW_CONFIG_CHANGED}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

file(WRITE "${RAYLIB_ANDROID_SOURCE}" "${RAYLIB_ANDROID_CONTENT}")
message(STATUS "Applied Selene Android SetWindowSize and orientation-resize patch to Raylib")
