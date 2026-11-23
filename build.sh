#!/usr/bin/env bash
# Build the plugin ZIP for the ChatGPT / Codex plugin directory.
#
#   ./build.sh            # vendors the skills, scans, writes dist/insumer-plugin-<version>.zip
#
# The seven REST skills are vendored from ../insumer-agent-skills (the same
# source as the Grok plugin); SKILLS_SOURCE records the commit. The ZIP is
# refused if anything in it looks like a secret, an internal hostname, or a
# vendor name that never appears in public material.
set -euo pipefail
cd "$(dirname "$0")"

SKILLS_REPO="${SKILLS_REPO:-../insumer-agent-skills}"
VERSION="$(python3 -c 'import json;print(json.load(open("plugin.json"))["version"])')"
OUT="dist/insumer-plugin-${VERSION}.zip"

# 1. Vendor the skills (SKILL.md, references, scripts; no caches).
for s in insumer-auth insumer-attest insumer-trust insumer-trust-batch insumer-jwks-verify insumer-discount insumer-x402-recipes; do
  rm -rf "skills/$s"
  rsync -a --exclude '__pycache__' --exclude '*.pyc' "$SKILLS_REPO/skills/$s/" "skills/$s/"
done
git -C "$SKILLS_REPO" rev-parse HEAD > SKILLS_SOURCE
echo "skills vendored from insumer-agent-skills@$(cut -c1-7 SKILLS_SOURCE)"

# 2. Validate the manifests.
python3 - <<'EOF'
import json
p = json.load(open("plugin.json")); m = json.load(open("mcp.json"))
i = p["extensions"]["com.openai"]["interface"]
assert len(i["displayName"]) <= 30, "displayName > 30"
assert len(i["shortDescription"]) <= 30, "shortDescription > 30"
assert len(i["longDescription"]) <= 4000, "longDescription > 4000"
assert len(i["developerName"]) <= 80, "developerName > 80"
assert m["mcpServers"]["insumer"]["url"] == "https://api.insumermodel.com/mcp"
import re
for f in ("plugin.json", "mcp.json", "skills/insumer-hosted-tools/SKILL.md"):
    t = open(f, encoding="utf-8").read()
    assert "—" not in t, f"em dash in {f}"
print("manifests ok")
EOF

# 3. Leak scan over everything that will ship.
# Key shapes are checked here; the names that must never ship are kept in a
# private file outside the repository (INSUMER_LEAK_PATTERNS, default
# ~/.insumer-leak-patterns, one extended regex per line). No file, no build.
PRIVATE_PATTERNS="${INSUMER_LEAK_PATTERNS:-$HOME/.insumer-leak-patterns}"
if [[ ! -s "$PRIVATE_PATTERNS" ]]; then
  echo "REFUSED: private leak patterns not found at $PRIVATE_PATTERNS" >&2
  exit 1
fi
PATTERN="insr_live_[0-9a-f]{12,}|BEGIN [A-Z ]*PRIVATE KEY|npm_[A-Za-z0-9]{30,}|$(grep -vE '^[[:space:]]*(#|$)' "$PRIVATE_PATTERNS" | paste -sd'|' -)"
if grep -rEn "$PATTERN" plugin.json mcp.json skills assets README.md LICENSE 2>/dev/null; then
  echo "REFUSED: the lines above must not ship." >&2
  exit 1
fi
# 64-hex strings are allowed only as the documented public EAS schema IDs, or as
# one of the exact public values listed here. Each was recomputed from public
# inputs before it was added; a new 64-hex value stops the build until someone
# has done the same for it.
#   c5d246...a470  keccak256 of empty input (an account with no code)
#   fd7b6a...ccbc  conditionHash of {type account_code, chainId 1, expect contract, operator code_state}
#   def6fa...f18b  conditionHash of {type account_code, chainId 1, expect eip7702, operator code_state}
#   6c5752...dc46  conditionHash of {type account_code, chainId 8453, expect eip7702, operator code_state}
PUBLIC_HEX='0xc5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470|0xfd7b6aa42eb012184fa54d9d5d99c6ab18481e0ce33ec0ec0e9d28d37b54ccbc|0xdef6fadcef95f59f4621fa2bf788e6be0ffc0492dba22038999b8cd757adf18b|0x6c5752bfbfcfd6ba36c9cda6c74df567f0e0414da6b7a3176061ba734aeadc46'
if grep -rEn '0x[0-9a-fA-F]{64}' skills plugin.json mcp.json | grep -v 'schemaId' | sed -E "s/($PUBLIC_HEX)//g" | grep -E '0x[0-9a-fA-F]{64}' ; then
  echo "REFUSED: unexplained 64-hex value above (private key shaped)." >&2
  exit 1
fi
echo "leak scan clean"

# 4. Zip with the plugin root at the top level.
mkdir -p dist
rm -f "$OUT"
zip -q -r "$OUT" plugin.json mcp.json skills assets README.md LICENSE SKILLS_SOURCE -x '*/__pycache__/*' -x '*.pyc' -x '.DS_Store'
echo "wrote $OUT ($(du -h "$OUT" | cut -f1))"
unzip -l "$OUT" | tail -1
