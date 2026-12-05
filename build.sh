#!/usr/bin/env bash
# LayerKill — build rootless .deb + rootful .deb + raw .dylib, then rename
# the dylib/plist pair to a plausible system-looking name picked per build
# so static inspection of the tweak file name is less obvious.
set -euo pipefail

cd "$(dirname "$0")"
export THEOS="${THEOS:-$HOME/theos}"
export PATH="$THEOS/bin:$PATH"

OUTDIR="$PWD/build"
mkdir -p "$OUTDIR"

say() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }

# -----------------------------------------------------------------------------
# Pick a system-looking dylib base name.
# Env var LK_DYLIB_NAME overrides. Otherwise randomize from a curated pool.
# Nothing here collides with a real Apple binary — they are plausible-looking
# but distinct, so the loader never gets confused with a true system lib.
# -----------------------------------------------------------------------------
POOL=(
  "libSystemUIShim"
  "libCoreUIAssist"
  "libUIKitHelper"
  "libFoundationShim"
  "libAccessibilityUI"
  "libSystemSupport"
  "libMobileInputKit"
  "libRenderUIBridge"
  "libCoreAnimationExt"
  "libBackBoardShim"
  "libRemoteUIX"
)
if [[ -n "${LK_DYLIB_NAME:-}" ]]; then
  BASE_NAME="$LK_DYLIB_NAME"
else
  RAND_IDX=$(( RANDOM % ${#POOL[@]} ))
  BASE_NAME="${POOL[$RAND_IDX]}"
fi
say "obfuscated dylib base name: $BASE_NAME"

say "cleaning previous artifacts"
"$THEOS/bin/dm.pl" clean >/dev/null 2>&1 || true
rm -rf .theos packages
rm -f "$OUTDIR"/*.deb "$OUTDIR"/*.dylib "$OUTDIR"/*.plist

STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

###############################################################################
# 1. Rootless .deb
###############################################################################
say "building rootless .deb"
export THEOS_PACKAGE_SCHEME=rootless
make clean >/dev/null 2>&1 || true
make package FINALPACKAGE=1

R_L="$(ls -1t packages/*.deb 2>/dev/null | head -n1 || true)"
if [[ -n "${R_L:-}" ]]; then
  cp "$R_L" "$STAGE_DIR/rootless.deb"
  ROOTLESS_SRC="$STAGE_DIR/rootless.deb"
else
  ROOTLESS_SRC=""
fi

###############################################################################
# 2. Rootful .deb
###############################################################################
say "building rootful .deb"
unset THEOS_PACKAGE_SCHEME
rm -rf .theos packages
make clean >/dev/null 2>&1 || true
make package FINALPACKAGE=1

R_F="$(ls -1t packages/*.deb 2>/dev/null | head -n1 || true)"
if [[ -n "${R_F:-}" ]]; then
  cp "$R_F" "$STAGE_DIR/rootful.deb"
  ROOTFUL_SRC="$STAGE_DIR/rootful.deb"
else
  ROOTFUL_SRC=""
fi

###############################################################################
# 3. Raw .dylib (TrollStore / sideload) — renamed to $BASE_NAME.dylib
###############################################################################
say "extracting raw .dylib + filter plist (renamed to $BASE_NAME)"
DYLIB_SRC="$(find .theos/obj -maxdepth 4 -name 'LayerKill.dylib' | head -n1 || true)"
if [[ -z "${DYLIB_SRC:-}" ]]; then
  DYLIB_SRC="$(find .theos/_ -maxdepth 6 -name 'LayerKill.dylib' | head -n1 || true)"
fi
if [[ -n "${DYLIB_SRC:-}" ]]; then
  cp "$DYLIB_SRC" "$OUTDIR/${BASE_NAME}.dylib"
  "$(command -v ldid || echo ldid)" -S "$OUTDIR/${BASE_NAME}.dylib" || true
fi
cp LayerKill.plist "$OUTDIR/${BASE_NAME}.plist"

###############################################################################
# 4. Repack each .deb with the dylib + plist renamed to $BASE_NAME
###############################################################################
repack_deb () {
  local SRC="$1"
  local TAG="$2"   # rootless | rootful
  [[ -z "$SRC" ]] && return 0
  local TMP; TMP="$(mktemp -d)"
  dpkg-deb -R "$SRC" "$TMP"
  # Rename LayerKill.dylib -> $BASE_NAME.dylib (and the matching .plist).
  find "$TMP" -name 'LayerKill.dylib' -print | while read -r f; do
    mv "$f" "$(dirname "$f")/${BASE_NAME}.dylib"
  done
  find "$TMP" -name 'LayerKill.plist' -print | while read -r f; do
    mv "$f" "$(dirname "$f")/${BASE_NAME}.plist"
  done
  # Keep the control package id and version; name the output file after $BASE_NAME.
  local VER; VER="$(grep '^Version:' "$TMP/DEBIAN/control" | awk '{print $2}')"
  local ARCH
  if [[ "$TAG" == "rootless" ]]; then ARCH="iphoneos-arm64"; else ARCH="iphoneos-arm"; fi
  local OUT="$OUTDIR/${BASE_NAME}_${VER}_${ARCH}-${TAG}.deb"
  dpkg-deb -b "$TMP" "$OUT" >/dev/null
  rm -rf "$TMP"
  echo "$OUT"
}

say "repacking debs with renamed dylib"
[[ -n "${ROOTLESS_SRC:-}" ]] && repack_deb "$ROOTLESS_SRC" "rootless"
[[ -n "${ROOTFUL_SRC:-}"  ]] && repack_deb "$ROOTFUL_SRC"  "rootful"

say "done — artifacts in $OUTDIR"
ls -lh "$OUTDIR"
echo
echo "obfuscated name used this build: $BASE_NAME"
