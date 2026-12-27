extends Node
## 게임 진행 저장 (Autoload "SaveManager" — class_name 을 두면 싱글턴 이름과 충돌하므로 두지 않는다).
## user://save_data.json 에 JSON 으로 저장한다. 웹 빌드에서는 user:// 가 브라우저 저장소(IndexedDB)라
## iPad 사파리에서도 그대로 유지된다. 값이 바뀌는 즉시 저장하며, 임시 파일에 쓴 뒤 바꿔치기해
## 쓰는 도중 꺼져도 이전 저장이 깨지지 않게 한다.
## 테스트용: 실행 인자 `-- --save-path=<경로>` 로 저장 파일 위치를 바꿀 수 있다.

const DEFAULT_PATH := "user://save_data.json"
const SAVE_VERSION := 1
## 간격 복습: level 0 배우는 중 → 1 → 2 → 3 → 4 완전히 익힘. level 이 되고 REVIEW_DAYS[level] 일 뒤에 다시 낸다.
const REVIEW_DAYS := [0, 1, 3, 7, 30]
const KNOWN_LEVEL := 2
const MASTER_LEVEL := 4
const MASTER_BONUS := 3                       # 단어를 처음 완전히 익힐 때 (별)
const MASTER_MILESTONE := 10                  # 별 10개마다 더 큰 보너스
const MASTER_MILESTONE_BONUS := 10
const LOG_DAYS := 28
const LOG_KEYS := ["new", "again", "wrong", "quiz_ok", "quiz_no", "write", "say", "story"]
const BACKUP_APP := "language-hunter"
const BACKUP_MAX := 2000000                   # 글자 수. 실제 기록은 수백 KB 이하
const PLAY_REWARD_MAX := 3
const MIGRATE_PER_DAY := 5                    # 옛 기록의 단어는 하루 5개꼴로 나눠 복습에 넣는다
const DEFAULT_UPGRADES := {"harpoon": 1, "net": 1, "fins": 1}
const MAX_UPGRADE_LEVEL := 3
## 다음 레벨로 올리는 비용 (도달 레벨 → 진주)
const UPGRADE_COSTS := {2: 3, 3: 6}
## 숲 전용 장비 (바다 장비와 별도 레벨·도토리로 강화). 저장 키 = "<type>_level"
const FOREST_GEAR := ["forest_net", "forest_bow", "forest_shoes"]
## 테마 → 재화 종류 (바다 = 진주, 숲 = 도토리)
const CURRENCY := {"ocean": "pearls", "forest": "acorns"}
## 코스튬 카탈로그 (id → 부위·이름·가격·소속 테마). 4부위(hat/face/outfit/back)를 동시에 겹쳐 입는다.
## "theme": "sea"(바다 전용, 진주로 구매) / "forest"(숲 전용, 도토리로 구매). 옷장은 지금 테마 아이템만 보여 주고,
## 착용 상태도 테마별(equipped_sea / equipped_forest)로 따로 저장해 서로 섞이지 않는다.
## "none" = 아무것도 안 입음 (처음부터 보유, 상점에서는 "기본 헬멧"으로 보여 모두 벗기기에 쓴다)
const SLOTS := ["hat", "face", "outfit", "back"]
const COSTUMES := {
	"none": {"slot": "", "name": "기본 헬멧", "price": 0},
	"crown": {"slot": "hat", "name": "황금 왕관", "price": 4, "theme": "sea"},
	"explorer_hat": {"slot": "hat", "name": "탐험가 모자", "price": 4, "theme": "forest"},
	"gat": {"slot": "hat", "name": "전통 갓", "price": 5, "theme": "sea"},
	"goggles": {"slot": "face", "name": "별빛 수경", "price": 3, "theme": "sea"},
	"heart_glasses": {"slot": "face", "name": "하트 선글라스", "price": 4, "theme": "sea"},
	"blush": {"slot": "face", "name": "반짝이 볼터치", "price": 2, "theme": "forest"},
	"scarf": {"slot": "outfit", "name": "히어로 머플러", "price": 3, "theme": "sea"},
	"turtle_shell": {"slot": "outfit", "name": "거북이 등껍질", "price": 5, "theme": "sea"},
	"angel_wings": {"slot": "outfit", "name": "천사 날개", "price": 6, "theme": "sea"},
	"hanbok_vest": {"slot": "outfit", "name": "전통 쾌자", "price": 5, "theme": "sea"},
	# 오마주 스페셜 (장식은 기존 3부위 중 등·얼굴 칸에 걸친다)
	"orange_mushroom": {"slot": "hat", "name": "주황버섯 갓", "price": 3, "theme": "forest"},
	"pink_bean": {"slot": "hat", "name": "핑크빈 후드", "price": 4, "theme": "sea"},
	"yeti": {"slot": "hat", "name": "예티 인형탈", "price": 4, "theme": "sea"},
	"danjin_jar": {"slot": "hat", "name": "단진 항아리", "price": 5, "theme": "sea"},
	"warrior_band": {"slot": "hat", "name": "무사 머리띠", "price": 3, "theme": "sea"},
	"mage_hat": {"slot": "hat", "name": "마도학자 마녀모자", "price": 4, "theme": "sea"},
	"mage_cape": {"slot": "outfit", "name": "마도학자 별빛망토", "price": 4, "theme": "sea"},
	"snail_shell": {"slot": "outfit", "name": "달팽이 등껍질", "price": 3, "theme": "sea"},
	"gunner_goggles": {"slot": "face", "name": "거너 고글과 머플러", "price": 4, "theme": "sea"},
	# 숲 테마 오마주 (메이플스토리·던전앤파이터 풍). "back" = 장식(등 뒤 레이어)
	"green_mushroom": {"slot": "hat", "name": "초록버섯 갓", "price": 3, "theme": "forest"},
	"slime_hat": {"slot": "hat", "name": "슬라임 모자", "price": 4, "theme": "forest"},
	"fairy_tunic": {"slot": "outfit", "name": "숲의 요정 튜닉", "price": 4, "theme": "forest"},
	"fairy_wings": {"slot": "back", "name": "요정 날개", "price": 5, "theme": "forest"},
	# 테마 전용 오마주 8종 (바다 4 / 숲 4)
	"pirate_hat": {"slot": "hat", "name": "해적 선장 모자", "price": 4, "theme": "sea"},
	"aqua_crown": {"slot": "hat", "name": "물방울 왕관", "price": 5, "theme": "sea"},
	"mermaid_suit": {"slot": "outfit", "name": "인어 비늘 의상", "price": 5, "theme": "sea"},
	"sea_turtle_shell": {"slot": "back", "name": "바다거북 등껍질", "price": 4, "theme": "sea"},
	"horned_cap": {"slot": "hat", "name": "뿔버섯 갓", "price": 3, "theme": "forest"},
	"pepe_hood": {"slot": "hat", "name": "페페 펭귄 후드", "price": 4, "theme": "forest"},
	"archer_tunic": {"slot": "outfit", "name": "숲의 궁수 튜닉", "price": 4, "theme": "forest"},
	"acorn_pack": {"slot": "back", "name": "왕도토리 배낭", "price": 5, "theme": "forest"},
	# 동물 코스튬 세트 (머리 + 등 장식). 새 동물 옷 = 여기 한 줄 + COSTUME_ORDER + PixelArtFactory 그림 + (세트면) THEME_SETS
	"bear_hood": {"slot": "hat", "name": "곰돌이 후드", "price": 4, "theme": "forest"},
	"honey_pack": {"slot": "back", "name": "곰돌이 꿀단지", "price": 4, "theme": "forest"},
	"bunny_ears": {"slot": "hat", "name": "토끼 귀 머리띠", "price": 3, "theme": "forest"},
	"bunny_tail": {"slot": "back", "name": "토끼 솜꼬리", "price": 3, "theme": "forest"},
	"dino_hood": {"slot": "hat", "name": "아기 공룡 후드", "price": 4, "theme": "sea"},
	"dino_tail": {"slot": "back", "name": "아기 공룡 꼬리", "price": 4, "theme": "sea"},
	"shark_hood": {"slot": "hat", "name": "아기 상어 후드", "price": 4, "theme": "sea"},
	"shark_fin": {"slot": "back", "name": "아기 상어 지느러미", "price": 3, "theme": "sea"},
	# 포획 보상 모자·망토 5세트: 모든 친구·바다/숲 공용("all"), 누적 음절 포획 수("captures")로만 해금 (구매 불가)
	"tiny_explorer_hat": {"slot": "hat", "name": "깃털 탐험가 모자", "price": 0, "theme": "all", "captures": 5},
	"traveler_cape": {"slot": "outfit", "name": "초록 여행자 망토", "price": 0, "theme": "all", "captures": 5},
	"star_wizard_hat": {"slot": "hat", "name": "별무늬 고깔모자", "price": 0, "theme": "all", "captures": 10},
	"starlight_cape": {"slot": "outfit", "name": "밤하늘 별빛 망토", "price": 0, "theme": "all", "captures": 10},
	"berry_beret": {"slot": "hat", "name": "딸기 베레모", "price": 0, "theme": "all", "captures": 15},
	"petal_cape": {"slot": "outfit", "name": "분홍 꽃잎 망토", "price": 0, "theme": "all", "captures": 15},
	"sailor_cap": {"slot": "hat", "name": "흰색 세일러 모자", "price": 0, "theme": "all", "captures": 25},
	"marine_cape": {"slot": "outfit", "name": "파란 마린 망토", "price": 0, "theme": "all", "captures": 25},
	"mini_crown": {"slot": "hat", "name": "미니 황금 왕관", "price": 0, "theme": "all", "captures": 35},
	"velvet_cape": {"slot": "outfit", "name": "빨간 벨벳 망토", "price": 0, "theme": "all", "captures": 35},
}
## 포획 보상 세트를 맨 앞에 둬 [머리]·[의상] 탭 첫 줄에서 진행도가 바로 보이게 한다
const COSTUME_ORDER := ["none", "tiny_explorer_hat", "traveler_cape", "star_wizard_hat", "starlight_cape",
	"berry_beret", "petal_cape", "sailor_cap", "marine_cape", "mini_crown", "velvet_cape", "crown", "explorer_hat", "gat", "goggles", "heart_glasses", "blush",
	"scarf", "turtle_shell", "angel_wings", "hanbok_vest",
	"orange_mushroom", "pink_bean", "yeti", "danjin_jar", "warrior_band", "mage_hat", "mage_cape",
	"snail_shell", "gunner_goggles", "green_mushroom", "slime_hat", "fairy_tunic", "fairy_wings",
	"pirate_hat", "aqua_crown", "mermaid_suit", "sea_turtle_shell", "horned_cap", "pepe_hood", "archer_tunic", "acorn_pack",
	"bear_hood", "honey_pack", "bunny_ears", "bunny_tail", "dino_hood", "dino_tail", "shark_hood", "shark_fin"]
## 망토 (의상 부위지만 몸 뒤 레이어로 펄럭인다 — 앞쪽 의상 레이어엔 목 걸쇠만)
const CAPE_IDS := ["traveler_cape", "starlight_cape", "petal_cape", "marine_cape", "velvet_cape"]
## 테마 세트: 구성품을 모두 모으면(구매) 1회 한정 보너스 (세트 테마의 재화로 지급)
const SET_BONUS := 3
const THEME_SETS := {
	"joseon_scholar": {"name": "조선 선비", "items": ["gat", "hanbok_vest"], "theme": "sea"},
	"ocean_hero": {"name": "바다 히어로", "items": ["goggles", "scarf"], "theme": "sea"},
	"royal_angel": {"name": "왕실 천사", "items": ["crown", "heart_glasses", "angel_wings"], "theme": "sea"},
	"archmage": {"name": "마도학자", "items": ["mage_hat", "mage_cape"], "theme": "sea"},
	"forest_fairy": {"name": "숲의 요정", "items": ["fairy_tunic", "fairy_wings"], "theme": "forest"},
	"forest_archer": {"name": "숲의 궁수", "items": ["archer_tunic", "acorn_pack", "explorer_hat"], "theme": "forest"},
	"teddy_bear": {"name": "곰돌이", "items": ["bear_hood", "honey_pack"], "theme": "forest"},
	"bunny": {"name": "토끼", "items": ["bunny_ears", "bunny_tail"], "theme": "forest"},
	"baby_dino": {"name": "아기 공룡", "items": ["dino_hood", "dino_tail"], "theme": "sea"},
	"baby_shark": {"name": "아기 상어", "items": ["shark_hood", "shark_fin"], "theme": "sea"},
	# 포획 보상 세트 (해금 자체가 보상이라 세트 보너스 재화는 없다)
	"little_explorer": {"name": "꼬마 탐험가", "items": ["tiny_explorer_hat", "traveler_cape"], "theme": "all", "captures": 5},
	"star_wizard": {"name": "별빛 마법사", "items": ["star_wizard_hat", "starlight_cape"], "theme": "all", "captures": 10},
	"berry_fairy": {"name": "딸기 요정", "items": ["berry_beret", "petal_cape"], "theme": "all", "captures": 15},
	"little_captain": {"name": "꼬마 바다 선장", "items": ["sailor_cap", "marine_cape"], "theme": "all", "captures": 25},
	"little_crown": {"name": "작은 왕관", "items": ["mini_crown", "velvet_cape"], "theme": "all", "captures": 35},
}
## 누적 포획 수로 차례로 열리는 세트 순서
const CAPTURE_SET_ORDER := ["little_explorer", "star_wizard", "berry_fairy", "little_captain", "little_crown"]
const SET_ORDER := ["joseon_scholar", "ocean_hero", "royal_angel", "archmage", "forest_fairy", "forest_archer",
	"teddy_bear", "bunny", "baby_dino", "baby_shark"] + CAPTURE_SET_ORDER
## 도구(장비) 카탈로그: 소속 테마 + 종류 (ranged = 원거리 발사 / melee = 근거리 채집 / move = 이동)
## HUD 도구 선택 메뉴는 지금 테마의 ranged·melee 도구만 보여 준다.
const EQUIPMENT := {
	"harpoon": {"theme": "sea", "kind": "ranged"},
	"net": {"theme": "sea", "kind": "melee"},
	"fins": {"theme": "sea", "kind": "move"},
	"forest_bow": {"theme": "forest", "kind": "ranged"},
	"forest_net": {"theme": "forest", "kind": "melee"},
	"forest_shoes": {"theme": "forest", "kind": "move"},
}
## 테마별 기본 채집 도구: 원거리 1종 + 근거리 1종이 처음부터 해금·장착되어 있다 (어느 슬롯도 비지 않는다).
const DEFAULT_TOOLS := {
	"sea": {"ranged": "harpoon", "melee": "net"},
	"forest": {"ranged": "forest_bow", "melee": "forest_net"},
}
## 장비 id → 다이버가 쓰는 도구 종류 (발사/휘두르기 연출 키)
const TOOL_KIND := {"harpoon": "harpoon", "net": "net", "forest_bow": "bow", "forest_net": "bugnet"}
const CHARACTERS := ["cat", "rabbit", "otter", "koala", "bear",
	"baby_fox", "baby_tiger", "baby_lion", "baby_quokka", "baby_penguin", "baby_panda"]
## 처음부터 함께하는 기본 친구 (항상 해금)
const BASE_CHARACTERS := ["cat", "rabbit", "otter", "koala", "bear"]
## 아기 동물 친구: 스티커 도감 완성 단어 수 → 순차 해금
const FRIEND_UNLOCK_WORDS := {"baby_fox": 2, "baby_tiger": 4, "baby_lion": 6,
	"baby_quokka": 8, "baby_penguin": 10, "baby_panda": 12}
const DEFAULT_EQUIPPED := {"hat": "none", "face": "none", "outfit": "none", "back": "none"}

signal pearls_changed(total: int)
signal acorns_changed(total: int)
signal words_changed(unlocked: Array[String])
signal upgrades_changed(levels: Dictionary)
signal costume_changed(equipped: Dictionary, unlocked: Array[String])
signal character_changed(char_id: String)
signal learning_lang_changed(lang: String)
## 테마 세트가 새로 완성됨 (보너스 진주는 이미 지급된 뒤)
signal sets_completed(set_ids: Array[String])
## 아기 동물 친구가 새로 해금됨 (도감 단어 수 달성)
signal friends_unlocked(char_ids: Array[String])
## 포획 보상 모자·망토 세트가 새로 해금됨 (누적 포획 수 달성)
signal costume_sets_unlocked(set_ids: Array[String])

var save_path := DEFAULT_PATH
var total_pearls := 0
var acorns: int = 0                           # 숲 전용 재화 (진주와 별도)
var forest_net_level := 1                     # 숲 장비 레벨 1~3 (바다 upgrade_levels 와 분리)
var forest_bow_level := 1
var forest_shoes_level := 1
var unlocked_words: Array[String] = []        # 완성한 단어 (WordDatabase 에 있는 것만)
## 학습 기록 (한글·영어 따로): {"ko": {단어 id: {"done": 완성 횟수, "wrong": 오답 횟수, "review": 틀려서 다시 낼 단어인가,
## "level": 0~4 익힌 정도, "due": 다음 복습 날, "first": 처음 완성한 날, "star": 완전히 익힘 보너스를 받았나}}, "en": {...}}
var word_stats: Dictionary = {"ko": {}, "en": {}}
var confusions: Dictionary = {"ko": {}, "en": {}}   # "정답>잡은 글자" → 횟수 (부모 화면)
var stories_done: Dictionary = {"ko": [], "en": []} # 끝까지 읽은 그림 이야기 id
var last_backup_day := 0                      # 마지막으로 파일에 백업한 날 (0 = 아직)
var daily_log: Dictionary = {"ko": {}, "en": {}}    # 날짜 번호 → {LOG_KEYS: 횟수}
var play_reward_day := 0
var play_reward_count := 0
var day_offset := 0                           # 검사용: 날짜를 앞당겨 복습 흐름을 확인한다 (저장하지 않음)
var words_since_review := 0                   # 마지막 복습 뒤에 나온 단어 수 (복습 간격)
var equipped_sea: Dictionary = DEFAULT_EQUIPPED.duplicate()       # 바다 테마 착용: 부위 → 아이템 id ("none" = 비움)
var equipped_forest: Dictionary = DEFAULT_EQUIPPED.duplicate()    # 숲 테마 착용 (바다와 완전히 분리)
var selected_character := "cat"               # CHARACTERS 중 하나 (해금된 친구만)
var unlocked_friends: Array[String] = []      # 해금된 아기 동물 친구 (축하 팝업은 해금될 때 한 번만)
var total_captures := 0                       # 누적 정답 음절 포획 수 (모자·망토 세트 해금 조건)
var new_costumes: Array[String] = []          # 해금됐지만 옷장에서 아직 안 눌러 본 아이템 (NEW 뱃지)
var upgrade_levels: Dictionary = DEFAULT_UPGRADES.duplicate()
var unlocked_costumes: Array[String] = ["none"]
var completed_sets: Array[String] = []        # 보너스를 받은 테마 세트
var is_muted := false                         # 전체 소리 끔 (Master 버스)
var learning_lang: String = "ko"              # 탐험 학습 언어: "ko" 한글 / "en" 영어 (도감 해금은 같은 단어 id)
var bgm_volume: float = 0.5                   # BGM 전용 볼륨 0.0~1.0 (효과음·발음에는 영향 없음)
var camp_theme := "ocean"                     # 캠프에서 마지막으로 고른 테마 ("ocean" 보트 / "forest" 캠핑 텐트)
var equipped_tools: Dictionary = {}           # {"sea": {"ranged": id, "melee": id}, "forest": {...}} — ensure_default_tools() 가 채운다
var active_tool_mode: Dictionary = {"sea": "ranged", "forest": "ranged"}   # 테마별 마지막으로 고른 도구 모드


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--save-path="):
			save_path = arg.trim_prefix("--save-path=")
	ensure_default_tools()
	load_data()


# ───────────────────────── 채집 도구 (원거리/근거리) ─────────────────────────

## 바다·숲 각각 원거리/근거리 슬롯이 비었거나(null·"") 다른 테마·종류의 도구면 기본 도구로 채운다.
func ensure_default_tools() -> void:
	for theme: String in DEFAULT_TOOLS:
		var cur: Variant = equipped_tools.get(theme)
		var slots: Dictionary = cur if cur is Dictionary else {}
		for mode: String in ["ranged", "melee"]:
			var id := str(slots.get(mode, "")) if slots.get(mode) != null else ""
			var spec: Dictionary = EQUIPMENT.get(id, {})
			if spec.is_empty() or spec.theme != theme or spec.kind != mode:
				slots[mode] = DEFAULT_TOOLS[theme][mode]
		equipped_tools[theme] = slots
		var m := str(active_tool_mode.get(theme, "ranged"))
		active_tool_mode[theme] = "melee" if m == "melee" else "ranged"


## 그 테마·모드에 장착된 도구 id (항상 유효한 값)
func tool_id_for(theme: String, mode: String) -> String:
	theme = "forest" if theme_key_of(theme) == "forest" else "sea"
	mode = "melee" if mode == "melee" else "ranged"
	var slots: Variant = equipped_tools.get(theme)
	if slots is Dictionary and EQUIPMENT.has(str((slots as Dictionary).get(mode, ""))):
		return str(slots[mode])
	ensure_default_tools()
	return str(DEFAULT_TOOLS[theme][mode])


## 그 테마·모드의 도구 종류 (harpoon / net / bow / bugnet)
func tool_kind_for(theme: String, mode: String) -> String:
	return str(TOOL_KIND.get(tool_id_for(theme, mode), "harpoon"))


func get_tool_mode(theme: String) -> String:
	theme = "forest" if theme_key_of(theme) == "forest" else "sea"
	return "melee" if str(active_tool_mode.get(theme, "ranged")) == "melee" else "ranged"


func set_tool_mode(theme: String, mode: String) -> void:
	theme = "forest" if theme_key_of(theme) == "forest" else "sea"
	mode = "melee" if mode == "melee" else "ranged"
	if active_tool_mode.get(theme) == mode:
		return
	active_tool_mode[theme] = mode
	save_data()


# ───────────────────────── 진행 API ─────────────────────────

func add_pearls(n: int) -> void:
	if n <= 0:
		return
	total_pearls += n
	save_data()
	pearls_changed.emit(total_pearls)


func add_acorns(n: int) -> void:
	if n <= 0:
		return
	acorns += n
	save_data()
	acorns_changed.emit(acorns)


## 테마의 재화를 더한다 ("forest" = 도토리, 그 밖 = 진주)
func add_currency(theme_id: String, n: int) -> void:
	if theme_id == "forest":
		add_acorns(n)
	else:
		add_pearls(n)


func get_currency(theme_id: String) -> int:
	return acorns if theme_id == "forest" else total_pearls


## 테마의 재화를 쓴다. 모자라면 false.
func spend_currency(theme_id: String, amount: int) -> bool:
	if theme_id != "forest":
		return spend_pearls(amount)
	if amount < 0 or acorns < amount:
		return false
	if amount > 0:
		acorns -= amount
		save_data()
		acorns_changed.emit(acorns)
	return true


## 단어를 도감에 등록한다. 새로 등록됐으면 true.
func unlock_word(word: String) -> bool:
	if unlocked_words.has(word) or WordDatabase.get_word(word).is_empty():
		return false
	unlocked_words.append(word)
	save_data()
	words_changed.emit(unlocked_words)
	check_friend_unlocks()
	return true


## 오늘 날짜 번호 (기기 현지 시각 기준, 하루에 1씩 커진다). 복습 날짜는 모두 이 번호로 센다.
func today() -> int:
	return floori(Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system()) / 86400.0) + day_offset


static func _lang_key(lang: String) -> String:
	return "en" if lang == "en" else "ko"


## 단어의 학습 기록 (없으면 모두 0). 읽기 전용 사본.
func word_stat(word: String, lang: String) -> Dictionary:
	var st: Dictionary = (word_stats[_lang_key(lang)] as Dictionary).get(word, {})
	return {"done": int(st.get("done", 0)), "wrong": int(st.get("wrong", 0)), "review": bool(st.get("review", false)),
		"level": int(st.get("level", 0)), "due": int(st.get("due", 0)), "first": int(st.get("first", 0)),
		"star": bool(st.get("star", false))}


## 단어를 풀다가 다른 글자를 잡았다 → 오답 +1, 복습 대상으로 표시 (도중에 그만둬도 남게 즉시 저장).
func record_word_wrong(word: String, lang: String) -> void:
	var st := word_stat(word, lang)
	st.wrong += 1
	st.review = true
	word_stats[_lang_key(lang)][word] = st
	_count_today("wrong", lang)
	save_data()


## 단어 완성 → 횟수 +1, 다음 복습 날짜를 정한다. 돌려주는 값 = 처음으로 완전히 익혔을 때의 보너스 재화 (아니면 0).
## 오답 없음(clean): 복습 날이 됐으면 level +1 → REVIEW_DAYS 뒤에 다시. 아직 날이 안 됐으면 그대로 둔다.
## 힌트를 보고 풀었으면(hinted) level 은 그대로, 내일 다시. 오답이 있었으면 level -1, 오늘 다시.
func record_word_done(word: String, lang: String, clean: bool, hinted: bool = false) -> int:
	var st := word_stat(word, lang)
	var day := today()
	var bonus := 0
	_count_today("new" if st.done == 0 else "again", lang)
	st.done += 1
	if st.first == 0:
		st.first = day
	if not clean:
		st.level = maxi(0, st.level - 1)
		st.due = day
	else:
		st.review = false
		if hinted and st.level > 0:
			st.due = day + 1
		elif st.level == 0 or st.due <= day:
			st.level = mini(st.level + 1, MASTER_LEVEL)
			st.due = day + int(REVIEW_DAYS[st.level])
		if st.level >= MASTER_LEVEL and not st.star:
			st.star = true
			bonus = MASTER_BONUS
	word_stats[_lang_key(lang)][word] = st
	if bonus > 0 and star_count() % MASTER_MILESTONE == 0:
		bonus += MASTER_MILESTONE_BONUS
	save_data()
	return bonus


## 완전히 익힌 단어(별) 수. lang "" = 한글 + 영어.
func star_count(lang: String = "") -> int:
	var n := 0
	for l: String in word_stats:
		if lang == "" or l == lang:
			for st: Dictionary in (word_stats[l] as Dictionary).values():
				n += 1 if bool(st.get("star", false)) else 0
	return n


## 한 번이라도 완성한 단어 (이 언어로)
func learned_words(lang: String) -> Array[String]:
	var out: Array[String] = []
	for w: String in word_stats[_lang_key(lang)]:
		if is_learned(w, lang):
			out.append(w)
	return out


func is_learned(word: String, lang: String) -> bool:
	return word_stat(word, lang).done > 0


## 익숙한 단어: 복습을 한 번 이상 통과했다.
func is_known(word: String, lang: String) -> bool:
	var st := word_stat(word, lang)
	return st.level >= KNOWN_LEVEL and not st.review


func is_mastered(word: String, lang: String) -> bool:
	return word_stat(word, lang).star


## 틀렸던 단어라 다시 풀어야 한다
func needs_review(word: String, lang: String) -> bool:
	return bool(word_stat(word, lang).review)


## 다시 낼 때가 된 단어: 틀렸거나, 배운 뒤 복습 날짜가 됐다
func is_due(word: String, lang: String) -> bool:
	var st := word_stat(word, lang)
	return st.review or (st.done > 0 and st.due <= today())


## 캠프 놀이 문제 하나의 결과. mark_review = 뜻을 몰라 틀렸다 → 탐험에서 다시 낸다.
func record_quiz(word: String, lang: String, ok: bool, mark_review: bool) -> void:
	_count_today("quiz_ok" if ok else "quiz_no", lang)
	if not ok and mark_review and is_learned(word, lang):
		word_stats[_lang_key(lang)][word] = word_stat(word, lang).merged({"review": true}, true)
	save_data()


## 헷갈린 글자 짝 기록 (정답 → 잡은 글자). 저장은 곧이어 부르는 record_* 가 한다.
func record_confusion(expected: String, caught: String, lang: String) -> void:
	if expected == "" or caught == "" or expected == caught:
		return
	var key := expected + ">" + caught
	var by_pair: Dictionary = confusions[_lang_key(lang)]
	by_pair[key] = int(by_pair.get(key, 0)) + 1


## 많이 헷갈린 순서로 [정답, 잡은 글자, 횟수]
func top_confusions(lang: String, count: int) -> Array:
	var by_pair: Dictionary = confusions[_lang_key(lang)]
	var out: Array = []
	for key: String in by_pair:
		var p := key.split(">")
		out.append([p[0], p[1], int(by_pair[key])])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2])
	return out.slice(0, count)


## 하루 학습량 (LOG_DAYS 일치만 남긴다)
func _count_today(what: String, lang: String) -> void:
	var log_of: Dictionary = daily_log[_lang_key(lang)]
	var key := str(today())
	var row := day_log(today(), lang)
	row[what] += 1
	log_of[key] = row
	for k: String in log_of.keys():
		if int(k) <= today() - LOG_DAYS:
			log_of.erase(k)


func day_log(day: int, lang: String) -> Dictionary:
	var row: Dictionary = (daily_log[_lang_key(lang)] as Dictionary).get(str(day), {})
	var out := {}
	for k: String in LOG_KEYS:
		out[k] = int(row.get(k, 0))
	return out


## 놀이 한 판을 끝낸 보상. 하루 PLAY_REWARD_MAX 번까지만 준다 (탐험이 중심이 되게).
func claim_play_reward(theme_id: String) -> int:
	if play_reward_day != today():
		play_reward_day = today()
		play_reward_count = 0
	if play_reward_count >= PLAY_REWARD_MAX:
		return 0
	play_reward_count += 1
	add_currency(theme_id, 1)
	return 1


func is_unlocked(word: String) -> bool:
	return unlocked_words.has(word)


## 진주를 amount 만큼 쓴다. 모자라면 아무것도 바꾸지 않고 false.
func spend_pearls(amount: int) -> bool:
	if amount < 0 or total_pearls < amount:
		return false
	if amount > 0:
		total_pearls -= amount
		save_data()
		pearls_changed.emit(total_pearls)
	return true


func get_level(type: String) -> int:
	if FOREST_GEAR.has(type):
		return int(get(type + "_level"))
	return int(upgrade_levels.get(type, 1))


## 다음 레벨 강화 비용. 최고 단계이거나 없는 장비면 -1.
func upgrade_cost(type: String) -> int:
	if not (upgrade_levels.has(type) or FOREST_GEAR.has(type)) or get_level(type) >= MAX_UPGRADE_LEVEL:
		return -1
	return int(UPGRADE_COSTS[get_level(type) + 1])


## 장비를 한 단계 강화한다 (바다 장비 = 진주, 숲 장비 = 도토리 차감 + 즉시 저장). 성공하면 true.
func upgrade_equipment(type: String) -> bool:
	var cost := upgrade_cost(type)
	var forest := FOREST_GEAR.has(type)
	if cost < 0 or not spend_currency("forest" if forest else "ocean", cost):
		return false
	if forest:
		set(type + "_level", get_level(type) + 1)
	else:
		upgrade_levels[type] = get_level(type) + 1
	save_data()
	upgrades_changed.emit(upgrade_levels)
	return true


func has_costume(id: String) -> bool:
	return unlocked_costumes.has(id)


## 코스튬을 산다 — 그 아이템 소속 테마의 재화(바다 진주 / 숲 도토리)로 (이미 있으면 true, 모자라면 false).
func unlock_costume(id: String) -> bool:
	if not COSTUMES.has(id):
		return false
	if has_costume(id):
		return true
	if is_capture_item(id):
		return false                              # 포획 보상 아이템은 살 수 없다
	if not spend_currency(currency_theme_of(id), int(COSTUMES[id].price)):
		return false
	unlocked_costumes.append(id)
	save_data()
	costume_changed.emit(equipped_for(), unlocked_costumes)
	check_and_award_sets()
	return true


## 세트 구성품을 모두 가진 테마 세트를 1회만 완성 처리하고 세트당 진주 SET_BONUS 개를 준다.
## 새로 완성된 세트 id 목록을 돌려준다 (없으면 빈 배열).
func check_and_award_sets() -> Array[String]:
	var done: Array[String] = []
	for set_id: String in SET_ORDER:
		if completed_sets.has(set_id):
			continue
		if set_progress(set_id) >= (THEME_SETS[set_id].items as Array).size():
			completed_sets.append(set_id)
			if not THEME_SETS[set_id].has("captures"):     # 포획 세트는 해금 팝업이 보상 (보너스·배너 없음)
				done.append(set_id)
	if done.is_empty():
		return done
	for set_id in done:
		add_currency(theme_id_of_key(str(THEME_SETS[set_id].get("theme", "sea"))), SET_BONUS)   # 세트 테마의 재화로 보너스
	sets_completed.emit(done)
	return done


## 세트 구성품 중 가진 개수
func set_progress(set_id: String) -> int:
	var n := 0
	for id: String in THEME_SETS[set_id].items:
		if unlocked_costumes.has(id):
			n += 1
	return n


## 코스튬을 사는 재화의 테마 id ("ocean" 진주 / "forest" 도토리) = 아이템 소속 테마
func currency_theme_of(id: String) -> String:
	return theme_id_of_key(theme_of(id)) if COSTUMES.get(id, {}).has("theme") else camp_theme


## 아이템 소속 테마 키 ("sea" / "forest", "none" 등 공용은 "")
static func theme_of(id: String) -> String:
	return str(COSTUMES.get(id, {}).get("theme", ""))


## 테마 id("ocean"/"forest") → 아이템 테마 키("sea"/"forest")
static func theme_key_of(theme_id: String) -> String:
	return "forest" if theme_id == "forest" else "sea"


## 아이템 테마 키("sea"/"forest") → 테마 id("ocean"/"forest")
static func theme_id_of_key(key: String) -> String:
	return "forest" if key == "forest" else "ocean"


## 이 테마(id 또는 키, "" = 지금 캠프 테마)의 아이템인가 (공용 "none" 은 어디서나 true)
static func item_in_theme(id: String, theme: String) -> bool:
	var t := theme_of(id)
	return t == "" or t == "all" or t == theme_key_of(theme)


## 테마별 착용 사전 (theme: "ocean"/"forest"/"sea", "" = 지금 캠프 테마). 돌려준 사전을 고치면 그 테마 착용이 바뀐다.
func equipped_for(theme: String = "") -> Dictionary:
	if theme == "":
		theme = camp_theme
	return equipped_forest if theme == "forest" else equipped_sea


static func slot_of(id: String) -> String:
	return str(COSTUMES[id].slot) if COSTUMES.has(id) else ""


## 그 부위에 입은 아이템 (theme "" = 지금 캠프 테마). 다른 테마 아이템이 섞여 있으면 "none" 으로 본다.
func equipped_in(slot: String, theme: String = "") -> String:
	var id := str(equipped_for(theme).get(slot, "none"))
	return id if item_in_theme(id, theme if theme != "" else camp_theme) else "none"


func is_equipped(id: String, theme: String = "") -> bool:
	var slot := slot_of(id)
	return slot != "" and equipped_in(slot, theme) == id


## 가진 아이템을 지금 테마의 그 부위에 입힌다 (다른 부위는 그대로).
## 부위가 안 맞거나, 없는 아이템이거나, 다른 테마 아이템이면 false.
func equip_slot_item(slot: String, item_id: String) -> bool:
	if not SLOTS.has(slot):
		return false
	if item_id == "none":
		return unequip_slot(slot)
	if slot_of(item_id) != slot or not has_costume(item_id) or not item_in_theme(item_id, camp_theme):
		return false
	equipped_for()[slot] = item_id
	save_data()
	costume_changed.emit(equipped_for(), unlocked_costumes)
	return true


## 지금 테마의 그 부위를 비운다.
func unequip_slot(slot: String) -> bool:
	if not SLOTS.has(slot):
		return false
	equipped_for()[slot] = "none"
	save_data()
	costume_changed.emit(equipped_for(), unlocked_costumes)
	return true


## 지금 테마의 모든 부위를 비운다 (다른 테마 착용은 그대로).
func unequip_all() -> void:
	var eq := equipped_for()
	for slot: String in SLOTS:
		eq[slot] = "none"
	save_data()
	costume_changed.emit(equipped_for(), unlocked_costumes)


## (호환용) 아이템 id 만으로 입기 — 자기 부위에 입힌다. "none" 이면 모두 벗기.
func equip_costume(id: String) -> bool:
	if id == "none":
		unequip_all()
		return true
	return equip_slot_item(slot_of(id), id)


func set_muted(m: bool) -> void:
	is_muted = m
	save_data()


## BGM 볼륨 (0~1). save=false 면 값만 바꾸고 저장은 미룬다 (슬라이더를 끄는 동안 매 틱 쓰지 않게).
func set_bgm_volume(v: float, save: bool = true) -> void:
	bgm_volume = clampf(v, 0.0, 1.0)
	if save:
		save_data()


func set_camp_theme(theme_id: String) -> void:
	if theme_id not in ["ocean", "forest"] or theme_id == camp_theme:
		return
	camp_theme = theme_id
	save_data()
	costume_changed.emit(equipped_for(), unlocked_costumes)    # 테마별 착용으로 마네킹·다이버 외형을 다시 그린다


## 학습 언어 전환 ("ko" / "en"). 바뀌면 즉시 저장.
func set_learning_lang(lang: String) -> void:
	if lang not in ["ko", "en"] or lang == learning_lang:
		return
	learning_lang = lang
	save_data()
	learning_lang_changed.emit(learning_lang)


# ───────────────────────── 친구 해금 ─────────────────────────

## 기본 5종은 항상, 아기 동물은 해금된 뒤에만 true
func is_character_unlocked(char_id: String) -> bool:
	return BASE_CHARACTERS.has(char_id) or unlocked_friends.has(char_id)


## 해금에 필요한 도감 단어 수 (기본 친구 = 0)
static func friend_required_words(char_id: String) -> int:
	return int(FRIEND_UNLOCK_WORDS.get(char_id, 0))


## 지금 도감 단어 수로 새로 조건을 채운 아기 동물을 해금하고 friends_unlocked 를 알린다.
func check_friend_unlocks() -> Array[String]:
	var done: Array[String] = []
	for id: String in CHARACTERS:
		if FRIEND_UNLOCK_WORDS.has(id) and not unlocked_friends.has(id) \
				and unlocked_words.size() >= friend_required_words(id):
			unlocked_friends.append(id)
			done.append(id)
	if not done.is_empty():
		save_data()
		friends_unlocked.emit(done)
	return done


## (설정 · 테스트) 아기 동물 6종을 모두 해금한다. 새로 열린 친구는 축하 팝업도 뜬다.
func debug_unlock_all_friends() -> void:
	var done: Array[String] = []
	for id: String in FRIEND_UNLOCK_WORDS:
		if not unlocked_friends.has(id):
			unlocked_friends.append(id)
			done.append(id)
	save_data()
	character_changed.emit(selected_character)
	if not done.is_empty():
		friends_unlocked.emit(done)


## (설정 · 테스트) 아기 동물 6종을 다시 잠근다 (도감 단어는 그대로 — 다음 단어 완성 때 조건대로 다시 열린다).
func debug_reset_friends() -> void:
	unlocked_friends.clear()
	if not is_character_unlocked(selected_character):
		selected_character = "cat"
	save_data()
	character_changed.emit(selected_character)


# ───────────────────────── 포획 보상 모자·망토 ─────────────────────────

## 누적 포획 수로 해금되는 아이템인가 (친구 체형 맞춤으로 그린다)
static func is_capture_item(id: String) -> bool:
	return COSTUMES.get(id, {}).has("captures")


static func is_cape(id: String) -> bool:
	return CAPE_IDS.has(id)


## 해금에 필요한 누적 포획 수 (포획 아이템이 아니면 0)
static func capture_required(id: String) -> int:
	return int(COSTUMES.get(id, {}).get("captures", 0))


## 정답 음절을 잡을 때마다 (OceanWorld) — 조건을 채운 세트를 해금한다.
func add_capture(n: int = 1) -> void:
	total_captures += n
	if check_capture_unlocks().is_empty():
		save_data()


## 누적 포획 수로 새로 조건을 채운 세트의 모자·망토를 해금하고 costume_sets_unlocked 를 알린다.
func check_capture_unlocks() -> Array[String]:
	var done: Array[String] = []
	for set_id: String in CAPTURE_SET_ORDER:
		if total_captures < int(THEME_SETS[set_id].captures):
			continue
		var fresh := false
		for id: String in THEME_SETS[set_id].items:
			if not unlocked_costumes.has(id):
				unlocked_costumes.append(id)
				if not new_costumes.has(id):
					new_costumes.append(id)
				fresh = true
		if fresh:
			done.append(set_id)
	if done.is_empty():
		return done
	check_and_award_sets()
	save_data()
	costume_changed.emit(equipped_for(), unlocked_costumes)
	costume_sets_unlocked.emit(done)
	return done


## 옷장에서 눌러 봤으면 NEW 뱃지를 뗀다.
func mark_costume_seen(id: String) -> void:
	if new_costumes.has(id):
		new_costumes.erase(id)
		save_data()


## (설정 · 테스트) 포획 세트 5종을 모두 해금 (누적 포획 수를 마지막 조건까지 채운다 — 축하 팝업도 뜬다).
func debug_unlock_capture_costumes() -> void:
	total_captures = maxi(total_captures, capture_required(CAPE_IDS[-1]))
	if check_capture_unlocks().is_empty():
		save_data()


## (설정 · 테스트) 포획 세트를 다시 잠그고 누적 포획 수를 0 으로 (입고 있던 것도 벗긴다).
func debug_reset_capture_costumes() -> void:
	total_captures = 0
	for set_id: String in CAPTURE_SET_ORDER:
		completed_sets.erase(set_id)
		for id: String in THEME_SETS[set_id].items:
			unlocked_costumes.erase(id)
			new_costumes.erase(id)
			for eq: Dictionary in [equipped_sea, equipped_forest]:
				for slot: String in SLOTS:
					if str(eq[slot]) == id:
						eq[slot] = "none"
	save_data()
	costume_changed.emit(equipped_for(), unlocked_costumes)


func select_character(char_id: String) -> bool:
	if not CHARACTERS.has(char_id) or not is_character_unlocked(char_id):
		return false
	selected_character = char_id
	save_data()
	character_changed.emit(selected_character)
	return true


# ───────────────────────── 파일 ─────────────────────────

func _snapshot() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"total_pearls": total_pearls,
		"acorns": acorns,
		"forest_net_level": forest_net_level,
		"forest_bow_level": forest_bow_level,
		"forest_shoes_level": forest_shoes_level,
		"unlocked_words": unlocked_words,
		"word_stats": word_stats,
		"words_since_review": words_since_review,
		"confusions": confusions,
		"daily_log": daily_log,
		"play_reward_day": play_reward_day,
		"play_reward_count": play_reward_count,
		"equipped_sea": equipped_sea,
		"equipped_forest": equipped_forest,
		"selected_character": selected_character,
		"unlocked_friends": unlocked_friends,
		"total_captures": total_captures,
		"new_costumes": new_costumes,
		"upgrade_levels": upgrade_levels,
		"unlocked_costumes": unlocked_costumes,
		"completed_sets": completed_sets,
		"is_muted": is_muted,
		"learning_lang": learning_lang,
		"bgm_volume": bgm_volume,
		"camp_theme": camp_theme,
		"equipped_tools": equipped_tools,
		"active_tool_mode": active_tool_mode,
		"stories_done": stories_done,
		"last_backup_day": last_backup_day,
	}


func save_data() -> bool:
	return _write_save(JSON.stringify(_snapshot(), "\t"))


func _write_save(text: String) -> bool:
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("저장 실패: %s (%s)" % [tmp, error_string(FileAccess.get_open_error())])
		return false
	var stored := f.store_string(text)
	f.close()
	if not stored:                                 # 저장 공간 부족 등 — 멀쩡한 기존 파일을 덮지 않는다
		push_warning("저장 실패: %s" % tmp)
		return false
	if FileAccess.file_exists(save_path):          # 직전 저장을 백업으로 남긴다 (load_data 가 깨진 파일 대신 읽는다)
		DirAccess.copy_absolute(save_path, save_path + ".bak")
	if DirAccess.rename_absolute(tmp, save_path) != OK:
		# 바꿔치기가 안 되는 환경이면 직접 덮어쓴다
		var g := FileAccess.open(save_path, FileAccess.WRITE)
		if g == null:
			push_warning("저장 실패: %s" % save_path)
			return false
		g.store_string(text)
		g.close()
	return true


# ───────────────────────── 파일 백업 ─────────────────────────

## 부모님이 파일로 간직할 백업 글. 다른 기기에서 read_backup → restore_backup 으로 되살린다.
func make_backup() -> String:
	return JSON.stringify({"app": BACKUP_APP, "backup": 1, "day": today(), "save": _snapshot()})


## 백업 파일 내용을 확인한다. 이 앱의 백업이 아니면 빈 Dictionary. (값 하나하나는 load_data 가 다시 거른다)
func read_backup(text: String) -> Dictionary:
	if text.length() > BACKUP_MAX:
		return {}
	var json := JSON.new()
	if json.parse(text.strip_edges().trim_prefix("\ufeff")) != OK or not (json.data is Dictionary):
		return {}
	var d: Dictionary = json.data
	var data: Variant = d.get("save")
	if str(d.get("app", "")) != BACKUP_APP or not (data is Dictionary) or not (data.get("unlocked_words") is Array) \
			or not (data.get("word_stats") is Dictionary) or _count_of(data.get("version")) > SAVE_VERSION:
		return {}
	return {"day": _count_of(d.get("day")), "words": (data.unlocked_words as Array).size(), "save": data}


## read_backup 으로 확인한 기록으로 바꾼다. 쓰지 못하면 지금 기록을 그대로 두고 false.
func restore_backup(backup: Dictionary) -> bool:
	if not (backup.get("save") is Dictionary) or not _write_save(JSON.stringify(backup.save, "\t")):
		return false
	load_data()
	last_backup_day = maxi(last_backup_day, mini(_count_of(backup.get("day")), today()))
	return save_data()


func mark_backup() -> void:
	last_backup_day = today()
	save_data()


## 놀이 횟수 기록 (LOG_KEYS 의 write / say / story)
func count_play(what: String, lang: String) -> void:
	_count_today(what, lang)
	save_data()


func finish_story(id: String, lang: String) -> void:
	var done: Array = stories_done[_lang_key(lang)]
	if not done.has(id):
		done.append(id)
	count_play("story", lang)


func is_story_done(id: String, lang: String) -> bool:
	return (stories_done[_lang_key(lang)] as Array).has(id)


## 저장 파일의 횟수 값 (숫자가 아니거나 음수면 0)
static func _count_of(v: Variant) -> int:
	return maxi(0, int(v)) if v is int or v is float else 0


## 저장 파일 하나를 읽는다. 없거나 깨졌으면 빈 Dictionary.
static func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not (json.data is Dictionary):
		return {}
	return json.data


## 간격 복습이 없던 때의 기록 옮기기: 완성한 단어는 level 1 로 보고, 한꺼번에 몰리지 않게 며칠에 나눠 복습 날을 준다.
## 학습 기록조차 없던 때 도감에 모은 단어는 한글로 한 번 완성한 것으로 친다.
func _migrate_review_days() -> void:
	for w in unlocked_words:
		if not word_stats.ko.has(w) and not word_stats.en.has(w):
			word_stats.ko[w] = {"done": 1, "wrong": 0, "review": false, "level": 0, "due": 0, "first": 0, "star": false}
	for lang: String in word_stats:
		var i := 0
		for st: Dictionary in (word_stats[lang] as Dictionary).values():
			if st.done > 0 and st.due == 0:
				st.level = maxi(1, st.level)
				st.due = today() + floori(i / float(MIGRATE_PER_DAY)) % 14
				i += 1


## 저장 파일을 읽는다. 없거나 깨졌으면 백업(.bak)으로 되살리고, 그것도 없으면 기본값으로 시작한다
## (값마다 형식을 확인해 받아들인다). 깨진 파일은 .corrupt 로 옮겨 두어 백업을 덮어쓰지 않는다.
func load_data() -> void:
	var d := _read_save(save_path)
	var recovered := false
	if d.is_empty():
		if FileAccess.file_exists(save_path):
			DirAccess.rename_absolute(save_path, save_path + ".corrupt")
		d = _read_save(save_path + ".bak")
		if d.is_empty():
			return
		recovered = true
		push_warning("저장 파일을 읽을 수 없어 백업으로 되살립니다: %s" % save_path)
	total_pearls = maxi(0, int(d.get("total_pearls", 0)))
	acorns = maxi(0, int(d.get("acorns", 0)))
	for g: String in FOREST_GEAR:
		set(g + "_level", clampi(int(d.get(g + "_level", 1)), 1, MAX_UPGRADE_LEVEL))
	unlocked_words.clear()
	var words: Variant = d.get("unlocked_words", [])
	if words is Array:
		for w: Variant in words:
			if w is String and not unlocked_words.has(w) and not WordDatabase.get_word(w).is_empty():
				unlocked_words.append(w)
	# 학습 기록: 구버전 세이브에는 없다 → 빈 기록. 모르는 단어·깨진 값은 버린다.
	word_stats = {"ko": {}, "en": {}}
	var stats: Variant = d.get("word_stats", {})
	for lang: String in word_stats:
		var by_word: Variant = (stats as Dictionary).get(lang) if stats is Dictionary else null
		if not (by_word is Dictionary):
			continue
		for w: Variant in by_word:
			var st: Variant = by_word[w]
			if w is String and st is Dictionary and not WordDatabase.get_word(w).is_empty():
				word_stats[lang][w] = {"done": _count_of(st.get("done")), "wrong": _count_of(st.get("wrong")),
					"review": st.get("review") is bool and st.get("review"),
					"level": mini(_count_of(st.get("level")), MASTER_LEVEL),
					"due": mini(_count_of(st.get("due")), today() + int(REVIEW_DAYS[MASTER_LEVEL])),
					"first": _count_of(st.get("first")), "star": st.get("star") is bool and st.get("star")}
	_migrate_review_days()
	confusions = {"ko": {}, "en": {}}
	daily_log = {"ko": {}, "en": {}}
	var conf: Variant = d.get("confusions", {})
	var logs: Variant = d.get("daily_log", {})
	for lang: String in confusions:
		var pairs: Variant = (conf as Dictionary).get(lang) if conf is Dictionary else null
		if pairs is Dictionary:
			for k: Variant in pairs:
				if k is String and (k as String).split(">").size() == 2:
					confusions[lang][k] = _count_of(pairs[k])
		var days: Variant = (logs as Dictionary).get(lang) if logs is Dictionary else null
		if days is Dictionary:
			for k: Variant in days:
				if k is String and (k as String).is_valid_int() and days[k] is Dictionary:
					var row := {}
					for what: String in LOG_KEYS:
						row[what] = _count_of((days[k] as Dictionary).get(what))
					daily_log[lang][k] = row
	stories_done = {"ko": [], "en": []}
	var read: Variant = d.get("stories_done", {})
	for lang: String in stories_done:
		var ids: Variant = (read as Dictionary).get(lang) if read is Dictionary else null
		if ids is Array:
			for id: Variant in ids:
				if id is String and StoryDatabase.STORIES.has(id) and not stories_done[lang].has(id):
					stories_done[lang].append(id)
	last_backup_day = mini(_count_of(d.get("last_backup_day")), today())
	play_reward_day = _count_of(d.get("play_reward_day"))
	play_reward_count = _count_of(d.get("play_reward_count"))
	words_since_review = _count_of(d.get("words_since_review"))
	# 코스튬: 구버전 세이브에는 unlocked_costumes 가 없다 → 기본 ["none"]. 모르는 id 는 버린다.
	unlocked_costumes = ["none"]
	var costumes: Variant = d.get("unlocked_costumes", [])
	if costumes is Array:
		for c: Variant in costumes:
			if c is String and COSTUMES.has(c) and not unlocked_costumes.has(c):
				unlocked_costumes.append(c)
	# 테마 세트: 구버전 세이브에는 없다 → []. 모르는 세트 id 는 버린다.
	is_muted = bool(d.get("is_muted", false))
	learning_lang = "en" if str(d.get("learning_lang", "ko")) == "en" else "ko"
	bgm_volume = clampf(float(d.get("bgm_volume", 0.5)), 0.0, 1.0)
	camp_theme = "forest" if str(d.get("camp_theme", "ocean")) == "forest" else "ocean"
	var et: Variant = d.get("equipped_tools", {})
	equipped_tools = (et as Dictionary).duplicate(true) if et is Dictionary else {}
	var am: Variant = d.get("active_tool_mode", {})
	active_tool_mode = (am as Dictionary).duplicate() if am is Dictionary else {}
	ensure_default_tools()                     # 구버전·깨진 세이브여도 바다/숲 원거리·근거리 슬롯을 모두 채운다
	completed_sets.clear()
	var sets: Variant = d.get("completed_sets", [])
	if sets is Array:
		for sid: Variant in sets:
			if sid is String and THEME_SETS.has(sid) and not completed_sets.has(sid):
				completed_sets.append(sid)
	# 착용: 테마별 equipped_sea / equipped_forest {부위: id}. 갖고 있지 않거나, 부위·테마가 맞지 않는 값은 "none".
	# 구버전(공용 equipped_costumes / 단일 equipped_costume)은 아이템 소속 테마의 사전으로 나눠 옮긴다.
	equipped_sea = DEFAULT_EQUIPPED.duplicate()
	equipped_forest = DEFAULT_EQUIPPED.duplicate()
	var sources: Array = [[d.get("equipped_sea", {}), "sea"], [d.get("equipped_forest", {}), "forest"]]
	if not d.has("equipped_sea") and not d.has("equipped_forest"):
		sources = [[d.get("equipped_costumes", {}), ""]]
		var legacy := str(d.get("equipped_costume", "none"))
		if slot_of(legacy) != "":
			sources.append([{slot_of(legacy): legacy}, ""])
	for src: Array in sources:
		if not (src[0] is Dictionary):
			continue
		for slot: String in SLOTS:
			var id := str((src[0] as Dictionary).get(slot, "none"))
			var key := theme_of(id)
			if id == "none" or slot_of(id) != slot or not unlocked_costumes.has(id) or key == "":
				continue
			if src[1] != "" and key != "all" and src[1] != key:
				continue                                   # 다른 테마 사전에 잘못 들어간 아이템은 버린다
			if key == "all":                               # 공용 아이템은 들어 있던 사전 그대로 (구버전은 바다)
				key = "sea" if src[1] == "" else str(src[1])
			var dst := equipped_forest if key == "forest" else equipped_sea
			if str(dst[slot]) == "none":
				dst[slot] = id
	unlocked_friends.clear()
	var fr: Variant = d.get("unlocked_friends", [])
	if fr is Array:
		for c: Variant in fr:
			if c is String and FRIEND_UNLOCK_WORDS.has(c) and not unlocked_friends.has(c):
				unlocked_friends.append(c)
	total_captures = maxi(0, int(d.get("total_captures", 0)))
	new_costumes.clear()
	var nc: Variant = d.get("new_costumes", [])
	if nc is Array:
		for c: Variant in nc:
			if c is String and unlocked_costumes.has(c) and not new_costumes.has(c):
				new_costumes.append(c)
	selected_character = str(d.get("selected_character", "cat"))
	if not CHARACTERS.has(selected_character) or not is_character_unlocked(selected_character):
		selected_character = "cat"
	upgrade_levels = DEFAULT_UPGRADES.duplicate()
	var up: Variant = d.get("upgrade_levels", {})
	if up is Dictionary:
		for k: String in upgrade_levels:
			if (up as Dictionary).has(k):
				upgrade_levels[k] = clampi(int(up[k]), 1, MAX_UPGRADE_LEVEL)
	if recovered:
		save_data()                                # 되살린 내용으로 저장 파일을 다시 만든다
