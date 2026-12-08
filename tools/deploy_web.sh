#!/bin/bash
# 〈바닷속 한글 탐험〉 Web 내보내기 + 캐시 버스팅 + gh-pages 배포
#   tools/deploy_web.sh "커밋 메시지"        (메시지 생략 시 기본값)
#   NO_PUSH=1 tools/deploy_web.sh ...        (커밋만, 푸시 안 함)
#   SKIP_EXPORT=1 tools/deploy_web.sh ...    (build/web 을 다시 내보내지 않고 후처리·배포만)
#
# 빌드 해시(pck+wasm+js)로:
#   - index.pck → index-<hash>.pck (mainPack), index.js?v=<hash>
#   - web/sw.js(Network-First) → build/web/sw.js, version.json {"build": "<hash>"}
#   - 시작 시 web/shell.html 의 게이트가 version.json 을 확인해 빌드가 바뀌면 캐시·SW 를 비우고 새로 연다.
set -euo pipefail
cd "$(dirname "$0")/.."
G="${GODOT:-$HOME/Downloads/Godot.app/Contents/MacOS/Godot}"
OUT=build/web
MSG="${1:-Deploy web build}"
mkdir -p build && touch build/.gdignore   # Godot 가 build/ (gh-pages 워크트리 포함) 의 png 를 임포트하지 않게

if [ -z "${SKIP_EXPORT:-}" ]; then
	rm -rf "$OUT" && mkdir -p "$OUT"
	"$G" --headless --path . --export-release "Web" "$OUT/index.html"
fi

grep -q "__LH_BUILD__" "$OUT/index.html" || { echo "index.html 에 __LH_BUILD__ 가 없음: custom_html_shell=res://web/shell.html 확인" >&2; exit 1; }
[ -f "$OUT/index.pck" ] || { echo "$OUT/index.pck 없음" >&2; exit 1; }

HASH=$(cat "$OUT/index.pck" "$OUT/index.wasm" "$OUT/index.js" | shasum -a 256 | cut -c1-8)
PCK="index-$HASH.pck"
mv "$OUT/index.pck" "$OUT/$PCK"

python3 - "$OUT/index.html" "$HASH" "$PCK" <<'EOF'
import json, re, sys
path, build, pck = sys.argv[1:]
s = open(path, encoding="utf-8").read()
m = re.search(r"const GODOT_CONFIG = (\{.*?\});\n", s)
cfg = json.loads(m.group(1))
cfg["mainPack"] = pck
sizes = cfg.get("fileSizes", {})
if "index.pck" in sizes:
    sizes[pck] = sizes.pop("index.pck")
s = s[:m.start(1)] + json.dumps(cfg, separators=(",", ":")) + s[m.end(1):]
s = s.replace("__LH_BUILD__", build)
open(path, "w", encoding="utf-8").write(s)
EOF

sed -e "s/__LH_BUILD__/$HASH/g" -e "s/__LH_PCK__/$PCK/g" web/sw.js > "$OUT/sw.js"
printf '{"build":"%s","pck":"%s","time":"%s"}\n' "$HASH" "$PCK" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$OUT/version.json"
find "$OUT" -name "*.import" -delete   # Godot 가 build/web 의 png 를 임포트하며 남기는 파일
touch "$OUT/.nojekyll"
echo "build $HASH → $OUT"

# ── gh-pages 배포 (build/gh-pages 워크트리) ──
WT=build/gh-pages
if [ ! -d "$WT/.git" ] && [ ! -f "$WT/.git" ]; then
	git worktree prune
	git fetch origin gh-pages
	git worktree add "$WT" gh-pages
fi
git -C "$WT" pull --ff-only origin gh-pages
git -C "$WT" rm -rq --ignore-unmatch .
cp -R "$OUT"/. "$WT"/
find "$WT" -name "*.import" -not -path "*/.git/*" -delete
git -C "$WT" add -A
if git -C "$WT" diff --cached --quiet; then
	echo "변경 없음"; exit 0
fi
git -C "$WT" commit -q -F - <<EOF
$MSG (build $HASH)

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
EOF
[ -n "${NO_PUSH:-}" ] || git -C "$WT" push origin gh-pages
git -C "$WT" log --oneline -1
