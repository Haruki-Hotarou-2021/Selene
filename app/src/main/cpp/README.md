# Native runtime builds

The same C runtime can be built as a desktop executable on Linux and Windows.
The desktop configuration uses the platform adapter under `platform/linux` or
`platform/windows`, Raylib for rendering/input, PhysicsFS for the VFS, and a
static LuaJIT build staged into the CMake build directory. The dependency
submodules are not modified by the build.

## Linux

Install CMake, Ninja, GNU Make, a C/C++ compiler, and the X11/OpenGL development
packages used by Raylib:

```sh
sudo apt install build-essential cmake ninja-build pkg-config \
  libgl1-mesa-dev libx11-dev libxrandr-dev libxinerama-dev \
  libxcursor-dev libxi-dev libxext-dev libxfixes-dev
git submodule update --init --recursive
cmake -S app/src/main/cpp -B build/linux -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DAPP_LIB_NAME=selene
cmake --build build/linux --parallel
./build/linux/selene
```

The Linux file picker uses Zenity when it is installed. Install `zenity` to
enable native file/folder dialogs.

## Windows

Use a MinGW-w64 x86_64 toolchain (the CI workflow uses MSYS2 MINGW64), CMake,
Ninja, GNU Make, and Git:

```sh
git submodule update --init --recursive
cmake -S app/src/main/cpp -B build/windows -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DAPP_LIB_NAME=selene
cmake --build build/windows --parallel
./build/windows/selene.exe
```

The Windows file picker uses the native Windows common-file-dialog API.
The executable and the runtime assets are uploaded as separate Linux and
Windows GitHub Actions artifacts by the desktop workflows.

## Runtime layout

Run the executable from its distribution directory. The PhysicsFS adapter
creates the `internal`, `external`, and `user` writable storage directories
there and mounts the packaged `assets` directory when present.
