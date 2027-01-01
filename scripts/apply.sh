#!/bin/bash
# Note: This code is purely AI-generated.
# Apply enabled features into a LineageOS source tree (run on the build host after sync).
set -eu
HERE="$(cd "$(dirname "$0")/.." && pwd)"
TREE="${1:?usage: apply.sh <lineage-tree> [features.conf]}"
CONF="${2:-$HERE/config/features.conf}"
[ -f "$CONF" ] || { echo "addon-features: missing config $CONF" >&2; exit 13; }
# shellcheck disable=SC1090
. "$CONF"
LOCK="$HERE/upstreams.lock"
ADDOUT="$TREE/vendor/rmx1992/addons"
FEATMK="$ADDOUT/features.mk"
log() { printf 'addon-features: %s\n' "$*"; }
die() { printf 'addon-features: ERROR: %s\n' "$*" >&2; exit 13; }
mkdir -p "$ADDOUT"
: > "$FEATMK.tmp"

lock_fields() { # $1 feature id
  awk -F'|' -v id="$1" '$1=="git" && $2==id {print $3"|"$4"|"$5"|"$6; exit}' "$LOCK"
}

checkout_git() { # $1 dest, $2 repo, $3 branch, $4 commit
  local dest="$1" repo="$2" branch="$3" commit="$4"
  if [ ! -d "$dest/.git" ]; then
    mkdir -p "$dest"
    git -C "$dest" init -q
    git -C "$dest" remote add origin "$repo" 2>/dev/null || true
  fi
  if ! git -C "$dest" cat-file -e "$commit^{commit}" 2>/dev/null; then
    git -C "$dest" fetch -q --depth 1 origin "$commit" 2>/dev/null \
      || git -C "$dest" fetch -q --depth 1 origin "$branch"
  fi
  git -C "$dest" checkout -q --detach "$commit"
  git -C "$dest" reset -q --hard "$commit"
  git -C "$dest" clean -fdq
}

if [ "${ENABLE_GAMESPACE:-0}" = "1" ]; then
  IFS='|' read -r repo branch commit dest_rel <<EOF
$(lock_fields gamespace)
EOF
  [ -n "${commit:-}" ] && [ "${commit:-}" != "-" ] || die "gamespace pin missing in upstreams.lock"
  DEST="$TREE/$dest_rel"
  checkout_git "$DEST" "$repo" "$branch" "$commit"
  for p in "$HERE"/features/gamespace/0*.patch; do
    [ -e "$p" ] || continue
    if git -C "$DEST" apply --reverse --check "$p" 2>/dev/null; then
      log "gamespace patch already applied: $(basename "$p")"
    elif git -C "$DEST" apply --check "$p"; then
      git -C "$DEST" apply "$p"
      log "gamespace patch applied: $(basename "$p")"
    else
      die "gamespace patch cannot apply: $(basename "$p")"
    fi
  done
  printf 'PRODUCT_PACKAGES += GameSpace\n' >> "$FEATMK.tmp"
  printf 'PRODUCT_SOONG_NAMESPACES += packages/apps/GameSpace/app/src/main\n' >> "$FEATMK.tmp"
  log "enabled feature gamespace (Evolution-X packages_apps_GameSpace @ ${commit:0:8}, patched for LOS 24 namespace)"
else
  log "feature gamespace disabled"
fi

if [ "${ENABLE_REALMEPARTS:-0}" = "1" ]; then
  IFS='|' read -r repo branch commit dest_rel <<EOF
$(lock_fields realme-parts)
EOF
  [ -n "${commit:-}" ] && [ "${commit:-}" != "-" ] || die "realme-parts pin missing in upstreams.lock"
  DEST="$TREE/$dest_rel"
  checkout_git "$DEST" "$repo" "$branch" "$commit"
  for p in "$HERE"/features/realme-parts/0*.patch; do
    [ -e "$p" ] || continue
    if git -C "$DEST" apply --reverse --check "$p" 2>/dev/null; then
      log "realme-parts patch already applied: $(basename "$p")"
    elif git -C "$DEST" apply --check "$p"; then
      git -C "$DEST" apply "$p"
      log "realme-parts patch applied: $(basename "$p")"
    else
      die "realme-parts patch cannot apply: $(basename "$p")"
    fi
  done
  # A17 Soong denylists Android.mk under packages/ (androidmk_denylist.go); the synchronized
  # package builds from Android.bp. Remove any stale Android.mk left by an older apply.
  if [ -e "$DEST/Android.mk" ]; then
    rm -f "$DEST/Android.mk"
    log "removed blocked packages/apps/RealmeParts/Android.mk (Android.bp is authoritative)"
  fi
  # Device tree still carries the old in-tree copy at the pinned SHA; remove it so the
  # upstream-synced package is the only RealmeParts module (device.mk already lists it).
  if [ -d "$TREE/device/realme/X2/RealmeParts" ]; then
    rm -rf "$TREE/device/realme/X2/RealmeParts"
    log "removed in-tree device/X2/RealmeParts (feature-addons package is authoritative)"
  fi
  grep -q 'RealmeParts' "$TREE/device/realme/X2/device.mk" || die "device.mk does not request RealmeParts"
  log "enabled feature realme-parts (HyperTeam lineage-21 @ ${commit:0:8} + X2/modern patches)"
else
  log "feature realme-parts disabled (in-tree copy remains)"
fi

if [ "${ENABLE_CRDROID_SETTINGS:-0}" = "1" ]; then
  IFS='|' read -r repo branch commit dest_rel <<EOF
$(lock_fields crdroid-settings)
EOF
  [ -n "${commit:-}" ] && [ "${commit:-}" != "-" ] || die "crdroid-settings pin missing in upstreams.lock"
  checkout_git "$TREE/$dest_rel" "$repo" "$branch" "$commit"
  SETTINGS="$TREE/packages/apps/Settings"
  [ -f "$SETTINGS/Android.bp" ] || die "Settings app missing at $SETTINGS"
  rm -rf "$SETTINGS/crDroidSettings"
  mkdir -p "$SETTINGS/crDroidSettings"
  cp -a "$HERE/features/crdroid-settings/payload/." "$SETTINGS/crDroidSettings/"
  PATCHES="$HERE/features/crdroid-settings/settings"
  for p in "$PATCHES"/0*.patch; do
    [ -e "$p" ] || continue
    if git -C "$SETTINGS" apply --reverse --check "$p" 2>/dev/null; then
      log "crdroid-settings Settings patch already applied: $(basename "$p")"
    elif git -C "$SETTINGS" apply --check "$p"; then
      git -C "$SETTINGS" apply "$p"
      log "crdroid-settings Settings patch applied: $(basename "$p")"
    else
      die "crdroid-settings Settings patch cannot apply: $(basename "$p")"
    fi
  done
  log "enabled feature crdroid-settings (selective QuickSettings port, upstream ${commit:0:8})"
else
  log "feature crdroid-settings disabled"
fi

if [ "${ENABLE_EVOLVER:-0}" = "1" ]; then
  die "ENABLE_EVOLVER is a planned feature with no integration port yet; leave 0"
fi
mv "$FEATMK.tmp" "$FEATMK"
exit 0
