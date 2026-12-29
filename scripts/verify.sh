#!/bin/bash
# Note: This code is purely AI-generated.
# Verify enabled feature-addons state in a LineageOS tree.
set -eu
HERE="$(cd "$(dirname "$0")/.." && pwd)"
TREE="${1:?usage: verify.sh <lineage-tree>}"
CONF="${ROOT_CONF:-$HERE/config/features.conf}"
# shellcheck disable=SC1090
. "$CONF"
FEATMK="$TREE/vendor/rmx1992/addons/features.mk"
fail=0
ok()  { printf '  OK   %s\n' "$*"; }
bad() { printf '  FAIL %s\n' "$*"; fail=1; }
if [ "${ENABLE_GAMESPACE:-0}" = "1" ]; then
  DEST="$TREE/packages/apps/GameSpace"
  if [ -f "$DEST/app/src/main/Android.bp" ]; then ok "GameSpace source present"; else bad "GameSpace source missing"; fi
  if grep -q "PRODUCT_PACKAGES += GameSpace" "$FEATMK" 2>/dev/null; then ok "features.mk includes GameSpace"; else bad "features.mk missing GameSpace"; fi
  if grep -q '"com.crdroid.apps.resources"' "$DEST/app/src/main/Android.bp" 2>/dev/null; then bad "LOS24 compat patch not applied"; else ok "LOS24 compat patch applied"; fi
else
  ok "gamespace disabled by config"
fi
[ "$fail" -eq 0 ] && echo "feature-addons verify: PASS" || echo "feature-addons verify: FAIL"
exit "$fail"
