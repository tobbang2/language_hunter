class_name WordDatabase
extends RefCounted
## 유아용 한글 학습 단어 20개 (3단계 난이도).
## 각 항목: {word, syllables(정답 음절 순서), distractors(헷갈리기 쉬운 방해 음절), tier, theme("ocean"/"forest"/"all")}
## 한 판(라운드)에 나오는 생물은 ROUND_SIZE 마리 = 정답 음절 + 부족한 만큼의 방해 음절.

const ROUND_SIZE := 6

const WORDS: Array[Dictionary] = [
	# ── 1단계: 단일 음절 (방해 음절 5개) ──
	{"word": "가", "syllables": ["가"], "distractors": ["나", "다", "카", "마", "자"], "tier": 1, "theme": "all"},
	{"word": "나", "syllables": ["나"], "distractors": ["가", "다", "라", "마", "너"], "tier": 1, "theme": "all"},
	{"word": "다", "syllables": ["다"], "distractors": ["가", "나", "타", "라", "더"], "tier": 1, "theme": "all"},
	{"word": "소", "syllables": ["소"], "distractors": ["수", "조", "고", "보", "오"], "tier": 1, "theme": "forest"},
	{"word": "물", "syllables": ["물"], "distractors": ["불", "풀", "말", "문", "술"], "tier": 1, "theme": "all"},
	{"word": "배", "syllables": ["배"], "distractors": ["베", "대", "매", "개", "바"], "tier": 1, "theme": "ocean"},
	# ── 2단계: 2음절 낱말 (방해 음절 4개) ──
	{"word": "바다", "syllables": ["바", "다"], "distractors": ["소", "물", "리", "고"], "tier": 2, "theme": "ocean"},
	{"word": "고래", "syllables": ["고", "래"], "distractors": ["거", "대", "구", "라"], "tier": 2, "theme": "ocean"},
	{"word": "상어", "syllables": ["상", "어"], "distractors": ["산", "장", "아", "여"], "tier": 2, "theme": "ocean"},
	{"word": "문어", "syllables": ["문", "어"], "distractors": ["물", "눈", "오", "머"], "tier": 2, "theme": "ocean"},
	{"word": "조개", "syllables": ["조", "개"], "distractors": ["주", "고", "게", "재"], "tier": 2, "theme": "ocean"},
	{"word": "새우", "syllables": ["새", "우"], "distractors": ["세", "오", "사", "유"], "tier": 2, "theme": "ocean"},
	{"word": "게살", "syllables": ["게", "살"], "distractors": ["개", "기", "사", "날"], "tier": 2, "theme": "ocean"},
	{"word": "거북", "syllables": ["거", "북"], "distractors": ["고", "버", "부", "국"], "tier": 2, "theme": "ocean"},
	# ── 유아 맞춤: 동물·탈것·과일 ──
	{"word": "사자", "syllables": ["사", "자"], "distractors": ["소", "아", "가", "차"], "tier": 2, "theme": "forest"},
	{"word": "판다", "syllables": ["판", "다"], "distractors": ["반", "단", "파", "나"], "tier": 2, "theme": "forest"},
	{"word": "하마", "syllables": ["하", "마"], "distractors": ["아", "바", "허", "다"], "tier": 2, "theme": "forest"},
	{"word": "여우", "syllables": ["여", "우"], "distractors": ["오", "유", "어", "이"], "tier": 2, "theme": "forest"},
	{"word": "오리", "syllables": ["오", "리"], "distractors": ["우", "이", "라", "아"], "tier": 2, "theme": "forest"},
	{"word": "버스", "syllables": ["버", "스"], "distractors": ["보", "서", "사", "부"], "tier": 2, "theme": "forest"},
	{"word": "택시", "syllables": ["택", "시"], "distractors": ["태", "씨", "식", "박"], "tier": 2, "theme": "forest"},
	{"word": "보트", "syllables": ["보", "트"], "distractors": ["버", "도", "토", "부"], "tier": 2, "theme": "ocean"},
	{"word": "기차", "syllables": ["기", "차"], "distractors": ["가", "자", "지", "카"], "tier": 2, "theme": "forest"},
	{"word": "트럭", "syllables": ["트", "럭"], "distractors": ["터", "드", "덕", "탁"], "tier": 2, "theme": "forest"},
	{"word": "사과", "syllables": ["사", "과"], "distractors": ["자", "고", "아", "파"], "tier": 2, "theme": "forest"},
	{"word": "포도", "syllables": ["포", "도"], "distractors": ["보", "조", "토", "바"], "tier": 2, "theme": "forest"},
	{"word": "딸기", "syllables": ["딸", "기"], "distractors": ["달", "빨", "리", "지"], "tier": 2, "theme": "forest"},
	{"word": "수박", "syllables": ["수", "박"], "distractors": ["소", "북", "바", "우"], "tier": 2, "theme": "forest"},
	{"word": "레몬", "syllables": ["레", "몬"], "distractors": ["래", "문", "리", "모"], "tier": 2, "theme": "forest"},
	{"word": "망고", "syllables": ["망", "고"], "distractors": ["방", "마", "소", "공"], "tier": 2, "theme": "forest"},
	# ── 3단계: 3음절 & 받침 (방해 음절 4개, 한 판에 3개 사용) ──
	{"word": "가오리", "syllables": ["가", "오", "리"], "distractors": ["고", "우", "라", "나"], "tier": 3, "theme": "ocean"},
	{"word": "해파리", "syllables": ["해", "파", "리"], "distractors": ["하", "퍼", "라", "개"], "tier": 3, "theme": "ocean"},
	{"word": "바지락", "syllables": ["바", "지", "락"], "distractors": ["버", "자", "랑", "미"], "tier": 3, "theme": "ocean"},
	{"word": "소라게", "syllables": ["소", "라", "게"], "distractors": ["수", "러", "개", "고"], "tier": 3, "theme": "ocean"},
	{"word": "달팽이", "syllables": ["달", "팽", "이"], "distractors": ["돌", "펭", "니", "발"], "tier": 3, "theme": "forest"},
	{"word": "복어찜", "syllables": ["복", "어", "찜"], "distractors": ["북", "오", "짐", "볶"], "tier": 3, "theme": "ocean"},
	{"word": "호랑이", "syllables": ["호", "랑", "이"], "distractors": ["후", "동", "낭", "리"], "tier": 3, "theme": "forest"},
	{"word": "코알라", "syllables": ["코", "알", "라"], "distractors": ["고", "말", "나", "아"], "tier": 3, "theme": "forest"},
	{"word": "개구리", "syllables": ["개", "구", "리"], "distractors": ["게", "고", "나", "우"], "tier": 3, "theme": "forest"},
	{"word": "자동차", "syllables": ["자", "동", "차"], "distractors": ["사", "종", "카", "타"], "tier": 3, "theme": "forest"},
	{"word": "자전거", "syllables": ["자", "전", "거"], "distractors": ["사", "진", "고", "저"], "tier": 3, "theme": "forest"},
	{"word": "비행기", "syllables": ["비", "행", "기"], "distractors": ["미", "향", "지", "배"], "tier": 3, "theme": "forest"},
	{"word": "복숭아", "syllables": ["복", "숭", "아"], "distractors": ["북", "송", "어", "사"], "tier": 3, "theme": "forest"},
	{"word": "바나나", "syllables": ["바", "나", "나"], "distractors": ["버", "다", "라", "가"], "tier": 3, "theme": "forest"},
]


## 영어 단어 (도감의 영어 발음·표기용). 새 단어를 추가할 때 여기에도 적으면 되고, 없으면 한글만 보인다.
const ENGLISH := {
	"가": "Shore", "나": "Me", "다": "All", "소": "Cow", "물": "Water", "배": "Boat",
	"바다": "Sea", "고래": "Whale", "상어": "Shark", "문어": "Octopus", "조개": "Clam",
	"새우": "Shrimp", "게살": "Crab", "거북": "Turtle",
	"가오리": "Ray", "해파리": "Jellyfish", "바지락": "Cockle", "소라게": "Hermit Crab",
	"달팽이": "Snail", "복어찜": "Puffer Stew",
	"사자": "Lion",
	"판다": "Panda",
	"하마": "Hippo",
	"여우": "Fox",
	"오리": "Duck",
	"버스": "Bus",
	"택시": "Taxi",
	"보트": "Boat",
	"기차": "Train",
	"트럭": "Truck",
	"사과": "Apple",
	"포도": "Grape",
	"딸기": "Berry",
	"수박": "Melon",
	"레몬": "Lemon",
	"망고": "Mango",
	"호랑이": "Tiger",
	"코알라": "Koala",
	"개구리": "Frog",
	"자동차": "Car",
	"자전거": "Bike",
	"비행기": "Plane",
	"복숭아": "Peach",
	"바나나": "Banana",
}

## 출현 테마: 바다 탐험은 "ocean"+"all", 숲 탐험(예정)은 "forest"+"all" 단어만 나온다.
const THEME_NAMES := {"": "전체", "ocean": "바다", "forest": "숲"}
const TIER_NAMES := {1: "1단계 · 한 글자", 2: "2단계 · 두 글자", 3: "3단계 · 세 글자·받침"}
## 도감 카드 아이콘: 그 단어를 나타내는 생물 도트가 있으면 그것, 없으면 바다 방울("bubble")
const ICONS := {"해파리": "jelly", "조개": "clam", "바지락": "clam"}


static func icon_for(word: String) -> String:
	return ICONS.get(word, "bubble")


## 영어 단어. 등록이 없으면 빈 문자열.
static func english_for(word: String) -> String:
	return ENGLISH.get(word, "")


## 단어 문자열로 항목을 찾는다. 없으면 빈 Dictionary.
static func get_word(word: String) -> Dictionary:
	for w in WORDS:
		if w.word == word:
			return w
	return {}


## tier(1~3) 단어들. tier 가 0 이면 전체. theme 이 있으면 그 테마 + "all" 단어만 (빈 문자열 = 전체).
static func get_words(tier: int = 0, theme: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for w in WORDS:
		if (tier == 0 or int(w.tier) == tier) and matches_theme(w, theme):
			out.append(w)
	return out


## 단어 항목이 theme 에 나올 수 있는가. theme 이 빈 문자열이면 항상 true, "all" 단어는 어느 테마에나 나온다.
static func matches_theme(entry: Dictionary, theme: String) -> bool:
	return theme == "" or entry.get("theme", "all") in [theme, "all"]


## 목표 단어 1개를 뽑아 한 판 데이터를 만든다. word 를 주면 그 단어, 아니면 tier 안에서 무작위.
## 반환: {word, syllables, tier, choices: [{syllable: String, correct: bool}, ...] (섞인 순서)}
static func pick_round(tier: int = 0, word: String = "") -> Dictionary:
	var entry := get_word(word) if word != "" else {}
	if entry.is_empty():
		var pool := get_words(tier)
		if pool.is_empty():
			return {}
		entry = pool.pick_random()
	return make_round(entry)


## 단어 항목 → 정답 음절 + (ROUND_SIZE - 정답 수)개의 방해 음절을 섞은 한 판 데이터.
static func make_round(entry: Dictionary) -> Dictionary:
	var choices: Array[Dictionary] = []
	var syllables: Array = entry.syllables
	for s in syllables:
		choices.append({"syllable": s, "correct": true})
	var distractors: Array = entry.distractors.duplicate()
	distractors.shuffle()
	var need := maxi(0, ROUND_SIZE - syllables.size())
	for i in mini(need, distractors.size()):
		choices.append({"syllable": distractors[i], "correct": false})
	choices.shuffle()
	return {"word": entry.word, "syllables": syllables.duplicate(), "tier": entry.tier, "choices": choices}


# ───────────────────────── 자모 분해 기반 유사 글자 ─────────────────────────

const HANGUL_BASE := 0xAC00
const HANGUL_LAST := 0xD7A3
## 기본 모음 ㅏㅑㅓㅕㅗㅛㅜㅠㅡㅣ 의 중성 번호
const BASE_VOWELS := [0, 2, 4, 6, 8, 12, 13, 17, 18, 20]
## 획이 비슷해 헷갈리기 쉬운 모음 짝 (먼저 고른다): ㅏ↔ㅑㅓ, ㅗ↔ㅛㅜ, ㅜ↔ㅠㅓㅗ ...
const VOWEL_NEAR := {0: [2, 4], 2: [0, 6], 4: [6, 0], 6: [4, 2], 8: [12, 13], 12: [8, 17],
		13: [17, 4, 8], 17: [13, 12], 18: [20, 13], 20: [18, 0]}
## 기본 초성 ㄱㄴㄷㅁㅂㅅㅇㅈㅊㅍㅎ 의 초성 번호
const BASE_ONSETS := [0, 2, 3, 6, 7, 9, 11, 12, 14, 17, 18]
## 모양·소리가 비슷한 영어 대문자
const EN_SIMILAR := {"A": ["E", "O"], "B": ["P", "D", "R"], "C": ["G", "O"], "D": ["B", "P", "O"],
		"E": ["F", "A"], "F": ["E", "P"], "G": ["C", "Q"], "H": ["N", "K"], "I": ["L", "T"],
		"J": ["G", "I"], "K": ["X", "H"], "L": ["I", "T"], "M": ["N", "W"], "N": ["M", "H"],
		"O": ["Q", "C", "U"], "P": ["B", "R"], "Q": ["O", "G"], "R": ["P", "B"], "S": ["Z", "C"],
		"T": ["I", "L"], "U": ["V", "O"], "V": ["U", "W"], "W": ["M", "V"], "X": ["K", "Y"],
		"Y": ["V", "X"], "Z": ["S", "N"]}


## syllable 과 모양이 닮은 오답 글자 count 개. exclude(목표 단어 글자들)와 겹치는 것은 뺀다.
## 한글 mode: "vowel"(같은 초성·종성 + 다른 기본 모음) / "onset"(다른 기본 초성 + 같은 중성·종성) / "mixed"(번갈아)
static func generate_similar_distractors(syllable: String, lang: String, count: int,
		exclude: Array = [], mode: String = "mixed") -> Array[String]:
	var out: Array[String] = []
	if syllable.is_empty() or count <= 0:
		return out
	var pools: Array = []          # 후보 목록들 (mixed 면 번갈아 꺼낸다)
	if lang == "en":
		var ch := syllable.to_upper().left(1)
		var near: Array = EN_SIMILAR.get(ch, []).duplicate()
		var rest: Array = []
		for k in EN_SIMILAR.keys():
			if k != ch and not near.has(k):
				rest.append(k)
		rest.shuffle()
		pools.append(near + rest)          # 미등록·부족분은 랜덤 알파벳
	else:
		var code := syllable.unicode_at(0)
		if code < HANGUL_BASE or code > HANGUL_LAST:
			return out
		var off := code - HANGUL_BASE
		var cho := floori(off / 588.0)
		var jung := floori((off % 588) / 28.0)
		var jong := off % 28
		if mode != "onset":
			var near_v: Array = VOWEL_NEAR.get(jung, []).duplicate()
			var other_v: Array = BASE_VOWELS.filter(func(v: int) -> bool: return v != jung and not near_v.has(v))
			other_v.shuffle()
			pools.append((near_v + other_v).map(func(v: int) -> String:
				return String.chr(HANGUL_BASE + cho * 588 + v * 28 + jong)))
		if mode != "vowel":
			var other_c: Array = BASE_ONSETS.filter(func(c: int) -> bool: return c != cho)
			other_c.shuffle()
			pools.append(other_c.map(func(c: int) -> String:
				return String.chr(HANGUL_BASE + c * 588 + jung * 28 + jong)))
	var k := 0
	while out.size() < count and pools.any(func(p: Array) -> bool: return not p.is_empty()):
		var pool: Array = pools[k % pools.size()]
		k += 1
		if pool.is_empty():
			continue
		var s: String = pool.pop_front()
		if s != syllable and not exclude.has(s) and not out.has(s):
			out.append(s)
	return out


## 받침이 있는 한글 글자인가 (조사 고르기: 이에요/예요, 을/를)
static func has_final(syllable: String) -> bool:
	if syllable.is_empty():
		return false
	var code := syllable.unicode_at(syllable.length() - 1)
	return code >= HANGUL_BASE and code <= HANGUL_LAST and (code - HANGUL_BASE) % 28 != 0
