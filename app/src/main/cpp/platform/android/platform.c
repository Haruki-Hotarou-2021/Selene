#include "../platform.h"

#include "physfs.h"
#include "raylib.h"

#include <android/log.h>
#include <stdio.h>
#include <stdarg.h>
#include <stdbool.h>

/* Lifecycle hooks are implemented by the Selene Android adapter. */
extern void SeleneAndroidLifecycleSetHandlers(void (*resize_fn)(int, int), void (*focus_fn)(int));
extern void SeleneAndroidInstallLifecycleHooks(void);
extern void SeleneAndroidUninstallLifecycleHooks(void);
extern void SeleneAndroidLifecyclePump(void);

/* -------------------------------------------------------------------------
 * Platform logging
 * ------------------------------------------------------------------------- */

void SelenePlatformLogInfo(const char *format, ...)
{
    va_list args;
    va_start(args, format);
    __android_log_vprint(ANDROID_LOG_INFO, "selene", format, args);
    va_end(args);
}

void SelenePlatformLogError(const char *message)
{
    if (message == NULL)
    {
        message = "unknown error";
    }

    __android_log_print(ANDROID_LOG_ERROR, "Selene", "%s", message);
    fprintf(stderr, "[Selene] ERROR: %s\n", message);
    fflush(stderr);
}

/* -------------------------------------------------------------------------
 * Android lifecycle bridge
 * ------------------------------------------------------------------------- */

static lua_State *s_lifecycle_L = NULL;

static void SeleneEmitLifecycleEvent(const char *name)
{
    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "emit_event");
    if (!lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pop(s_lifecycle_L, 1);
        return;
    }

    lua_pushstring(s_lifecycle_L, name);
    if (lua_pcall(s_lifecycle_L, 1, 0, 0) != LUA_OK)
    {
        TraceLog(
            LOG_WARNING,
            "event '%s': %s",
            name,
            lua_tostring(s_lifecycle_L, -1)
        );
        lua_pop(s_lifecycle_L, 1);
    }
}

static void SeleneLifeFocus(int focused)
{
    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "focus");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pushboolean(s_lifecycle_L, focused != 0);
        if (lua_pcall(s_lifecycle_L, 1, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "focus(): %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    lua_getglobal(s_lifecycle_L, "emit_event");
    if (!lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pop(s_lifecycle_L, 1);
        return;
    }

    lua_pushliteral(s_lifecycle_L, "focus");
    lua_pushboolean(s_lifecycle_L, focused != 0);

    if (lua_pcall(s_lifecycle_L, 2, 0, 0) != LUA_OK)
    {
        TraceLog(LOG_WARNING, "event 'focus': %s", lua_tostring(s_lifecycle_L, -1));
        lua_pop(s_lifecycle_L, 1);
    }

    if (!focused)
    {
        SeleneEmitLifecycleEvent("blur");
    }
}

static int s_last_lifecycle_orientation = -1;

static void SeleneLifeResize(int width, int height)
{
    if (width <= 0 || height <= 0) return;

    /*
     * Android has already delivered its new native surface. Let the Launcher
     * select the logical dimensions (fixed aspect ratio, automatic size or
     * fullscreen) before notifying the game's resize callback.
     *
     * Do not refresh the framebuffer from APP_CMD_* callbacks: they can race
     * with the EGL surface/context transition.
     */
    if (IsWindowReady())
    {
        bool handled = false;
        if (s_lifecycle_L)
        {
            lua_getglobal(s_lifecycle_L, "__selene_launcher_resize");
            if (lua_isfunction(s_lifecycle_L, -1))
            {
                lua_pushinteger(s_lifecycle_L, width);
                lua_pushinteger(s_lifecycle_L, height);
                if (lua_pcall(s_lifecycle_L, 2, 1, 0) == LUA_OK)
                {
                    handled = lua_toboolean(s_lifecycle_L, -1) != 0;
                    lua_pop(s_lifecycle_L, 1);
                }
                else
                {
                    TraceLog(LOG_WARNING, "Launcher Android resize: %s", lua_tostring(s_lifecycle_L, -1));
                    lua_pop(s_lifecycle_L, 1);
                }
            }
            else lua_pop(s_lifecycle_L, 1);
        }
        if (!handled) SetWindowSize(width, height);
    }

    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "resize");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pushinteger(s_lifecycle_L, width);
        lua_pushinteger(s_lifecycle_L, height);

        if (lua_pcall(s_lifecycle_L, 2, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "resize(): %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    lua_getglobal(s_lifecycle_L, "emit_event");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pushliteral(s_lifecycle_L, "resize");
        lua_pushinteger(s_lifecycle_L, width);
        lua_pushinteger(s_lifecycle_L, height);

        if (lua_pcall(s_lifecycle_L, 3, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "event 'resize': %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    if (width > 0 && height > 0)
    {
        int orientation = width >= height;

        if (
            s_last_lifecycle_orientation >= 0 &&
            orientation != s_last_lifecycle_orientation
        )
        {
            lua_getglobal(s_lifecycle_L, "emit_event");
            if (lua_isfunction(s_lifecycle_L, -1))
            {
                lua_pushliteral(s_lifecycle_L, "orientation");
                lua_pushstring(
                    s_lifecycle_L,
                    orientation ? "landscape" : "portrait"
                );
                lua_pushinteger(s_lifecycle_L, width);
                lua_pushinteger(s_lifecycle_L, height);

                if (lua_pcall(s_lifecycle_L, 4, 0, 0) != LUA_OK)
                {
                    TraceLog(
                        LOG_WARNING,
                        "event 'orientation': %s",
                        lua_tostring(s_lifecycle_L, -1)
                    );
                    lua_pop(s_lifecycle_L, 1);
                }
            }
            else
            {
                lua_pop(s_lifecycle_L, 1);
            }
        }

        s_last_lifecycle_orientation = orientation;
    }
}

void SelenePlatformInitialize(lua_State *L)
{
    s_lifecycle_L = L;

    if (L != NULL)
    {
        lua_pushboolean(L, 1);
        lua_setglobal(L, "__selene_android");

        lua_pushliteral(L, "android");
        lua_setglobal(L, "__selene_platform");
    }

    SeleneAndroidLifecycleSetHandlers(
        SeleneLifeResize,
        SeleneLifeFocus
    );

    SeleneAndroidInstallLifecycleHooks();
}

void SelenePlatformShutdown(void)
{
    SeleneAndroidUninstallLifecycleHooks();
    s_lifecycle_L = NULL;
    s_last_lifecycle_orientation = -1;
}

void SelenePlatformPump(void)
{
    /* Drain JNI notifications on the Lua/runtime thread, never on the UI thread. */
    SeleneAndroidLifecyclePump();
}
