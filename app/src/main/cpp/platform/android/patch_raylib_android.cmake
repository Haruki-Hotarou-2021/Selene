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
    # Older builds injected framebuffer refreshes directly into Android
    # APP_CMD_* and EGL context-rebind callbacks. Remove those calls even when
    # the Raylib source was already patched by an earlier configure/build.
    string(REPLACE
        "SeleneRefreshAndroidFramebuffer(0, 0, true);"
        ""
        RAYLIB_ANDROID_CONTENT
        "${RAYLIB_ANDROID_CONTENT}")

    SELENE_PATCH_ANDROID_MONITOR_SURFACE_SIZE()

    # Migrate earlier teardown patches. GPU resources must be released before
    # ANativeActivity_finish(), while EGL is still current; only EGL itself is
    # destroyed after NativeActivity's destroy loop.
    set(OLD_FINAL_GRAPHICS_TEARDOWN [=[    // SELENE_ANDROID_FINAL_GRAPHICS_TEARDOWN
    // Release Raylib GPU resources while the EGL context is still current.
    // CloseWindow() may already have done this for the active game; the
    // CORE.Window.ready guard prevents a second unload in that case.
    if (CORE.Window.ready)
    {
#if defined(SUPPORT_MODULE_RTEXT) && defined(SUPPORT_DEFAULT_FONT)
        UnloadFontDefault();
#endif
        rlglClose();
    }

    // EGL and the Android platform are the final layer to be destroyed.
    ClosePlatform();]=])
    set(NEW_FINAL_PLATFORM_TEARDOWN [=[    // SELENE_ANDROID_FINAL_PLATFORM_TEARDOWN
    // The native loop has observed destroyRequested; now EGL can be destroyed.
    ClosePlatform();]=])
    string(REPLACE "${OLD_FINAL_GRAPHICS_TEARDOWN}" "${NEW_FINAL_PLATFORM_TEARDOWN}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

    # Also migrate the clean-build variant from the previous patch revision,
    # whose explanatory comments differed but whose lifecycle placement was
    # the same (after the destroy loop).
    set(OLD_FINAL_GRAPHICS_TEARDOWN_CLEAN [=[    // SELENE_ANDROID_FINAL_GRAPHICS_TEARDOWN
    // Activity destruction is the platform boundary, not a game's
    // CloseWindow(). Release Raylib GPU resources while EGL is still current.
    // If the game already called CloseWindow(), CORE.Window.ready is false
    // and Raylib's font/rlgl resources have already been released.
    if (CORE.Window.ready)
    {
#if defined(SUPPORT_MODULE_RTEXT) && defined(SUPPORT_DEFAULT_FONT)
        UnloadFontDefault();
#endif
        rlglClose();
    }

    // Finally destroy EGL and reset Raylib's static CORE/platform state.
    ClosePlatform();]=])
    string(REPLACE "${OLD_FINAL_GRAPHICS_TEARDOWN_CLEAN}" "${NEW_FINAL_PLATFORM_TEARDOWN}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

    # Migrate already-patched sources whose default-font cleanup was
    # accidentally compiled out by the nonexistent SUPPORT_DEFAULT_FONT flag.
    # Match both comment variants emitted by the previous patch revisions.
    set(OLD_PRE_FINISH_GRAPHICS_TEARDOWN [=[    // SELENE_ANDROID_PRE_FINISH_GRAPHICS_TEARDOWN
    // Free Raylib GPU resources before Android detaches the EGL context.
    // A game's CloseWindow() is virtualized by Selene and does not reach here.
    if (CORE.Window.ready)
    {
#if defined(SUPPORT_MODULE_RTEXT) && defined(SUPPORT_DEFAULT_FONT)
        UnloadFontDefault();
#endif
        rlglClose();
    }

    ANativeActivity_finish(app->activity);]=])
    set(NEW_PRE_FINISH_GRAPHICS_TEARDOWN [=[    // SELENE_ANDROID_PRE_FINISH_GRAPHICS_TEARDOWN
    // Free Raylib GPU resources before Android detaches the EGL context.
    // A game's CloseWindow() is virtualized by Selene and does not reach here.
    if (CORE.Window.ready)
    {
#if SUPPORT_MODULE_RTEXT
        UnloadFontDefault();
#endif
        rlglClose();
    }

    ANativeActivity_finish(app->activity);]=])
    string(REPLACE "${OLD_PRE_FINISH_GRAPHICS_TEARDOWN}" "${NEW_PRE_FINISH_GRAPHICS_TEARDOWN}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

    set(OLD_PRE_FINISH_GRAPHICS_TEARDOWN_CLEAN [=[    // SELENE_ANDROID_PRE_FINISH_GRAPHICS_TEARDOWN
    // Release Raylib GPU resources while the EGL context is still current.
    // The Launcher virtualizes a game's CloseWindow(), so the root window
    // remains ready here unless the application itself closed it.
    if (CORE.Window.ready)
    {
#if defined(SUPPORT_MODULE_RTEXT) && defined(SUPPORT_DEFAULT_FONT)
        UnloadFontDefault();
#endif
        rlglClose();
    }

    ANativeActivity_finish(app->activity);]=])
    set(NEW_PRE_FINISH_GRAPHICS_TEARDOWN_CLEAN [=[    // SELENE_ANDROID_PRE_FINISH_GRAPHICS_TEARDOWN
    // Release Raylib GPU resources while the EGL context is still current.
    // The Launcher virtualizes a game's CloseWindow(), so the root window
    // remains ready here unless the application itself closed it.
    if (CORE.Window.ready)
    {
#if SUPPORT_MODULE_RTEXT
        UnloadFontDefault();
#endif
        rlglClose();
    }

    ANativeActivity_finish(app->activity);]=])
    string(REPLACE "${OLD_PRE_FINISH_GRAPHICS_TEARDOWN_CLEAN}" "${NEW_PRE_FINISH_GRAPHICS_TEARDOWN_CLEAN}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")

    if(NOT RAYLIB_ANDROID_CONTENT MATCHES "SELENE_ANDROID_PRE_FINISH_GRAPHICS_TEARDOWN")
        set(OLD_ANDROID_FINISH [=[    ANativeActivity_finish(app->activity);]=])
        set(NEW_ANDROID_FINISH [=[    // SELENE_ANDROID_PRE_FINISH_GRAPHICS_TEARDOWN
    // Free Raylib GPU resources before Android detaches the EGL context.
    // A game's CloseWindow() is virtualized by Selene and does not reach here.
    if (CORE.Window.ready)
    {
#if SUPPORT_MODULE_RTEXT
        UnloadFontDefault();
#endif
        rlglClose();
    }

    ANativeActivity_finish(app->activity);]=])
        string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_ANDROID_FINISH}" OLD_ANDROID_FINISH_INDEX)
        if(OLD_ANDROID_FINISH_INDEX EQUAL -1)
            message(FATAL_ERROR "Raylib Android ANativeActivity_finish insertion point not found")
        endif()
        string(REPLACE "${OLD_ANDROID_FINISH}" "${NEW_ANDROID_FINISH}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")
    endif()

    if(NOT RAYLIB_ANDROID_CONTENT MATCHES "SELENE_ANDROID_FINAL_PLATFORM_TEARDOWN")
        set(OLD_ANDROID_MAIN_END [=[    }
}

// NOTE: Add this to header (if apps really need it)]=])
        set(NEW_ANDROID_MAIN_END [=[    }

    // SELENE_ANDROID_FINAL_PLATFORM_TEARDOWN
    // The native loop has observed destroyRequested; now EGL can be destroyed.
    ClosePlatform();
}

// NOTE: Add this to header (if apps really need it)]=])
        string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_ANDROID_MAIN_END}" OLD_ANDROID_MAIN_END_INDEX)
        if(OLD_ANDROID_MAIN_END_INDEX EQUAL -1)
            message(FATAL_ERROR "Raylib Android android_main teardown insertion point not found")
        endif()
        string(REPLACE "${OLD_ANDROID_MAIN_END}" "${NEW_ANDROID_MAIN_END}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")
    endif()

    file(WRITE "${RAYLIB_ANDROID_SOURCE}" "${RAYLIB_ANDROID_CONTENT}")
    message(STATUS "Raylib Android SetWindowSize patch already applied; legacy parallel resize hooks removed")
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

    // Recalculate the logical-to-physical scale for the current surface.
    // SetupFramebuffer() computes renderOffset for Raylib's old native-buffer
    // geometry. Selene keeps the ANativeWindow at the full Android surface
    // size (0x0 buffer geometry), so those offsets belong to a different
    // coordinate space and must be recalculated for the actual surface.
    SetupFramebuffer(displayWidth, displayHeight);

    float surfaceScale = 1.0f;
    if ((CORE.Window.screen.width > displayWidth) ||
        (CORE.Window.screen.height > displayHeight))
    {
        float widthScale = (float)displayWidth/(float)CORE.Window.screen.width;
        float heightScale = (float)displayHeight/(float)CORE.Window.screen.height;
        surfaceScale = (widthScale < heightScale)? widthScale : heightScale;
    }

    int scaledWidth = (int)roundf((float)CORE.Window.screen.width*surfaceScale);
    int scaledHeight = (int)roundf((float)CORE.Window.screen.height*surfaceScale);

    // Center the logical viewport inside the real Android surface. The
    // screenScale matrix handles downscaling; renderOffset supplies only the
    // remaining letterbox/pillarbox origin used by SetupViewport()/2.
    CORE.Window.renderOffset.x = (float)(displayWidth - scaledWidth);
    CORE.Window.renderOffset.y = (float)(displayHeight - scaledHeight);

    // Raylib's default render target and projection remain in logical units.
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

# Android surface notifications are handled by Selene's lifecycle queue.
# SeleneLifeResize() calls the public SetWindowSize() on the runtime thread,
# after the Activity reports its new layout. Keeping framebuffer updates out
# of APP_CMD_CONFIG_CHANGED / APP_CMD_WINDOW_RESIZED / context-rebind avoids
# a second, competing resize path inside Raylib.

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

# The native thread returns from Selene's main() while its EGL context is
# still current. Release GPU resources before ANativeActivity_finish() can
# trigger APP_CMD_TERM_WINDOW and detach that context.
if(NOT RAYLIB_ANDROID_CONTENT MATCHES "SELENE_ANDROID_PRE_FINISH_GRAPHICS_TEARDOWN")
    set(OLD_ANDROID_FINISH [=[    ANativeActivity_finish(app->activity);]=])
    set(NEW_ANDROID_FINISH [=[    // SELENE_ANDROID_PRE_FINISH_GRAPHICS_TEARDOWN
    // Release Raylib GPU resources while the EGL context is still current.
    // The Launcher virtualizes a game's CloseWindow(), so the root window
    // remains ready here unless the application itself closed it.
    if (CORE.Window.ready)
    {
#if SUPPORT_MODULE_RTEXT
        UnloadFontDefault();
#endif
        rlglClose();
    }

    ANativeActivity_finish(app->activity);]=])

    string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_ANDROID_FINISH}" OLD_ANDROID_FINISH_INDEX)
    if(OLD_ANDROID_FINISH_INDEX EQUAL -1)
        message(FATAL_ERROR "Raylib Android ANativeActivity_finish insertion point not found")
    endif()

    string(REPLACE "${OLD_ANDROID_FINISH}" "${NEW_ANDROID_FINISH}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")
endif()

# EGL is destroyed only after NativeActivity has completed its destroy loop.
if(NOT RAYLIB_ANDROID_CONTENT MATCHES "SELENE_ANDROID_FINAL_PLATFORM_TEARDOWN")
    set(OLD_ANDROID_MAIN_END [=[    }
}

// NOTE: Add this to header (if apps really need it)]=])
    set(NEW_ANDROID_MAIN_END [=[    }

    // SELENE_ANDROID_FINAL_PLATFORM_TEARDOWN
    // The native loop has observed destroyRequested; now EGL can be destroyed.
    ClosePlatform();
}

// NOTE: Add this to header (if apps really need it)]=])

    string(FIND "${RAYLIB_ANDROID_CONTENT}" "${OLD_ANDROID_MAIN_END}" OLD_ANDROID_MAIN_END_INDEX)
    if(OLD_ANDROID_MAIN_END_INDEX EQUAL -1)
        message(FATAL_ERROR "Raylib Android android_main teardown insertion point not found")
    endif()

    string(REPLACE "${OLD_ANDROID_MAIN_END}" "${NEW_ANDROID_MAIN_END}" RAYLIB_ANDROID_CONTENT "${RAYLIB_ANDROID_CONTENT}")
endif()

file(WRITE "${RAYLIB_ANDROID_SOURCE}" "${RAYLIB_ANDROID_CONTENT}")
message(STATUS "Applied Selene Android SetWindowSize, orientation-resize and physical-surface-size patches to Raylib")
