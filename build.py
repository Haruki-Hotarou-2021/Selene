#!/usr/bin/env python3

"""Selene build helper.

Regenerates the Lua bindings, optionally cleans stale native build output and
builds the Android APK with Gradle.

Usage:
    python3 build.py                      # debug APK
    python3 build.py --variant release    # release APK
    python3 build.py release              # release APK (legacy positional)
    python3 build.py --clean-native       # also wipe app/.cxx (slow rebuild)
    python3 build.py --dry-run            # print what would run, change nothing
"""

import argparse
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent

BINDINGS_GENERATOR = ROOT / "app/src/main/cpp/generate_lua_bindings.py"

# Directories removed by a normal clean. app/.cxx holds the CMake cache and is
# only removed when --clean-native is passed, because wiping it forces LuaJIT,
# raylib and PhysFS to be rebuilt for every ABI.
CLEAN_DIRS = [
    ROOT / "build",
    ROOT / "app/build",
]
NATIVE_CACHE_DIRS = [
    ROOT / "app/.cxx",
]

# Windows uses gradlew.bat, everything else uses the shell script.
GRADLEW = ROOT / ("gradlew.bat" if sys.platform.startswith("win") else "gradlew")

EXPECTED_APK_COUNT = 5


def run_cmd(cmd, dry_run=False):
    printable = " ".join(str(part) for part in cmd)
    print(f"Running: {printable}", flush=True)
    if dry_run:
        return
    subprocess.run(cmd, cwd=ROOT, check=True)


def clean_output(dry_run=False):
    for directory in CLEAN_DIRS:
        if directory.exists():
            print(f"Removing: {directory}", flush=True)
            if not dry_run:
                shutil.rmtree(directory)
    for directory in NATIVE_CACHE_DIRS:
        if directory.exists():
            print(f"Removing native cache: {directory}", flush=True)
            if not dry_run:
                shutil.rmtree(directory)


def list_apks():
    return sorted((ROOT / "app/build/outputs/apk").rglob("*.apk"))


def parse_args(argv):
    parser = argparse.ArgumentParser(description="Build Selene APKs.")
    parser.add_argument(
        "variant_positional",
        nargs="?",
        choices=["debug", "release"],
        help="Legacy positional variant (debug|release).",
    )
    parser.add_argument(
        "--variant",
        choices=["debug", "release"],
        default=None,
        help="Build variant (default: debug).",
    )
    parser.add_argument(
        "--skip-generate",
        action="store_true",
        help="Do not regenerate the Lua bindings.",
    )
    parser.add_argument(
        "--clean-native",
        action="store_true",
        help="Also remove app/.cxx (forces full native rebuild).",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print the commands without executing them.",
    )
    args = parser.parse_args(argv)

    if args.variant and args.variant_positional and args.variant != args.variant_positional:
        parser.error("conflicting variants given via --variant and positionally")

    args.variant = args.variant or args.variant_positional or "debug"
    return args


def main(argv):
    args = parse_args(argv)
    variant = args.variant

    clean_output(dry_run=args.dry_run)
    if args.clean_native:
        for directory in NATIVE_CACHE_DIRS:
            if directory.exists():
                print(f"Removing native cache: {directory}", flush=True)
                if not args.dry_run:
                    shutil.rmtree(directory)
    if not args.skip_generate:
        run_cmd([sys.executable, str(BINDINGS_GENERATOR)], dry_run=args.dry_run)
    run_cmd([str(GRADLEW), f"assemble{variant.capitalize()}"], dry_run=args.dry_run)

    if args.dry_run:
        print(f"Dry run finished ({variant}). Nothing was built.")
        return

    apks = list_apks()
    print(f"Build finished ({variant}). APKs:")
    for apk in apks:
        print(f"  {apk.relative_to(ROOT)}")

    if len(apks) != EXPECTED_APK_COUNT:
        print(
            f"WARNING: expected {EXPECTED_APK_COUNT} APKs, found {len(apks)}.",
            file=sys.stderr,
        )


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except subprocess.CalledProcessError as exc:
        print(f"Command failed with exit code {exc.returncode}", file=sys.stderr)
        sys.exit(exc.returncode)
