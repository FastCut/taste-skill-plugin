#!/usr/bin/env bash
# Copies the awwwards and jury skills from juliobsz/skills into
# awwwards/skills/ and jury/skills/ and updates both plugin versions.
# Upstream has no version numbers or tags, so the version is derived from the
# upstream commit: 1.0.0-<commit time UTC>.g<short sha>. It changes with every
# upstream commit, so Claude picks up each update.
# Usage: scripts/sync-juliobsz.sh <path-to-upstream-checkout>
set -euo pipefail

UP="${1:?path to upstream checkout}"
PLUGINS="awwwards jury"

for p in $PLUGINS; do
  [ -f "$UP/$p/SKILL.md" ] || { echo "Upstream skill $p not found"; exit 1; }
  grep -q "^name: $p\$" "$UP/$p/SKILL.md" || { echo "Unexpected skill name upstream for $p"; exit 1; }
done

for p in $PLUGINS; do
  DEST="$p/skills/$p"
  rm -rf "$DEST"
  mkdir -p "$(dirname "$DEST")"
  cp -R "$UP/$p" "$DEST"
  cp "$UP/LICENSE" "$p/LICENSE"
done

SHA=$(git -C "$UP" rev-parse HEAD)
STAMP=$(TZ=UTC git -C "$UP" log -1 --format=%cd --date=format-local:%Y%m%d%H%M%S)
VER="1.0.0-${STAMP}.g${SHA:0:7}"

python3 - "$VER" $PLUGINS <<'EOF'
import json, sys
ver, names = sys.argv[1], sys.argv[2:]
with open(".claude-plugin/marketplace.json") as f:
    data = json.load(f)
for p in data["plugins"]:
    if p["name"] in names:
        p["version"] = ver
with open(".claude-plugin/marketplace.json", "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
for name in names:
    path = f"{name}/.claude-plugin/plugin.json"
    with open(path) as f:
        data = json.load(f)
    data["version"] = ver
    with open(path, "w") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
EOF

echo "$SHA" > .upstream-commit-juliobsz
echo "Synced awwwards and jury $VER from ${SHA:0:7}"
