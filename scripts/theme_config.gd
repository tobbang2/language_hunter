class_name ThemeConfig
extends RefCounted
## 탐험 테마별 환경 설정 묶음 — 월드 배경색·이동 상단 경계·출제 단어 태그·BGM·캐릭터 모드.
## 월드/HUD/다이버는 하드코딩 대신 OceanWorld.current_theme 의 값을 읽는다.

var theme_id := "ocean"            # "ocean" / "forest"
var environment_mode := "ocean"    # CatDiver.set_environment_mode() 에 넘기는 값
var display_name_ko := ""
var display_name_en := ""
var theme_short_ko := ""           # HUD 뱃지용 짧은 이름 (푸른 바다 / 초록 숲)
var theme_short_en := ""           # 영어 UI 뱃지 이름 (Blue Ocean / Green Forest)
var word_theme_tag := "ocean"      # WordDatabase.get_words(tier, tag) — "all" 단어는 항상 포함
var sky_color := Color.WHITE       # 하늘 위쪽
var sky_horizon_color := Color.WHITE   # 하늘 아래쪽(지평선) — 그라데이션 끝색·미니맵 하늘 띠
var upper_bg_color := Color.WHITE  # 탐험 영역 위쪽(바다: 수면 바로 아래 햇빛 물빛)
var lower_bg_color := Color.BLACK  # 탐험 영역 가장 깊은 곳(바다: 심해 바닥)
var floor_color := Color.WHITE     # 활성 영역 바닥(바다: 모래)
var top_boundary_y := 175.0        # 캐릭터가 올라갈 수 있는 최소 Y (바다: 수면 아래 / 숲: 숲길 상단)
var bgm_type := "ocean"            # "ocean" / "forest"
## 난이도별 활성 맵 크기 (기본 화면 683x512 배율). 만 4세가 빈 공간을 오래 헤매지 않도록 작게 잡는다.
var tier_scale := {1: Vector2(1.35, 1.25), 2: Vector2(1.75, 1.55), 3: Vector2(2.20, 1.80)}


static func create_ocean() -> ThemeConfig:
	var t := ThemeConfig.new()
	t.theme_id = "ocean"
	t.environment_mode = "ocean"
	t.display_name_ko = "바닷속 탐험"
	t.display_name_en = "Ocean Dive"
	t.theme_short_ko = "푸른 바다"
	t.theme_short_en = "Blue Ocean"
	t.word_theme_tag = "ocean"
	t.sky_color = Color("7cc8f5")
	t.sky_horizon_color = Color("d6f2ff")
	t.upper_bg_color = Color("63d6ea")
	t.lower_bg_color = Color("0d1a33")
	t.floor_color = Color("e8cf94")
	t.top_boundary_y = 175.0
	t.bgm_type = "ocean"
	return t


static func create_forest() -> ThemeConfig:
	var t := ThemeConfig.new()
	t.theme_id = "forest"
	t.environment_mode = "forest"
	t.display_name_ko = "숲속 탐험"
	t.display_name_en = "Forest Trek"
	t.theme_short_ko = "초록 숲"
	t.theme_short_en = "Green Forest"
	t.word_theme_tag = "forest"
	t.sky_color = Color("8fd3ff")
	t.sky_horizon_color = Color("e4f7d2")
	t.upper_bg_color = Color("7cc36a")
	t.lower_bg_color = Color("2f5a2c")
	t.floor_color = Color("a0703f")
	t.top_boundary_y = 160.0
	t.bgm_type = "forest"
	return t
