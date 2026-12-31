# For more information about using CMake with Android Studio, read the
# documentation: https://d.android.com/studio/projects/add-native-code.html

cmake_minimum_required(VERSION 3.22.1)

# -----------------------------------------------------------------------------
# Language standards
# -----------------------------------------------------------------------------

set(CMAKE_C_STANDARD 99)
set(CMAKE_CXX_STANDARD 11)


# -----------------------------------------------------------------------------
# Project
# -----------------------------------------------------------------------------

if(NOT APP_LIB_NAME)
    set(APP_LIB_NAME "selene")
endif()
project("${APP_LIB_NAME}" LANGUAGES C CXX)

# -----------------------------------------------------------------------------
# Cross-platform networking (LuaSocket + ENet/lua-enet)
# -----------------------------------------------------------------------------
include(FetchContent)

FetchContent_Declare(selene_luasocket
    GIT_REPOSITORY https://github.com/lunarmodules/luasocket.git
    GIT_TAG 95b7efa9da506ef968c1347edf3fc56370f0deed
    GIT_SHALLOW FALSE)
FetchContent_Declare(selene_enet
    GIT_REPOSITORY https://github.com/lsalzman/enet.git
    GIT_TAG 2662c0de09e36f2a2030ccc2c528a3e4c9e8138a
    GIT_SHALLOW FALSE)
FetchContent_Declare(selene_lua_enet
    GIT_REPOSITORY https://github.com/leafo/lua-enet.git
    GIT_TAG 14a8c12e8baaa5fb47b7eed404dab9eaf3c17d39
    GIT_SHALLOW FALSE)

FetchContent_GetProperties(selene_luasocket)
if(NOT selene_luasocket_POPULATED)
    FetchContent_Populate(selene_luasocket)
endif()
FetchContent_GetProperties(selene_enet)
if(NOT selene_enet_POPULATED)
    FetchContent_Populate(selene_enet)
endif()
FetchContent_GetProperties(selene_lua_enet)
if(NOT selene_lua_enet_POPULATED)
    FetchContent_Populate(selene_lua_enet)
endif()

find_package(Python3 COMPONENTS Interpreter REQUIRED)
set(SELENE_NETWORK_GENERATED_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated/network")
file(MAKE_DIRECTORY "${SELENE_NETWORK_GENERATED_DIR}")
# The central Lua binding generator owns all generated runtime preload code.
# Relative paths keep MSYS/MinGW drive-letter handling reliable.
file(RELATIVE_PATH SELENE_BINDING_GENERATOR
    "${CMAKE_BINARY_DIR}" "${CMAKE_SOURCE_DIR}/tools/generate_lua_bindings.py")
file(RELATIVE_PATH SELENE_NETWORK_LUASOCKET_SRC
    "${CMAKE_BINARY_DIR}" "${selene_luasocket_SOURCE_DIR}/src")
file(RELATIVE_PATH SELENE_NETWORK_GENERATED_DIR_REL
    "${CMAKE_BINARY_DIR}" "${SELENE_NETWORK_GENERATED_DIR}")
execute_process(
    COMMAND "${Python3_EXECUTABLE}"
        "${SELENE_BINDING_GENERATOR}"
        --network-only
        --network-luasocket-src "${SELENE_NETWORK_LUASOCKET_SRC}"
        --network-output-dir "${SELENE_NETWORK_GENERATED_DIR_REL}"
    WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
    RESULT_VARIABLE SELENE_BINDING_GENERATOR_RESULT)
if(NOT SELENE_BINDING_GENERATOR_RESULT EQUAL 0)
    message(FATAL_ERROR "Central Lua binding generator failed to generate runtime network modules.")
endif()

set(SELENE_NETWORK_COMMON_SOURCES
    "${selene_luasocket_SOURCE_DIR}/src/luasocket.c"
    "${selene_luasocket_SOURCE_DIR}/src/timeout.c"
    "${selene_luasocket_SOURCE_DIR}/src/buffer.c"
    "${selene_luasocket_SOURCE_DIR}/src/io.c"
    "${selene_luasocket_SOURCE_DIR}/src/auxiliar.c"
    "${selene_luasocket_SOURCE_DIR}/src/options.c"
    "${selene_luasocket_SOURCE_DIR}/src/inet.c"
    "${selene_luasocket_SOURCE_DIR}/src/except.c"
    "${selene_luasocket_SOURCE_DIR}/src/select.c"
    "${selene_luasocket_SOURCE_DIR}/src/tcp.c"
    "${selene_luasocket_SOURCE_DIR}/src/udp.c"
    "${selene_luasocket_SOURCE_DIR}/src/compat.c"
    "${selene_luasocket_SOURCE_DIR}/src/mime.c"
    "${selene_lua_enet_SOURCE_DIR}/enet.c"
    "${selene_enet_SOURCE_DIR}/callbacks.c"
    "${selene_enet_SOURCE_DIR}/compress.c"
    "${selene_enet_SOURCE_DIR}/host.c"
    "${selene_enet_SOURCE_DIR}/list.c"
    "${selene_enet_SOURCE_DIR}/packet.c"
    "${selene_enet_SOURCE_DIR}/peer.c"
    "${selene_enet_SOURCE_DIR}/protocol.c")

function(selene_add_network_support target)
    target_sources(${target} PRIVATE ${SELENE_NETWORK_COMMON_SOURCES}
        "${SELENE_NETWORK_GENERATED_DIR}/network_modules.c")
    target_include_directories(${target} PRIVATE
        "${selene_luasocket_SOURCE_DIR}/src"
        "${selene_enet_SOURCE_DIR}/include"
        "${SELENE_NETWORK_GENERATED_DIR}")
    target_compile_definitions(${target} PRIVATE LUA_COMPAT_MODULE)
    if(WIN32)
        target_sources(${target} PRIVATE
            "${selene_luasocket_SOURCE_DIR}/src/wsocket.c"
            "${selene_enet_SOURCE_DIR}/win32.c")
        target_link_libraries(${target} PRIVATE ws2_32 winmm)
    else()
        target_sources(${target} PRIVATE
            "${selene_luasocket_SOURCE_DIR}/src/usocket.c"
            "${selene_enet_SOURCE_DIR}/unix.c")
        if(ANDROID)
            # Android's NDK headers already define socklen_t. ENet's
            # fallback typedef is guarded by a glibc-specific macro, so
            # explicitly tell this source that the platform type exists.
            set_source_files_properties(
                "${selene_enet_SOURCE_DIR}/unix.c"
                PROPERTIES COMPILE_DEFINITIONS HAS_SOCKLEN_T)
        endif()
    endif()
endfunction()

# Generated ABI and FFI validation units use the C17 mode of Box2D/Box3D.
set_source_files_properties(
    "${CMAKE_SOURCE_DIR}/deps/api/box2d/box2d_abi.c"
    "${CMAKE_SOURCE_DIR}/deps/api/box3d/box3d_abi.c"
    "${CMAKE_SOURCE_DIR}/deps/api/box2d/box2d_ffi_validate.c"
    "${CMAKE_SOURCE_DIR}/deps/api/box3d/box3d_ffi_validate.c"
    "${CMAKE_SOURCE_DIR}/deps/api/ffi_types_ffi_validate.c"
    PROPERTIES C_STANDARD 17 C_STANDARD_REQUIRED ON
)

# -----------------------------------------------------------------------------
# Native desktop builds (Linux / Windows)
# -----------------------------------------------------------------------------

if(NOT ANDROID AND NOT EMSCRIPTEN)
    if(WIN32)
        set(SELENE_PLATFORM_NAME "Windows")
    elseif(UNIX)
        set(SELENE_PLATFORM_NAME "Linux")
    else()
        message(FATAL_ERROR "Unsupported native desktop platform.")
    endif()

    message(STATUS "Selene desktop build: ${SELENE_PLATFORM_NAME}")

    # Raylib desktop backend.
    # GLFW maps mouse buttons to touch points. Its upstream release callback
    # leaves Touch.pointCount at 1 after the mouse button is released, which
    # makes GetTouchPointCount() report a permanently active touch on Linux.
    if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
        include(${CMAKE_SOURCE_DIR}/platform/linux/patch_raylib_linux.cmake)
    endif()
    set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    set(BUILD_GAMES OFF CACHE BOOL "" FORCE)
    set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
    set(PLATFORM "Desktop" CACHE STRING "" FORCE)
    add_subdirectory(${CMAKE_SOURCE_DIR}/deps/raylib)

    # Physics APIs are linked into the host executable so LuaJIT FFI can
    # resolve their exported C symbols through ffi.C on every desktop target.
    set(BOX2D_SAMPLES OFF CACHE BOOL "" FORCE)
    set(BOX2D_BENCHMARKS OFF CACHE BOOL "" FORCE)
    set(BOX2D_DOCS OFF CACHE BOOL "" FORCE)
    set(BOX2D_UNIT_TESTS OFF CACHE BOOL "" FORCE)
    set(BOX2D_DOUBLE_PRECISION OFF CACHE BOOL "" FORCE)
    set(BOX2D_VALIDATE ON CACHE BOOL "" FORCE)
    set(BOX3D_SAMPLES OFF CACHE BOOL "" FORCE)
    set(BOX3D_BENCHMARKS OFF CACHE BOOL "" FORCE)
    set(BOX3D_DOCS OFF CACHE BOOL "" FORCE)
    set(BOX3D_UNIT_TESTS OFF CACHE BOOL "" FORCE)
    set(BOX3D_DOUBLE_PRECISION OFF CACHE BOOL "" FORCE)
    set(BOX3D_VALIDATE ON CACHE BOOL "" FORCE)
    set(BOX3D_BUILD_SHADERS OFF CACHE BOOL "" FORCE)
    add_subdirectory(${CMAKE_SOURCE_DIR}/deps/box2d ${CMAKE_CURRENT_BINARY_DIR}/box2d)
    add_subdirectory(${CMAKE_SOURCE_DIR}/deps/box3d ${CMAKE_CURRENT_BINARY_DIR}/box3d)
    # Override upstream hidden visibility so ffi.C can resolve public C symbols.
    set_target_properties(box2d PROPERTIES C_VISIBILITY_PRESET default)
    set_target_properties(box3d PROPERTIES C_VISIBILITY_PRESET default)
    # Box2D's 128-bit SIMD implementation uses SSE intrinsics. 32-bit x86
    # GCC/Clang targets do not enable SSE by default, unlike x86_64.
    if(CMAKE_SIZEOF_VOID_P EQUAL 4 AND (MINGW OR UNIX))
        target_compile_options(box2d PRIVATE
            $<$<C_COMPILER_ID:GNU,Clang>:-msse2>)
        target_compile_options(box3d PRIVATE
            $<$<C_COMPILER_ID:GNU,Clang>:-msse2>)
    endif()

    # PhysicsFS: same archive/storage support as Android.
    set(PHYSFS_BUILD_SHARED OFF CACHE BOOL "" FORCE)
    set(PHYSFS_BUILD_STATIC ON CACHE BOOL "" FORCE)
    set(PHYSFS_BUILD_TEST OFF CACHE BOOL "" FORCE)
    set(PHYSFS_BUILD_DOCS OFF CACHE BOOL "" FORCE)
    set(PHYSFS_INSTALL OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_ZIP ON CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_7Z OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_GRP OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_WAD OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_CSM OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_HOG OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_MVL OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_QPAK OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_ROFS OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_SLB OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_ISO9660 OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_VDF OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_LECARCHIVES OFF CACHE BOOL "" FORCE)
    set(PHYSFS_ARCHIVE_POD OFF CACHE BOOL "" FORCE)
    set(PHYSFS_PLATFORM_SDL3 OFF CACHE BOOL "" FORCE)
    add_subdirectory(${CMAKE_SOURCE_DIR}/deps/physfs
        ${CMAKE_CURRENT_BINARY_DIR}/physfs EXCLUDE_FROM_ALL)

    if(NOT TARGET PhysFS::PhysFS-static)
        message(FATAL_ERROR "PhysicsFS static target was not created.")
    endif()

    # Build LuaJIT from an isolated copy; never dirty the dependency submodule.
    set(LUAJIT_SOURCE_DIR "${CMAKE_SOURCE_DIR}/deps/luajit")
    set(LUAJIT_BUILD_DIR "${CMAKE_CURRENT_BINARY_DIR}/luajit-build")
    set(LUAJIT_SRC_DIR "${LUAJIT_BUILD_DIR}/src")
    set(LUAJIT_LIBRARY "${LUAJIT_SRC_DIR}/libluajit.a")
    if(NOT EXISTS "${LUAJIT_SOURCE_DIR}/src/Makefile")
        message(FATAL_ERROR "LuaJIT submodule is missing or uninitialized: ${LUAJIT_SOURCE_DIR}")
    endif()
    find_program(LUAJIT_MAKE NAMES make mingw32-make gmake)
    if(NOT LUAJIT_MAKE)
        message(FATAL_ERROR "GNU Make is required to build LuaJIT.")
    endif()
    file(REMOVE_RECURSE "${LUAJIT_BUILD_DIR}")
    file(MAKE_DIRECTORY "${LUAJIT_BUILD_DIR}")
    execute_process(COMMAND "${CMAKE_COMMAND}" -E copy_directory
        "${LUAJIT_SOURCE_DIR}" "${LUAJIT_BUILD_DIR}"
        RESULT_VARIABLE LUAJIT_COPY_RESULT)
    if(NOT LUAJIT_COPY_RESULT EQUAL 0)
        message(FATAL_ERROR "Failed to stage LuaJIT sources.")
    endif()

    if(WIN32)
        set(LUAJIT_TARGET_SYS "Windows")
    else()
        set(LUAJIT_TARGET_SYS "Linux")
    endif()

    # Use the same compiler and ABI selected by CMake. This is essential for
    # the 32-bit Linux build and also keeps Windows ARM64 on its native
    # ARM64 MinGW/LLVM toolchain.
    set(LUAJIT_CC "${CMAKE_C_COMPILER}")
    set(LUAJIT_HOST_CC "${CMAKE_C_COMPILER}")
    if(UNIX AND CMAKE_SIZEOF_VOID_P EQUAL 4)
        string(APPEND LUAJIT_CC " -m32")
        string(APPEND LUAJIT_HOST_CC " -m32")
    endif()

    execute_process(
        COMMAND "${LUAJIT_MAKE}" -C "${LUAJIT_SRC_DIR}"
            "CC=${LUAJIT_CC}"
            "HOST_CC=${LUAJIT_HOST_CC}"
            "CFLAGS=${CMAKE_C_FLAGS}"
            "HOST_CFLAGS=${CMAKE_C_FLAGS}"
            "TARGET_CFLAGS=${CMAKE_C_FLAGS}"
            "TARGET_LDFLAGS=${CMAKE_EXE_LINKER_FLAGS}"
            "BUILDMODE=static" "TARGET_SYS=${LUAJIT_TARGET_SYS}" libluajit.a
        RESULT_VARIABLE LUAJIT_BUILD_RESULT)
    if(NOT LUAJIT_BUILD_RESULT EQUAL 0 OR NOT EXISTS "${LUAJIT_LIBRARY}")
        message(FATAL_ERROR "LuaJIT static library build failed.")
    endif()
    add_library(luajit STATIC IMPORTED GLOBAL)
    set_target_properties(luajit PROPERTIES
        IMPORTED_LOCATION "${LUAJIT_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES "${LUAJIT_SRC_DIR}")

    # Select shared runtime and exactly one native platform adapter.
    file(GLOB_RECURSE SOURCES "${CMAKE_SOURCE_DIR}/*.c" "${CMAKE_SOURCE_DIR}/*.cpp")
    list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/deps/.*")
    list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/tools/.*")
    if(WIN32)
        list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/platform/(android|linux|web)/")
    else()
        list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/platform/(android|windows|web)/")
    endif()

    if(WIN32)
        # Embed the shared Selene brand icon in every Windows executable.
        set(SELENE_ICON_FILE "${CMAKE_SOURCE_DIR}/resources/Selene.ico")
        configure_file(
            "${CMAKE_SOURCE_DIR}/resources/selene.rc.in"
            "${CMAKE_CURRENT_BINARY_DIR}/selene.rc"
            @ONLY)
        add_executable(selene ${SOURCES} "${CMAKE_CURRENT_BINARY_DIR}/selene.rc")
    else()
        add_executable(selene ${SOURCES})
    endif()

    selene_add_network_support(selene)

    target_sources(selene PRIVATE
        "${CMAKE_SOURCE_DIR}/deps/api/box2d/box2d_abi.c"
        "${CMAKE_SOURCE_DIR}/deps/api/box3d/box3d_abi.c"
        "${CMAKE_SOURCE_DIR}/deps/api/box2d/box2d_ffi_validate.c"
        "${CMAKE_SOURCE_DIR}/deps/api/box3d/box3d_ffi_validate.c"
        "${CMAKE_SOURCE_DIR}/deps/api/ffi_types_ffi_validate.c")
    target_include_directories(selene PRIVATE
        "${CMAKE_SOURCE_DIR}/deps/raylib"
        "${CMAKE_SOURCE_DIR}/deps/raylib/src"
        "${LUAJIT_SRC_DIR}"
        "${CMAKE_SOURCE_DIR}/deps/physfs/src"
        "${CMAKE_SOURCE_DIR}/deps/api/raylib"
        "${CMAKE_SOURCE_DIR}/deps/api/selene"
        "${CMAKE_SOURCE_DIR}/deps/box2d/include"
        "${CMAKE_SOURCE_DIR}/deps/box3d/include")

    target_compile_definitions(selene PRIVATE PLATFORM_DESKTOP)
    set_target_properties(selene PROPERTIES ENABLE_EXPORTS TRUE)

    target_link_libraries(selene PRIVATE
        "-Wl,--whole-archive" raylib box2d box3d "-Wl,--no-whole-archive"
        luajit PhysFS::PhysFS-static)

    if(WIN32)
        target_link_libraries(selene PRIVATE ole32 shell32 uuid winmm gdi32 opengl32 ws2_32)
    else()
        find_package(Threads REQUIRED)
        target_link_libraries(selene PRIVATE ${CMAKE_DL_LIBS} m Threads::Threads)
    endif()

    if(NOT CMAKE_BUILD_TYPE MATCHES "Debug")
        target_compile_options(selene PRIVATE
            $<$<C_COMPILER_ID:GNU,Clang>:-O2>
            $<$<C_COMPILER_ID:GNU,Clang>:-ffunction-sections>
            $<$<C_COMPILER_ID:GNU,Clang>:-fdata-sections>)
    endif()
    if(UNIX AND NOT APPLE)
        target_link_options(selene PRIVATE
            "-Wl,--export-dynamic" "-Wl,--gc-sections")
    endif()

    install(TARGETS selene RUNTIME DESTINATION .)
    if(UNIX AND NOT APPLE)
        install(FILES "${CMAKE_SOURCE_DIR}/resources/Selene.svg"
            DESTINATION share/icons/hicolor/scalable/apps RENAME Selene.svg)
        install(FILES "${CMAKE_SOURCE_DIR}/resources/Selene.desktop"
            DESTINATION share/applications)
    endif()
    return()
endif()

# -----------------------------------------------------------------------------
# Android configuration
# -----------------------------------------------------------------------------

if(NOT ANDROID)
    message(FATAL_ERROR "This project must be built for Android.")
endif()

if(NOT ANDROID_ABI)
    message(FATAL_ERROR "ANDROID_ABI is not defined.")
endif()

# Selene supports Android 7.0+.
# Android 7.0 = API 24.
set(LUAJIT_ANDROID_API 24)

if(NOT ANDROID_PLATFORM)
    message(
        FATAL_ERROR
        "ANDROID_PLATFORM was not provided by the Android build system."
    )
endif()

string(
    REGEX REPLACE
    "^android-([0-9]+).*$"
    "\\1"
    ANDROID_PLATFORM_API
    "${ANDROID_PLATFORM}"
)

if(NOT ANDROID_PLATFORM_API MATCHES "^[0-9]+$")
    message(
        FATAL_ERROR
        "Unable to determine Android API level from ANDROID_PLATFORM='${ANDROID_PLATFORM}'."
    )
endif()

if(ANDROID_PLATFORM_API LESS LUAJIT_ANDROID_API)
    message(
        FATAL_ERROR
        "Android API ${ANDROID_PLATFORM_API} is lower than the required minimum API ${LUAJIT_ANDROID_API}."
    )
endif()


# -----------------------------------------------------------------------------
# Information
# -----------------------------------------------------------------------------

message(STATUS "========================================")
message(STATUS "Selene native build")
message(STATUS "ABI: ${ANDROID_ABI}")
message(STATUS "Android API: ${ANDROID_PLATFORM_API}")
message(STATUS "LuaJIT minimum API: ${LUAJIT_ANDROID_API}")
message(STATUS "========================================")


# -----------------------------------------------------------------------------
# Dependencies
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# Raylib
# -----------------------------------------------------------------------------

# Patch the pinned Android backend in the build workspace. The upstream
# submodule pointer remains untouched; platform-specific behavior stays here.
include(${CMAKE_SOURCE_DIR}/platform/android/patch_raylib_android.cmake)

add_subdirectory(
    ${CMAKE_SOURCE_DIR}/deps/raylib
)

# Keep both physics libraries static; their symbols are force-linked into
# the Android shared runtime for LuaJIT FFI lookup.
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
# Box2D and Box3D public C APIs are exposed to LuaJIT through FFI.
set(BOX2D_SAMPLES OFF CACHE BOOL "" FORCE)
set(BOX2D_BENCHMARKS OFF CACHE BOOL "" FORCE)
set(BOX2D_DOCS OFF CACHE BOOL "" FORCE)
set(BOX2D_UNIT_TESTS OFF CACHE BOOL "" FORCE)
set(BOX2D_DOUBLE_PRECISION OFF CACHE BOOL "" FORCE)
set(BOX2D_VALIDATE ON CACHE BOOL "" FORCE)
set(BOX3D_SAMPLES OFF CACHE BOOL "" FORCE)
set(BOX3D_BENCHMARKS OFF CACHE BOOL "" FORCE)
set(BOX3D_DOCS OFF CACHE BOOL "" FORCE)
set(BOX3D_UNIT_TESTS OFF CACHE BOOL "" FORCE)
set(BOX3D_DOUBLE_PRECISION OFF CACHE BOOL "" FORCE)
set(BOX3D_VALIDATE ON CACHE BOOL "" FORCE)
set(BOX3D_BUILD_SHADERS OFF CACHE BOOL "" FORCE)
add_subdirectory(
    ${CMAKE_SOURCE_DIR}/deps/box2d
    ${CMAKE_CURRENT_BINARY_DIR}/box2d
)
add_subdirectory(
    ${CMAKE_SOURCE_DIR}/deps/box3d
    ${CMAKE_CURRENT_BINARY_DIR}/box3d
)
# Override upstream hidden visibility for LuaJIT ffi.C symbol lookup.
set_target_properties(box2d PROPERTIES C_VISIBILITY_PRESET default)
set_target_properties(box3d PROPERTIES C_VISIBILITY_PRESET default)


# -----------------------------------------------------------------------------
# PhysicsFS
# -----------------------------------------------------------------------------

set(PHYSFS_BUILD_SHARED OFF CACHE BOOL "Build PhysicsFS shared library" FORCE)
set(PHYSFS_BUILD_STATIC ON CACHE BOOL "Build PhysicsFS static library" FORCE)
set(PHYSFS_BUILD_TEST OFF CACHE BOOL "Build PhysicsFS test programs" FORCE)
set(PHYSFS_BUILD_DOCS OFF CACHE BOOL "Build PhysicsFS documentation" FORCE)
set(PHYSFS_INSTALL OFF CACHE BOOL "Install PhysicsFS" FORCE)
set(PHYSFS_ARCHIVE_ZIP ON CACHE BOOL "Enable PhysicsFS ZIP support" FORCE)

set(PHYSFS_ARCHIVE_7Z OFF CACHE BOOL "Enable PhysicsFS 7zip support" FORCE)
set(PHYSFS_ARCHIVE_GRP OFF CACHE BOOL "Enable PhysicsFS GRP support" FORCE)
set(PHYSFS_ARCHIVE_WAD OFF CACHE BOOL "Enable PhysicsFS WAD support" FORCE)
set(PHYSFS_ARCHIVE_CSM OFF CACHE BOOL "Enable PhysicsFS CSM support" FORCE)
set(PHYSFS_ARCHIVE_HOG OFF CACHE BOOL "Enable PhysicsFS HOG support" FORCE)
set(PHYSFS_ARCHIVE_MVL OFF CACHE BOOL "Enable PhysicsFS MVL support" FORCE)
set(PHYSFS_ARCHIVE_QPAK OFF CACHE BOOL "Enable PhysicsFS QPAK support" FORCE)
set(PHYSFS_ARCHIVE_ROFS OFF CACHE BOOL "Enable PhysicsFS ROFS support" FORCE)
set(PHYSFS_ARCHIVE_SLB OFF CACHE BOOL "Enable PhysicsFS SLB support" FORCE)
set(PHYSFS_ARCHIVE_ISO9660 OFF CACHE BOOL "Enable PhysicsFS ISO9660 support" FORCE)
set(PHYSFS_ARCHIVE_VDF OFF CACHE BOOL "Enable PhysicsFS VDF support" FORCE)
set(PHYSFS_ARCHIVE_LECARCHIVES OFF CACHE BOOL "Enable PhysicsFS LucasArts archive support" FORCE)
set(PHYSFS_ARCHIVE_POD OFF CACHE BOOL "Enable PhysicsFS POD support" FORCE)
set(PHYSFS_PLATFORM_SDL3 OFF CACHE BOOL "Enable PhysicsFS SDL3 filesystem support" FORCE)

add_subdirectory(
    ${CMAKE_SOURCE_DIR}/deps/physfs
    ${CMAKE_CURRENT_BINARY_DIR}/physfs
    EXCLUDE_FROM_ALL
)

if(NOT TARGET PhysFS::PhysFS-static)
    message(
        FATAL_ERROR
        "PhysicsFS static target PhysFS::PhysFS-static was not created."
    )
endif()

message(STATUS "PhysicsFS:")
message(STATUS "  Source: ${CMAKE_SOURCE_DIR}/deps/physfs")
message(STATUS "  Static target: PhysFS::PhysFS-static")
message(STATUS "  ZIP support: ${PHYSFS_ARCHIVE_ZIP}")


# Android VFS,
# SAF and platform services are implemented in platform/android/.

# -----------------------------------------------------------------------------
# LuaJIT
# -----------------------------------------------------------------------------

set(LUAJIT_SOURCE_DIR "${CMAKE_SOURCE_DIR}/deps/luajit")
set(LUAJIT_BUILD_DIR "${CMAKE_CURRENT_BINARY_DIR}/luajit-build")
set(LUAJIT_SRC_DIR "${LUAJIT_BUILD_DIR}/src")
set(LUAJIT_LIBRARY "${LUAJIT_SRC_DIR}/libluajit.a")


# -----------------------------------------------------------------------------
# Validate LuaJIT submodule
# -----------------------------------------------------------------------------

if(NOT EXISTS "${LUAJIT_SOURCE_DIR}/Makefile")
    message(FATAL_ERROR "LuaJIT submodule was not initialized correctly:\n  ${LUAJIT_SOURCE_DIR}")
endif()

if(NOT EXISTS "${LUAJIT_SOURCE_DIR}/src/Makefile")
    message(FATAL_ERROR "LuaJIT source Makefile was not found:\n  ${LUAJIT_SOURCE_DIR}/src/Makefile")
endif()


# -----------------------------------------------------------------------------
# Host build tools
# -----------------------------------------------------------------------------

find_program(LUAJIT_HOST_CC_BIN NAMES gcc)
if(NOT LUAJIT_HOST_CC_BIN)
    message(FATAL_ERROR "gcc was not found. LuaJIT requires a native host compiler to build minilua and buildvm.")
endif()

find_program(LUAJIT_MAKE NAMES make)
if(NOT LUAJIT_MAKE)
    message(FATAL_ERROR "make was not found. Please install GNU Make.")
endif()


# -----------------------------------------------------------------------------
# Android NDK LLVM toolchain
# -----------------------------------------------------------------------------

if(NOT CMAKE_ANDROID_NDK)
    message(FATAL_ERROR "CMAKE_ANDROID_NDK is not defined.")
endif()

set(LUAJIT_NDK_BIN "${CMAKE_ANDROID_NDK}/toolchains/llvm/prebuilt/linux-x86_64/bin")

if(NOT EXISTS "${LUAJIT_NDK_BIN}")
    message(FATAL_ERROR "Android NDK LLVM toolchain directory was not found:\n  ${LUAJIT_NDK_BIN}")
endif()


# -----------------------------------------------------------------------------
# Required LLVM tools
# -----------------------------------------------------------------------------

set(LUAJIT_LLVM_AR "${LUAJIT_NDK_BIN}/llvm-ar")
set(LUAJIT_LLVM_STRIP "${LUAJIT_NDK_BIN}/llvm-strip")

if(NOT EXISTS "${LUAJIT_LLVM_AR}")
    message(FATAL_ERROR "llvm-ar was not found:\n  ${LUAJIT_LLVM_AR}")
endif()

if(NOT EXISTS "${LUAJIT_LLVM_STRIP}")
    message(FATAL_ERROR "llvm-strip was not found:\n  ${LUAJIT_LLVM_STRIP}")
endif()


# -----------------------------------------------------------------------------
# Select target triple
# -----------------------------------------------------------------------------

if(ANDROID_ABI STREQUAL "arm64-v8a")
    set(LUAJIT_TARGET_TRIPLE "aarch64-linux-android")
elseif(ANDROID_ABI STREQUAL "armeabi-v7a")
    set(LUAJIT_TARGET_TRIPLE "armv7a-linux-androideabi")
elseif(ANDROID_ABI STREQUAL "x86")
    set(LUAJIT_TARGET_TRIPLE "i686-linux-android")
elseif(ANDROID_ABI STREQUAL "x86_64")
    set(LUAJIT_TARGET_TRIPLE "x86_64-linux-android")
else()
    message(FATAL_ERROR "Unsupported Android ABI for LuaJIT: ${ANDROID_ABI}")
endif()


# -----------------------------------------------------------------------------
# Target compiler
# -----------------------------------------------------------------------------

set(LUAJIT_CROSS "${LUAJIT_NDK_BIN}/${LUAJIT_TARGET_TRIPLE}-")
set(LUAJIT_CLANG "${LUAJIT_NDK_BIN}/${LUAJIT_TARGET_TRIPLE}${LUAJIT_ANDROID_API}-clang")

if(NOT EXISTS "${LUAJIT_CLANG}")
    message(FATAL_ERROR "LuaJIT Android compiler was not found:\n  ${LUAJIT_CLANG}")
endif()


# -----------------------------------------------------------------------------
# Host compiler
# -----------------------------------------------------------------------------

if(ANDROID_ABI STREQUAL "armeabi-v7a" OR ANDROID_ABI STREQUAL "x86")
    set(LUAJIT_HOST_CC "${LUAJIT_HOST_CC_BIN} -m32")
else()
    set(LUAJIT_HOST_CC "${LUAJIT_HOST_CC_BIN}")
endif()


# -----------------------------------------------------------------------------
# Prepare isolated LuaJIT build directory
# -----------------------------------------------------------------------------

file(REMOVE_RECURSE "${LUAJIT_BUILD_DIR}")
file(MAKE_DIRECTORY "${LUAJIT_BUILD_DIR}")


# -----------------------------------------------------------------------------
# Copy clean LuaJIT source tree
# -----------------------------------------------------------------------------

execute_process(
    COMMAND
        "${CMAKE_COMMAND}"
        -E
        copy_directory
        "${LUAJIT_SOURCE_DIR}"
        "${LUAJIT_BUILD_DIR}"
    RESULT_VARIABLE LUAJIT_COPY_RESULT
)

if(NOT LUAJIT_COPY_RESULT EQUAL 0)
    message(FATAL_ERROR "Failed to copy LuaJIT source tree.")
endif()


# -----------------------------------------------------------------------------
# Clean LuaJIT object files
# -----------------------------------------------------------------------------

file(
    GLOB
    LUAJIT_ROOT_OBJECTS
    "${LUAJIT_SRC_DIR}/*.o"
    "${LUAJIT_SRC_DIR}/*.obj"
    "${LUAJIT_SRC_DIR}/*.a"
    "${LUAJIT_SRC_DIR}/*.so"
    "${LUAJIT_SRC_DIR}/*.dll"
    "${LUAJIT_SRC_DIR}/*.exe"
)

if(LUAJIT_ROOT_OBJECTS)
    file(REMOVE ${LUAJIT_ROOT_OBJECTS})
endif()


# -----------------------------------------------------------------------------
# Remove generated LuaJIT files
# -----------------------------------------------------------------------------

set(
    LUAJIT_GENERATED_FILES
    "${LUAJIT_SRC_DIR}/luajit"
    "${LUAJIT_SRC_DIR}/libluajit.a"
    "${LUAJIT_SRC_DIR}/libluajit.so"
    "${LUAJIT_SRC_DIR}/lj_vm.S"
    "${LUAJIT_SRC_DIR}/lj_bcdef.h"
    "${LUAJIT_SRC_DIR}/lj_ffdef.h"
    "${LUAJIT_SRC_DIR}/lj_libdef.h"
    "${LUAJIT_SRC_DIR}/lj_recdef.h"
    "${LUAJIT_SRC_DIR}/lj_folddef.h"
    "${LUAJIT_SRC_DIR}/host/buildvm_arch.h"
    "${LUAJIT_SRC_DIR}/luajit.h"
    "${LUAJIT_SRC_DIR}/luajit_relver.txt"
    "${LUAJIT_SRC_DIR}/jit/vmdef.lua"
    "${LUAJIT_SRC_DIR}/host/minilua"
    "${LUAJIT_SRC_DIR}/host/buildvm"
)

foreach(GENERATED_FILE IN LISTS LUAJIT_GENERATED_FILES)
    if(EXISTS "${GENERATED_FILE}")
        file(REMOVE "${GENERATED_FILE}")
    endif()
endforeach()


# -----------------------------------------------------------------------------
# Remove generated object files inside host/
# -----------------------------------------------------------------------------

file(
    GLOB
    LUAJIT_HOST_OBJECTS
    "${LUAJIT_SRC_DIR}/host/*.o"
    "${LUAJIT_SRC_DIR}/host/*.obj"
    "${LUAJIT_SRC_DIR}/host/*.a"
    "${LUAJIT_SRC_DIR}/host/*.so"
)

if(LUAJIT_HOST_OBJECTS)
    file(REMOVE ${LUAJIT_HOST_OBJECTS})
endif()


# -----------------------------------------------------------------------------
# Build LuaJIT
# -----------------------------------------------------------------------------

execute_process(
    COMMAND
        "${LUAJIT_MAKE}"
        -C "${LUAJIT_SRC_DIR}"
        "HOST_CC=${LUAJIT_HOST_CC}"
        "CROSS=${LUAJIT_CROSS}"
        "STATIC_CC=${LUAJIT_CLANG}"
        "DYNAMIC_CC=${LUAJIT_CLANG} -fPIC"
        "TARGET_LD=${LUAJIT_CLANG}"
        "TARGET_AR=${LUAJIT_LLVM_AR} rcus"
        "TARGET_STRIP=${LUAJIT_LLVM_STRIP}"
        "TARGET_SYS=Linux"
        "BUILDMODE=static"
        "CFLAGS=-fPIC"
        "TARGET_CFLAGS=-fPIC"
        "libluajit.a"
    RESULT_VARIABLE LUAJIT_BUILD_RESULT
)

if(NOT LUAJIT_BUILD_RESULT EQUAL 0)
    message(FATAL_ERROR "LuaJIT build failed for ABI ${ANDROID_ABI}.")
endif()


# -----------------------------------------------------------------------------
# Import generated LuaJIT static library
# -----------------------------------------------------------------------------

add_library(luajit STATIC IMPORTED GLOBAL)

set_target_properties(
    luajit
    PROPERTIES
        IMPORTED_LOCATION "${LUAJIT_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES "${LUAJIT_SRC_DIR}"
)


# -----------------------------------------------------------------------------
# Fetch project source files
# -----------------------------------------------------------------------------

file(GLOB_RECURSE SOURCES "${CMAKE_SOURCE_DIR}/*.c" "${CMAKE_SOURCE_DIR}/*.cpp")
list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/deps/.*")
# Host-side generators are executed by Python and must never be compiled
# into the Android shared library (rlparser.c has its own main()).
list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/tools/.*")

# Compile exactly one platform adapter. The Android toolchain is the
# only enabled target in this stage; the other branches establish source
# selection for the upcoming desktop and Web toolchain work.
if(ANDROID)
    list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/platform/(windows|linux|web)/")
elseif(WIN32)
    list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/platform/(android|linux|web)/")
elseif(EMSCRIPTEN)
    list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/platform/(android|windows|linux)/")
elseif(UNIX)
    list(FILTER SOURCES EXCLUDE REGEX "${CMAKE_SOURCE_DIR}/platform/(android|windows|web)/")
else()
    message(FATAL_ERROR "Unsupported Selene platform.")
endif()


# -----------------------------------------------------------------------------
# Android native_app_glue
# Mantemos o include_directories para acesso aos cabeçalhos (.h),
# mas NÃO adicionamos o .c ao SOURCES pois a Raylib já o compila internamente.
# -----------------------------------------------------------------------------

include_directories("${CMAKE_ANDROID_NDK}/sources/android/native_app_glue/")


# -----------------------------------------------------------------------------
# Main shared library
# -----------------------------------------------------------------------------

add_library(${APP_LIB_NAME} SHARED ${SOURCES})

selene_add_network_support(${APP_LIB_NAME})

target_sources(${APP_LIB_NAME} PRIVATE
    "${CMAKE_SOURCE_DIR}/deps/api/box2d/box2d_abi.c"
    "${CMAKE_SOURCE_DIR}/deps/api/box3d/box3d_abi.c"
    "${CMAKE_SOURCE_DIR}/deps/api/box2d/box2d_ffi_validate.c"
    "${CMAKE_SOURCE_DIR}/deps/api/box3d/box3d_ffi_validate.c"
    "${CMAKE_SOURCE_DIR}/deps/api/ffi_types_ffi_validate.c")


# -----------------------------------------------------------------------------
# Compiler definitions
# -----------------------------------------------------------------------------

target_compile_definitions(${APP_LIB_NAME} PRIVATE PLATFORM_ANDROID)

if(CMAKE_BUILD_TYPE MATCHES "Debug")
    target_compile_definitions(${APP_LIB_NAME} PRIVATE _DEBUG DEBUG)
endif()


# -----------------------------------------------------------------------------
# Size / performance optimization (Release & RelWithDebInfo)
# -----------------------------------------------------------------------------

# Prefer size over speed for the final APK.
if(NOT CMAKE_BUILD_TYPE MATCHES "Debug")
    target_compile_options(${APP_LIB_NAME} PRIVATE
        -Os
        -ffunction-sections
        -fdata-sections
    )
    # Keep symbols needed by LuaJIT FFI visible.
    target_compile_options(${APP_LIB_NAME} PRIVATE
        -fvisibility-inlines-hidden
    )
endif()

# Always enable section GC so unused object code is dropped from the .so
target_link_options(${APP_LIB_NAME} PRIVATE
    -Wl,--gc-sections
    -Wl,--as-needed
    # Require 16 KB alignment for every ELF PT_LOAD segment.
    -Wl,-z,max-page-size=16384
)


# -----------------------------------------------------------------------------
# Include directories
# -----------------------------------------------------------------------------

target_include_directories(
    ${APP_LIB_NAME}
    PRIVATE
        "${CMAKE_SOURCE_DIR}/deps/raylib"
        "${CMAKE_SOURCE_DIR}/deps/raylib/src"
        "${LUAJIT_SRC_DIR}"
        "${CMAKE_SOURCE_DIR}/deps/physfs/src"
        "${CMAKE_SOURCE_DIR}/deps/api/raylib"
        "${CMAKE_SOURCE_DIR}/deps/api/selene"
        "${CMAKE_SOURCE_DIR}/deps/box2d/include"
        "${CMAKE_SOURCE_DIR}/deps/box3d/include"
)


# -----------------------------------------------------------------------------
# Properties and Export Symbols for LuaJIT FFI
# -----------------------------------------------------------------------------

set_target_properties(
    ${APP_LIB_NAME}
    PROPERTIES
        ENABLE_EXPORTS TRUE
)


# -----------------------------------------------------------------------------
# Link native libraries
# -----------------------------------------------------------------------------

target_link_libraries(
    ${APP_LIB_NAME}

    # Raylib (force inclusion of symbols required by LuaJIT FFI).
    "-Wl,--whole-archive"
    raylib
    box2d
    box3d
    "-Wl,--no-whole-archive"

    # LuaJIT
    luajit

    # PhysicsFS
    PhysFS::PhysFS-static

    # Android System Libraries
    android
    log
    dl
    m
)


# -----------------------------------------------------------------------------
# Export native symbols dynamically
# -----------------------------------------------------------------------------

target_link_options(
    ${APP_LIB_NAME}
    PRIVATE
        "-Wl,--export-dynamic"
)
