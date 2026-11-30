#!/usr/bin/env bash
# Copies the oil-motion skill from oil-oil/oil-motion (SKILL.md at the
# repository root) into oil-motion/skills/oil-motion/ and updates the plugin
# version. Upstream has no version numbers or tags, so the version is derived
# from the upstream commit: 1.0.0-<commit time UTC>.g<short sha>.
# Usage: scripts/sync-oil-motion.sh <path-to-upstream-checkout>
set -euo pipefail

UP="${1:?path to upstream checkout}"
DEST="oil-motion/skills/oil-motion"

[ -f "$UP/SKILL.md" ] || { echo "Upstream SKILL.md not found"; exit 1; }
grep -q '^name: oil-motion$' "$UP/SKILL.md" || { echo "Unexpected skill name upstream"; exit 1; }

rm -rf "$DEST"
mkdir -p "$DEST"
# Everything except Git metadata, so the skill keeps all files its SKILL.md
# references. The upstream .gitignore is left out so no copied file is ignored.
(cd "$UP" && tar --exclude=./.git --exclude=./.github --exclude=./.gitignore -cf - .) | (cd "$DEST" && tar -xf -)
cp "$UP/LICENSE" oil-motion/LICENSE

SHA=$(git -C "$UP" rev-parse HEAD)
STAMP=$(TZ=UTC git -C "$UP" log -1 --format=%cd --date=format-local:%Y%m%d%H%M%S)
VER="1.0.0-${STAMP}.g${SHA:0:7}"

python3 - "$VER" <<'EOF'
import json, sys
ver = sys.argv[1]
with open(".claude-plugin/marketplace.json") as f:
    data = json.load(f)
for p in data["plugins"]:
    if p["name"] == "oil-motion":
        p["version"] = ver
with open(".claude-plugin/marketplace.json", "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
path = "oil-motion/.claude-plugin/plugin.json"
with open(path) as f:
    data = json.load(f)
data["version"] = ver
with open(path, "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
EOF

echo "$SHA" > .upstream-commit-oil-motion
echo "Synced oil-motion $VER from ${SHA:0:7}"
