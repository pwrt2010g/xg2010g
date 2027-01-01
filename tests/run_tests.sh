#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Assertion-counting test harness for xg2010g (README / release discipline).
set -u
cd "$(dirname "$0")/.." || exit 2
P=0; F=0
chk() { if eval "$2" >/dev/null 2>&1; then P=$((P+1)); else echo "FAIL  $1"; F=$((F+1)); fi; }

chk "README.md exists and non-empty" '[ -s README.md ]'
chk "LICENSE exists" '[ -s LICENSE ]'
chk "THIRD-PARTY.md exists" '[ -s THIRD-PARTY.md ]'
chk "LICENSE states CC-BY-SA-4.0" 'grep -q "CC-BY-SA-4.0" LICENSE'
chk "LICENSE states GPL-2.0-or-later for firmware sources" 'grep -q "GPL-2.0-or-later" LICENSE'
chk "README SPDX header" 'head -1 README.md | grep -q "SPDX-License-Identifier"'

VER=$(grep -oE '当前版本 \*\*[0-9]{8}-[0-9a-z]{6,40}\*\*' README.md | head -1 | grep -oE '[0-9]{8}-[0-9a-z]+')
chk "current version parsed" '[ -n "$VER" ]'
chk "version format YYYYMMDD-hex" 'echo "$VER" | grep -qE "^[0-9]{8}-[0-9a-z]{6,40}$"'
chk "firmware filename carries version" 'grep -q "XG2010G-$VER-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb" README.md'
MD5=$(grep -A2 "当前固件" README.md | grep -oE 'MD5：`[0-9a-f]{32}`' | head -1 | grep -oE '[0-9a-f]{32}')
SHA=$(grep -A3 "当前固件" README.md | grep -oE 'SHA256：`[0-9a-f]{64}`' | head -1 | grep -oE '[0-9a-f]{64}')
chk "current MD5 is 32 hex" '[ ${#MD5} -eq 32 ]'
chk "current SHA256 is 64 hex" '[ ${#SHA} -eq 64 ]'
chk "size line present" 'grep -q "大小：191,485,197 字节" README.md'
chk "update-log section for current version" 'grep -q "^## $VER 更新记录" README.md'
chk "OTA config-epoch documented" 'grep -q "config-epoch" README.md'
chk "OTA commit-epoch value 3" 'grep -q "config-epoch=3" README.md'
chk "extras interlink" 'grep -q "github.com/pwrt2010g/xg2010g-extras" README.md'
chk "extras link appears at least once in header" 'head -12 README.md | grep -q "xg2010g-extras"'
chk "Releases link present" 'grep -q "Releases" README.md'
chk "flash section present" 'grep -q "## 刷机" README.md'
chk "sysupgrade -T documented" 'grep -q "sysupgrade -T" README.md'
chk "pre-flash backup advice" 'grep -q "备份" README.md'
chk "997-A documented" 'grep -q "997-A" README.md'
chk "986-03 documented" 'grep -q "986-03" README.md'
chk "cleanroom script present" '[ -x scripts/check_cleanroom.sh ]'
chk "contract_abi.c present" '[ -s tests/contract/contract_abi.c ]'
chk "contract has >= 12 _Static_assert" '[ $(grep -c "_Static_assert" tests/contract/contract_abi.c) -ge 12 ]'
chk "workflow present" '[ -s .github/workflows/gate.yml ]'
chk "workflow runs cleanroom" 'grep -q "check_cleanroom.sh" .github/workflows/gate.yml'
chk "workflow runs tests" 'grep -q "run_tests.sh" .github/workflows/gate.yml'
chk ".reuse/dep5 present" '[ -s .reuse/dep5 ]'
chk "spdx_dep5.py present" '[ -x scripts/spdx_dep5.py ]'
chk "unit test present" '[ -s tests/unit/test_ppe_ib1.c ]'
if [ -f tests/unit/test_ppe_ib1.c ]; then
  if gcc -std=c11 -O2 -Wall -Wextra -Werror tests/unit/test_ppe_ib1.c -o /tmp/unit_ppe 2>/dev/null && out=$(/tmp/unit_ppe); then
    p=$(echo "$out" | sed -n 's/.*PASS=\([0-9]*\).*/\1/p'); P=$((P+p)); echo "ok  unit test (tests/unit/test_ppe_ib1.c): $p assertions"
  else fail "unit test"; fi
fi

chk "no real WAN IPv4 in README" '! grep -qE "223\.166\.[0-9]+\.[0-9]+|139\.226\.[0-9]+\.[0-9]+" README.md'
chk "no hardware MAC in README" '! grep -qE "f8:de:73:6b:22:85|f8:58:28:b8:3a" README.md'
chk "no real 2408 IPv6 in README" '! grep -qE "2408:[0-9a-f]{4}:[0-9a-f]{4}:" README.md'
chk "no LOID tail in README" '! grep -q "137975" README.md'
# every git tag must be mentioned in README version history
if git rev-parse --git-dir >/dev/null 2>&1; then
  for t in $(git tag); do chk "tag $t listed in README" "grep -q \"$t\" README.md"; done
else
  chk "git metadata available" 'false'
fi
echo "RESULT: PASS=$P FAIL=$F"
[ "$F" -eq 0 ]
