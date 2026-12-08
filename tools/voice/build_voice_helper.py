#!/usr/bin/env python3
"""녹음 목록 추출 + 녹음 도우미 만들기.

scripts/word_database.gd 에서 한/영 단어, 정답 음절, 게임이 만들 수 있는 모든 방해 음절
(ocean_world.make_similar_round → WordDatabase.generate_similar_distractors 의 모음·초성 변형),
A~Z 를 중복 없이 뽑아 voice_items.json 을 쓰고, voice-helper.template.html 에 넣어
voice-helper.html 을 만든다. 이미 audio/<lang>/<file>.ogg 가 있는 항목은 뺀다 (--all 이면 전부).

    python3 tools/voice/build_voice_helper.py [--all]
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent

B = 0xAC00
BASE_V = [0, 4, 8, 13, 18, 20]
NEAR_V = {0: [4], 2: [0], 4: [0], 6: [4], 8: [13], 12: [8], 13: [8, 4], 17: [13], 18: [20, 13], 20: [18, 0]}
BASE_O = [0, 2, 3, 6, 7, 9, 11, 12, 14, 17, 18]


def file_base(lang: str, kind: str, text: str) -> str:
    """ASCII 파일 이름 (확장자 없음). 한글은 코드포인트 uXXXX, 영어는 소문자_밑줄."""
    if lang == "ko":
        return "ko_%s_%s" % ("s" if kind == "syllable" else "w", "".join("u%04X" % ord(c) for c in text))
    slug = re.sub(r"[^a-z0-9]+", "_", text.lower()).strip("_")
    return "en_%s_%s" % ("l" if kind == "letter" else "w", slug)


def _list(key: str, row: str) -> list:
    m = re.search(r'"%s":\s*\[([^\]]*)\]' % key, row)
    return re.findall(r'"([^"]*)"', m.group(1)) if m else []


def extract() -> list:
    src = (ROOT / "scripts/word_database.gd").read_text(encoding="utf-8")
    rows = re.findall(r'^\t\{"word".*\},?$', src, re.M)
    ko_words, en_words, correct, extra, theme_of = [], [], set(), set(), {}
    for r in rows:
        w = re.search(r'"word":\s*"([^"]+)"', r).group(1)
        en = re.search(r'"en":\s*"([^"]+)"', r).group(1)
        th = re.search(r'"theme":\s*"([^"]+)"', r).group(1)
        ko_words.append(w)
        en_words.append(en)
        theme_of[w] = theme_of[en] = th
        syl = _list("syllables", r)
        correct.update(syl)
        extra.update(_list("distractors", r))
        for s in syl:
            o = ord(s) - B
            c, j, k = o // 588, (o % 588) // 28, o % 28
            for v in set(BASE_V + NEAR_V.get(j, [])):
                extra.add(chr(B + c * 588 + v * 28 + k))
            for cc in BASE_O:
                extra.add(chr(B + cc * 588 + j * 28 + k))
    items = []
    ko_set = sorted(set(ko_words))
    for w in ko_set:
        # 한 글자 단어는 음절 파일을 같이 쓴다
        kind = "syllable" if len(w) == 1 else "word"
        items.append({"lang": "ko", "kind": kind, "text": w, "group": "ko_word", "theme": theme_of[w]})
    for s in sorted(correct | extra):
        if s in ko_set:
            continue
        items.append({"lang": "ko", "kind": "syllable", "text": s,
                      "group": "ko_syl" if s in correct else "ko_dis"})
    for e in sorted(set(en_words)):
        items.append({"lang": "en", "kind": "word", "text": e, "group": "en_word", "theme": theme_of[e]})
    for a in map(chr, range(65, 91)):
        items.append({"lang": "en", "kind": "letter", "text": a, "group": "en_letter"})
    for it in items:
        it["file"] = file_base(it["lang"], it["kind"], it["text"])
    assert len({i["file"] for i in items}) == len(items), "파일 이름 중복"
    return items


def main() -> None:
    items = extract()
    (HERE / "voice_items.json").write_text(json.dumps(items, ensure_ascii=False, indent=0), encoding="utf-8")
    if "--all" not in sys.argv:
        items = [i for i in items if not (ROOT / "audio" / i["lang"] / (i["file"] + ".ogg")).exists()]
    tpl = (HERE / "voice-helper.template.html").read_text(encoding="utf-8")
    out = tpl.replace("/*ITEMS*/[]", json.dumps(items, ensure_ascii=False))
    (HERE / "voice-helper.html").write_text(out, encoding="utf-8")
    print("항목 %d개 · %d자 → tools/voice/voice-helper.html" % (len(items), sum(len(i["text"]) for i in items)))


if __name__ == "__main__":
    main()
