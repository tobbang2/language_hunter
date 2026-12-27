class_name OceanWorld
extends Node2D
## 〈바닷속 한글 탐험〉 바다 월드
## 하늘·수면·다이빙 보트·5대 바이옴 배경과 도트 오브젝트를 전부 코드(Rect 픽셀)로 그린다.
## 카메라 화면 영역 안의 배경/오브젝트만 그리는 뷰포트 컬링을 적용한다.
## 바이옴 판정은 전부 get_biome_at() 하나로만 한다 (배경 수색·오브젝트 배치·HUD 뱃지·미니맵).

const WORLD_W := 3415.0
const WORLD_H := 2560.0
const SURFACE_Y := 140.0
const BOAT_POS := Vector2(340, 135)
const P := 4.0            # 도트 1칸 크기(px)
const BAND := 8.0         # 하늘 그라데이션 밴드 높이(px)
const CULL_MARGIN := 48.0
## 지금 탐험 중인 테마 — 배경 팔레트·상단 경계·출제 단어 태그·BGM·캐릭터 모드를 여기서 읽는다.
## (다이버·HUD 가 OceanWorld.active_bounds 처럼 정적으로 참조한다)
static var current_theme: ThemeConfig = ThemeConfig.create_ocean()

# 5x5 그리드 (1칸 = 화면 1장 683x512)
const GRID := 5
const CELL_W := WORLD_W / GRID
const CELL_H := WORLD_H / GRID

enum Biome { SHOAL, CORAL, KELP, WRECK, TRENCH }
const BIOME_NAMES: Array[String] = [
	"햇살 얕은 여울", "무지개 산호 정원", "거대 다시마 숲", "고대 난파선 동굴", "심해 야광 해구",
]
const BIOME_NAMES_EN: Array[String] = [
	"Sunny Shallows", "Coral Garden", "Kelp Forest", "Shipwreck Cave", "Glow Trench",
]
# 바이옴 대표 물색 — 배경 수색 보간과 미니맵 칸 색이 함께 쓴다
const BIOME_WATER: Array[Color] = [
	Color("3cc0e0"),   # 햇살 얕은 여울: 맑은 하늘색
	Color("6a8ce0"),   # 무지개 산호 정원: 라벤더빛 파랑
	Color("1f7a68"),   # 거대 다시마 숲: 초록빛 청록
	Color("34465e"),   # 고대 난파선 동굴: 탁한 회청색
	Color("0c1a36"),   # 심해 야광 해구: 짙은 남색
]
const WATER_BLOCK := Vector2(16, 8)     # 수색 텍스처 1픽셀 = 월드 16x8px (도트 계단 느낌)
const BLEND_FRAC := 0.2                 # 칸 경계 양쪽으로 칸 크기의 20% 구간에서 물색이 섞인다

var coral_palette: Array[Color] = [
	Color("ff5d73"), Color("ff922b"), Color("ffd43b"), Color("51cf66"),
	Color("339af0"), Color("9775fa"), Color("f06595"),
]
var jelly_palette: Array[Color] = [
	Color("7df9ff"), Color("ff7bd5"), Color("b388ff"), Color("8affc1"),
]

# 탐험 코스: 출항 때 고른 난이도(tier)에서 목표 단어 수(싱글 1 / 더블 3)만큼 단어를 차례로
const CELEBRATE_TIME := 1.5     # 단어 완성 축하 연출 시간(초) — 그 뒤 다음 단어 또는 완주
const COMPLETE_VOICE_MAX := 7.0 # 단어 완성 발음(차임·단어·뜻)을 기다리는 최대 시간
const COURSE_REWARD := {1: 2, 3: 5}   # 완주 기본 진주 (싱글 1단어 2개 / 더블 3단어 5개)
const REVIEW_GAP := 2          # 틀린 단어는 다른 단어가 이만큼 나온 뒤에 다시 낸다 (세 단어 중 하나꼴)
const REVIEW_BUSY := 5         # 밀린 복습이 이만큼이면 한 단어 걸러 하나씩
const REVIEW_FULL := 12        # 이만큼이면 복습부터 끝낸다
const NEW_WORD_BONUS := 1       # 이번 탐험에서 처음 완성한(도감에 없던) 단어마다 +1
# 더블 코스 탐험 유도: n번째 단어는 이 깊이 쪽으로 스폰 방향을 기울인다 (여울·산호 → 다시마·난파선 → 해구)
# 활성 영역 높이에 대한 비율로 잡아, 맵 크기가 달라져도 "얕은 곳 → 중간 → 깊은 곳" 순서를 지킨다
const GUIDE_DEPTH_FRACS := [0.2, 0.55, 0.85]
const GUIDE_CONE := deg_to_rad(65.0)  # 유도 방향 ±각도 안에서만 스폰
const GUIDE_R_MAX := 720.0      # 유도 스폰 최대 반경 (≈ 1~1.5 화면 — 길을 잃지 않게)
# 생물 안전 경계 (활성 영역 기준): 좌우 70px 안쪽, 수면 아래 Y ≥ 185, 바닥에서 50px 위까지
const SAFE_SIDE := 70.0
const SAFE_TOP := 185.0
const FLOOR_MARGIN := 50.0
## 음절 크리처 전용 플레이 영역(playable_rect): 화면 크기 비율만큼 활성 영역 안쪽으로 들인다.
## 배경은 그대로 끝까지 채우고, 크리처만 좌우 15% · 상단 20%(목표 단어 HUD 아래) · 하단 24%(하단 HUD·제스처 영역) 안쪽에서 산다.
const PLAY_SIDE_FRAC := 0.15
const PLAY_TOP_FRAC := 0.20
const PLAY_BOTTOM_FRAC := 0.24
const PLAY_SOFT_BAND := 36.0        # 경계 안쪽 완충 구간: 여기 들어오면 중앙 쪽으로 부드럽게 선회
const PLAY_STEER := 3.0             # 완충 구간 선회 세기 (1/초)
# 난이도별 활성 맵 (5x5 그리드 중 왼쪽 위부터 cols x rows 칸)
const TIER_GRID := {1: Vector2i(2, 2), 2: Vector2i(3, 3), 3: Vector2i(5, 4)}
const DEEP_ROW_Y := 2048.0       # 5번째 행(심해 야광 해구) 시작 — 확장팩 전용
const SAND_H := 28.0             # 활성 영역 바닥 모래 띠 두께
const CREATURE_GAP := 88.0      # 생물끼리 이보다 가까우면 부드럽게 밀어낸다 (글자 방울 52px + 터치 반경 여유)
const SEPARATE_SPEED := 90.0    # 밀어내는 속도 (px/s)
## 화면 글자 수 단계 (GameSettings "letter_density": 0 보통 / 1 많음(기본) / 2 매우 많음) → 단계별 오답 글자 수.
## 한글은 난이도(tier)별, 영어는 단어 철자가 길어 조금 적게.
const DISTRACTOR_CAPS := {
	"ko": [{1: 2, 2: 4, 3: 6}, {1: 5, 2: 7, 3: 9}, {1: 8, 2: 10, 3: 12}],
	"en": [{1: 2, 2: 3, 3: 4}, {1: 4, 2: 6, 3: 7}, {1: 6, 2: 8, 3: 10}],
}
const ENSURE_INTERVAL := 0.5    # 정답 글자 보장 검사 주기 (초)
# 길잡이 황금 기포
const HINT_IDLE := 5.0          # 이만큼 가만히 있으면 힌트
const HINT_REPEAT := 4.0
const SPAWN_R_MIN := 220.0      # 다이버(입수 지점)로부터 거리
const SPAWN_R_MAX := 650.0
const SPAWN_MIN_Y := 230.0      # 수면(140) 아래 — 방울 꼭대기까지 물속에 들도록
const SPAWN_GAP := 110.0        # 생물끼리 최소 간격
const CLAM_ROCKS := ["srock", "krock", "trock", "cave"]   # 조개를 올려놓을 바위 종류

## 활성 맵이 바뀜 (잠수 시작 때 난이도에 따라)
signal active_area_changed(bounds: Rect2, cols: int, rows: int)
## 새 단어 판 시작 (round = make_round 결과, word_no = 1부터, goal = 목표 단어 수)
signal round_started(round_data: Dictionary, word_no: int, goal: int)
## 정답 음절 포획 (index = 지금까지 맞힌 음절 수)
signal syllable_captured(word: String, index: int)
## 남은 빈칸에 없는 글자를 잡았을 때 (caught = 잡은 글자, expected = 남은 빈칸 중 첫 정답 글자)
signal wrong_captured(caught: String, expected: String)
## 단어 하나 완성 (word_no = 완성한 단어 수)
signal word_completed(word: String, word_no: int, goal: int)
## 목표 단어를 모두 채움 — reward = 보트로 돌아가면 받을 진주(보너스 포함), bonus = 그중 새 단어 보너스
signal course_completed(reward: int, bonus: int)
## 보물상자를 열었다 (pearls = 이번 탐험에 더해진 재화 — 바다 진주 / 숲 도토리)
signal treasure_found(pearls: int)
## 가만히 있어서 힌트 기포를 보냈다 (HUD 가 숨긴 글자를 다시 보여 준다)
signal hint_shown
## 숲 탐험 제한 시간이 다 됐다 (난이도 = 힙색/백팩/대형 배낭으로 늘어난다)
signal time_up
## 숲 난이도(가방) 1~3단계: 1단어 코스 제한 시간(초). 3단어 코스는 2배.
const BAG_TIMES := [90.0, 120.0, 150.0]
## 캠프에서 동물 친구를 톡 건드렸다 (HUD 가 "뿅" 소리를 낸다)
signal pal_tapped(char_id: String)

const SAVE_SCRIPT := preload("res://scripts/save_manager.gd")
const CAMP_GROUND_Y := 148.0        # 숲 캠프 잔디 공터 지면 (CatDiver.CAMP_SPOT 의 발밑)
const PAL_JUMP_TIME := 0.5

@export var diver_path: NodePath = ^"../CatDiver"

var objects: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _time := 0.0
var _cell_water: Array[Color] = []     # 5x5 칸별 물색 (get_biome_at 으로 채움, 인덱스 gy*GRID+gx)
var _water_tex: ImageTexture
var _creature_layer: Node2D           # 글자 생물들의 부모 (월드 배경·오브젝트 위에 그려진다)
var _spawn_rng := RandomNumberGenerator.new()
var _diver: CatDiver
## 저장 매니저 (Autoload "SaveManager"). 전역 이름 대신 노드로 찾아,
## Autoload 가 없는 실행(-s 테스트 등)에서도 스크립트가 컴파일되게 한다. 없으면 null.
var _save: Node
## 코스 설정·진행
## 심해 야광 해구(5번째 행) 확장팩. false 면 3단계도 5x4 까지만 열리고 심해 조명은 잠긴다.
## (심해 그리기·조명 코드는 그대로 두고 이 플래그로만 막는다 — static 이라 다이버·HUD 도 바로 읽는다)
static var deep_sea_expansion_unlocked: bool = false
## 현재 코스의 활성 영역 (카메라·다이버·생물·미니맵이 모두 이것을 기준으로 제한된다)
static var active_cols := 3
static var active_rows := 3
static var active_bounds := Rect2(0, 0, CELL_W * 1.75, CELL_H * 1.55)
## 지금 보이는 화면 크기 (canvas_items + expand 라 기기·사파리 툴바에 따라 바뀐다) — playable_rect 비율 계산용
static var screen_size := Vector2(683, 512)
## 작아진 활성 맵 안에 원래 난이도의 바이옴 배치(cols x rows 칸)를 그대로 압축해 넣는 배율 (가상 그리드 = 실제 * biome_scale)
static var biome_scale := Vector2(3.0 / 1.75, 3.0 / 1.55)
## 캠프(보트 / 캠핑 텐트) 화면인지 — HUD 가 바꾼다. true 면 동물 친구들을 그리고 숲은 텐트 공터를 그린다.
var camp_mode := true
var _pal_jump := {}                 # char_id → 남은 점프 시간
var _pal_tex := {}                  # char_id → 64x64 직립 텍스처
var _camp_tex := {}                 # "tent" / "fire0~2" / "log" / "lantern"
var _gen_scale := Vector2.ZERO      # 지금 objects 를 만든 biome_scale (바뀌면 다시 만든다)

var course_tier := 2
var course_lang := "ko"            # 학습 언어: "ko" 한글 음절 / "en" 영어 알파벳 (SaveManager.learning_lang)
var course_goal := 1               # 목표 단어 수
var words_done := 0                # 이번 탐험에서 완성한 단어 수
var course_pearls := 0             # 이번 탐험에서 얻은 진주 (단어당 1, 완주 보너스 포함)
var course_done := false
var last_earned := 0               # 마지막 복귀 때 정산한 재화 (HUD 안내용)
var _used_words: Array[String] = []
var _round_wrong := 0              # 이번 단어에서 잘못 잡은 횟수 (0 이면 복습 졸업)
var _round_hinted := false         # 이번 단어에서 힌트 기포가 나왔는지 (혼자 힘으로 푼 것과 구별)
var last_mastered_bonus := 0       # 방금 완성한 단어를 완전히 익혔을 때 받은 보너스 (아니면 0)
var finished_words: Array[String] = []   # 이번 탐험에서 완성한 단어 (캠프 퀴즈가 먼저 낸다)
var last_word_was_new := false     # 방금 완성한 단어가 처음 얻은 단어인지 (HUD 안내용)
var _new_words := 0                # 이번 탐험에서 새로 도감에 등록한 단어 수
# 장식 중층 생물 (터치 판정 없음 — _draw 로만 그린다) {kind, tex, pos, base_y, dir, speed, phase}
const DECOR_KINDS := ["fish", "turtle", "seahorse", "ray", "clownfish", "fish"]
const DECOR_SPEED := {"fish": 40.0, "turtle": 16.0, "seahorse": 6.0, "ray": 24.0, "clownfish": 46.0}
const CHEST_GROUP := "treasure_chest"
var _decor: Array[Dictionary] = []
var _decor_tex := {}               # "kind/variant/flip" → ImageTexture
var _chest: Sprite2D               # 이번 판 보물상자 (meta "opened")
var _chest_tex := {}
var _chest_pearls := 0             # 이번 탐험에서 보물상자로 얻은 진주 (보트 복귀 때 정산)
# 숲 배경 생물 (터치 판정 없음) {kind, dir, phase, speed, pos, base_y, frame, anchor?, fig8?}
const FOREST_LIFE_KINDS := ["bluebird", "bunny", "bee", "ladybug", "seed"]
const FOREST_LIFE_SPEED := {"bluebird": 38.0, "bunny": 46.0, "bee": 0.0, "ladybug": 14.0, "seed": 12.0}
const FLOWER_GAP := 70.0
var _ambient: Array[Dictionary] = []
var _ambient_tex := {}
var _hint_cooldown := 0.0
## 현재 판 데이터 (make_similar_round 결과), 칸별 채움 여부 (아무 순서로 잡아도 맞는 빈칸에 안착)
var current_round := {}
var slot_filled: Array[bool] = []
## 아직 안 채워진 첫 칸 (HUD 안내·힌트용). 다 채웠으면 음절 수.
var next_index := 0
var time_left := -1.0              # 숲 탐험 남은 시간 (-1 = 제한 없음: 바다)
var ui_paused := false            # 설정 창이 열려 있으면 숲 제한 시간을 멈춘다
var letter_density := 1          # 화면 글자 수 단계 (0 보통 / 1 많음 / 2 매우 많음) — set_letter_density()
var _ensure_t := 0.0
var _round_gen := 0               # 판이 바뀌면 증가 — 지난 판의 지연 콜백을 무시하기 위함


func _ready() -> void:
	letter_density = int(GameSettings.get_value("letter_density"))
	GameSettings.changed.connect(func(key: String, v: Variant) -> void:
		if key == "letter_density":
			set_letter_density(int(v)))
	_rng.seed = 20261202
	_spawn_rng.randomize()
	_save = get_node_or_null(^"/root/SaveManager")
	apply_active_area(course_tier)            # 배경 수색 텍스처·바닥 오브젝트도 이 크기에 맞춰 만든다
	_creature_layer = Node2D.new()
	_creature_layer.name = "Creatures"
	add_child(_creature_layer)
	_diver = get_node_or_null(diver_path) as CatDiver
	if _diver:
		_diver.dive_started.connect(_on_dive_started)
		_diver.returned_to_boat.connect(_on_returned_to_boat)
		_diver.tool_hit.connect(_on_tool_hit)
		_diver.chest_reached.connect(open_chest)


## 탐험 테마 교체 (숲 마일스톤용): 배경 팔레트를 다시 굽고 다이버 모드를 맞춘다.
func apply_theme(theme: ThemeConfig) -> void:
	current_theme = theme
	_build_water_texture()
	if _diver:
		_diver.set_environment_mode(theme.environment_mode)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	screen_size = get_viewport_rect().size
	_update_decor(delta)
	_update_forest_life(delta)
	_update_pals(delta)
	_separate_creatures(delta)
	_ensure_t -= delta
	if _ensure_t <= 0.0:
		_ensure_t = ENSURE_INTERVAL
		_ensure_needed_letters()
	_update_hint(delta)
	_update_time_limit(delta)
	queue_redraw()


func _update_time_limit(delta: float) -> void:
	if time_left < 0.0 or course_done or ui_paused or _diver == null or not _diver.is_diving:
		return
	time_left = maxf(0.0, time_left - delta)
	if time_left <= 0.0:
		time_left = -1.0
		time_up.emit()


## 이번 탐험에서 쓰는 재화 이름 (HUD 안내용)
func currency_name() -> String:
	return "도토리" if is_forest() else "진주"


## 생물끼리 CREATURE_GAP 보다 가까우면 서로 반대쪽으로 부드럽게 밀어낸다 (조개는 바위에서 안 떨어지게 옆으로만).
## 모든 생물은 수중 안전 경계 안에 고정된다.
func _separate_creatures(delta: float) -> void:
	var list := get_tree().get_nodes_in_group(LetterCreature.GROUP)
	var n := list.size()
	for i in n:
		var a := list[i] as LetterCreature
		for j in range(i + 1, n):
			var b := list[j] as LetterCreature
			var pa := a.layout_point()
			var pb := b.layout_point()
			var d := pa.distance_to(pb)
			if d >= CREATURE_GAP:
				continue
			var dir := (pb - pa).normalized() if d > 0.01 else Vector2.RIGHT
			var step := minf(SEPARATE_SPEED * delta, (CREATURE_GAP - d) * 0.5)
			a.nudge(-dir * step)
			b.nudge(dir * step)


## 다이버가 HINT_IDLE 초 이상 가만히 있으면, 지금 찾을 음절 생물 쪽으로 황금 기포를 흘려 보낸다.
func _update_hint(delta: float) -> void:
	_hint_cooldown = maxf(0.0, _hint_cooldown - delta)
	if _diver == null or not _diver.is_diving or current_round.is_empty() or _hint_cooldown > 0.0:
		return
	if _diver.idle_time < HINT_IDLE or not bool(GameSettings.get_value("hint_bubbles")):
		return
	var goal := hint_target()
	if goal == null:
		return
	_diver.show_hint_bubbles(goal.get_aim_point())
	_round_hinted = true
	hint_shown.emit()
	_hint_cooldown = HINT_REPEAT


## 지금 찾아야 할 음절을 든 생물 중 다이버에게 가장 가까운 것 (없으면 null)
func hint_target() -> LetterCreature:
	var syl := expected_syllable()
	var best: LetterCreature = null
	for n in get_tree().get_nodes_in_group(LetterCreature.GROUP):
		var c := n as LetterCreature
		if c.syllable == syl and (best == null or
				c.global_position.distance_to(_diver.global_position) < best.global_position.distance_to(_diver.global_position)):
			best = c
	return best


# ───────────────────────── 바이옴 ─────────────────────────

## 월드 좌표 → 바이옴 정보. 바이옴 판정은 반드시 이 함수 하나로만 한다.
## 반환: {id: Biome, name: String, color: 대표 물색(미니맵 칸 색), grid: Vector2i(5x5 좌표)}
static func get_biome_at(pos: Vector2) -> Dictionary:
	return biome_of_cell(_cell_of(pos * biome_scale))


## 가상 그리드 좌표(원래 5x5 월드 크기) → 칸
static func _cell_of(v: Vector2) -> Vector2i:
	return Vector2i(clampi(floori(v.x / CELL_W), 0, GRID - 1), clampi(floori(v.y / CELL_H), 0, GRID - 1))


## 5x5 칸 → 바이옴 정보 (미니맵 칸 색·배경 수색용)
static func biome_of_cell(g: Vector2i) -> Dictionary:
	var id: int
	if g.y >= 4:
		id = Biome.TRENCH                                 # 맨 아래 행 전체
	elif g.y >= 2:
		id = Biome.WRECK if g.x >= 3 else Biome.KELP      # 3~4행: 오른쪽 난파선 / 왼쪽 다시마
	else:
		id = Biome.CORAL if g.x >= 3 else Biome.SHOAL     # 1~2행: 오른쪽 산호 / 왼쪽 여울
	return {"id": id, "name": BIOME_NAMES[id], "name_en": BIOME_NAMES_EN[id], "color": BIOME_WATER[id], "grid": g}


## 월드 좌표의 물색. 이웃한 네 칸 중심의 바이옴 물색을 칸 경계 근처에서만 부드럽게 섞는다.
func water_color(p: Vector2) -> Color:
	var u := p.x * biome_scale.x / CELL_W - 0.5
	var v := p.y * biome_scale.y / CELL_H - 0.5
	var gx0 := clampi(floori(u), 0, GRID - 1)
	var gy0 := clampi(floori(v), 0, GRID - 1)
	var gx1 := mini(gx0 + 1, GRID - 1)
	var gy1 := mini(gy0 + 1, GRID - 1)
	var tx := smoothstep(0.5 - BLEND_FRAC, 0.5 + BLEND_FRAC, u - floorf(u))
	var ty := smoothstep(0.5 - BLEND_FRAC, 0.5 + BLEND_FRAC, v - floorf(v))
	var top := _cell_water[gy0 * GRID + gx0].lerp(_cell_water[gy0 * GRID + gx1], tx)
	var bottom := _cell_water[gy1 * GRID + gx0].lerp(_cell_water[gy1 * GRID + gx1], tx)
	var c := top.lerp(bottom, ty)
	# 수면 바로 아래는 햇빛으로 밝게, 깊을수록 살짝 어둡게
	c = c.lerp(current_theme.upper_bg_color, (1.0 - smoothstep(SURFACE_Y, SURFACE_Y + 220.0, p.y)) * 0.6)
	return c.darkened(0.12 * clampf((p.y - SURFACE_Y) / (WORLD_H - SURFACE_Y), 0.0, 1.0))


## 수색은 시간에 따라 변하지 않으므로 한 번만 계산해 저해상도 텍스처로 굽는다.
func _build_water_texture() -> void:
	_cell_water.clear()
	for gy in GRID:
		for gx in GRID:
			_cell_water.append(biome_of_cell(Vector2i(gx, gy)).color)
	var iw := ceili(WORLD_W / WATER_BLOCK.x)
	var ih := ceili((WORLD_H - SURFACE_Y) / WATER_BLOCK.y)
	var img := Image.create(iw, ih, false, Image.FORMAT_RGBA8)
	for y in ih:
		for x in iw:
			var wp := Vector2((x + 0.5) * WATER_BLOCK.x, SURFACE_Y + (y + 0.5) * WATER_BLOCK.y)
			img.set_pixel(x, y, water_color(wp))
	_water_tex = ImageTexture.create_from_image(img)


# ───────────────────────── 글자 생물 ─────────────────────────

## 출항 설정: 학습 단계(1~3)·목표 단어 수·학습 언어. 잠수 시작 전에 HUD 가 부른다.
func configure_course(tier: int, goal: int, lang: String = "ko") -> void:
	course_tier = clampi(tier, 1, 3)
	course_goal = maxi(1, goal)
	course_lang = "en" if lang == "en" else "ko"


## tier 에 맞춰 활성 맵 크기를 정한다: 테마의 tier_scale 배율(1단계 1.35x1.25 / 2단계 1.75x1.55 / 3단계 2.2x1.8 화면).
## 바이옴 배치는 원래 칸 수(2x2 / 3x3 / 5x4)를 그 크기에 압축해 유지한다 (미니맵 칸도 그대로). 확장팩이면 3단계는 전체 5x5.
func apply_active_area(tier: int) -> void:
	tier = clampi(tier, 1, 3)
	var g: Vector2i = TIER_GRID.get(tier, Vector2i(3, 3))
	var sz: Vector2 = Vector2(CELL_W, CELL_H) * (current_theme.tier_scale.get(tier, Vector2(g)) as Vector2)
	if g.y == 4 and deep_sea_expansion_unlocked:
		g.y = GRID
		sz = Vector2(WORLD_W, WORLD_H)
	active_cols = g.x
	active_rows = g.y
	active_bounds = Rect2(Vector2.ZERO, sz.round())
	biome_scale = Vector2(CELL_W * g.x, CELL_H * g.y) / active_bounds.size
	if not _gen_scale.is_equal_approx(biome_scale):
		_gen_scale = biome_scale
		_build_water_texture()
		_generate()
	active_area_changed.emit(active_bounds, active_cols, active_rows)


## 탱크 수 → 목표 단어 수 (싱글 1 / 더블 3)
static func goal_for_tanks(tanks: int) -> int:
	return 3 if tanks >= 2 else 1


## 입수 시작: 코스를 초기화하고 입수 지점(DIVE_SPOT) 둘레에 첫 단어를 놓는다.
func _on_dive_started() -> void:
	apply_active_area(course_tier)
	words_done = 0
	course_pearls = 0
	course_done = false
	_new_words = 0
	_chest_pearls = 0
	time_left = -1.0
	if is_forest():
		time_left = float(BAG_TIMES[clampi(course_tier, 1, 3) - 1]) * (2.0 if course_goal >= 3 else 1.0)
	_used_words.clear()
	finished_words.clear()
	_decor.clear()
	_ambient.clear()
	if is_forest():
		_spawn_forest_life()
	else:
		_spawn_decor()
	_spawn_chest()
	_start_next_word(CatDiver.DIVE_SPOT)


## 같은 난이도에서 이번 탐험에 아직 안 나온 단어를 뽑아 center 둘레에 스폰한다.
## 틀렸던 단어가 있으면 REVIEW_GAP 단어마다 하나씩 복습으로 내고, 그 밖에는 도감에 없는(안 배운) 단어를 먼저 뽑는다.
func _start_next_word(center: Vector2) -> void:
	var pool: Array[Dictionary] = []
	var all := WordDatabase.get_spawn_words(course_tier, current_theme.word_theme_tag, course_lang)
	for w in all:
		if not _used_words.has(w.word):
			pool.append(w)
	if pool.is_empty():
		pool = all                                   # 다 썼으면 다시 처음부터
	_round_wrong = 0
	_round_hinted = false
	if _save:
		pool = _learning_pool(pool)
	var entry: Dictionary = pool[_spawn_rng.randi() % pool.size()]
	_used_words.append(entry.word)
	spawn_word_creatures(make_similar_round(entry, course_tier, course_lang, letter_density), center,
			_guide_dir(words_done, center))
	round_started.emit(current_round, words_done + 1, course_goal)


## 출제 후보를 학습 기록으로 좁힌다. 복습 차례 = 틀렸던 단어 → 복습 날이 된 단어 / 그 밖 = 안 배운 단어 → 배운 단어.
## 밀린 복습이 많을수록 복습을 더 자주 낸다 (새 단어만 쌓이고 잊어버리지 않게).
func _learning_pool(pool: Array[Dictionary]) -> Array[Dictionary]:
	var due := pool.filter(func(w: Dictionary) -> bool: return _save.is_due(w.word, course_lang))
	# 아래 단계에서 배운 단어도 날짜가 되면 지금 단계에서 복습한다
	for t in range(1, course_tier):
		for w in WordDatabase.get_words(t, current_theme.word_theme_tag, course_lang):
			if _save.is_due(w.word, course_lang) and not _used_words.has(w.word) and not due.has(w):
				due.append(w)
	var rest := pool.filter(func(w: Dictionary) -> bool: return not _save.is_due(w.word, course_lang))
	var fresh := rest.filter(func(w: Dictionary) -> bool: return not _save.is_learned(w.word, course_lang))
	var gap := REVIEW_GAP if due.size() < REVIEW_BUSY else (1 if due.size() < REVIEW_FULL else 0)
	if not due.is_empty() and (fresh.is_empty() or int(_save.words_since_review) >= gap):
		_save.words_since_review = 0
		var missed := due.filter(func(w: Dictionary) -> bool: return _save.needs_review(w.word, course_lang))
		return due if missed.is_empty() else missed
	_save.words_since_review += 1                    # 다음 저장 때 함께 기록된다
	return rest if fresh.is_empty() else fresh


## 더블(3단어) 코스: word_index 번째 단어를 GUIDE_DEPTHS 쪽(위/아래)으로 유도할 방향. 유도 없음 = ZERO.
func _guide_dir(word_index: int, from: Vector2) -> Vector2:
	if course_goal < 3 or word_index >= GUIDE_DEPTH_FRACS.size():
		return Vector2.ZERO
	var dy: float = GUIDE_DEPTH_FRACS[word_index] * active_bounds.end.y - from.y
	if absf(dy) < minf(200.0, active_bounds.size.y * 0.2):
		return Vector2.ZERO                          # 이미 그 깊이 근처면 사방으로
	return Vector2(0, signf(dy))


## 지금 찾아야 할 음절 ("" = 없음) — HUD 힌트 다시 듣기용
func expected_syllable() -> String:
	if current_round.is_empty():
		return ""
	var syllables: Array = current_round.syllables
	return syllables[next_index] if next_index < syllables.size() else ""


## 정답 음절 + 난이도별 자모 변형 오답(모음·초성)으로 한 판을 만든다.
## 1단계: 모음 변형 1~2개 / 2단계: 글자당 모음1+초성1 (최대 4) / 3단계: 글자당 2개 섞어서 (최대 6)
## lang "en": 정답 = en_syllables(알파벳), 오답 = 글자마다 모양·소리가 닮은 알파벳 (B↔P/D, M↔N …).
## 영어 단어는 글자 수가 많아 오답은 2/3/4개로 줄여 화면이 너무 붐비지 않게 한다.
## 반환 word = 단어 id(한글, 도감 해금용), display = 화면에 보일 단어(영어면 대문자 철자)
static func make_similar_round(entry: Dictionary, tier: int, lang: String = "ko", density: int = 1) -> Dictionary:
	var en := lang == "en" and entry.has("en_syllables")
	var syllables: Array = WordDatabase.letters_for(entry, "en" if en else "ko")
	var wrong: Array[String] = []
	if en:
		var letters := syllables.duplicate()
		letters.shuffle()
		for s: String in letters:
			if s == " ":                           # 띄어쓰기 칸은 오답을 만들지 않는다
				continue
			for d in WordDatabase.generate_similar_distractors(s, "en", 1, syllables + wrong):
				wrong.append(d)
		wrong = wrong.slice(0, distractor_cap(tier, "en", density))
	else:
		var specs: Array = {1: [["vowel", randi_range(1, 2)]], 2: [["vowel", 1], ["onset", 1]],
				3: [["mixed", 2]]}.get(tier, [["mixed", 1]])
		var cap := distractor_cap(tier, "ko", density)
		for s: String in syllables:
			for spec: Array in specs:
				for d in WordDatabase.generate_similar_distractors(s, "ko", spec[1], syllables + wrong, spec[0]):
					wrong.append(d)
		wrong = wrong.slice(0, cap)
	_top_up_distractors(wrong, syllables, "en" if en else "ko", distractor_cap(tier, "en" if en else "ko", density))
	var choices: Array[Dictionary] = []
	for s in syllables:
		if s != " ":                               # 띄어쓰기는 잡을 생물이 없다
			choices.append({"syllable": s, "correct": true})
	for d in wrong:
		choices.append({"syllable": d, "correct": false})
	choices.shuffle()
	return {"word": entry.word, "syllables": syllables.duplicate(), "tier": entry.tier, "choices": choices,
		"lang": "en" if en else "ko", "display": "".join(PackedStringArray(syllables)) if en else str(entry.word)}


## 단계별 오답 글자 수
static func distractor_cap(tier: int, lang: String, density: int) -> int:
	var caps: Array = DISTRACTOR_CAPS["en" if lang == "en" else "ko"]
	return int((caps[clampi(density, 0, caps.size() - 1)] as Dictionary).get(clampi(tier, 1, 3), 4))


## 오답이 cap 보다 적으면 글자마다 닮은 글자를 한 개씩 더 뽑아 채운다 (중복·정답 글자 제외).
static func _top_up_distractors(wrong: Array[String], syllables: Array, lang: String, cap: int) -> void:
	for pass_i in 6:
		if wrong.size() >= cap:
			break
		var before := wrong.size()
		for s: String in syllables:
			if s == " " or wrong.size() >= cap:
				continue
			for d in WordDatabase.generate_similar_distractors(s, lang, 1, syllables + wrong, "mixed"):
				wrong.append(d)
		if wrong.size() == before:
			break


## 디버그: "B A N A _ _ next=4 expect=N left=6" 형태의 진행 상태 (채운 칸은 글자, 빈 칸은 _)
func debug_slots() -> String:
	if current_round.is_empty():
		return "(no round)"
	var syl: Array = current_round.syllables
	var cells: PackedStringArray = []
	for i in syl.size():
		cells.append(str(syl[i]) if i < slot_filled.size() and slot_filled[i] else "_")
	return "%s next=%d expect=%s creatures=%d" % [" ".join(cells), next_index, expected_syllable(),
		get_tree().get_nodes_in_group(LetterCreature.GROUP).size()]


## 칸 채움 상태로 next_index(첫 빈칸)를 다시 계산
func _update_next_index() -> void:
	next_index = slot_filled.find(false)
	if next_index < 0:
		next_index = slot_filled.size()


## 도구 명중 판정: 아직 빈칸 중 이 글자와 맞는 가장 앞 칸에 안착. 없으면 발음 비교 안내 (패널티 없음).
func _on_tool_hit(c: LetterCreature, _tool: String) -> void:
	if c.captured or current_round.is_empty() or _diver == null:
		DebugInput.trace("tool_hit ignored: captured=%s round_empty=%s" % [c.captured, current_round.is_empty()])
		return
	var syllables: Array = current_round.syllables
	var slot := -1
	# 중복 철자(BANANA 의 A×3, N×2)도 아직 빈 칸 중 가장 앞 칸 하나에만 안착한다 (한 번에 한 칸, 반복 없음)
	for i in mini(syllables.size(), slot_filled.size()):
		if not slot_filled[i] and syllables[i] == c.syllable:
			slot = i
			break
	DebugInput.trace("capture '%s' → slot %d | %s" % [c.syllable, slot, debug_slots()])
	if slot >= 0:
		_diver.play_feedback(true, c.syllable)
		c.play_capture(_diver)
		slot_filled[slot] = true
		_update_next_index()
		if _save:
			_save.add_capture()                     # 누적 포획 수 → 모자·망토 세트 순차 해금
		syllable_captured.emit(current_round.word, slot)
		DebugInput.trace("slot filled → %s" % debug_slots())
		if not slot_filled.has(false):
			_on_word_completed()
	else:
		if _save and slot_filled.has(false):
			_round_wrong += 1
			var lang: String = current_round.get("lang", "ko")
			_save.record_confusion(_closest_open_syllable(c.syllable), c.syllable, lang)
			_save.record_word_wrong(current_round.word, lang)
		_diver.play_wrong_feedback(c.syllable)
		c.play_wrong_pop(_diver)
		wrong_captured.emit(c.syllable, expected_syllable())


## 잡은 오답과 가장 닮은 빈칸 글자 (어느 글자로 착각했는지 기록용. 글자는 아무 순서로나 잡을 수 있다)
func _closest_open_syllable(caught: String) -> String:
	var best := ""
	var best_score := -1
	for i in slot_filled.size():
		if slot_filled[i]:
			continue
		var s: String = current_round.syllables[i]
		var score := WordDatabase.likeness(s, caught)
		if score > best_score:
			best_score = score
			best = s
	return best


## 단어 완성: 남은 방해 생물을 흐리게 지우고, 차임 → 낱말 전체 → 뜻 발음이 끝난 뒤(최소 1.5초)
## 남은 단어가 있으면 다음 단어를 스폰하고, 목표를 채웠으면 완주(진주 정산 대기).
func _on_word_completed() -> void:
	var word: String = current_round.word
	DebugInput.trace("word completed '%s' (%d/%d)" % [current_round.get("display", word), words_done + 1, course_goal])
	var lang: String = current_round.get("lang", "ko")
	last_word_was_new = false
	last_mastered_bonus = 0
	if _save:
		last_mastered_bonus = _save.record_word_done(word, lang, _round_wrong == 0, _round_hinted)
		if last_mastered_bonus > 0:
			_save.add_currency(current_theme.theme_id, last_mastered_bonus)
	finished_words.append(word)
	if _save and _save.unlock_word(word):           # 도감 등록 + 즉시 저장 (새 단어면 true)
		_new_words += 1
		last_word_was_new = true
	words_done += 1
	course_pearls += 1                              # 단어 패널의 진주 아이콘 (완성한 단어 수)
	for c in get_tree().get_nodes_in_group(LetterCreature.GROUP):
		(c as LetterCreature).fade_out()
	_diver.celebrate(CELEBRATE_TIME)
	word_completed.emit(word, words_done, course_goal)
	# 발음 큐: 마지막 글자 발음이 끝나면 축하 차임 → 완성 단어 전체 → 한/영 뜻이 순서대로 이어진다
	VoiceManager.speak_word_complete(word, WordDatabase.english_for(word), lang)
	var gen := _round_gen
	var t0 := Time.get_ticks_msec()
	await VoiceManager.wait_idle(COMPLETE_VOICE_MAX)   # 다음 단어 글자 발음과 섞이지 않게 다 읽을 때까지
	var left := CELEBRATE_TIME - (Time.get_ticks_msec() - t0) / 1000.0
	if left > 0.0:
		await get_tree().create_timer(left).timeout
	if gen != _round_gen or not _diver.is_diving:
		return
	if words_done < course_goal:
		_start_next_word(_diver.global_position)
	else:
		var bonus := _new_words * NEW_WORD_BONUS
		course_done = true
		course_completed.emit(_words_reward() + _chest_pearls, bonus)


## 이번 탐험에서 완성한 단어 보상. 완주 = COURSE_REWARD, 도중 복귀·시간 초과 = 완성한 단어마다 1개. 새 단어 보너스는 항상 준다.
func _words_reward() -> int:
	var base := int(COURSE_REWARD.get(course_goal, course_goal)) if words_done >= course_goal else words_done
	return base + _new_words * NEW_WORD_BONUS


## 보트 복귀: 완성한 단어만큼 재화를 누적(SaveManager)하고, 바닷속 생물을 정리한다.
func _on_returned_to_boat() -> void:
	var earned := _chest_pearls + _words_reward()
	last_earned = earned
	if earned > 0 and _save:
		_save.add_currency(current_theme.theme_id, earned)   # 완주 보상 + 보물 정산 (바다 진주 / 숲 도토리) + 즉시 저장
	time_left = -1.0
	words_done = 0                                  # 정산 끝 — 다시 복귀해도 두 번 주지 않는다
	_new_words = 0
	_chest_pearls = 0
	course_done = false
	clear_word_creatures()
	_decor.clear()
	_ambient.clear()
	if is_instance_valid(_chest):
		_chest.queue_free()
	_chest = null


# ───────────────────────── 장식 생물 · 보물상자 ─────────────────────────

## 활성 맵 크기에 비례해 8~14마리를 중층(수면 아래 ~ 바닥 위)에 고르게 흩뿌린다.
func _spawn_decor() -> void:
	_decor.clear()
	var f := PixelArtFactory.new()
	var n := _ambient_count()
	var top := maxf(active_bounds.position.y + 45.0, SURFACE_Y + 45.0)    # 수면 아래로
	var bottom := active_bounds.end.y - 45.0
	for i in n:
		var kind: String = DECOR_KINDS[i % DECOR_KINDS.size()]
		var variant := _spawn_rng.randi() % 3 if kind == "fish" else 0
		var dir := 1.0 if _spawn_rng.randf() < 0.5 else -1.0
		# 세로는 칸을 나눠 고르게, 가로는 무작위
		var y := lerpf(top, bottom, (i + _spawn_rng.randf()) / n)
		_decor.append({"kind": kind, "variant": variant, "dir": dir,
			"pos": Vector2(_spawn_rng.randf_range(60.0, active_bounds.end.x - 60.0), y), "base_y": y,
			"speed": float(DECOR_SPEED[kind]) * _spawn_rng.randf_range(0.8, 1.2), "phase": _spawn_rng.randf() * TAU})
		for v in ([0, 1] if kind == "ray" else [variant]):
			for flip in [false, true]:
				var key := "%s/%d/%s" % [kind, v, flip]
				if not _decor_tex.has(key):
					var img := f.create_sea_life_texture(kind, v).get_image()
					if flip:
						img.flip_x()
					_decor_tex[key] = ImageTexture.create_from_image(img)


## 배경 생물 수: 활성 맵 넓이(화면 장수)에 비례해 6~10마리
func _ambient_count() -> int:
	return clampi(roundi(2.0 + active_bounds.get_area() / (CELL_W * CELL_H) * 2.0), 6, 10)


func _update_decor(delta: float) -> void:
	var lo := 40.0
	var hi := active_bounds.end.x - 40.0
	for d in _decor:
		var p: Vector2 = d.pos
		var sp: float = d.speed
		var dir: float = d.dir
		var ph: float = d.phase
		p.x += dir * sp * delta
		if p.x < lo or p.x > hi:
			d.dir = -dir
			p.x = clampf(p.x, lo, hi)
		var by: float = d.base_y
		match str(d.kind):
			"turtle": p.y = by + sin(_time * 0.8 + ph) * 4.0          # 완만한 파동 활공
			"seahorse": p.y = by + sin(_time * 1.5 + ph) * 9.0        # 둥실둥실
			"ray": p.y = by + sin(_time * 1.0 + ph) * 3.0
			"clownfish": p.y = by - absf(sin(_time * 4.0 + ph)) * 5.0 # 통통 튀는 리듬
			_: p.y = by + sin(_time * 2.0 + ph) * 2.0
		d.pos = p


func _draw_decor(view: Rect2) -> void:
	for d in _decor:
		var p: Vector2 = d.pos
		if not view.grow(30.0).has_point(p):
			continue
		var v: int = d.variant
		if str(d.kind) == "ray":
			v = 0 if fmod(_time * 3.0 + float(d.phase), 2.0) < 1.0 else 1   # 날개 펄럭임
		var tex: Texture2D = _decor_tex.get("%s/%d/%s" % [d.kind, v, float(d.dir) < 0.0])
		if tex:
			draw_texture(tex, (p - tex.get_size() * 0.5).round())


## 활성 맵 바닥 근처 무작위 위치에 닫힌 보물상자 1개 (판당 1개)
func _spawn_chest() -> void:
	if is_instance_valid(_chest):
		_chest.queue_free()
	if _chest_tex.is_empty():
		var f := PixelArtFactory.new()
		_chest_tex = {"closed": f.create_chest_texture(false), "open": f.create_chest_texture(true),
			"forest_closed": f.create_basket_texture(false), "forest_open": f.create_basket_texture(true)}
	var pre := "forest_" if is_forest() else ""        # 숲: 리본 달린 피크닉 보물 바구니
	_chest = Sprite2D.new()
	_chest.name = "TreasureBasket" if is_forest() else "TreasureChest"
	_chest.texture = _chest_tex[pre + "closed"]
	var cx := _spawn_rng.randf_range(120.0, active_bounds.end.x - 120.0)
	if absf(cx - CatDiver.DIVE_SPOT.x) < 90.0:                 # 입수 지점 바로 밑은 피해 한쪽으로
		cx = clampf(CatDiver.DIVE_SPOT.x + signf(cx - CatDiver.DIVE_SPOT.x + 0.1) * 160.0, 120.0, active_bounds.end.x - 120.0)
	_chest.position = Vector2(roundf(cx), active_bounds.end.y - 32.0)
	_chest.set_meta("opened", false)
	_chest.add_to_group(CHEST_GROUP)
	add_child(_chest)
	move_child(_chest, 0)                            # 글자 생물보다 아래에 그려지게


## 다이버가 상자에 닿았을 때: 뚜껑 열림 + 반짝임 + 차임 + 이번 탐험 진주 +1
func open_chest(chest: Node2D) -> void:
	if not is_instance_valid(chest) or chest.get_meta("opened", false):
		return
	chest.set_meta("opened", true)
	chest.remove_from_group(CHEST_GROUP)
	var forest := is_forest()
	(chest as Sprite2D).texture = _chest_tex["forest_open" if forest else "open"]
	if forest:
		CatDiver.burst_leaves(chest.global_position + Vector2(0, -8), self)
		if _diver:
			_diver.play_chime()                       # 산들바람 차임
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 20
	p.lifetime = 0.9
	p.direction = Vector2.UP
	p.spread = 60.0
	p.gravity = Vector2(0, 40)
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 110.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.0
	p.color = Color("ffe066")
	chest.add_child(p)
	p.position = Vector2(0, -6)
	p.emitting = true
	if _diver and not forest:
		_diver.play_feedback(true, "")              # "띠링" (발음 없음)
	_chest_pearls += 1
	course_pearls += 1
	treasure_found.emit(1)


## 한 판 데이터(WordDatabase.pick_round/make_round 결과, 또는 단어 항목)를 받아
## center 주변 링(SPAWN_R_MIN~MAX)에 정답·방해 음절 생물을 겹치지 않게 놓는다.
## 부유형(해파리)과 바닥형(조개)을 번갈아 배정해 고르게 섞는다. 조개는 근처 바위 위에 붙인다.
func spawn_word_creatures(word_data: Dictionary, center: Vector2 = CatDiver.DIVE_SPOT,
		guide: Vector2 = Vector2.ZERO) -> Array[LetterCreature]:
	clear_word_creatures()
	screen_size = get_viewport_rect().size            # playable_rect 를 지금 화면 비율로
	var round_data := word_data if word_data.has("choices") else WordDatabase.make_round(word_data)
	current_round = round_data
	slot_filled.clear()
	slot_filled.resize(round_data.get("syllables", []).size())
	slot_filled.fill(false)
	var round_letters: Array = round_data.get("syllables", [])
	for i in round_letters.size():                # 띄어쓰기 칸(HERMIT CRAB)은 처음부터 채운다
		slot_filled[i] = str(round_letters[i]) == " "
	_update_next_index()
	var choices: Array = round_data.get("choices", [])
	var placed: Array[Vector2] = []
	var out: Array[LetterCreature] = []
	var forest := is_forest()
	var rock_spots: Array[Vector2] = []
	if not forest:
		rock_spots = _rock_tops_near(center, guide)
	choices = _fit_choices(choices)
	for i in choices.size():
		var ch: Dictionary = choices[i]
		# 바다: 3마리 중 1마리만 바위 위 조개, 나머지는 물속 동물(해파리·거북이·복어·해마) / 숲: 공중·땅 번갈아
		var bottom := (i % 2 == 1) if forest else (i % 3 == 2)
		var pos := _find_spawn_spot(center, placed, rock_spots if bottom else [], guide)
		if forest:
			pos = _forest_layer_spot(pos, center, bottom)
		placed.append(pos)
		out.append(_spawn_creature(str(ch.syllable), bool(ch.correct), bottom, pos))
	return out


## 글자 생물 한 마리 — 테마 스폰 풀(CreatureCatalog)에서 자리 타입에 맞는 동물을 가중치로 고른다.
func _spawn_creature(syl: String, correct: bool, bottom: bool, pos: Vector2) -> LetterCreature:
	var c := LetterCreature.new()
	c.kind = CreatureCatalog.pick("forest" if is_forest() else "ocean", "bottom" if bottom else "floating", _spawn_rng)
	c.creature_type = "bottom" if bottom else "floating"
	c.syllable = syl
	c.is_correct = correct
	c.forest = is_forest()
	c.position = pos
	_creature_layer.add_child(c)
	return c


## 플레이 영역에 간격(SPAWN_GAP)을 지키며 들어갈 수 있는 수만큼만 남긴다 — 넘치면 오답부터 뺀다 (정답은 절대 안 뺀다).
func _fit_choices(choices: Array) -> Array:
	var pr := playable_rect()
	var max_n := maxi(6, int(pr.get_area() / (SPAWN_GAP * SPAWN_GAP * 0.85)))
	if choices.size() <= max_n:
		return choices
	var out: Array = []
	var wrong_left := max_n
	for ch: Dictionary in choices:
		if ch.correct:
			wrong_left -= 1
	for ch: Dictionary in choices:
		if ch.correct:
			out.append(ch)
		elif wrong_left > 0:
			out.append(ch)
			wrong_left -= 1
	return out


## 살아 있는(포획 중 아닌) 글자 생물들
func _live_creatures() -> Array[LetterCreature]:
	var out: Array[LetterCreature] = []
	for n in get_tree().get_nodes_in_group(LetterCreature.GROUP):
		var c := n as LetterCreature
		if c and not c.captured and not c.is_queued_for_deletion():
			out.append(c)
	return out


func _live_positions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for c in _live_creatures():
		out.append(c.position)
	return out


## 정답 보장: 아직 빈 칸에 필요한 글자마다 살아 있는 생물 수가 모자라면, 다이버 둘레 플레이 영역 안에 새로 띄운다.
func _ensure_needed_letters() -> void:
	if current_round.is_empty() or course_done or _diver == null or not _diver.is_diving:
		return
	var need := {}
	var syl: Array = current_round.syllables
	for i in mini(syl.size(), slot_filled.size()):
		if not slot_filled[i]:
			need[syl[i]] = int(need.get(syl[i], 0)) + 1
	if need.is_empty():
		return
	for c in _live_creatures():
		if need.has(c.syllable):
			need[c.syllable] = int(need[c.syllable]) - 1
	var placed := _live_positions()
	for letter: String in need:
		for k in int(need[letter]):
			var pos := _find_spawn_spot(_diver.global_position, placed, [])
			placed.append(pos)
			var c := _spawn_creature(letter, true, false, pos)
			c.modulate.a = 0.0
			c.create_tween().tween_property(c, "modulate:a", 1.0, 0.4)
			DebugInput.trace("ensure: respawned needed letter '%s'" % letter)


## 화면 글자 수 단계 변경 — 진행 중인 판에도 즉시 반영 (오답을 더 띄우거나 남는 오답을 흐리게 지운다).
func set_letter_density(d: int) -> void:
	letter_density = clampi(d, 0, 2)
	if current_round.is_empty() or course_done:
		return
	var lang: String = current_round.get("lang", "ko")
	var syl: Array = current_round.syllables
	var target := distractor_cap(course_tier, lang, letter_density)
	var wrong_live: Array[LetterCreature] = []
	var labels: Array = syl.duplicate()
	for c in _live_creatures():
		labels.append(c.syllable)
		if not c.is_correct:
			wrong_live.append(c)
	if wrong_live.size() > target:
		for i in range(target, wrong_live.size()):
			wrong_live[i].fade_out(0.4)            # 터치 그룹에서 빠지고 서서히 사라진다
		return
	var extra: Array[String] = []
	for pass_i in 6:
		if wrong_live.size() + extra.size() >= target:
			break
		for s: String in syl:
			if s == " " or wrong_live.size() + extra.size() >= target:
				continue
			for dd in WordDatabase.generate_similar_distractors(s, lang, 1, labels + extra, "mixed"):
				extra.append(dd)
	var placed := _live_positions()
	var center := _diver.global_position if _diver else playable_rect().get_center()
	var i := 0
	for letter in extra:
		if placed.size() >= int(playable_rect().get_area() / (SPAWN_GAP * SPAWN_GAP * 0.85)):
			break
		var bottom := is_forest() and i % 2 == 1
		var pos := _find_spawn_spot(center, placed, [])
		if is_forest():
			pos = _forest_layer_spot(pos, center, bottom)
		placed.append(pos)
		var c := _spawn_creature(letter, false, bottom, pos)
		c.modulate.a = 0.0
		c.create_tween().tween_property(c, "modulate:a", 1.0, 0.4)
		i += 1


## 숲: 나비는 중·상층(공중), 다람쥐는 중·하단으로 — center 기준 위아래로 뒤집어 거리는 유지한다.
func _forest_layer_spot(p: Vector2, center: Vector2, bottom: bool) -> Vector2:
	var low := p.y > center.y
	if low != bottom and absf(p.y - center.y) > 1.0:
		var flipped := Vector2(p.x, 2.0 * center.y - p.y)
		if _is_safe(flipped):
			return flipped.round()
	if bottom:
		p.y = maxf(p.y, lerpf(safe_rect().position.y, safe_rect().end.y, 0.4))
	return clamp_safe(p).round()


func clear_word_creatures() -> void:
	_round_gen += 1
	current_round = {}
	slot_filled.clear()
	next_index = 0
	if _creature_layer == null:
		return
	for c in _creature_layer.get_children():
		c.remove_from_group(LetterCreature.GROUP)    # 사라지는 프레임에도 터치되지 않게
		c.queue_free()


func get_word_creatures() -> Array[Node]:
	return _creature_layer.get_children()


## center 링 안에 있는 바위 윗면(조개를 올려놓을 자리) 후보. 무작위 순서.
func _rock_tops_near(center: Vector2, guide: Vector2 = Vector2.ZERO) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for o in objects:
		if not CLAM_ROCKS.has(o.t):
			continue
		var w: int = o.w
		var h: int = o.h
		var half := maxf(0.0, w * P - 20.0)       # 조개(32px)가 바위 밖으로 삐져나오지 않게
		var x: float = o.x + _spawn_rng.randf_range(-half, half) * 0.6
		var top: float = o.y - h * P
		var p := Vector2(snappedf(x, P), top)
		if _in_spawn_zone(p, center, guide) and _is_safe(p):
			spots.append(p)
	spots.shuffle()
	return spots


## 겹치지 않는 스폰 위치. rock_spots 가 있으면 그중 먼저 고르고, 없으면 링 안 무작위 물속.
## p 가 center 둘레 스폰 링 안이고, 유도 방향이 있으면 그 원뿔(±GUIDE_CONE) 안인지
func _in_spawn_zone(p: Vector2, center: Vector2, guide: Vector2) -> bool:
	var d := p.distance_to(center)
	var r := _spawn_radii()
	if guide == Vector2.ZERO:
		return d >= r.x and d <= r.y and p.y >= SPAWN_MIN_Y
	return d >= r.x and d <= r.z and absf(guide.angle_to(p - center)) <= GUIDE_CONE


## 맵 크기에 비례한 스폰 링 (x = 최소, y = 최대, z = 유도 최대). 작은 맵에서는 링을 좁혀 화면 1~1.5장 안에 모은다.
func _spawn_radii() -> Vector3:
	var r_max := clampf(minf(active_bounds.size.x, active_bounds.size.y) * 0.85, 380.0, SPAWN_R_MAX)
	return Vector3(clampf(r_max * 0.34, 160.0, SPAWN_R_MIN), r_max, minf(GUIDE_R_MAX, r_max * 1.1))


## 음절·알파벳 크리처가 존재할 수 있는 사각형 (스폰·배회·넉백 모두 여기 안에서만).
## 활성 영역에서 화면 너비의 15%(좌우), 화면 높이의 20%(위, 수면 경계와 더 깊은 쪽), 24%(아래)를 뺀다.
static func playable_rect() -> Rect2:
	var b := active_bounds
	var side := maxf(SAFE_SIDE, screen_size.x * PLAY_SIDE_FRAC)
	var lo := Vector2(b.position.x + side, maxf(SAFE_TOP, b.position.y + screen_size.y * PLAY_TOP_FRAC))
	var hi := Vector2(b.end.x - side, b.end.y - maxf(FLOOR_MARGIN, screen_size.y * PLAY_BOTTOM_FRAC))
	hi = hi.max(lo + Vector2(96, 96))             # 아주 작은 화면에서도 영역이 뒤집히지 않게
	return Rect2(lo, hi - lo)


## 예전 이름 (다이버·숲 생물 코드 호환) — playable_rect 와 같다
static func safe_rect() -> Rect2:
	return playable_rect()


## 완충 구간(PLAY_SOFT_BAND) 안에서 바깥으로 향하는 속도를 화면 중앙(영역 중심) 쪽으로 부드럽게 돌린다.
static func steer_in_playable(p: Vector2, v: Vector2, delta: float) -> Vector2:
	var r := playable_rect()
	var push := Vector2.ZERO
	var dl := p.x - r.position.x
	var dr := r.end.x - p.x
	var dt := p.y - r.position.y
	var db := r.end.y - p.y
	if dl < PLAY_SOFT_BAND:
		push.x += 1.0 - maxf(dl, 0.0) / PLAY_SOFT_BAND
	if dr < PLAY_SOFT_BAND:
		push.x -= 1.0 - maxf(dr, 0.0) / PLAY_SOFT_BAND
	if dt < PLAY_SOFT_BAND:
		push.y += 1.0 - maxf(dt, 0.0) / PLAY_SOFT_BAND
	if db < PLAY_SOFT_BAND:
		push.y -= 1.0 - maxf(db, 0.0) / PLAY_SOFT_BAND
	if push == Vector2.ZERO:
		return v
	var speed := maxf(v.length(), 1.0)
	var to_center := (r.get_center() - p).normalized()
	var want := (push.normalized() + to_center * 0.5).normalized() * speed
	return v.lerp(want, clampf(PLAY_STEER * push.length() * delta, 0.0, 1.0))


## 경계를 넘으면 그 축의 속도를 안쪽으로 반사하고 좌표를 영역 안으로 클램프한다. 반환: [위치, 속도]
static func bounce_in_playable(p: Vector2, v: Vector2) -> Array:
	var r := playable_rect()
	if p.x < r.position.x:
		v.x = absf(v.x)
	elif p.x > r.end.x:
		v.x = -absf(v.x)
	if p.y < r.position.y:
		v.y = absf(v.y)
	elif p.y > r.end.y:
		v.y = -absf(v.y)
	return [p.clamp(r.position, r.end), v]


## 넉백 목적지: 경계 밖으로 나가는 만큼 경계에서 거울처럼 되돌려(반사) 구석에 박히지 않게 한다.
static func reflect_into_playable(p: Vector2) -> Vector2:
	var r := playable_rect()
	if p.x < r.position.x:
		p.x = r.position.x + (r.position.x - p.x)
	elif p.x > r.end.x:
		p.x = r.end.x - (p.x - r.end.x)
	if p.y < r.position.y:
		p.y = r.position.y + (r.position.y - p.y)
	elif p.y > r.end.y:
		p.y = r.end.y - (p.y - r.end.y)
	return p.clamp(r.position, r.end)


static func _is_safe(p: Vector2) -> bool:
	var r := safe_rect()
	return p.x >= r.position.x and p.x <= r.end.x and p.y >= r.position.y and p.y <= r.end.y


static func clamp_safe(p: Vector2) -> Vector2:
	var r := safe_rect()
	return p.clamp(r.position, r.end)


## 심해 조명이 켜질 위치인지 — 확장팩이 열렸고 5번째 행(Y ≥ 2048)일 때만
static func is_deep_sea(p: Vector2) -> bool:
	return deep_sea_expansion_unlocked and p.y >= DEEP_ROW_Y


func _find_spawn_spot(center: Vector2, placed: Array[Vector2], rock_spots: Array,
		guide: Vector2 = Vector2.ZERO) -> Vector2:
	for s in rock_spots:
		var sp: Vector2 = s
		if _far_from_all(sp, placed, SPAWN_GAP):
			rock_spots.erase(s)
			return sp
	var gap := SPAWN_GAP
	var radii := _spawn_radii()
	for attempt in 600:
		if attempt == 300:
			gap *= 0.8                               # 자리가 모자라면 간격을 조금씩 줄인다
		elif attempt == 450:
			radii.x *= 0.7
		var ang := _spawn_rng.randf() * TAU
		var r_max := radii.y
		if guide != Vector2.ZERO:
			ang = guide.angle() + _spawn_rng.randf_range(-GUIDE_CONE, GUIDE_CONE)
			r_max = radii.z
		var r := sqrt(_spawn_rng.randf_range(radii.x * radii.x, r_max * r_max))
		var p := center + Vector2.from_angle(ang) * r
		if p.y < SPAWN_MIN_Y or not _is_safe(p):
			continue                                 # playable_rect 밖 좌표는 버린다 (경계에 몰리지 않게 클램프 대신 재추첨)
		var d := p.distance_to(center)
		if d >= radii.x and d <= r_max and _far_from_all(p, placed, gap):
			return p.round()
	var pr := playable_rect()                        # 링 안에 자리가 없으면 플레이 영역 안 아무 곳(간격 유지)
	for attempt in 200:
		var q := Vector2(_spawn_rng.randf_range(pr.position.x, pr.end.x), _spawn_rng.randf_range(pr.position.y, pr.end.y))
		if _far_from_all(q, placed, SPAWN_GAP * (0.8 if attempt < 100 else 0.5)):
			return q.round()
	return clamp_safe(center + Vector2(radii.x, 0).rotated(placed.size())).round()


func _far_from_all(p: Vector2, placed: Array[Vector2], gap: float) -> bool:
	for q in placed:
		if p.distance_to(q) < gap:
			return false
	return true


# ───────────────────────── 생성 ─────────────────────────

func _add(type: String, x: float, y: float, rel: Rect2, extra: Dictionary = {}) -> void:
	var sx := snappedf(clampf(x, 0.0, WORLD_W), P)
	var sy := snappedf(y, P)
	var o := {"t": type, "x": sx, "y": sy, "v": _rng.randi(),
		"rect": Rect2(rel.position + Vector2(sx, sy), rel.size)}
	o.merge(extra)
	objects.append(o)


func _rand_x() -> float:
	return _rng.randf_range(40.0, WORLD_W - 40.0)


## biome 구역 안에 오브젝트를 놓는다. 오브젝트 영역(rel) 네 귀퉁이가 모두 그 바이옴이어야 한다.
## 위치는 원래 크기의 가상 월드에서 고른 뒤 biome_scale 로 나눠 실제(압축된) 활성 맵 좌표에 놓는다.
## 맵이 작아진 만큼 일부만 놓아 바닥이 너무 빽빽하지 않게 한다.
func _place(type: String, biome: int, rel: Rect2, extra: Dictionary = {},
		y_min: float = SURFACE_Y + 60.0) -> void:
	if _rng.randf() > clampf(1.8 / (biome_scale.x * biome_scale.y), 0.3, 1.0):
		return
	for attempt in 300:
		var x := snappedf(_rand_x(), P)
		var y := snappedf(_rng.randf_range(y_min, WORLD_H - 16.0), P)
		var r := Rect2(rel.position + Vector2(x, y), rel.size)
		if _rect_in_biome(r, biome):
			_add(type, x / biome_scale.x, maxf(y / biome_scale.y, SURFACE_Y + 40.0), rel, extra)
			return


func _rect_in_biome(r: Rect2, biome: int) -> bool:
	for corner in [r.position, Vector2(r.end.x - 1.0, r.position.y),
			Vector2(r.position.x, r.end.y - 1.0), r.end - Vector2.ONE]:
		var b := biome_of_cell(_cell_of(corner))
		if b.id != biome:
			return false
	return true


func _generate() -> void:
	objects.clear()
	_rng.seed = 20261202                        # 같은 크기면 늘 같은 바닷속
	# 하늘: 구름
	for i in 10:
		var s := _rng.randi_range(1, 2)
		_add("cloud", _rand_x(), _rng.randf_range(12.0, 80.0),
			Rect2(-16, 0, 16 * P * s + 32, 4 * P * s), {"s": s})
	# 햇살 얕은 여울: 해초 바위·불가사리
	for i in 30:
		var w := _rng.randi_range(5, 9)
		var h := _rng.randi_range(4, 7)
		_place("srock", Biome.SHOAL, Rect2(-w * P, -(h + 8) * P, w * 2 * P, (h + 9) * P),
			{"w": w, "h": h}, SURFACE_Y + 160.0)
	# 무지개 산호 정원
	for i in 40:
		_place("coral", Biome.CORAL, Rect2(-9 * P, -18 * P, 18 * P, 19 * P),
			{"c": coral_palette[_rng.randi() % coral_palette.size()]}, SURFACE_Y + 160.0)
	# 거대 다시마 숲
	for i in 55:
		var h := _rng.randi_range(28, 70)
		_place("kelp", Biome.KELP, Rect2(-12 * P, -(h + 3) * P, 24 * P, (h + 5) * P), {"h": h})
	for i in 12:
		var w := _rng.randi_range(8, 14)
		var h := _rng.randi_range(4, 7)
		_place("krock", Biome.KELP, Rect2(-w * P, -h * P, w * 2 * P, h * P), {"w": w, "h": h})
	# 고대 난파선 동굴: 동굴 바위 + 난파선 3척
	for i in 14:
		var w := _rng.randi_range(22, 40)
		var h := _rng.randi_range(12, 20)
		_place("cave", Biome.WRECK, Rect2(-w * P, -h * P, w * 2 * P, h * P), {"w": w, "h": h})
	for i in 3:
		_place("wreck", Biome.WRECK, Rect2(-34 * P, -40 * P, 68 * P, 46 * P))
	# 심해 야광 해구: 해파리·플랑크톤·어두운 바위
	for i in 10:
		var w := _rng.randi_range(6, 11)
		var h := _rng.randi_range(5, 9)
		_place("trock", Biome.TRENCH, Rect2(-w * P, -h * P, w * 2 * P, h * P), {"w": w, "h": h})
	for i in 36:
		_place("jelly", Biome.TRENCH, Rect2(-10 * P, -12 * P - 8, 20 * P, 24 * P + 16),
			{"c": jelly_palette[_rng.randi() % jelly_palette.size()]})
	for i in 110:
		_place("plankton", Biome.TRENCH, Rect2(0, 0, P, P))


# ───────────────────────── 숲 테마 ─────────────────────────

func is_forest() -> bool:
	return current_theme.theme_id == "forest"


static func _hash(i: int) -> int:
	var h := (i * 73856093) ^ 0x5bd1e995
	h = (h ^ (h >> 13)) * 1274126177
	return (h ^ (h >> 16)) & 0x7fffffff


static func _flower_x(k: int) -> float:
	return k * FLOWER_GAP + float(_hash(k) % 40) + 20.0


## 숲 3단 배경: 하늘+구름 / 나무 기둥·수관·햇살 줄기 / 이끼 풀밭+들꽃 (바다 수면·해저는 그리지 않는다)
func _draw_forest(view: Rect2) -> void:
	_draw_forest_backdrop(view)
	for o in objects:
		if o.t == "cloud" and view.intersects(o.rect):
			_draw_cloud(o)
	_draw_forest_trees(view, 105.0, 11, Color("3d6b3a"), Color("4f7f45"), [Color("2f6a3a"), Color("3f8a45"), Color("5fae55")], 3, 90.0)
	_draw_forest_trees(view, 190.0, 29, Color("5e3b20"), Color("7a4a22"), [Color("1f5a2a"), Color("2f8a38"), Color("6bd66b")], 4, 30.0)
	_draw_forest_rays(view)
	_draw_forest_life(view)
	_draw_forest_floor(view)
	_draw_trail_entrance(view)                  # 숲에는 보트 대신 오솔길 입구 아치


## 숲길 입구: 넝쿨 감긴 나무 아치 + 표지판 (다이버가 여기서 숲으로 걸어 들어간다)
func _draw_trail_entrance(view: Rect2) -> void:
	var base := Vector2(CatDiver.TRAIL_START.x, CatDiver.TRAIL_START.y + 28.0)   # 발밑
	if not view.intersects(Rect2(base.x - 60.0, base.y - 110.0, 140.0, 120.0)):
		return
	var wood := Color("7a4a22")
	var wood_l := Color("a0652f")
	var vine := Color("3f8a45")
	_bc(base, -9, -22, 2, 22, wood)                  # 왼쪽·오른쪽 기둥
	_bc(base, -9, -22, 1, 22, wood_l)
	_bc(base, 7, -22, 2, 22, wood)
	_bc(base, 7, -22, 1, 22, wood_l)
	_bc(base, -10, -24, 20, 2, wood)                 # 가로 들보
	_bc(base, -8, -26, 16, 2, wood_l)
	for k in range(-9, 10, 3):                       # 넝쿨·꽃
		_bc(base, k, -23 + absi(k) % 2, 1, 2, vine)
		if k % 2 == 0:
			_bc(base, k, -21, 1, 1, Color("ff8fc8"))
	for y in range(-20, 0, 4):
		_bc(base, -8 + (absi(y) >> 2) % 2, y, 1, 2, vine)
		_bc(base, 8 - (absi(y) >> 2) % 2, y, 1, 2, vine)
	_bc(base, 11, -10, 1, 10, wood)                  # 표지판
	_bc(base, 10, -14, 8, 4, wood_l)
	_bc(base, 11, -13, 6, 1, Color("f2e6c9"))
	_bc(base, 11, -11, 4, 1, Color("f2e6c9"))


func _draw_forest_backdrop(view: Rect2) -> void:
	var x0 := maxf(view.position.x, 0.0)
	var x1 := minf(view.end.x, WORLD_W)
	if x1 <= x0:
		return
	var top := current_theme.top_boundary_y
	var floor_y := active_bounds.end.y
	var y := floorf(maxf(view.position.y, 0.0) / BAND) * BAND
	var y_end := minf(view.end.y, floor_y)
	while y < y_end:
		var c: Color
		if y < top:
			c = current_theme.sky_color.lerp(current_theme.sky_horizon_color, y / top)
		else:
			c = current_theme.upper_bg_color.lerp(current_theme.lower_bg_color, clampf((y - top) / (floor_y - top), 0.0, 1.0) * 0.75)
		draw_rect(Rect2(x0, y, x1 - x0, BAND), c)
		y += BAND


## 나무 한 겹: 기둥 + 풍성한 잎 수관 (leaves = [어두운, 중간, 밝은 잎색])
func _draw_forest_trees(view: Rect2, gap: float, seed_v: int, trunk: Color, trunk_hi: Color,
		leaves: Array, trunk_cells: int, top_off: float) -> void:
	var top := current_theme.top_boundary_y
	var floor_y := minf(active_bounds.end.y, view.end.y + 20.0)
	var i0 := floori((view.position.x - 90.0) / gap)
	var i1 := ceili((view.end.x + 90.0) / gap)
	for i in range(maxi(i0, 0), i1 + 1):
		var h := _hash(i * 31 + seed_v)
		var x := snappedf(i * gap + float(h % 50), P)
		if x > active_bounds.end.x + 80.0:
			continue
		var ty := snappedf(top - 20.0 + top_off + float(h % 40), P)
		var tw := trunk_cells * P
		draw_rect(Rect2(x, ty, tw, floor_y - ty), trunk)
		draw_rect(Rect2(x, ty, P, floor_y - ty), trunk_hi)
		var r := 6 + h % 3
		var c := Vector2(x + tw * 0.5, ty)
		for part in [[Vector2(0, 0), r], [Vector2(-6 * P, 5 * P), r - 2], [Vector2(6 * P, 4 * P), r - 2], [Vector2(0, 8 * P), r - 3]]:
			_pixel_disc(c + part[0], part[1], leaves[0])
			_pixel_disc(c + part[0] + Vector2(-P, -P), part[1] - 2, leaves[1])
			_pixel_disc(c + part[0] + Vector2(-2 * P, -2 * P), maxi(part[1] - 5, 1), leaves[2])
		# 기둥 중간중간 달린 잎 덩어리 (아래쪽에서도 숲이 풍성하게)
		var yy := ty + 220.0 + float(h % 60)
		while yy < floor_y - 70.0:
			if yy > view.position.y - 40.0 and yy < view.end.y + 40.0:
				var side := -1.0 if int(yy / 100.0 + h) % 2 == 0 else 1.0
				var cc := Vector2(x + tw * 0.5 + side * 3.0 * P, snappedf(yy, P))
				_pixel_disc(cc, 5, leaves[0])
				_pixel_disc(cc + Vector2(-P, -P), 3, leaves[1])
				_pixel_disc(cc + Vector2(side * 5.0 * P, 3.0 * P), 4, leaves[0])
			yy += 200.0


## 나뭇잎 사이로 비스듬히 내려오는 따뜻한 햇살 줄기 (천천히 일렁인다)
func _draw_forest_rays(view: Rect2) -> void:
	var top := current_theme.top_boundary_y
	var bottom := active_bounds.end.y - 20.0
	if view.end.y < top or view.position.y > bottom:
		return
	var y0 := maxf(top, floorf(view.position.y / BAND) * BAND)
	var y1 := minf(bottom, view.end.y)
	var rx := -160.0
	while rx < active_bounds.end.x + 200.0:
		var y := y0
		while y < y1:
			var k := (y - top) / (bottom - top)
			var x := snappedf(rx + (y - top) * 0.45 + sin(_time * 0.5 + rx) * 6.0, P)
			var w := snappedf(28.0 + k * 40.0, P)
			if x + w > view.position.x and x < view.end.x:
				draw_rect(Rect2(x, y, w, BAND), Color(1.0, 0.93, 0.6, 0.15 * (1.0 - k * 0.55)))
			y += BAND
		rx += 260.0


func _forest_floor_top(x: float) -> float:
	return snappedf(active_bounds.end.y - SAND_H + sin(x * 0.012) * 6.0 + sin(x * 0.041 + 1.3) * 3.0, P)


## 활성 영역 바닥: 이끼 낀 풀밭 + 풀잎 + 빨강·노랑 야생화
func _draw_forest_floor(view: Rect2) -> void:
	var floor_y := active_bounds.end.y
	if view.end.y < floor_y - SAND_H - 20.0:
		return
	var moss := Color("3f8f3a")
	var soil := current_theme.floor_color
	var xs := floorf(maxf(view.position.x, 0.0) / P) * P
	var x := xs
	var x_end := minf(view.end.x, active_bounds.end.x)
	while x < x_end:
		var top := _forest_floor_top(x)
		draw_rect(Rect2(x, top, P, floor_y - top), soil)
		draw_rect(Rect2(x, top, P, P * 2.0), moss)
		draw_rect(Rect2(x, top, P, P), Color("6bd66b"))
		if int(x / P) % 5 == 2:
			draw_rect(Rect2(x, top - P, P, P), Color("5fcf5f"))          # 풀잎
		if int(x / P) % 9 == 4:
			draw_rect(Rect2(x, top + P * 3.0, P, P), soil.darkened(0.25))
		x += P
	if view.end.y > floor_y:
		draw_rect(Rect2(xs, floor_y, x_end - xs, view.end.y - floor_y), soil.darkened(0.35))
	for k in range(maxi(floori(view.position.x / FLOWER_GAP) - 1, 0), ceili(view.end.x / FLOWER_GAP) + 1):
		var fx := snappedf(_flower_x(k), P)
		if fx > active_bounds.end.x:
			continue
		var fy := _forest_floor_top(fx)
		var petal := Color("ff4d4d") if k % 2 == 0 else Color("ffd93b")
		draw_rect(Rect2(fx, fy - P * 3.0, P, P * 3.0), Color("2f8f3a"))   # 줄기
		draw_rect(Rect2(fx - P, fy - P * 4.0, P * 3.0, P), petal)
		draw_rect(Rect2(fx, fy - P * 5.0, P, P * 3.0), petal)
		draw_rect(Rect2(fx, fy - P * 4.0, P, P), Color("fff3a8") if k % 2 == 0 else Color("a8541a"))


## 활성 영역 크기에 비례해 8~14마리의 순수 장식 생물(5종 순환)을 고르게 놓는다.
func _spawn_forest_life() -> void:
	_ambient.clear()
	var f := PixelArtFactory.new()
	var n := _ambient_count()
	var top := current_theme.top_boundary_y + 40.0
	var floor_y := active_bounds.end.y
	var max_k := maxi(int(active_bounds.end.x / FLOWER_GAP) - 2, 2)
	for i in n:
		var kind: String = FOREST_LIFE_KINDS[i % FOREST_LIFE_KINDS.size()]
		var d := {"kind": kind, "frame": 0, "phase": _spawn_rng.randf() * TAU,
			"dir": 1.0 if _spawn_rng.randf() < 0.5 else -1.0,
			"speed": float(FOREST_LIFE_SPEED[kind]) * _spawn_rng.randf_range(0.8, 1.2),
			"pos": Vector2.ZERO, "base_y": top}
		match kind:
			"bluebird": d.base_y = _spawn_rng.randf_range(top, lerpf(top, floor_y, 0.5))     # 상·중층 나뭇가지 높이
			"bunny": d.base_y = floor_y - 24.0
			"ladybug": d.base_y = _spawn_rng.randf_range(lerpf(top, floor_y, 0.3), lerpf(top, floor_y, 0.75))
			"seed": d.base_y = _spawn_rng.randf_range(top, lerpf(top, floor_y, 0.7))
			"bee":
				d.anchor = Vector2(_flower_x(_spawn_rng.randi_range(1, max_k)), floor_y - 58.0)   # 야생화 위
				d.fig8 = int(i / float(FOREST_LIFE_KINDS.size())) % 2 == 1                                   # 원형 / 8자 번갈아
		d.pos = Vector2(_spawn_rng.randf_range(80.0, active_bounds.end.x - 80.0), d.base_y)
		_ambient.append(d)
		for v in ([0] if kind == "seed" else [0, 1]):
			for flip in [false, true]:
				var key := "%s/%d/%s" % [kind, v, flip]
				if not _ambient_tex.has(key):
					var img := f.create_forest_life_texture(kind, v).get_image()
					if flip:
						img.flip_x()
					_ambient_tex[key] = ImageTexture.create_from_image(img)


func _update_forest_life(delta: float) -> void:
	if _ambient.is_empty():
		return
	var lo := 40.0
	var hi := active_bounds.end.x - 40.0
	var top := current_theme.top_boundary_y + 40.0
	var floor_y := active_bounds.end.y
	for d in _ambient:
		var p: Vector2 = d.pos
		var sp: float = d.speed
		var dir: float = d.dir
		var ph: float = d.phase
		var by: float = d.base_y
		var kind := str(d.kind)
		match kind:
			"bluebird":                                   # 날갯짓하며 가로 활공
				p.x += dir * sp * delta
				p.y = by + sin(_time * 1.3 + ph) * 10.0
				d.frame = 0 if sin(_time * 11.0 + ph) > 0.0 else 1
			"bunny":                                      # 깡총깡총: 0.6초 점프 + 휴식
				var cyc := fmod(_time + ph, 2.2)
				if cyc < 0.6:
					p.x += dir * sp * delta
					p.y = by - sin(cyc / 0.6 * PI) * 20.0
					d.frame = 1
				else:
					p.y = by
					d.frame = 0
			"bee":                                        # 야생화 둘레 원형 / 8자 비행
				var a: Vector2 = d.anchor
				var w := _time * 1.6 + ph
				var np := a + (Vector2(sin(w) * 46.0, sin(2.0 * w) * 16.0) if d.fig8 else Vector2(cos(w) * 42.0, sin(w) * 20.0))
				if absf(np.x - p.x) > 0.05:
					d.dir = 1.0 if np.x > p.x else -1.0
				p = np
				d.frame = 0 if sin(_time * 40.0 + ph) > 0.0 else 1
			"ladybug":                                    # 나뭇잎 사이를 느리게
				p.x += dir * sp * delta
				p.y = by + sin(_time * 0.7 + ph) * 14.0 + sin(_time * 1.9 + ph) * 3.0
				d.frame = 0 if sin(_time * 16.0 + ph) > 0.0 else 1
			_:                                            # 민들레 홀씨: 햇살 속 대각선 부유
				p.x += dir * sp * delta
				p.y += (sp * 0.55 + sin(_time * 1.4 + ph) * 6.0) * delta
				if p.y > floor_y - 70.0 or p.x < lo or p.x > hi:
					p = Vector2(lo if dir > 0.0 else hi, _spawn_rng.randf_range(top, top + 140.0))
		if kind != "bee" and kind != "seed" and (p.x < lo or p.x > hi):
			d.dir = -dir
			p.x = clampf(p.x, lo, hi)
		d.pos = p


func _draw_forest_life(view: Rect2) -> void:
	for d in _ambient:
		var p: Vector2 = d.pos
		if not view.grow(30.0).has_point(p):
			continue
		var tex: Texture2D = _ambient_tex.get("%s/%d/%s" % [d.kind, d.frame, float(d.dir) < 0.0])
		if tex:
			draw_texture(tex, (p - tex.get_size() * 0.5).round())


# ───────────────────────── 그리기 ─────────────────────────

func _draw() -> void:
	var view := _view_rect()
	if is_forest():
		if camp_mode:
			_draw_forest_camp(view)
		else:
			_draw_forest(view)
		return
	_draw_background(view)
	_draw_light_rays(view)
	for o in objects:
		if view.intersects(o.rect):
			_draw_object(o)
	_draw_trench_floor(view)
	_draw_decor(view)
	_draw_sand_floor(view)
	_draw_surface(view)
	_draw_boat(view)
	if camp_mode:
		var bob := Vector2(0, roundf(sin(_time * 1.6) * 1.5))          # 보트와 같은 박자로 출렁
		_draw_pals(_pal_spots().map(func(v: Vector2) -> Vector2: return v + bob))


## 현재 카메라가 보는 영역(이 노드의 로컬 좌표) + 여유 마진
func _view_rect() -> Rect2:
	var inv := get_global_transform_with_canvas().affine_inverse()
	return (inv * get_viewport_rect()).grow(CULL_MARGIN)


func _cells(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(x, y, w * P, h * P), c)


func _pixel_disc(center: Vector2, radius: int, c: Color) -> void:
	for gy in range(-radius, radius + 1):
		var half := int(sqrt(float(radius * radius - gy * gy)) + 0.5)
		draw_rect(Rect2(center.x - half * P, center.y + gy * P, (half * 2 + 1) * P, P), c)


func _draw_background(view: Rect2) -> void:
	var x0 := maxf(view.position.x, 0.0)
	var x1 := minf(view.end.x, WORLD_W)
	if x1 <= x0:
		return
	# 하늘 (밴드 그라데이션)
	var y := floorf(maxf(view.position.y, 0.0) / BAND) * BAND
	var sky_end := minf(view.end.y, SURFACE_Y)
	while y < sky_end:
		var next := minf(y + BAND, SURFACE_Y)
		draw_rect(Rect2(x0, y, x1 - x0, next - y), current_theme.sky_color.lerp(current_theme.sky_horizon_color, y / SURFACE_Y))
		y = next
	# 물 — 미리 구운 수색 텍스처에서 화면에 보이는 영역만 잘라 그린다
	var tex_size := _water_tex.get_size()
	var wy0 := maxf(view.position.y, SURFACE_Y)
	var wy1 := minf(view.end.y, WORLD_H)
	if wy1 > wy0:
		var bx0 := floorf(x0 / WATER_BLOCK.x)
		var bx1 := minf(ceilf(x1 / WATER_BLOCK.x), tex_size.x)
		var by0 := floorf((wy0 - SURFACE_Y) / WATER_BLOCK.y)
		var by1 := minf(ceilf((wy1 - SURFACE_Y) / WATER_BLOCK.y), tex_size.y)
		var src := Rect2(bx0, by0, bx1 - bx0, by1 - by0)
		var dst := Rect2(src.position * WATER_BLOCK + Vector2(0, SURFACE_Y), src.size * WATER_BLOCK)
		draw_texture_rect_region(_water_tex, dst, src)
	# 해
	var sun := Vector2(600, 44)
	if view.has_point(sun):
		_pixel_disc(sun, 6, Color(1.0, 0.95, 0.6, 0.35))
		_pixel_disc(sun, 4, Color("ffe680"))


func _draw_light_rays(view: Rect2) -> void:
	var top := SURFACE_Y + P
	var bottom := 600.0
	if view.position.y > bottom or view.end.y < top:
		return
	var y0 := maxf(top, floorf(view.position.y / BAND) * BAND)
	var y1 := minf(bottom, view.end.y)
	var rx := -160.0
	while rx < WORLD_W:
		var y := y0
		while y < y1:
			var k := (y - top) / (bottom - top)
			var x := snappedf(rx + (y - top) * 0.45 + sin(_time * 0.6 + rx) * 6.0, P)
			var w := snappedf(24.0 + k * 32.0, P)
			if x + w > view.position.x and x < view.end.x:
				draw_rect(Rect2(x, y, w, BAND), Color(1.0, 1.0, 0.85, 0.16 * (1.0 - k)))
			y += BAND
		rx += 230.0


func _draw_surface(view: Rect2) -> void:
	if view.position.y > SURFACE_Y + 12.0 or view.end.y < SURFACE_Y - 12.0:
		return
	var x := floorf(maxf(view.position.x, 0.0) / P) * P
	var x_end := minf(view.end.x, WORLD_W)
	draw_rect(Rect2(x, SURFACE_Y, x_end - x, P), Color("bff4ff"))
	while x < x_end:
		var wv := sin(x * 0.05 + _time * 2.0)
		if wv > 0.55:
			draw_rect(Rect2(x, SURFACE_Y - P, P, P), Color("e8fdff"))
		elif wv < -0.6:
			draw_rect(Rect2(x, SURFACE_Y + P, P, P), Color(1, 1, 1, 0.35))
		x += P


## 활성 영역 바닥에 부드러운 모래 해저: 물결 모양 윗면 + 밝은 모래 알갱이. 월드 끝(심해 바닥)이면 그리지 않는다.
func _draw_sand_floor(view: Rect2) -> void:
	var floor_y := active_bounds.end.y
	if floor_y >= WORLD_H:
		return
	if view.end.y < floor_y - SAND_H - 12.0 or view.position.y > floor_y:
		return
	var x := floorf(maxf(view.position.x, 0.0) / P) * P
	var x_end := minf(view.end.x, active_bounds.end.x)
	var sand := current_theme.floor_color
	var sand_d := Color("c9a86a")
	var sand_l := Color("f6e6b8")
	while x < x_end:
		var bump := sin(x * 0.012) * 6.0 + sin(x * 0.041 + 1.3) * 3.0
		var top := snappedf(floor_y - SAND_H + bump, P)
		draw_rect(Rect2(x, top, P, floor_y - top), sand)
		draw_rect(Rect2(x, top, P, P), sand_l)
		draw_rect(Rect2(x, floor_y - P * 2.0, P, P * 2.0), sand_d)
		if int(x / P) % 7 == 3:
			draw_rect(Rect2(x, top + P * 2.0, P, P), sand_d)        # 모래 알갱이
		if int(x / P) % 29 == 11:
			draw_rect(Rect2(x, top - P, P, P), Color("ffb3c1"))     # 작은 분홍 조개껍데기
		x += P


func _draw_trench_floor(view: Rect2) -> void:
	if view.end.y < WORLD_H - 90.0:
		return
	var x := floorf(maxf(view.position.x, 0.0) / P) * P
	var x_end := minf(view.end.x, WORLD_W)
	while x < x_end:
		var h := 28.0 + sin(x * 0.011) * 18.0 + sin(x * 0.037) * 9.0
		h += 8.0 if sin(x * 0.13) > 0.7 else 0.0
		var top := snappedf(WORLD_H - h, P)
		draw_rect(Rect2(x, top, P, WORLD_H - top), current_theme.lower_bg_color)
		draw_rect(Rect2(x, top, P, P), Color("1f3358"))
		if int(x / P) % 23 == 0:
			var glow := 0.35 + 0.35 * sin(_time * 1.7 + x)
			draw_rect(Rect2(x, top + P * 2.0, P, P), Color(0.4, 1.0, 0.9, glow))
		x += P


func _draw_object(o: Dictionary) -> void:
	match o.t:
		"cloud": _draw_cloud(o)
		"srock": _draw_shallow_rock(o)
		"coral": _draw_coral(o)
		"kelp": _draw_kelp(o)
		"krock":
			_draw_rock(o.x, o.y, o.w, o.h, o.v, Color("3e5a5a"), Color("567575"), Color("2a4040"))
		"cave": _draw_cave(o)
		"wreck": _draw_wreck(o)
		"trock":
			_draw_rock(o.x, o.y, o.w, o.h, o.v, Color("141f3a"), Color("22325a"), Color("0b1328"))
		"jelly": _draw_jelly(o)
		"plankton": _draw_plankton(o)


# ── 오브젝트별 도트 그리기 ──

func _draw_cloud(o: Dictionary) -> void:
	var s: float = P * float(o.s)
	var ox: float = snappedf(o.x + sin(_time * 0.2 + float(o.v % 100)) * 8.0, P)
	var oy: float = o.y
	var rows := [[4, 6], [1, 13], [0, 16], [2, 12]]
	for r in rows.size():
		var c := Color("d4ecf7") if r == rows.size() - 1 else Color.WHITE
		draw_rect(Rect2(ox + rows[r][0] * s, oy + r * s, rows[r][1] * s, s), c)


## 바닥이 (ox, oy)인 도트 바위. inverted=false 면 위로 갈수록 좁아진다.
func _draw_rock(ox: float, oy: float, w: int, h: int, v: int,
		base: Color, light: Color, dark: Color) -> void:
	for r in h:
		var k := float(r + 1) / float(h)
		var half := int(round(w * (0.35 + 0.65 * sqrt(k)))) + ((v >> (r % 24)) & 1)
		var c := light if r == 0 else (dark if r == h - 1 else base)
		_cells(ox - half * P, oy - float(h - r) * P, half * 2, 1, c)


func _draw_shallow_rock(o: Dictionary) -> void:
	var ox: float = o.x
	var oy: float = o.y
	var h: int = o.h
	var v: int = o.v
	_draw_rock(ox, oy, o.w, h, v, Color("7d8f99"), Color("a7bcc4"), Color("5b6b75"))
	# 흔들리는 해초
	var top := oy - h * P
	for b in 4:
		var bx := ox + float(b * 3 - 5) * P
		var blen := 3 + (v >> (b * 3)) % 4
		for i in blen:
			var dx := roundf(sin(_time * 1.5 + b + i * 0.5) * i * 0.25)
			var c := Color("81c784") if i == blen - 1 else Color("4caf50")
			_cells(bx + dx * P, top - (i + 1) * P, 1, 1, c)
	# 불가사리
	if v % 3 == 0:
		var sx := ox + 2.0 * P
		var sy := oy - 2.0 * P
		var star := Color("ff8a3d")
		_cells(sx, sy - P, 1, 3, star)
		_cells(sx - P, sy, 3, 1, star)
		_cells(sx, sy, 1, 1, Color("ffc078"))


func _draw_coral(o: Dictionary) -> void:
	var ox: float = o.x
	var oy: float = o.y
	var v: int = o.v
	var col: Color = o.c
	var tip := col.lightened(0.35)
	var shade := col.darkened(0.3)
	_draw_rock(ox, oy, 5, 2, v, Color("8a7f9a"), Color("a99fb8"), Color("6a6080"))
	var by := oy - 2.0 * P
	match v % 4:
		0:  # 가지 산호
			var th := 8 + v % 5
			_cells(ox, by - th * P, 1, th, col)
			_cells(ox, by - th * P - P, 1, 1, tip)
			for arm in [[-1, 3, 3], [1, 5, 4], [-1, 6, 2]]:
				var d: int = arm[0]
				var ay := by - float(arm[1]) * P
				_cells(ox + d * P, ay, 1, 1, col)
				_cells(ox + d * 2 * P, ay - float(arm[2]) * P, 1, arm[2] + 1, col)
				_cells(ox + d * 2 * P, ay - float(arm[2] + 1) * P, 1, 1, tip)
		1:  # 부채 산호
			var rad := 5 + v % 3
			for gy in rad:
				var half := int(sqrt(float(rad * rad - gy * gy)))
				for gx in range(-half, half + 1):
					if (gx + gy) % 3 != 0:
						var c := tip if gy == rad - 1 or absi(gx) == half else col
						_cells(ox + gx * P, by - float(gy + 2) * P, 1, 1, c)
			_cells(ox, by - 2.0 * P, 1, 2, shade)
		2:  # 관 산호
			for t in 4:
				var th := 3 + (v >> (t * 3)) % 6
				var tx := ox + float(t * 3 - 5) * P
				_cells(tx, by - th * P, 2, th, col)
				_cells(tx, by - th * P - P, 2, 1, tip)
				_cells(tx, by - th * P - P, 1, 1, shade)
		_:  # 뇌 산호
			var rows := [[-2, 4], [-3, 6], [-4, 8], [-4, 8]]
			for r in rows.size():
				var y := by - float(rows.size() - r) * P
				_cells(ox + rows[r][0] * P, y, rows[r][1], 1, tip if r % 2 == 0 else col)
				_cells(ox + (rows[r][0] + 1 + r % 2) * P, y, 1, 1, shade)


func _draw_kelp(o: Dictionary) -> void:
	var ox: float = o.x
	var oy: float = o.y
	var h: int = o.h
	var phase := float(int(o.v) % 628) / 100.0
	var stalk := Color("3d7a35")
	var leaf := Color("5aa344")
	var leaf_d := Color("2f5f2a")
	_draw_rock(ox, oy + 2.0 * P, 4, 2, o.v, Color("3e5a5a"), Color("567575"), Color("2a4040"))
	var x := ox
	for i in h:
		var dx := roundf(sin(_time * 1.1 + phase + i * 0.12) * i * 0.06)
		x = ox + dx * P
		var y := oy - float(i + 1) * P
		_cells(x, y, 1, 1, stalk)
		if i % 5 == 2 and i > 4:
			var side := 1.0 if (i % 10) < 5 else -1.0
			_cells(x + side * P, y, 1, 1, leaf_d)
			_cells(x + side * 2.0 * P, y, 1, 1, leaf)
			_cells(x + side * 2.0 * P, y - P, 1, 1, leaf)
			_cells(x + side * 3.0 * P, y - P, 1, 1, leaf)
	# 꼭대기 공기주머니
	_cells(x, oy - float(h + 2) * P, 2, 2, Color("a8b83a"))


func _draw_cave(o: Dictionary) -> void:
	var ox: float = o.x
	var oy: float = o.y
	var w: int = o.w
	var h: int = o.h
	var v: int = o.v
	_draw_rock(ox, oy, w, h, v, Color("2b3d55"), Color("40597a"), Color("1b2a3d"))
	# 동굴 입구
	var oh := int(h * 0.55)
	var ow := w * 0.4
	var mouth := Color("070f1d")
	for r in oh:
		var half := int(round(ow * sqrt(float(r + 1) / float(oh))))
		_cells(ox - half * P, oy - float(oh - r) * P, half * 2, 1, mouth)
	# 어둠 속에서 깜빡이는 눈
	if v % 3 == 0 and fmod(_time + float(v % 7), 5.0) > 0.25:
		var ey := oy - float(int(oh * 0.5)) * P
		_cells(ox - 2.0 * P, ey, 1, 1, Color("ffd43b"))
		_cells(ox + P, ey, 1, 1, Color("ffd43b"))


func _draw_wreck(o: Dictionary) -> void:
	var ox: float = o.x
	var oy: float = o.y
	var v: int = o.v
	var flip := 1.0 if v % 2 == 0 else -1.0
	var wood := Color("5b4634")
	var wood_l := Color("7a6048")
	var wood_d := Color("3b2d22")
	var moss := Color("3f6b4a")
	var gap := [5, 9, 11, 8, 4]  # 부서진 구멍 깊이
	var mast_top := 0.0
	for cx in range(-28, 28):
		var x := ox + cx * flip * P
		var top := -14 + int(round(cx * 0.18))
		var lift := int(pow(maxf(0.0, absf(cx) - 18.0), 2.0) / 6.0)
		var bottom := int(round(cx * 0.18)) - lift
		if cx >= 8 and cx < 13:
			top += gap[cx - 8]
		if bottom <= top:
			continue
		_cells(x, oy + top * P, 1, bottom - top, wood)
		_cells(x, oy + top * P, 1, 1, moss if ((v >> ((cx + 28) % 24)) & 1) != 0 else wood_l)
		for k in range(top + 4, bottom, 4):
			_cells(x, oy + k * P, 1, 1, wood_d)
		if cx % 7 == 0 and (cx < 8 or cx >= 13):
			_cells(x, oy + (top + 6) * P, 1, 1, Color("6fa8a0"))
		if cx == -8:
			mast_top = oy + top * P
	# 부러진 돛대
	for i in 20:
		var mx := ox + (-8.0 + roundf(i * 0.35)) * flip * P
		_cells(mx, mast_top - float(i + 1) * P, 1, 1, wood_d if i % 6 == 5 else wood)
	# 모래 언덕 + 보물상자
	for r in 3:
		_cells(ox - float(32 - r * 3) * P, oy + float(r - 1) * P, (32 - r * 3) * 2, 1, Color("3b4a5c"))
	var chx := ox + 20.0 * flip * P
	_cells(chx, oy - 4.0 * P, 4, 3, Color("6b4423"))
	_cells(chx, oy - 3.0 * P, 4, 1, Color("e0b040"))
	_cells(chx + P, oy - 3.0 * P, 1, 1, Color("fff3bf"))


func _draw_jelly(o: Dictionary) -> void:
	var phase := float(int(o.v) % 628) / 100.0
	var ox: float = o.x
	var oy: float = snappedf(o.y + sin(_time * 1.3 + phase) * 6.0, 2.0)
	var col: Color = o.c
	var pulse := 0.5 + 0.5 * sin(_time * 2.2 + phase)
	# 발광
	_pixel_disc(Vector2(ox, oy), 7, Color(col, 0.06 + 0.06 * pulse))
	_pixel_disc(Vector2(ox, oy), 4, Color(col, 0.10 + 0.10 * pulse))
	# 갓
	var rows := [[-1, 3], [-2, 5], [-3, 7], [-3, 7]]
	for r in rows.size():
		var c := col.lightened(0.45) if r == 0 else col
		_cells(ox + rows[r][0] * P, oy + float(r - 3) * P, rows[r][1], 1, c)
	_cells(ox - P, oy - 2.0 * P, 1, 1, Color(1, 1, 1, 0.8))
	# 촉수
	for t in 4:
		var tx := -3 + t * 2
		for k in range(1, 6 + t % 2):
			var wob := roundf(sin(_time * 2.0 + phase + k * 0.8 + t) * 0.8)
			_cells(ox + (tx + wob) * P, oy + k * P, 1, 1, Color(col, 0.8 - k * 0.1))


func _draw_plankton(o: Dictionary) -> void:
	var a := 0.25 + 0.5 * absf(sin(_time * 0.9 + float(int(o.v) % 628) / 100.0))
	draw_rect(Rect2(o.x, o.y, P, P), Color(0.6, 1.0, 0.95, a))


# ── 다이빙 보트 ──

func _bc(b: Vector2, cx: int, cy: int, w: int, h: int, c: Color) -> void:
	draw_rect(Rect2(b.x + cx * P, b.y + cy * P, w * P, h * P), c)


func _draw_boat(view: Rect2) -> void:
	var b := Vector2(BOAT_POS.x, BOAT_POS.y + roundf(sin(_time * 1.6) * 1.5))
	if not view.intersects(Rect2(b.x - 100.0, b.y - 90.0, 200.0, 120.0)):
		return
	var wood := Color("a0652f")
	var wood_l := Color("c08347")
	var wood_d := Color("5a3a22")
	var steel := Color("b8c4cc")
	# 물속 그림자
	draw_rect(Rect2(b.x - 13.0 * P, SURFACE_Y + P * 2.0, 26.0 * P, P * 2.0), Color(0.0, 0.2, 0.3, 0.25))
	# 선체 (행 0 = 수면 근처)
	_bc(b, -16, -4, 32, 1, wood_d)
	_bc(b, -15, -3, 30, 1, wood)
	_bc(b, -14, -2, 28, 1, wood_l)
	_bc(b, -13, -1, 26, 1, Color("c94f3d"))
	_bc(b, -12, 0, 24, 1, wood)
	_bc(b, -10, 1, 20, 1, wood_d)
	for i in range(-12, 14, 5):
		_bc(b, i, -3, 1, 1, wood_d)
	# 선실
	_bc(b, -10, -9, 11, 1, Color("c94f3d"))
	_bc(b, -9, -8, 9, 4, Color("f2e6c9"))
	_bc(b, -7, -7, 2, 2, Color("8fd3ff"))
	_bc(b, -3, -7, 2, 3, wood_d)
	# 돛대 + 다이빙 깃발(빨강 바탕 흰 대각선)
	_bc(b, 5, -19, 1, 15, Color("6b4423"))
	_bc(b, 6, -19, 5, 4, Color("d9342b"))
	for i in 4:
		_bc(b, 6 + i, -19 + i, 2 if i < 3 else 1, 1, Color.WHITE)
	# 산소통
	_bc(b, 9, -7, 2, 3, Color("ffd43b"))
	_bc(b, 9, -8, 2, 1, steel)
	_bc(b, 12, -6, 2, 2, Color("ff922b"))
	_bc(b, 12, -7, 2, 1, steel)
	# 선미 다이빙 사다리 (물속까지)
	_bc(b, 16, -5, 1, 9, steel)
	_bc(b, 18, -5, 1, 9, steel)
	for k in [-4, -2, 0, 2]:
		_bc(b, 17, k, 1, 1, steel)
	# 수면 아래 잠긴 부분에 물빛 덧칠
	var under := SURFACE_Y + P
	draw_rect(Rect2(b.x - 17.0 * P, under, 37.0 * P, b.y + 5.0 * P - under), Color(0.39, 0.84, 0.92, 0.4))


# ───────────────────────── 캠프: 동물 친구들 · 숲 캠핑 텐트 ─────────────────────────

func set_camp_mode(on: bool) -> void:
	camp_mode = on
	queue_redraw()


## 캠프에 나와 있는 동물 친구들 = 지금 탐험하는 친구를 뺀 해금된 친구 (최대 4)
func _pal_ids() -> Array[String]:
	var me := str(_save.selected_character) if _save else "cat"
	var out: Array[String] = []
	for id: String in SAVE_SCRIPT.CHARACTERS:
		if id != me and (_save == null or _save.is_character_unlocked(id)):
			out.append(id)
	return out.slice(0, 4)


## spots[i] = i번째 친구 발밑. 숨쉬기(세로 살짝 늘었다 줄기) + 터치하면 폴짝. 다이버 쪽을 바라본다.
func _draw_pals(spots: Array) -> void:
	var ids := _pal_ids()
	for i in mini(ids.size(), spots.size()):
		var id := ids[i]
		if not _pal_tex.has(id):
			_pal_tex[id] = PixelArtFactory.new().create_diver_texture(id, 1, false)
		var feet: Vector2 = spots[i]
		var jt: float = _pal_jump.get(id, 0.0)
		var jump := sin(PI * (1.0 - jt / PAL_JUMP_TIME)) * 18.0 if jt > 0.0 else 0.0
		var breathe := 1.0 + 0.04 * sin(_time * 2.4 + i * 1.3)
		var face := 1.0 if feet.x < CatDiver.BOAT_SPOT.x else -1.0
		if is_forest():
			draw_rect(Rect2(feet.x - 12.0, feet.y - 2.0, 24.0, 4.0), Color(0.1, 0.2, 0.05, 0.25))   # 그림자
		draw_set_transform(Vector2(feet.x, feet.y - roundf(jump)), 0.0, Vector2(face, breathe))
		draw_texture(_pal_tex[id], Vector2(-45, -63))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _pal_spots() -> Array:
	if is_forest():
		return [Vector2(184, CAMP_GROUND_Y + 4.0), Vector2(210, CAMP_GROUND_Y + 4.0),
			Vector2(236, CAMP_GROUND_Y + 4.0), Vector2(262, CAMP_GROUND_Y + 4.0)]
	return [Vector2(292, BOAT_POS.y - 16.0), Vector2(314, BOAT_POS.y - 16.0),
		Vector2(368, BOAT_POS.y - 16.0), Vector2(392, BOAT_POS.y - 16.0)]


## 캠프에서 친구를 터치하면 폴짝 뛴다 (다이버는 캠프에서 터치를 쓰지 않는다)
func _unhandled_input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if not camp_mode or touch == null or not touch.pressed:
		return
	var wp := get_global_transform_with_canvas().affine_inverse() * touch.position
	var ids := _pal_ids()
	var spots := _pal_spots()
	for i in mini(ids.size(), spots.size()):
		var feet: Vector2 = spots[i]
		if Rect2(feet + Vector2(-16, -52), Vector2(32, 56)).has_point(wp):
			_pal_jump[ids[i]] = PAL_JUMP_TIME
			pal_tapped.emit(ids[i])
			get_viewport().set_input_as_handled()
			return


func _update_pals(delta: float) -> void:
	for id in _pal_jump.keys():
		_pal_jump[id] = maxf(0.0, float(_pal_jump[id]) - delta)


## 숲 캠프: 하늘·먼 숲 능선 + 잔디 공터 + 랜턴 + 캠핑 텐트 + 통나무 의자 + 모닥불(불티) + 동물 친구들
func _draw_forest_camp(view: Rect2) -> void:
	if _camp_tex.is_empty():
		var f := PixelArtFactory.new()
		_camp_tex = {"tent": f.create_tent_texture(), "log": f.create_log_seat_texture(),
			"lantern": f.create_lantern_texture()}
		for k in 3:
			_camp_tex["fire%d" % k] = f.create_campfire_texture(k)
	_draw_forest_backdrop(view)
	for o in objects:
		if o.t == "cloud" and view.intersects(o.rect):
			_draw_cloud(o)
	var gy := CAMP_GROUND_Y
	var x1 := view.end.x
	for i in range(0, ceili(x1 / 36.0) + 1):                       # 먼 숲 능선 (두 겹)
		var h := _hash(i * 17 + 5)
		_pixel_disc(Vector2(i * 36.0 + float(h % 16), gy - 30.0 + float(h % 12)), 6 + h % 3, Color("5f9f55"))
	for i in range(0, ceili(x1 / 44.0) + 1):
		var h := _hash(i * 29 + 3)
		_pixel_disc(Vector2(i * 44.0 + 20.0 + float(h % 14), gy - 16.0 + float(h % 8)), 5 + h % 3, Color("3f8a45"))
	draw_rect(Rect2(0, gy - 8.0, x1, view.end.y - gy + 8.0), Color("7cc36a"))   # 잔디 공터
	draw_rect(Rect2(0, gy - 8.0, x1, P), Color("9edc7f"))
	var x := 0.0
	while x < x1:                                                     # 풀잎
		if int(x / P) % 7 == 3:
			draw_rect(Rect2(x, gy - 8.0 - P, P, P), Color("5fae55"))
		x += P
	draw_rect(Rect2(268, gy - 2.0, 72, 10), Color("c9a86a"))          # 모닥불 둘레 흙바닥
	draw_rect(Rect2(276, gy - 4.0, 56, 2), Color("c9a86a"))
	var glow := 0.16 + 0.05 * sin(_time * 7.0) + 0.03 * sin(_time * 13.0)
	_pixel_disc(Vector2(58, gy - 30.0), 5, Color(1.0, 0.85, 0.45, 0.10))   # 랜턴 빛
	draw_texture(_camp_tex.lantern, Vector2(48, gy - 44.0))
	draw_texture(_camp_tex.tent, Vector2(86, gy - 52.0))
	draw_texture(_camp_tex.log, Vector2(166, gy - 6.0))
	draw_texture(_camp_tex.log, Vector2(222, gy - 6.0))
	_pixel_disc(Vector2(304, gy - 8.0), 7, Color(1.0, 0.6, 0.2, glow))       # 모닥불 빛
	draw_texture(_camp_tex["fire%d" % (int(_time * 8.0) % 3)], Vector2(290, gy - 22.0))
	for k in 9:                                                       # 불티: 흔들리며 올라가다 사라짐
		var t := fmod(_time * 0.55 + k * 0.113, 1.0)
		var ex := 304.0 + sin(_time * 2.0 + k * 2.3) * 7.0 * t + float(k % 3 - 1) * 3.0
		var c := Color("ffe066").lerp(Color("ff5a2a"), t)
		c.a = 1.0 - t
		draw_rect(Rect2(roundf(ex), roundf(gy - 18.0 - t * 54.0), 2, 2), c)
	_draw_pals(_pal_spots())
