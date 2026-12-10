# Define a library for raymoblib
add_library(raymoblib STATIC
    helper.c
    sensor.c
    vibrator.c
    display.c
    android_ui.c
    soft_keyboard.c
    callback.c
    vfs.c
    saf.c
    lifecycle.c
)

# Include headers directory for android_native_app_glue.c
include_directories(${ANDROID_NDK}/sources/android/native_app_glue/)

# Define compiler macros for the library
target_compile_definitions(raymoblib PRIVATE PLATFORM_ANDROID)

# Include headers for raymob, raylib, and physfs
target_include_directories(raymoblib PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_SOURCE_DIR}/deps/raylib
    ${CMAKE_SOURCE_DIR}/deps/raylib/src
    ${CMAKE_SOURCE_DIR}/deps/physfs
    ${CMAKE_SOURCE_DIR}/deps/physfs/src
)

# Link required libraries to raymoblib
# PhysFS is built as physfs-static (CMake alias: PhysFS::PhysFS-static).
target_link_libraries(raymoblib PRIVATE raylib PhysFS::PhysFS-static)
