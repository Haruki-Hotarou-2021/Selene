#!/usr/bin/env python3

"""Selene build helper.

Regenerates the Lua bindings, cleans stale native build output and
builds the Android APK with Gradle.

Usage:
    python3 build.py            # debug APK
    python3 build.py release    # release APK
"""

import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent

BINDINGS_GENERATOR = ROOT / "app/src/main/cpp/generate_lua_bindings.py"

# Every directory that may contain stale compilation output.  Removing
# app/.cxx also removes the CMake cache, which forces LuaJIT to be rebuilt
# for each target ABI.
CLEAN_DIRS = [
    ROOT / "build",
    ROOT / "app/build",
    ROOT / "app/.cxx",
]

# Windows uses gradlew.bat, everything else uses the shell script.
GRADLEW = ROOT / ("gradlew.bat" if sys.platform.startswith("win") else "gradlew")


def run_cmd(cmd):
    print(f"Running: {' '.join(str(part) for part in cmd)}", flush=True)
    subprocess.run(cmd, cwd=ROOT, check=True)


def clean_output():
    for directory in CLEAN_DIRS:
        if directory.exists():
            print(f"Removing: {directory}", flush=True)
            shutil.rmtree(directory, ignore_errors=True)


def main():
    variant = "release" if "release" in sys.argv[1:] else "debug"

    clean_output()
    run_cmd([sys.executable, str(BINDINGS_GENERATOR)])
    run_cmd([str(GRADLEW), f"assemble{variant.capitalize()}"])

    print(f"Build finished successfully ({variant}).")
    print("APKs:")
    for apk in sorted((ROOT / "app/build/outputs/apk").rglob("*.apk")):
        print(f"  {apk.relative_to(ROOT)}")


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as exc:
        print(f"Command failed with exit code {exc.returncode}", file=sys.stderr)
        sys.exit(exc.returncode)
