#!/usr/bin/env bash
# Release script for Selene
#
# Usage:
#   ./release.sh [patch|minor|major] [telegram_caption]
#   ./release.sh --dry-run [patch|minor|major]
#
# Order of operations:
#   preflight -> bump -> build + verify (signed) -> commit -> tag -> push -> Telegram
#
# Prerequisites:
#   - clean working tree, on branch "main"
#   - keystore.properties + keystore/ (or release APKs fall back to debug signing)
#   - telegram.env or TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID in the environment

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GRADLE_PROPS="$ROOT/gradle.properties"
TELEGRAM_SCRIPT="$ROOT/send_to_telegram.sh"

# Colors (only used on stderr-facing logs, never in captured output)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()  { printf '%b[RELEASE]%b %s\n' "$GREEN" "$NC" "$*" >&2; }
warn() { printf '%b[WARN]%b %s\n' "$YELLOW" "$NC" "$*" >&2; }
err()  { printf '%b[ERROR]%b %s\n' "$RED" "$NC" "$*" >&2; }
die()  { err "$*"; exit 1; }

DRY_RUN=0
NEW_VERSION=""

get_version() {
    sed -n 's/^app\.version_name=//p' "$GRADLE_PROPS"
}

get_version_code() {
    sed -n 's/^app\.version_code=//p' "$GRADLE_PROPS"
}

current_branch() {
    git -C "$ROOT" rev-parse --abbrev-ref HEAD
}

preflight() {
    log "Preflight checks..."

    [[ -d "$ROOT/.git" ]] || die "Not a git repository."

    local branch
    branch="$(current_branch)"
    [[ "$branch" == "main" ]] || die "Must be on branch 'main' (currently '$branch')."

    if [[ -n "$(git -C "$ROOT" status --porcelain)" ]]; then
        git -C "$ROOT" status --short >&2
        die "Working tree is not clean. Commit or stash changes first."
    fi

    local version
    version="$(get_version)"
    [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "Invalid version in gradle.properties: '$version'"

    if [[ ! -f "$ROOT/keystore.properties" ]]; then
        warn "keystore.properties not found: release APKs will use the debug signature."
    fi

    log "Preflight OK (branch: $branch, version: $version)."
}

bump_version() {
    local bump_type="$1"
    local current_version current_code
    current_version="$(get_version)"
    current_code="$(get_version_code)"

    local major minor patch
    IFS='.' read -r major minor patch <<< "$current_version"

    # Do not use ((x++)) under set -e: it returns non-zero when the old value is 0.
    case "$bump_type" in
        major) major=$((major + 1)); minor=0; patch=0 ;;
        minor) minor=$((minor + 1)); patch=0 ;;
        patch) patch=$((patch + 1)) ;;
        *) die "Invalid bump type: $bump_type (use major|minor|patch)" ;;
    esac

    NEW_VERSION="$major.$minor.$patch"
    local new_code=$((current_code + 1))

    log "Bumping version: $current_version -> $NEW_VERSION (code: $current_code -> $new_code)"

    if [[ "$DRY_RUN" -eq 1 ]]; then
        return 0
    fi

    sed -i "s/^app\.version_name=.*/app.version_name=$NEW_VERSION/" "$GRADLE_PROPS"
    sed -i "s/^app\.version_code=.*/app.version_code=$new_code/" "$GRADLE_PROPS"
}

build_and_verify() {
    log "Building release APKs..."
    if [[ "$DRY_RUN" -eq 1 ]]; then
        log "[dry-run] python3 build.py --variant release"
        return 0
    fi

    ( cd "$ROOT" && python3 build.py --variant release )

    local apk_dir="$ROOT/app/build/outputs/apk/release"
    local apks
    mapfile -t apks < <(find "$apk_dir" -name '*.apk' -type f | sort)

    [[ ${#apks[@]} -eq 5 ]] || die "Expected 5 release APKs, found ${#apks[@]}."

    log "Verifying APK signatures..."
    local apk
    for apk in "${apks[@]}"; do
        if ! apksigner verify "$apk" >/dev/null 2>&1; then
            die "APK is not signed: $(basename "$apk")"
        fi
        log "  signed: $(basename "$apk")"
    done
}

commit_tag_push() {
    log "Committing, tagging and pushing..."
    if [[ "$DRY_RUN" -eq 1 ]]; then
        log "[dry-run] git commit -m 'chore: release v$NEW_VERSION'"
        log "[dry-run] git tag -a v$NEW_VERSION"
        log "[dry-run] git push origin main v$NEW_VERSION"
        return 0
    fi

    git -C "$ROOT" add "$GRADLE_PROPS"
    git -C "$ROOT" commit -m "chore: release v$NEW_VERSION"
    git -C "$ROOT" tag -a "v$NEW_VERSION" -m "Release v$NEW_VERSION"
    git -C "$ROOT" push origin main
    git -C "$ROOT" push origin "v$NEW_VERSION"
}

send_to_telegram() {
    local caption="$1"
    log "Sending APKs to Telegram..."
    if [[ "$DRY_RUN" -eq 1 ]]; then
        log "[dry-run] send 5 APKs to Telegram"
        return 0
    fi

    local apk_dir="$ROOT/app/build/outputs/apk/release"
    local apk
    while IFS= read -r apk; do
        log "  sending $(basename "$apk")..."
        "$TELEGRAM_SCRIPT" "$apk" "$caption — $(basename "$apk")" >/dev/null
    done < <(find "$apk_dir" -name '*.apk' -type f | sort)
}

main() {
    local args=()
    local arg
    for arg in "$@"; do
        if [[ "$arg" == "--dry-run" ]]; then
            DRY_RUN=1
        else
            args+=("$arg")
        fi
    done

    local bump_type="${args[0]:-patch}"
    local caption="${args[1]:-}"

    local dry_suffix=""
    [[ "$DRY_RUN" -eq 1 ]] && dry_suffix=" (dry-run)"
    log "Starting release process${dry_suffix}..."

    preflight
    bump_version "$bump_type"

    local final_caption="${caption:-Selene v$NEW_VERSION — Release APKs}"
    log "Target version: $NEW_VERSION"

    build_and_verify
    commit_tag_push
    send_to_telegram "$final_caption"

    log "Release v$NEW_VERSION completed successfully!"
}

main "$@"
