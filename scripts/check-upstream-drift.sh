#!/bin/bash
# Note: This code is purely AI-generated.
# Report newer upstream commits for tracked feature repos (implemented + candidate).
set -u
HERE="$(cd "$(dirname "$0")/.." && pwd)"
LOCK="$HERE/upstreams.lock"
drift=0
while IFS='|' read -r kind id repo branch pinned dest; do
  [ "$kind" = "git" ] || continue
  case "$repo" in
    *github.com)
      path="${repo#https://github.com/}"
      head="$(curl -fsSL "https://api.github.com/repos/$path/commits/$branch" 2>/dev/null \
        | python3 -c "import sys,json; print(json.load(sys.stdin).get('sha',''))" 2>/dev/null)"
      ;;
    *) head="" ;;
  esac
  if [ -n "$head" ] && [ "$head" != "$pinned" ]; then
    echo "DRIFT $id ($branch): pinned=${pinned} head=$head"
    drift=1
  else
    echo "ok    $id ($branch): pinned=${pinned}"
  fi
done < "$LOCK"
exit "$drift"
