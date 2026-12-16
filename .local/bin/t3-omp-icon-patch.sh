#!/bin/bash
# Re-apply OMP icon patch to T3 Code bundle after app updates.
# T3 source suppresses custom icons for source:"local" ACP instances in 3 places
# (branding in providerInstances.ts, card icon/agent in ProviderInstanceCard.tsx)
# and resolveOfficialAcpRegistryIconUrl only allows cdn.agentclientprotocol.com
# hosts (2 copies: web + server chunks). This patch:
#  1. `local` -> `locaX` in the 3 suppression comparisons (1 byte each)
#  2. hostname check `!==` -> `===` in both resolver copies (1 byte each)
#     (non-CDN https icons pass; official CDN icons still render via agentId fallback)
# Same-length byte patches only. Aborts unless every anchor matches exactly.
set -euo pipefail
ASAR=/opt/t3code-bin/resources/app.asar
TMP=$(mktemp -d /tmp/kilo/ompicon.XXXXXX)
trap 'rm -rf "$TMP"' EXIT
cp "$ASAR" "$TMP/app.asar.patched"
python3 - "$TMP/app.asar.patched" <<'PY'
import re, sys
p = sys.argv[1]
data = bytearray(open(p, "rb").read())
def count(pat):
    return len(list(re.finditer(pat, bytes(data))))
already = 0
already += count(rb"`locaX`\?void 0:Mi\(r\.config,`")              # card agent+icon (2)
already += count(rb"source===`locaX`\)return\{\.\.\.e,acpRegistry") # branding (1)
already += count(rb"t\.protocol!==`https:`\|\|t\.hostname===_6e")  # web resolver (1)
already += count(rb"t\.protocol!==`https:`\|\|t\.hostname===Dl")   # server resolver (1)
print(f"already patched sites: {already}/5")
if already == 5:
    print("ALREADY_PATCHED"); sys.exit(42)
def flip_local(pattern, name):
    ms = list(re.finditer(pattern, bytes(data)))
    print(f"{name}: {len(ms)} match(es)")
    for m in ms:
        seg = bytes(data[m.start():m.end()])
        i = seg.find(b"`local`"); assert i >= 0
        pos = m.start() + i + 5
        assert data[pos:pos+1] == b"l"
        data[pos] = ord("X")
    return len(ms)
def flip_host(pattern, name):
    ms = list(re.finditer(pattern, bytes(data)))
    print(f"{name}: {len(ms)} match(es)")
    for m in ms:
        seg = bytes(data[m.start():m.end()])
        i = seg.find(b"t.hostname!"); assert i >= 0
        pos = m.start() + i + len("t.hostname")
        assert data[pos:pos+1] == b"!"
        data[pos] = ord("=")
    return len(ms)
n = 0
n += flip_local(rb"Mi\(r\.config,`source`\)===`local`\?void 0:Mi\(r\.config,`agentId`\)", "card-agent")
n += flip_local(rb"Mi\(r\.config,`source`\)===`local`\?void 0:Mi\(r\.config,`registryIconUrl`\)", "card-icon")
n += flip_local(rb"r\?\.source===`local`\)return\{\.\.\.e,acpRegistryAgentId:void 0,acpRegistryIconUrl:void 0\}", "branding")
n += flip_host(rb"t\.protocol!==`https:`\|\|t\.hostname!==_6e", "resolver-web")
n += flip_host(rb"t\.protocol!==`https:`\|\|t\.hostname!==Dl", "resolver-server")
print(f"patched {n} site(s), expected {5 - already}")
if n != 5 - already:
    print("ABORT: anchor counts changed; bundle layout may have moved", file=sys.stderr); sys.exit(1)
open(p, "wb").write(bytes(data))
with open(p + ".EXPECTED", "w") as f: f.write(str(n))
PY
rc=$?
if [ $rc -eq 42 ]; then echo "OMP icon patch already fully applied."; exit 0; fi
[ $rc -eq 0 ] || { echo "Patch aborted, live bundle untouched."; exit $rc; }
EXPECTED=$(cat "$TMP/app.asar.patched.EXPECTED")
DIFF=$(cmp -l "$ASAR" "$TMP/app.asar.patched" | wc -l)
echo "byte diffs vs live bundle: $DIFF (expect $EXPECTED)"
[ "$DIFF" = "$EXPECTED" ] || { echo "ABORT: unexpected diff count."; exit 1; }
BAK="$ASAR.bak-ompicon-$(date +%Y%m%d%H%M%S)"
sudo cp "$ASAR" "$BAK"
sudo cp "$TMP/app.asar.patched" "$ASAR"
echo "installed. backup: $BAK"
sha256sum "$ASAR" "$TMP/app.asar.patched"
echo "Restart T3 Code to see the OMP icon."
