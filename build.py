#!/usr/bin/env python3
"""Build Selene for Android, Linux and Windows.

Examples:
  python build.py
  python build.py --platform android
  python build.py --platform android --arch arm64-v8a
  python build.py --platform linux
  python build.py --platform windows --arch x86_64
  python build.py --platform all --variant release
  python build.py --platform linux --toolchain-file cmake/toolchains/aarch64-linux.cmake
"""
import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BINDINGS_GENERATOR = ROOT / "app/src/main/cpp/tools/generate_lua_bindings.py"
CPP_DIR = ROOT / "app/src/main/cpp"
ANDROID_ABIS = ("armeabi-v7a", "arm64-v8a", "x86", "x86_64")
CLEAN_DIRS = (ROOT / "build", ROOT / "app/build")
NATIVE_CACHE_DIRS = (ROOT / "app/.cxx",)
GRADLEW = ROOT / ("gradlew.bat" if os.name == "nt" else "gradlew")


def run_cmd(cmd, dry_run=False, env=None):
    cmd = [str(part) for part in cmd]
    print("Running:", subprocess.list2cmdline(cmd), flush=True)
    if not dry_run:
        subprocess.run(cmd, cwd=ROOT, check=True, env=env)


def clean_output(dry_run=False, clean_native=False):
    for directory in CLEAN_DIRS + (NATIVE_CACHE_DIRS if clean_native else ()):
        if directory.exists():
            print(f"Removing: {directory}", flush=True)
            if not dry_run:
                shutil.rmtree(directory)


def parse_args(argv):
    parser = argparse.ArgumentParser(description="Build Selene for Android, Linux and Windows.")
    parser.add_argument("variant_positional", nargs="?", choices=("debug", "release"),
                        help="Legacy positional Android build variant.")
    parser.add_argument("--variant", choices=("debug", "release"), default=None)
    parser.add_argument("--platform", choices=("all", "android", "linux", "windows"),
                        default="all", help="Target platform (default: all supported on this host).")
    parser.add_argument("--arch", default="all",
                        help="Target architecture: all, Android ABI, x86_64, x86 or arm64.")
    parser.add_argument("--toolchain-file", type=Path,
                        help="CMake toolchain file for a desktop cross-compile.")
    parser.add_argument("--build-type", choices=("Debug", "Release", "RelWithDebInfo"),
                        default="Release", help="CMake build type for desktop.")
    parser.add_argument("--generator", default="Ninja", help="CMake generator for desktop builds.")
    parser.add_argument("--skip-generate", action="store_true")
    parser.add_argument("--clean-native", action="store_true",
                        help="Also remove app/.cxx and force a full Android native rebuild.")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args(argv)
    if args.variant and args.variant_positional and args.variant != args.variant_positional:
        parser.error("conflicting variants given via --variant and positionally")
    args.variant = args.variant or args.variant_positional or "debug"
    args.arch = args.arch.lower()
    return args


def android_arches(arch):
    aliases = {"arm": "armeabi-v7a", "arm64": "arm64-v8a",
               "x86_32": "x86", "amd64": "x86_64"}
    arch = aliases.get(arch, arch)
    if arch == "all":
        return list(ANDROID_ABIS)
    if arch not in ANDROID_ABIS:
        raise ValueError(f"Unsupported Android architecture '{arch}'. Choose: all, {', '.join(ANDROID_ABIS)}")
    return [arch]


def build_android(arch, variant, dry_run):
    abis = android_arches(arch)
    task = f"assemble{variant.capitalize()}"
    run_cmd([str(GRADLEW), task, f"-PseleneAbis={','.join(abis)}"], dry_run)
    if dry_run:
        return
    apks = sorted((ROOT / "app/build/outputs/apk").rglob("*.apk"))
    print(f"Android build finished ({variant}; {', '.join(abis)}). APKs:")
    for apk in apks:
        print(f"  {apk.relative_to(ROOT)}")
    if not apks:
        raise RuntimeError("Gradle completed but no APK was produced.")


def host_desktop_platform():
    # MSYS2 Python reports "cygwin" (and some distributions report "msys")
    # even though its compiler targets native Windows. Treat those shells as
    # Windows hosts so the Windows CI matrix can invoke the native toolchain.
    if sys.platform.startswith(("win", "cygwin", "msys")):
        return "windows"
    if sys.platform.startswith(("linux", "freebsd")):
        return "linux"
    raise RuntimeError(f"Desktop builds are not configured for host '{sys.platform}'.")


def desktop_arch(arch):
    machine = os.environ.get("PROCESSOR_ARCHITEW6432") or os.environ.get("PROCESSOR_ARCHITECTURE")
    if not machine:
        try:
            import platform
            machine = platform.machine()
        except Exception:
            machine = ""
    machine = machine.lower()
    aliases = {"amd64": "x86_64", "x64": "x86_64", "i386": "x86",
               "i686": "x86", "aarch64": "arm64", "arm64": "arm64"}
    host_arch = aliases.get(machine, machine)
    requested = host_arch if arch == "all" else aliases.get(arch, arch)
    if not requested:
        raise RuntimeError("Could not detect host architecture; pass --arch explicitly.")
    if requested not in ("x86_64", "x86", "arm64"):
        raise RuntimeError(
            f"Unsupported desktop architecture '{requested}'. Choose: x86_64, x86 or arm64.")
    # The selected compiler/toolchain determines the actual target. This is
    # intentional: CI uses native x86, x86_64 and ARM64 runners/toolchains.
    return requested


def build_desktop(platform_name, arch, args):
    if platform_name != host_desktop_platform() and not args.toolchain_file:
        raise RuntimeError(
            f"Cannot build {platform_name} on this {host_desktop_platform()} host without a cross-toolchain file.")
    target_arch = desktop_arch(arch)
    build_dir = ROOT / "build" / f"{platform_name}-{target_arch}"
    dist_dir = ROOT / "dist" / f"{platform_name}-{target_arch}"
    cmake = shutil.which("cmake")
    if not cmake:
        raise RuntimeError("CMake was not found in PATH.")
    processor_names = {"x86_64": "x86_64", "x86": "i686", "arm64": "aarch64"}
    configure = [cmake, "-S", str(CPP_DIR), "-B", str(build_dir),
                 "-G", args.generator, f"-DCMAKE_BUILD_TYPE={args.build_type}",
                 "-DAPP_LIB_NAME=selene",
                 f"-DCMAKE_SYSTEM_PROCESSOR={processor_names[target_arch]}"]
    # Ubuntu's x86 job runs on an x86_64 host with multilib enabled. Force
    # every CMake target (including Raylib and PhysicsFS) to the 32-bit ABI.
    if platform_name == "linux" and target_arch == "x86":
        configure.extend([
            "-DCMAKE_C_FLAGS=-m32",
            "-DCMAKE_CXX_FLAGS=-m32",
            "-DCMAKE_EXE_LINKER_FLAGS=-m32",
            "-DCMAKE_SHARED_LINKER_FLAGS=-m32",
            "-DCMAKE_LIBRARY_PATH=/usr/lib/i386-linux-gnu",
        ])
    if args.toolchain_file:
        toolchain = args.toolchain_file.resolve()
        if not toolchain.is_file():
            raise RuntimeError(f"CMake toolchain file not found: {toolchain}")
        configure.append(f"-DCMAKE_TOOLCHAIN_FILE={toolchain}")
    run_cmd(configure, args.dry_run)
    run_cmd([cmake, "--build", str(build_dir), "--config", args.build_type, "--parallel"], args.dry_run)
    if args.dry_run:
        return
    executable = build_dir / ("selene.exe" if platform_name == "windows" else "selene")
    if not executable.is_file():
        raise RuntimeError(f"Build succeeded but executable was not found: {executable}")
    if dist_dir.exists():
        shutil.rmtree(dist_dir)
    dist_dir.mkdir(parents=True)
    shutil.copy2(executable, dist_dir / executable.name)
    # Ship the same branding with every desktop package. Linux desktop
    # launchers use the standard hicolor icon theme directory layout.
    branding = ROOT / "app/src/main/cpp/resources"
    icon_source = branding / "Selene.ico"
    if icon_source.is_file():
        shutil.copy2(icon_source, dist_dir / "Selene.ico")
    if platform_name == "linux":
        icon_dir = dist_dir / "share/icons/hicolor/scalable/apps"
        applications_dir = dist_dir / "share/applications"
        icon_dir.mkdir(parents=True, exist_ok=True)
        applications_dir.mkdir(parents=True, exist_ok=True)
        shutil.copy2(branding / "Selene.svg", icon_dir / "Selene.svg")
        shutil.copy2(branding / "Selene.desktop", applications_dir / "Selene.desktop")
    assets = ROOT / "app/src/main/assets"
    if assets.is_dir():
        shutil.copytree(assets, dist_dir / "assets", dirs_exist_ok=True)
    print(f"Desktop build finished: {dist_dir.relative_to(ROOT)}")


def main(argv):
    args = parse_args(argv)
    if args.platform == "all":
        platforms = ["android", host_desktop_platform()]
    else:
        platforms = [args.platform]

    # In an "all" build, an Android ABI applies to Android and a desktop
    # architecture applies to the native desktop target. The other target
    # keeps its complete/default architecture set.
    android_arch = args.arch if args.arch in ANDROID_ABIS or args.arch in ("arm", "arm64", "x86_32", "amd64") else "all"
    desktop_arch_value = args.arch if args.arch in ("x86_64", "x86", "arm64", "amd64", "x64", "i386", "i686", "aarch64") else "all"

    clean_output(args.dry_run, args.clean_native)
    if not args.skip_generate:
        run_cmd([sys.executable, str(BINDINGS_GENERATOR)], args.dry_run)

    for platform_name in platforms:
        if platform_name == "android":
            build_android(android_arch if args.platform == "all" else args.arch, args.variant, args.dry_run)
        else:
            build_desktop(platform_name, desktop_arch_value if args.platform == "all" else args.arch, args)


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except (subprocess.CalledProcessError, RuntimeError, ValueError) as exc:
        print(f"Build failed: {exc}", file=sys.stderr)
        sys.exit(getattr(exc, "returncode", 1))
