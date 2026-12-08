#!/usr/bin/env python3
"""audio/ko, audio/en 의 녹음 파일(.ogg)로 scripts/voice_map.gd 를 만든다.

voice_items.json(build_voice_helper.py 결과)의 text → file 대응 중 실제 파일이 있는 것만 넣는다.
영어는 대소문자 구분 없이 찾도록 키를 소문자로 둔다.

    python3 tools/voice/make_voice_map.py
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent


def gd_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main() -> None:
    items = json.loads((HERE / "voice_items.json").read_text(encoding="utf-8"))
    maps = {"ko": {}, "en": {}}
    missing = []
    for it in items:
        if (ROOT / "audio" / it["lang"] / (it["file"] + ".ogg")).exists():
            key = it["text"].lower() if it["lang"] == "en" else it["text"]
            maps[it["lang"]][key] = it["file"]
        else:
            missing.append(it)
        if not (ROOT / "audio" / "slow" / it["lang"] / (it["file"] + ".ogg")).exists() and it not in missing:
            print("0.85x 파일 없음:", it["lang"], it["text"], it["file"])
    lines = [
        "class_name VoiceMap",
        "extends RefCounted",
        "## 학습 발음 녹음 파일 대응표 (tools/voice/make_voice_map.py 가 만든다 — 직접 고치지 말 것).",
        "## ElevenLabs eleven_v4_turbo 녹음 → Ogg Vorbis mono 32kHz 48kbps, res://audio/<lang>/<file>.ogg (+ 0.85x audio/slow/<lang>/)",
        "## 한글은 글자 그대로, 영어는 소문자 키. 여기 없는 글은 VoiceManager 가 기본 TTS 로 읽는다.",
        "",
    ]
    for lang in ("ko", "en"):
        lines.append("const %s := {" % lang.upper())
        for k, v in maps[lang].items():
            lines.append("\t%s: %s," % (gd_str(k), gd_str(v)))
        lines.append("}")
        lines.append("")
    lines += [
        "",
        "## text 의 녹음 파일 경로. 없으면 빈 문자열. slow = 천천히(0.85x, 음높이 유지) 버전 res://audio/slow/<lang>/",
        "static func path_for(text: String, lang: String, slow: bool = false) -> String:",
        "\tvar file: String = (EN.get(text.strip_edges().to_lower(), \"\") if lang == \"en\"",
        "\t\t\telse KO.get(text.strip_edges(), \"\"))",
        "\tif file == \"\":",
        "\t\treturn \"\"",
        "\treturn \"res://audio/%s%s/%s.ogg\" % [\"slow/\" if slow else \"\", lang, file]",
        "",
    ]
    (ROOT / "scripts" / "voice_map.gd").write_text("\n".join(lines), encoding="utf-8")
    print("voice_map.gd: ko %d · en %d" % (len(maps["ko"]), len(maps["en"])))
    for it in missing:
        print("파일 없음:", it["lang"], it["text"], it["file"])


if __name__ == "__main__":
    main()
