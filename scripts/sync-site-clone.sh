#!/usr/bin/env bash
# Copies the four site-clone skills (clone-site, dom-clone, remix-site,
# shader-extract) from cth9191/site-clone into site-clone/skills/ and updates
# the plugin version. Upstream has no version numbers or tags, so the version
# is derived from the upstream commit: 1.0.0-<commit time UTC>.g<short sha>.
# Usage: scripts/sync-site-clone.sh <path-to-upstream-checkout>
set -euo pipefail

UP="${1:?path to upstream checkout}"
DEST="site-clone/skills"
SKILLS="clone-site dom-clone remix-site shader-extract"

for s in $SKILLS; do
  [ -f "$UP/skills/$s/SKILL.md" ] || { echo "Upstream skill $s not found"; exit 1; }
  grep -q "^name: $s\$" "$UP/skills/$s/SKILL.md" || { echo "Unexpected skill name upstream for $s"; exit 1; }
done

rm -rf "$DEST"
mkdir -p "$DEST"
for s in $SKILLS; do
  cp -R "$UP/skills/$s" "$DEST/$s"
done
cp "$UP/LICENSE" site-clone/LICENSE

SHA=$(git -C "$UP" rev-parse HEAD)
STAMP=$(TZ=UTC git -C "$UP" log -1 --format=%cd --date=format-local:%Y%m%d%H%M%S)
VER="1.0.0-${STAMP}.g${SHA:0:7}"

python3 - "$VER" <<'EOF'
import json, sys
ver = sys.argv[1]
with open(".claude-plugin/marketplace.json") as f:
    data = json.load(f)
for p in data["plugins"]:
    if p["name"] == "site-clone":
        p["version"] = ver
with open(".claude-plugin/marketplace.json", "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
path = "site-clone/.claude-plugin/plugin.json"
with open(path) as f:
    data = json.load(f)
data["version"] = ver
with open(path, "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
EOF

echo "$SHA" > .upstream-commit-site-clone
echo "Synced site-clone $VER ($SKILLS) from ${SHA:0:7}"
