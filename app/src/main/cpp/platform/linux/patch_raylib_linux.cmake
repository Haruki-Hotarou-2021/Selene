# Apply the Linux-specific touch-count correction to the pinned Raylib
# GLFW backend in the build workspace. The dependency submodule pointer stays
# untouched, and a source mismatch fails configuration instead of silently
# producing a build with the known input bug.

set(SELENE_RAYLIB_LINUX_SOURCE
    "${CMAKE_SOURCE_DIR}/deps/raylib/src/platforms/rcore_desktop_glfw.c")

if(NOT EXISTS "${SELENE_RAYLIB_LINUX_SOURCE}")
    message(FATAL_ERROR
        "Selene Linux Raylib patch: GLFW backend source was not found.")
endif()

file(READ "${SELENE_RAYLIB_LINUX_SOURCE}" SELENE_RAYLIB_LINUX_CONTENT)

if(SELENE_RAYLIB_LINUX_CONTENT MATCHES "SELENE_LINUX_MOUSE_TOUCH_COUNT_RESET")
    message(STATUS "Selene Linux Raylib mouse/touch-count patch already applied")
    return()
endif()

set(SELENE_OLD_MOUSE_RELEASE [=[    else if (action == GLFW_RELEASE)
    {
        // Point count and id should be reseted at some point
        CORE.Input.Touch.currentTouchState[button] = 0; // ACTION: UP
        CORE.Input.Touch.currentPosition[button] = GetMousePosition();
    }]=])

set(SELENE_NEW_MOUSE_RELEASE [=[    else if (action == GLFW_RELEASE)
    {
        // A desktop mouse button is represented as one synthetic touch point.
        // Unlike a real touch backend, GLFW does not update pointCount for us.
        CORE.Input.Touch.currentTouchState[button] = 0; // ACTION: UP
        CORE.Input.Touch.currentPosition[button] = GetMousePosition();
        CORE.Input.Touch.pointCount = 0; // SELENE_LINUX_MOUSE_TOUCH_COUNT_RESET
    }]=])

string(FIND "${SELENE_RAYLIB_LINUX_CONTENT}"
    "${SELENE_OLD_MOUSE_RELEASE}" SELENE_MOUSE_RELEASE_INDEX)

if(SELENE_MOUSE_RELEASE_INDEX EQUAL -1)
    message(FATAL_ERROR
        "Selene Linux Raylib patch: expected GLFW mouse-release callback was not found; refusing an unsafe patch.")
endif()

string(REPLACE "${SELENE_OLD_MOUSE_RELEASE}"
    "${SELENE_NEW_MOUSE_RELEASE}"
    SELENE_RAYLIB_LINUX_CONTENT
    "${SELENE_RAYLIB_LINUX_CONTENT}")

file(WRITE "${SELENE_RAYLIB_LINUX_SOURCE}"
    "${SELENE_RAYLIB_LINUX_CONTENT}")

message(STATUS "Applied Selene Linux Raylib mouse/touch-count patch")
