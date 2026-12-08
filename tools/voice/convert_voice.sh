#!/bin/bash
# 녹음 도우미 ZIP 의 mp3 → 게임용 Ogg Vorbis (mono 32kHz 48kbps, 앞뒤 무음 0.05초)
#   보통 속도: audio/<lang>/<file>.ogg
#   천천히 0.85x (음높이 유지 atempo): audio/slow/<lang>/<file>.ogg
#   FFMPEG=/path/to/ffmpeg tools/voice/convert_voice.sh <mp3 폴더 | mp3 파일...>
# 끝나면 python3 tools/voice/make_voice_map.py 로 voice_map.gd 를 다시 만든다.
set -euo pipefail
cd "$(dirname "$0")/../.."
FF="${FFMPEG:-ffmpeg}"
T="silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.05:detection=peak"
TRIM="$T,areverse,$T,areverse"

one() {
	b=$(basename "$1" .mp3); lang=${b%%_*}
	mkdir -p "audio/$lang" "audio/slow/$lang"
	"$FF" -v error -y -i "$1" -af "$TRIM" -ac 1 -ar 32000 -c:a libvorbis -b:a 48k "audio/$lang/$b.ogg"
	"$FF" -v error -y -i "$1" -af "atempo=0.85,$TRIM" -ac 1 -ar 32000 -c:a libvorbis -b:a 48k "audio/slow/$lang/$b.ogg"
}
export -f one; export FF TRIM
for a in "$@"; do
	if [ -d "$a" ]; then find "$a" -maxdepth 1 -name '*.mp3'; else echo "$a"; fi
done | tr '\n' '\0' | xargs -0 -P 8 -n 1 bash -c 'one "$0"'
echo "변환 끝 (보통 + 0.85x)"
