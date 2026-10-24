#!/bin/bash
# import the extension sources from upstream and re-apply the Safari patches
# usage: scripts/sync-upstream.sh [tag|branch]  (defaults to the latest tag)

set -euo pipefail

UPSTREAM_REPO='https://github.com/tubearchivist/browser-extension.git'
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

REF="${1:-$(git ls-remote --tags --refs --sort=-v:refname "$UPSTREAM_REPO" | head -n 1 | sed 's|.*refs/tags/||')}"

echo "fetching upstream $REF"
git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$REF" "$UPSTREAM_REPO" "$TMP/upstream"
COMMIT="$(git -C "$TMP/upstream" rev-parse HEAD)"
VERSION="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$TMP/upstream/extension/manifest-chrome.json")"

# manifest.json is maintained here, everything else mirrors upstream
rsync -a --delete \
    --exclude 'manifest.json' \
    --exclude 'manifest-chrome.json' \
    --exclude 'manifest-firefox.json' \
    "$TMP/upstream/extension/" "$ROOT/extension/"

sed -i '' "s/\"version\": *\"[^\"]*\"/\"version\": \"$VERSION\"/" "$ROOT/extension/manifest.json"
PBXPROJ="$ROOT/Tube Archivist Companion/Tube Archivist Companion.xcodeproj/project.pbxproj"
if [[ -f "$PBXPROJ" ]]; then
    sed -i '' "s/MARKETING_VERSION = [^;]*;/MARKETING_VERSION = $VERSION;/" "$PBXPROJ"

    # the Xcode project references each top level entry on its own
    for entry in "$ROOT"/extension/*; do
        name="$(basename "$entry")"
        if ! grep -q "path = \.\./\.\./extension/$name;" "$PBXPROJ"; then
            echo "warning: extension/$name is new, add it to both extension targets in Xcode" >&2
        fi
    done
fi

shopt -s nullglob
for patch in "$ROOT"/patches/*.patch; do
    echo "applying $(basename "$patch")"
    git -C "$ROOT" apply "$patch"
done

printf '%s %s\n' "$REF" "$COMMIT" > "$ROOT/UPSTREAM"
echo "synced to $REF ($COMMIT), version $VERSION"
