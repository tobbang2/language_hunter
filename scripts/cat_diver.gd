class_name CatDiver
extends Node2D
## 고양이 다이버 — 원터치 수중 이동, 방향 버튼 연속 유영, 물결 링·기포 이펙트,
## 싱글/더블 탱크 외형 교체, 심해 야광 해구 헬멧 라이트 연출,
## 보트 대기(is_diving == false) ↔ 입수(start_dive) ↔ 복귀(return_to_boat) 순환,
## 손가락 터치·홀드(드래그) 자유 유영, 글자 생물 원터치 타겟팅 → 사거리까지 자동 접근 → 자동 도구(해파리=버블 작살, 조개=무지개 뜰채),
## 음절 발음(TTS)·포획/튕김 효과음.
## set_environment_mode("ocean"/"forest"): 바다 = 헬멧·산소통·유영 기울기·기포·작살/뜰채,
## 숲 = 장비 없이 귀·모자 노출·총총 바운스·풀잎/반짝 흙먼지·나비채 (스케일·데드존·사거리·글자 들어올리기는 공통).

const SURFACE_Y := 140.0
# 상단 이동 제한선은 OceanWorld.current_theme.top_boundary_y (바다 175: 수면 아래)
const FLOOR_MARGIN := 50.0     # 활성 영역 바닥에서 이만큼 위까지만
const WORLD_W := 3415.0
const WORLD_H := 2560.0
const BODY_MARGIN := 32.0      # 월드 가장자리 여유 (64x64 스프라이트 절반)

const MAX_SPEED := 170.0
const ACCEL := 320.0           # 가속·감속 정도
const ARRIVE_RADIUS := 90.0    # 이 거리 안에서부터 감속
const MAX_TILT := deg_to_rad(15.0)

const RIPPLE_TIME := 0.5
const BUBBLE_INTERVAL := 0.22
# 64x64 스프라이트 중심(32,32) 기준 (오른쪽을 볼 때) — PixelArtFactory.HELMET_C (45,30), 반지름 14
const HELMET_TOP := Vector2(13, -16)  # 헬멧 꼭대기
const HELMET_CENTER := Vector2(13, -2) # 헬멧 유리 중심
const DEADZONE := 20.0         # 목표 반경 이 안이면 방향·기울기를 그대로 두고 제자리 호버링 (손가락 밑 떨림 방지)

# 보트 대기·입수 위치 (보트는 OceanWorld.BOAT_POS 340,135 에서 sin(t*1.6)*1.5 로 출렁인다)
const BOAT_SPOT := Vector2(340, 122)
const DIVE_SPOT := Vector2(340, 240)
const CAMP_SPOT := Vector2(352, 118)    # 숲 캠프: 모닥불 옆 잔디 공터에 선 자리 (발밑 = OceanWorld.CAMP_GROUND_Y)

# 자동 도구
# 장비 강화 단계별 성능 (Lv.1 / Lv.2 / Lv.3) — SaveManager.upgrade_levels 로 고른다
const HARPOON_RANGES := [110.0, 145.0, 180.0]   # 해파리(floating) 사거리
const HARPOON_SPEEDS := [520.0, 650.0, 800.0]   # 작살 비행 속도 (px/s)
const NET_RANGES := [65.0, 95.0, 125.0]         # 조개(bottom) 사거리
const FIN_SPEED_MULTS := [1.0, 1.2, 1.4]        # 터보 오리발: 유영 속도 배율
# 숲 전용 장비 (SaveManager forest_* 레벨, 바다 장비와 별개)
const FOREST_NET_RANGES := [95.0, 120.0, 145.0]  # 잠자리채 근접 포획 반경
const BOW_RANGES := [240.0, 300.0, 360.0]        # 요정 활 사거리
const BOW_SPEEDS := [360.0, 460.0, 580.0]        # 별빛 비눗방울 화살 속도 (px/s)
const SHOE_SPEED_MULTS := [1.0, 1.2, 1.4]        # 운동화: 숲 걷기 속도 배율
const BOW_DRAW_TIME := 0.28                      # 활시위를 당기는 시간
const HAND := Vector2(6, 13)   # 스프라이트 중심 기준 앞발 (오른쪽을 볼 때)
## 숲 직립 자세용 텍스처가 따로 있는 옷
const _FOREST_OUTFITS := ["fairy_tunic", "archer_tunic", "mermaid_suit"]
const COSTUME_SLOTS := ["back", "outfit", "face", "hat"]   # 아래에서 위로 겹치는 순서 (back 은 몸 뒤)
const ROPE_COLOR := Color("f3e2bd")
const SPEAK_LEAD := 0.06       # 발음 전 아주 짧은 쉼 (앞소리 잘림 방지)
# 길잡이 황금 기포
const HINT_COUNT := 4
const HINT_TRAVEL := 1.6       # 한 기포가 흘러가는 시간(초)
const HINT_DIST := 190.0

# 심해 야광 해구(5번째 행) 조명 연출 — 바이옴 판정은 OceanWorld.get_biome_at()
const DEEP_COLOR := Color("182442")
const DEEP_FADE_TIME := 1.2    # 밝기 전환에 걸리는 시간(초)

# 숲 모드 연출
const HOP_FREQ := 11.0         # 총총 걸음 바운스 속도
const HOP_HEIGHT := 3.0        # 바운스 높이(px)
const DUST_INTERVAL := 0.12
const DUST_LIFE := 0.6
const FOOT := Vector2(-3, 31)  # 스프라이트 중심 기준 발밑 (숲 직립 자세, 오른쪽을 볼 때)
const FOREST_SHIFT := 13.0   # 숲 직립 스프라이트(몸통 중심 x=45)를 노드 원점(32)으로 당기는 거리 — 좌우 반전에도 제자리
const FOREST_HAND := Vector2(10, 14)   # 숲 직립 자세의 앞발 (몸통 정중앙 기준)
const DUST_COLORS: Array[Color] = [Color("7bd67a"), Color("4caf50"), Color("c9a86a"), Color("fff27a")]
const FOREST_RANGE := 95.0     # 숲: 잠자리채 포획·보물 바구니 열기 사거리
const TRAIL_START := Vector2(96, 240)   # 숲길 입구 (OceanWorld 가 입구 아치를 그린다)
const TRAIL_WALK_TIME := 1.1
## 입력 잠금 안전장치: 도구 사용(is_attacking)이 이 시간을 넘기면 강제로 풀고, 입수·숲길 입장 연출이 이 시간을 넘기면 조작을 켠다
const ATTACK_FAILSAFE := 1.5
const ENTER_FAILSAFE := 3.0

## 입수를 시작할 때 / 보트로 돌아왔을 때 (OceanWorld 가 글자 생물 스폰·정리에 쓴다)
signal dive_started
signal returned_to_boat
## 자동 도구를 쓰기 시작할 때 ("harpoon" / "net") — HUD 도구 뱃지용
signal tool_used(tool: String)
## 활성 도구 모드가 바뀜 ("ranged" 원거리 / "melee" 근거리)
signal tool_mode_changed(mode: String)
## 도구가 생물에 닿았을 때 — OceanWorld 가 정답/오답을 판정한다
signal tool_hit(creature: LetterCreature, tool: String)
## 보물상자 75px 안에 들어옴 — OceanWorld 가 상자를 연다
signal chest_reached(chest: Node2D)
const CHEST_RANGE := 75.0
const CHEST_GROUP := "treasure_chest"
var _chest_target: Node2D

@export var tank_count := 1
@export var canvas_modulate_path: NodePath = ^"../CanvasModulate"

var target := Vector2.ZERO
var velocity := Vector2.ZERO
var facing := 1.0              # 1 = 오른쪽, -1 = 왼쪽

var _factory := PixelArtFactory.new()
var _audio := AudioFactory.new()
var _textures := {}            # tank_count → ImageTexture 캐시
var _sprite: Sprite2D
var _sfx: AudioStreamPlayer
var _ripples: Array[Dictionary] = []   # {pos: Vector2, t: float}
var _bubbles: Array[Dictionary] = []   # {pos: Vector2, speed: float, phase: float, size: float}
var _bubble_timer := 0.0
var _time := 0.0
## 손가락 홀드 유영: 빈 바다를 누르고 있는 동안 true. 누른 화면 좌표(held_screen_pos)를
## 매 물리 프레임 월드 좌표로 바꿔 목표로 삼으므로, 카메라가 따라 움직여도 그 방향으로 계속 헤엄친다.
var is_touch_held := false:
	set(v):
		if v != is_touch_held:
			DebugInput.trace("touch_held %s → %s (idx %d)" % [is_touch_held, v, _held_index])
		is_touch_held = v
var held_screen_pos := Vector2.ZERO
var _held_index := -1           # 홀드를 시작한 손가락 번호 (다른 손가락은 무시)
var _held_world := Vector2.ZERO # 지금 손가락이 가리키는 월드 위치 (유도 링 그리기용)

## true = 수중 조작 가능, false = 보트 위 대기 (터치 이동·방향 버튼 무시)
var is_diving := false
var _entering := false         # 입수 연출(트윈) 진행 중
var _dive_tween: Tween
var _splash_sfx: AudioStreamPlayer
var _chime_sfx: AudioStreamPlayer

## 터치로 지정한 글자 생물 (null = 타겟 없음)
var target_creature: LetterCreature
## 작살·뜰채가 날아가는 중 — 이 동안은 새 조준·중복 발사를 막는다
var is_attacking := false:
	set(v):
		if v != is_attacking:
			DebugInput.trace("input_locked(is_attacking) %s → %s kind=%s" % [is_attacking, v, _tool_kind])
		is_attacking = v
		_attack_t = 0.0
var _attack_t := 0.0                   # is_attacking 이 켜진 뒤 흐른 시간 (안전장치)
var _entering_t := 0.0                 # 입수 연출 경과 시간 (안전장치)
## 활성 도구 모드: "ranged" = 원거리 발사(바다 버블 작살 / 숲 요정 활), "melee" = 근거리 채집(바다 뜰채 / 숲 잠자리채)
## HUD 우측 하단 도구 버튼의 선택 메뉴로 바꾼다.
var tool_mode := "ranged"
## 입력 없이 가만히 있은 시간 (OceanWorld 가 5초 넘으면 길잡이 황금 기포를 띄운다)
var idle_time := 0.0
var _hints: Array[Dictionary] = []     # 길잡이 황금 기포 {pos, vel, t, delay}
var _en_voice := ""
var _voice_player: AudioStreamPlayer
var _speak_token := 0                  # 연속 발음 요청 중 마지막 것만 말하기
var _tool_tween: Tween
var _tool_kind := ""
var _tool_creature: LetterCreature
var _tool_aim := Vector2.ZERO
var _harpoon: Sprite2D
var _net: Sprite2D
var _capture_sfx: AudioStreamPlayer
var _bounce_sfx: AudioStreamPlayer
var _fanfare_sfx: AudioStreamPlayer
var _celebrate_fx: CPUParticles2D
var _ko_voice := ""            # 한국어 TTS 음성 ID ("" = 없음 → 효과음만)

## 현재 장비 성능 (apply_upgrades_and_costume 가 채운다)
var harpoon_range: float = HARPOON_RANGES[0]
var harpoon_speed: float = HARPOON_SPEEDS[0]
var net_range: float = NET_RANGES[0]
var speed_mult: float = FIN_SPEED_MULTS[0]
var forest_net_range: float = FOREST_NET_RANGES[0]
var bow_range: float = BOW_RANGES[0]
var bow_speed: float = BOW_SPEEDS[0]
var _fin_mult: float = FIN_SPEED_MULTS[0]
var _shoe_mult: float = SHOE_SPEED_MULTS[0]
var _bow: Sprite2D                     # 활 (손에 든 채 당긴다)
var _star_arrow: Sprite2D              # 별빛 비눗방울 화살
var equipped_costumes := {"hat": "none", "face": "none", "outfit": "none", "back": "none"}
var character := "cat"         # 지금 다이버 친구 (SaveManager.selected_character)
## "ocean" = 수중(헬멧·산소통·기포), "forest" = 육지(장비 없음·흙먼지) — set_environment_mode() 로만 바꾼다
var environment_mode := "ocean"
var _dust: Array[Dictionary] = []      # 숲 풀잎·반짝 흙먼지 {pos, vel, t, c}
var _dust_timer := 0.0
var _net_tex: Texture2D
var _bug_net_tex: Texture2D
var _sweep: Array[Vector2] = []        # 나비채 휘두른 궤적 (월드 좌표)
## 본체 스프라이트의 자식 OutfitSprite → FaceSprite → HatSprite (기울기·둥실거림은 자식이라 자동)
var _slot_sprites := {}        # slot → Sprite2D
var _slot_tex := {}            # "slot/id" → ImageTexture 캐시
var _cape_sprite: Sprite2D     # 포획 세트 망토 본체 (몸 뒤 레이어 — 산소통·헬멧·지느러미를 덮지 않는다)
var _cape_frames: Array = []   # 펄럭임 프레임 (PixelArtFactory.CAPE_FRAMES 장)
var _cape_phase := 0.0         # 펄럭임 진행 (움직임이 빠를수록 빨리 돈다)
var _dress_tween: Tween
var _applied_once := false
var _save: Node                # Autoload "SaveManager" (노드로 찾는다 — 없으면 null)

@onready var _light: PointLight2D = get_node_or_null(^"HelmetLight") as PointLight2D
var _canvas_mod: CanvasModulate
var _light_energy := 1.0       # 씬에 설정된 라이트 최대 밝기
var _deep_blend := 0.0         # 0 = 원래 밝기, 1 = 심해 어둠 + 헬멧 라이트


func _ready() -> void:
	_sprite = Sprite2D.new()
	add_child(_sprite)
	for slot: String in COSTUME_SLOTS:
		var layer := Sprite2D.new()
		layer.name = "%sSprite" % slot.capitalize()      # BackSprite / OutfitSprite / FaceSprite / HatSprite
		layer.show_behind_parent = slot == "back"        # 요정 날개: 본체 뒤쪽 레이어
		layer.visible = false
		_sprite.add_child(layer)
		_slot_sprites[slot] = layer
		if slot == "back":                               # 망토는 등 장식 다음 · 몸 뒤 (앞 레이어엔 목 걸쇠만)
			_cape_sprite = Sprite2D.new()
			_cape_sprite.name = "CapeSprite"
			_cape_sprite.show_behind_parent = true
			_cape_sprite.visible = false
			_sprite.add_child(_cape_sprite)
	_sfx = AudioStreamPlayer.new()
	_sfx.stream = _audio.create_bubble_sound()
	_sfx.volume_db = -4.0
	add_child(_sfx)
	_chime_sfx = _make_player(_audio.create_forest_chime_sound(), -4.0)
	_splash_sfx = AudioStreamPlayer.new()
	_splash_sfx.stream = _audio.create_splash_sound()
	_splash_sfx.volume_db = -2.0
	add_child(_splash_sfx)
	_capture_sfx = _make_player(_audio.create_capture_sound(), -3.0)
	_bounce_sfx = _make_player(_audio.create_bounce_sound(), -2.0)
	_fanfare_sfx = _make_player(_audio.create_fanfare_sound(), -2.0)
	_celebrate_fx = _make_celebrate_particles()
	add_child(_celebrate_fx)
	# 도구 스프라이트: 월드 좌표로 직접 움직이도록 top_level
	_harpoon = Sprite2D.new()
	_harpoon.texture = _factory.create_harpoon_texture()
	_harpoon.top_level = true
	_harpoon.visible = false
	add_child(_harpoon)
	_net = Sprite2D.new()
	_net_tex = _factory.create_net_texture()
	_bug_net_tex = _factory.create_butterfly_net_texture()
	_net.texture = _net_tex
	_net.centered = false
	_net.offset = Vector2(-12, -23)          # 손잡이 끝이 원점 → 회전축
	_net.top_level = true
	_net.visible = false
	add_child(_net)
	_bow = Sprite2D.new()
	_bow.texture = _factory.create_forest_gear_texture("bow", 1)
	_bow.top_level = true
	_bow.visible = false
	add_child(_bow)
	_star_arrow = Sprite2D.new()
	_star_arrow.texture = _factory.create_star_bubble_texture()
	_star_arrow.top_level = true
	_star_arrow.visible = false
	add_child(_star_arrow)
	_ko_voice = _find_korean_voice()
	environment_mode = OceanWorld.current_theme.environment_mode
	set_tank_count(tank_count)
	_save = get_node_or_null(^"/root/SaveManager")
	if _save:
		_save.upgrades_changed.connect(func(_l: Dictionary) -> void: apply_upgrades_and_costume())
		_save.costume_changed.connect(func(_e: Dictionary, _u: Array[String]) -> void: apply_upgrades_and_costume())
		_save.character_changed.connect(func(_c: String) -> void: apply_upgrades_and_costume())
		tool_mode = str(_save.get_tool_mode(environment_mode))   # 저장된 활성 도구 모드로 시작
	apply_upgrades_and_costume()
	# 게임은 보트 위 대기 상태로 시작한다
	position = BOAT_SPOT if not is_diving else _clamp_to_water(position)
	target = position

	_canvas_mod = get_node_or_null(canvas_modulate_path) as CanvasModulate
	if _light:
		_light.texture = _factory.create_radial_light_texture(256)
		_light_energy = _light.energy
	# 심해에서 시작하면 전환 없이 바로 어두운 상태로
	_deep_blend = 1.0 if _in_trench() else 0.0
	_apply_depth_light()


## 수중("ocean") ↔ 육지("forest") 모드 전환: 장비 외형·이동 연출·파티클·포획 도구 표현을 바꾼다.
func set_environment_mode(mode: String) -> void:
	mode = "forest" if mode == "forest" else "ocean"
	if mode == environment_mode and _sprite and _sprite.texture:
		return
	environment_mode = mode
	var save := _save_mgr()
	if save:
		var m := str(save.get_tool_mode(mode))           # 테마마다 마지막으로 고른 도구 모드 복원
		if m != tool_mode:
			tool_mode = m
			tool_mode_changed.emit(m)
	_bubbles.clear()
	_dust.clear()
	_sweep.clear()
	if _sprite:
		_sprite.rotation = 0.0
	set_tank_count(tank_count)               # 헬멧·산소통 유무가 다른 텍스처로 교체
	if _sprite:
		apply_upgrades_and_costume()         # 숲 직립 자세에선 수영복 옷 레이어 숨김 + 숲/바다 이동 속도 배율
	_apply_depth_light()


func is_forest() -> bool:
	return environment_mode == "forest"


## 싱글(1)/더블(2) 탱크 외형을 즉시 교체한다.
func set_tank_count(count: int) -> void:
	tank_count = clampi(count, 1, 2)
	var key := "%s_%d_%s" % [character, tank_count, environment_mode]
	if not _textures.has(key):
		_textures[key] = _factory.create_diver_texture(character, tank_count, not is_forest())
	if _sprite:
		_sprite.texture = _textures[key]


## 손 떼기는 GUI 보다 먼저 받는다: 떼는 위치가 HUD 버튼 위여도(또는 사파리 touchcancel 이어도)
## 홀드 유영 상태가 고착되지 않게 한다.
func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch == null or touch.pressed:
		return
	if is_touch_held and (touch.index == _held_index or touch.canceled):
		DebugInput.trace("touch release idx=%d canceled=%s → release hold" % [touch.index, touch.canceled])
		release_touch()


## 포커스 이탈(탭 전환·홈 화면·멀티태스킹)이나 포인터가 창 밖으로 나가면 손가락 상태를 초기화한다.
func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT,
			NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_MOUSE_EXIT]:
		if is_touch_held:
			DebugInput.trace("focus/pointer lost (notification %d) → release hold" % what)
			release_touch()


func _unhandled_input(event: InputEvent) -> void:
	# 테스트용 임시 단축키: 1 = 싱글 탱크, 2 = 더블 탱크
	var key_event := event as InputEventKey
	if key_event:
		if key_event.pressed and not key_event.echo:
			if key_event.keycode == KEY_1 or key_event.keycode == KEY_KP_1:
				set_tank_count(1)
			elif key_event.keycode == KEY_2 or key_event.keycode == KEY_KP_2:
				set_tank_count(2)
		return
	# 터치·드래그 (마우스는 project.godot 의 터치 에뮬레이션으로 ScreenTouch/ScreenDrag 가 되어 들어오므로
	# 마우스 이벤트는 따로 받지 않는다 — 받으면 이중 처리). HUD 버튼 위 터치는 GUI 가 먼저 가져간다.
	var touch := event as InputEventScreenTouch
	if touch and is_diving:
		if not touch.pressed:
			return                            # 손 떼기는 _input 에서 처리 (GUI 에 먹혀도 풀리게)
		get_viewport().set_input_as_handled()
		idle_time = 0.0
		if is_touch_held:
			# 이전 손가락의 떼기 이벤트가 사라졌거나(사파리 touchcancel·포커스 이탈) 두 번째 손가락이 닿음:
			# 예전에는 여기서 모든 터치를 무시해 화면이 먹통이 됐다 → 홀드를 정리하고 새 터치로 처리한다.
			DebugInput.trace("press idx=%d while hold idx=%d → reset stale hold" % [touch.index, _held_index])
			release_touch()
		if is_attacking:
			DebugInput.trace("press idx=%d ignored: input_locked(is_attacking) %.2fs" % [touch.index, _attack_t])
			return
		var world_pos: Vector2 = get_canvas_transform().affine_inverse() * touch.position
		DebugInput.trace("press idx=%d screen=%s world=%s" % [touch.index, touch.position.round(), world_pos.round()])
		var c := creature_at(world_pos)
		var chest := _chest_at(world_pos)
		if c:
			set_target_creature(c)            # 처음 닿은 곳에 생물 → 조준·자동 포획 (홀드 유영은 켜지 않음)
		elif chest:
			clear_target()                    # 보물상자 → 다가가서 열기
			_chest_target = chest
			_ripples.append({"pos": chest.global_position.round(), "t": 0.0})
			_sfx.play()
		else:
			clear_target()                    # 빈 바닷물 → 조준 취소하고 홀드 유영 시작
			_held_index = touch.index
			is_touch_held = true
			held_screen_pos = touch.position
			_held_world = world_pos
			move_to(world_pos)
		return
	var drag := event as InputEventScreenDrag
	if drag and is_touch_held and drag.index == _held_index:
		held_screen_pos = drag.position
		get_viewport().set_input_as_handled()


## 월드 좌표를 목표 지점으로 정하고 물결 링·물방울 소리를 낸다.
func move_to(world_pos: Vector2) -> void:
	if not is_diving:
		return
	target = _clamp_to_water(world_pos)
	_ripples.append({"pos": target.round(), "t": 0.0})
	_sfx.play()


## 손가락 홀드 유영을 끝낸다 (목표는 마지막으로 가리킨 곳에 그대로 둔다).
func release_touch() -> void:
	is_touch_held = false
	_held_index = -1
	queue_redraw()


## 홀드 중이면 매 물리 프레임, 지금 손가락이 있는 화면 좌표를 월드 좌표로 바꿔 목표를 갱신한다.
## (카메라가 다이버를 따라 움직이므로, 화면 가장자리를 누르고 있으면 계속 그쪽으로 나아간다)
func _physics_process(_delta: float) -> void:
	if not is_touch_held:
		return
	if not is_diving:
		release_touch()
		return
	var world_target := get_viewport().get_canvas_transform().affine_inverse() * held_screen_pos
	_held_world = world_target
	if not is_attacking:
		target = _clamp_to_water(world_target)    # 활성 해저 영역(수면 Y 175 아래 ~ 바닥) 안으로


## 입력 잠금 안전장치 (노드 조기 삭제·트윈 중단·시그널 누락으로 플래그가 남아도 반드시 풀린다)
func _update_failsafes(delta: float) -> void:
	if is_attacking:
		_attack_t += delta
		if _attack_t > ATTACK_FAILSAFE:
			DebugInput.trace("FAILSAFE: input_locked(is_attacking) stuck %.2fs → force unlock" % _attack_t)
			_cancel_tool()
	if _entering:
		_entering_t += delta
		if _entering_t > ENTER_FAILSAFE:
			DebugInput.trace("FAILSAFE: dive entering stuck %.2fs → finish" % _entering_t)
			if _dive_tween:
				_dive_tween.kill()
			_finish_dive()


## 보트에서 폴짝 뛰어 "풍덩" 입수한 뒤 수중(DIVE_SPOT)까지 내려가고, 도착하면 조작을 켠다.
func start_dive() -> void:
	if is_diving or _entering:
		return
	_entering = true
	_entering_t = 0.0
	dive_started.emit()
	release_touch()
	velocity = Vector2.ZERO
	facing = 1.0
	_sprite.flip_h = false
	_sprite.position = Vector2.ZERO
	_sprite.rotation = 0.0
	if _dive_tween:
		_dive_tween.kill()
	if is_forest():
		_start_trail_walk()
		return
	position = BOAT_SPOT
	var tw := create_tween()
	_dive_tween = tw
	# 1) 살짝 뛰어오르며 고개를 든다
	tw.tween_property(self, "position:y", BOAT_SPOT.y - 18.0, 0.18) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_sprite, "rotation", -0.25, 0.18)
	# 2) 머리부터 수면으로 떨어진다
	tw.tween_property(self, "position:y", SURFACE_Y, 0.2) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_sprite, "rotation", MAX_TILT * 2.0, 0.2)
	# 3) 풍덩! 물보라 소리 + 물결 링 + 기포
	tw.tween_callback(_splash)
	# 4) 감속하며 수중 위치까지 내려가 자세를 바로잡는다
	tw.tween_property(self, "position", DIVE_SPOT, 0.55) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_sprite, "rotation", 0.0, 0.55)
	tw.tween_callback(_finish_dive)


## 숲: 보트·풍덩 없이 오솔길 입구에서 나뭇잎이 흩날리고 산들바람 차임과 함께 숲길로 총총 걸어 들어간다.
func _start_trail_walk() -> void:
	position = TRAIL_START
	_chime_sfx.play()
	burst_leaves(TRAIL_START + Vector2(0, -10), get_parent())
	var tw := create_tween()
	_dive_tween = tw
	tw.tween_property(self, "position", DIVE_SPOT, TRAIL_WALK_TIME) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(_finish_dive)


## 연두·노랑 나뭇잎 조각이 한꺼번에 흩날린다 (숲 출발·보물 바구니)
static func burst_leaves(at: Vector2, host: Node) -> void:
	if host == null:
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 22
	p.lifetime = 1.2
	p.direction = Vector2.UP
	p.spread = 80.0
	p.gravity = Vector2(18, 55)
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 100.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	var g := Gradient.new()
	g.set_color(0, Color("7bd67a"))
	g.set_color(1, Color(1.0, 0.95, 0.4, 0.0))
	g.add_point(0.5, Color("c9e85a"))
	p.color_ramp = g
	host.add_child(p)
	p.global_position = at
	p.emitting = true
	host.get_tree().create_timer(1.6).timeout.connect(p.queue_free)


## 숲 산들바람 차임
func play_chime() -> void:
	_chime_sfx.play()


## 보트 위로 즉시 돌아와 대기 상태가 된다 (심해 조명도 낮 밝기로 초기화).
func return_to_boat() -> void:
	if _dive_tween:
		_dive_tween.kill()
		_dive_tween = null
	_entering = false
	is_diving = false
	release_touch()
	velocity = Vector2.ZERO
	position = BOAT_SPOT
	target = position
	facing = 1.0
	_sprite.flip_h = false
	_sprite.rotation = 0.0
	_sprite.position = Vector2.ZERO
	_ripples.clear()
	_bubbles.clear()
	_hints.clear()
	idle_time = 0.0
	_cancel_tool()
	clear_target()
	reset_lighting()
	returned_to_boat.emit()


## 심해 어둠·헬멧 라이트를 즉시 낮 시간 밝기로 되돌린다.
func reset_lighting() -> void:
	_deep_blend = 0.0
	_apply_depth_light()


func _splash() -> void:
	_splash_sfx.play()
	_ripples.append({"pos": Vector2(position.x, SURFACE_Y).round(), "t": 0.0})
	for i in 8:
		_bubbles.append({
			"pos": Vector2(position.x + randf_range(-16, 16), SURFACE_Y + randf_range(14, 60)),
			"speed": randf_range(45.0, 75.0),
			"phase": randf() * TAU,
			"size": 2.0 if randf() < 0.6 else 3.0,
		})


func _finish_dive() -> void:
	_entering = false
	_dive_tween = null
	is_diving = true
	target = position
	velocity = Vector2.ZERO


# ───────────────────────── 글자 생물 타겟팅 & 자동 도구 ─────────────────────────

## 월드 좌표 p 에서 터치 판정 안에 드는 가장 가까운 글자 생물 (없으면 null)
func creature_at(p: Vector2) -> LetterCreature:
	var best: LetterCreature = null
	var best_d := 0.0
	for n in get_tree().get_nodes_in_group(LetterCreature.GROUP):
		var c := n as LetterCreature
		if c == null:
			continue
		var d := c.touch_distance(p)
		if d <= 0.0 and (best == null or d < best_d):
			best = c
			best_d = d
	return best


func set_target_creature(c: LetterCreature) -> void:
	if not is_diving or c == null or c.captured:
		return
	if is_attacking:
		return                                # 도구가 날아가는 중엔 새 조준·중복 발사 금지
	idle_time = 0.0
	_chest_target = null                      # 보물상자로 가던 중이어도 글자 조준이 이긴다 (상자 쪽에 묶여 조준이 무시되던 문제)
	if is_instance_valid(target_creature) and target_creature != c:
		target_creature.set_targeted(false)
	target_creature = c
	DebugInput.trace("target '%s' (%s) mode=%s" % [c.syllable, c.creature_type, tool_mode])
	c.set_targeted(true)
	release_touch()
	_ripples.append({"pos": c.get_aim_point().round(), "t": 0.0})
	_sfx.play()


## 월드 좌표 p 근처(34px)의 아직 안 열린 보물상자 (없으면 null)
func _chest_at(p: Vector2) -> Node2D:
	for n in get_tree().get_nodes_in_group(CHEST_GROUP):
		var ch := n as Node2D
		if ch and not ch.get_meta("opened", false) and ch.global_position.distance_to(p) <= 34.0:
			return ch
	return null


func clear_target() -> void:
	_chest_target = null
	if is_instance_valid(target_creature):
		target_creature.set_targeted(false)
	target_creature = null


## 활성 도구 모드를 바꾼다 ("ranged" / "melee"). 조준 중이면 다음 프레임부터 새 사거리로 다가가 쓴다.
func set_tool_mode(mode: String) -> void:
	mode = "melee" if mode == "melee" else "ranged"
	var save := _save_mgr()
	if save:
		save.set_tool_mode(environment_mode, mode)       # 테마별로 기억 (다음 탐험·재접속에도 유지)
	DebugInput.tool("set_tool_mode %s → %s (id=%s kind=%s theme=%s)" % [tool_mode, mode,
		_tool_id_for(mode), tool_kind_for(mode), environment_mode])
	if mode == tool_mode:
		return
	tool_mode = mode
	if is_instance_valid(target_creature) and not is_attacking:
		target = position                                  # 새 사거리로 다시 다가가게
	tool_mode_changed.emit(mode)


func _save_mgr() -> Node:
	return get_node_or_null(^"/root/SaveManager")


func _tool_id_for(mode: String) -> String:
	var save := _save_mgr()
	if save:
		return str(save.tool_id_for(environment_mode, mode))
	return ""


## 지금 테마에서 그 모드의 도구 ("" = 활성 모드): 바다 harpoon/net, 숲 bow/bugnet.
## SaveManager 의 테마별 장착 슬롯을 읽고, 없으면 기본 도구로 대신한다 (절대 빈 값이 아니다).
func tool_kind_for(mode: String = "") -> String:
	if mode == "":
		mode = tool_mode
	mode = "melee" if mode == "melee" else "ranged"
	var save := _save_mgr()
	if save:
		var k := str(save.tool_kind_for(environment_mode, mode))
		if k != "":
			return k
	if is_forest():
		return "bow" if mode == "ranged" else "bugnet"
	return "harpoon" if mode == "ranged" else "net"


func tool_range_for(_c: LetterCreature = null) -> float:
	match tool_kind_for():
		"bow":
			return bow_range                  # 요정 활 (원거리)
		"bugnet":
			return forest_net_range           # 잠자리채 (근거리, 나비·다람쥐 공통)
		"harpoon":
			return harpoon_range              # 버블 작살 (원거리)
	return net_range                          # 무지개 뜰채 (근거리)


## 타겟이 있으면 사거리 안쪽 접근 지점으로 목표를 잡고, 사거리에 들면 도구를 쓴다.
func _update_targeting() -> void:
	if _chest_target and not is_attacking:
		if not is_instance_valid(_chest_target) or _chest_target.get_meta("opened", false):
			_chest_target = null
		else:
			var cp := _chest_target.global_position
			var chest_reach := FOREST_RANGE if is_forest() else CHEST_RANGE
			if position.distance_to(cp) <= chest_reach:
				var ch := _chest_target
				_chest_target = null
				target = position
				chest_reached.emit(ch)
			else:
				var off := (position - cp).normalized()
				target = _clamp_to_water(cp + (off if off != Vector2.ZERO else Vector2.UP) * chest_reach * 0.6)
			return
	if is_attacking:
		return
	if not is_instance_valid(target_creature) or target_creature.captured:
		target_creature = null
		return
	var aim := target_creature.get_aim_point()
	var reach := tool_range_for(target_creature)
	if position.distance_to(aim) <= reach:
		_fire_tool(target_creature)           # 활성 모드의 도구 (원거리 발사 / 근거리 휘두르기)
		return
	var away := (position - aim).normalized()
	if away == Vector2.ZERO:
		away = Vector2.LEFT
	target = _clamp_to_water(aim + away * reach * 0.75)


func _fire_tool(c: LetterCreature) -> void:
	if is_attacking:
		return                                # 이미 발사 중 (중복 발사 잠금)
	DebugInput.tool("attack: mode=%s id=%s kind=%s target='%s'" % [tool_mode, _tool_id_for(tool_mode),
		tool_kind_for(), c.syllable])
	if tool_kind_for() == "bow":
		_fire_bow(c)                          # 숲 원거리: 요정 활
		return
	_tool_kind = tool_kind_for()
	is_attacking = true
	target = position
	velocity *= 0.3
	_tool_creature = c
	_tool_aim = c.get_aim_point()
	facing = 1.0 if _tool_aim.x >= position.x else -1.0
	_sprite.flip_h = facing < 0.0
	tool_used.emit(_tool_kind)
	if _tool_tween:
		_tool_tween.kill()
	var tw := create_tween()
	_tool_tween = tw
	if _tool_kind == "bugnet":
		# 숲 잠자리채: 나무 손잡이 채를 크게 원호로 휘둘러 떠낸다
		_net.texture = _bug_net_tex
		_net.visible = true
		_sweep.clear()
		tw.tween_method(_set_net_k, 0.0, 0.5, 0.18)
		tw.tween_callback(_tool_resolve)
		tw.tween_method(_set_net_k, 0.5, 1.0, 0.22)
	elif _tool_kind == "harpoon":
		# 버블 작살: 밧줄을 달고 날아가 명중 → 되감기
		_harpoon.visible = true
		var dur := clampf(_hand_global().distance_to(_tool_aim) / harpoon_speed, 0.1, 0.3)
		tw.tween_method(_set_harpoon_k, 0.0, 1.0, dur)
		tw.tween_callback(_tool_resolve)
		tw.tween_method(_set_harpoon_k, 1.0, 0.0, 0.22)
	else:
		# 무지개 뜰채: 앞으로 뻗으며 휘둘러 떠낸다
		_net.texture = _net_tex
		_net.visible = true
		tw.tween_method(_set_net_k, 0.0, 0.5, 0.16)
		tw.tween_callback(_tool_resolve)
		tw.tween_method(_set_net_k, 0.5, 1.0, 0.2)
	tw.tween_callback(_tool_done)


## 요정 활: 멈춰 서서 활시위를 당긴 뒤 별빛 비눗방울 화살을 날려 글자를 터뜨린다 → 머리 위로 끌어온다.
func _fire_bow(c: LetterCreature) -> void:
	if is_attacking:
		return
	_tool_kind = "bow"
	is_attacking = true
	target = position
	velocity = Vector2.ZERO
	_tool_creature = c
	_tool_aim = c.get_aim_point()
	facing = 1.0 if _tool_aim.x >= position.x else -1.0
	_sprite.flip_h = facing < 0.0
	_sync_layers()
	tool_used.emit(_tool_kind)
	if _tool_tween:
		_tool_tween.kill()
	_bow.visible = true
	_set_bow_k(0.0)
	var tw := create_tween()
	_tool_tween = tw
	tw.tween_method(_set_bow_k, 0.0, 1.0, BOW_DRAW_TIME)          # 시위 당기기
	tw.tween_callback(func() -> void:
		_sfx.play()
		_star_arrow.visible = true)
	var dur := clampf(_hand_global().distance_to(_tool_aim) / bow_speed, 0.15, 0.9)
	tw.tween_method(_set_arrow_k, 0.0, 1.0, dur)
	tw.tween_callback(func() -> void:
		_star_arrow.visible = false
		CatDiver.burst_leaves(_tool_aim, get_parent()))          # 화살이 터지며 반짝
	tw.tween_callback(_tool_resolve)
	tw.tween_interval(0.15)
	tw.tween_callback(_tool_done)


## 활시위 당김 k(0~1): 활을 손 앞에 들고 살짝 뒤로 당겨진다
func _set_bow_k(k: float) -> void:
	_follow_tool_aim()
	var hand := _hand_global()
	var dir := (_tool_aim - hand).normalized()
	_bow.global_position = (hand + dir * (8.0 - 3.0 * k)).round()
	_bow.rotation = dir.angle()
	_bow.scale = Vector2(1.0 - 0.15 * k, 1.0)


func _set_arrow_k(k: float) -> void:
	_follow_tool_aim()
	var hand := _hand_global()
	var p := hand.lerp(_tool_aim, k)
	p.y -= sin(k * PI) * 18.0                                        # 살짝 포물선
	_star_arrow.global_position = p.round()
	_star_arrow.rotation = _time * 8.0
	_bow.scale = Vector2.ONE


func _hand_global() -> Vector2:
	var h := FOREST_HAND if is_forest() else HAND
	return global_position + Vector2(h.x * facing, h.y + _sprite.position.y)


func _follow_tool_aim() -> void:
	if is_instance_valid(_tool_creature) and not _tool_creature.captured:
		_tool_aim = _tool_creature.get_aim_point()


func _set_harpoon_k(k: float) -> void:
	_follow_tool_aim()
	var hand := _hand_global()
	_harpoon.global_position = hand.lerp(_tool_aim, k).round()
	_harpoon.rotation = (_tool_aim - hand).angle()
	queue_redraw()


func _set_net_k(k: float) -> void:
	_follow_tool_aim()
	var hand := _hand_global()
	var to_aim := _tool_aim - hand
	var dir := to_aim.normalized()
	# 테 중심(손잡이 끝에서 14px)이 k=0.5 에서 생물에 닿도록 뻗었다가 돌아온다
	_net.global_position = (hand + dir * maxf(0.0, to_aim.length() - 14.0) * sin(k * PI)).round()
	var swing := 1.6 if is_forest() else 1.1  # 나비채는 더 크게 휘두른다
	_net.rotation = dir.angle() + PI * 0.5 + lerpf(-swing, swing, k) * facing
	if is_forest():
		# 테 끝(손잡이에서 18px) 궤적을 남겨 휘두른 자국을 그린다
		_sweep.append(_net.global_position + Vector2.UP.rotated(_net.rotation) * 18.0)
		if _sweep.size() > 10:
			_sweep.pop_front()


func _tool_resolve() -> void:
	var c := _tool_creature
	clear_target()
	if is_instance_valid(c) and not c.captured:
		DebugInput.trace("tool_hit '%s' by %s" % [c.syllable, _tool_kind])
		tool_hit.emit(c, _tool_kind)
	else:
		DebugInput.trace("tool_resolve: creature gone (freed/captured) — skip")


func _tool_done() -> void:
	_harpoon.visible = false
	_net.visible = false
	_bow.visible = false
	_star_arrow.visible = false
	_sweep.clear()
	_tool_creature = null
	is_attacking = false
	_tool_tween = null
	target = position
	queue_redraw()


func _cancel_tool() -> void:
	if _tool_tween:
		_tool_tween.kill()
	_tool_done()


## 디버그 오버레이 [Reset Input Lock]: 모든 입력 잠금·홀드·조준 상태를 강제로 초기화한다.
func force_reset_input() -> void:
	DebugInput.trace("force_reset_input: attacking=%s held=%s entering=%s chest=%s" % [
		is_attacking, is_touch_held, _entering, _chest_target != null])
	release_touch()
	_cancel_tool()
	_chest_target = null
	clear_target()
	if _entering:
		if _dive_tween:
			_dive_tween.kill()
		_finish_dive()
	idle_time = 0.0
	velocity = Vector2.ZERO
	target = position


## 디버그 오버레이용 입력 상태 스냅샷
func debug_state() -> Dictionary:
	return {
		"is_diving": is_diving, "entering": _entering, "is_attacking": is_attacking, "attack_t": _attack_t,
		"touch_held": is_touch_held, "held_index": _held_index, "chest_target": _chest_target != null,
		"target": target_creature.syllable if is_instance_valid(target_creature) else "-",
		"tool_mode": tool_mode, "tool_kind": tool_kind_for(),
	}


# ───────────────────────── 피드백: 효과음 & 음절 발음 ─────────────────────────

## 정답(포획) "띠링" / 오답(튕김) "통~" 효과음과 함께 그 음절 한 글자만 발음한다.
func play_feedback(correct: bool, syllable: String) -> void:
	(_capture_sfx if correct else _bounce_sfx).play()
	speak_syllable(syllable)


## 오답 비교: 경고음 없이 잡은 글자 발음을 또렷하게 먼저 들려주고, 방울이 머리 위에서 터질 때 "퐁".
func play_wrong_feedback(syllable: String) -> void:
	speak_syllable(syllable, "en" if syllable.unicode_at(0) < 0x80 else "ko")
	get_tree().create_timer(LetterCreature.WRONG_HOLD_TIME).timeout.connect(_sfx.play)


## 음절(또는 낱말)을 읽는다. lang: "ko" / "en".
## 1) res://audio/<lang>/<text>.ogg|.mp3 가 있으면 그 음성 파일을 재생하고, 2) 없으면 TTS 로 읽는다.
## 음성 엔진이 없으면 조용히 넘어간다.
func speak_syllable(text: String, lang: String = "ko") -> void:
	if text.is_empty():
		return
	if text.unicode_at(0) < 0x80:
		lang = "en"                           # 알파벳(영어 탐험 글자·단어)은 영어로 읽는다
	if _play_voice_file(text, lang):
		return
	if not _tts_available():
		return
	var voice := _ko_voice if lang == "ko" else _en_voice
	if voice == "":
		voice = _find_voice(lang)             # 웹은 음성 목록이 늦게 채워질 수 있어 다시 찾는다
		if voice == "":
			return
		if lang == "ko":
			_ko_voice = voice
		else:
			_en_voice = voice
	# 앞소리 잘림 보정: 이전 발음을 끊고 아주 잠깐 쉰 뒤, 앞에 공백을 하나 붙여 읽는다.
	# 빠르게 연달아 부르면 마지막 요청만 말한다.
	DisplayServer.tts_stop()
	_speak_token += 1
	var token := _speak_token
	await get_tree().create_timer(SPEAK_LEAD).timeout
	if token != _speak_token:
		return
	var vol := GameSettings.tts_volume()                # 설정의 [단어 발음] 볼륨 (음소거면 0)
	if vol <= 0:
		return
	BgmManager.duck_for_voice()                         # 발음하는 동안 BGM 을 살짝 줄인다 (끝나면 자동 복구)
	DisplayServer.tts_speak(" " + text, voice, vol, 1.05, 0.85)


## 준비된 음성 파일(res://audio/<lang>/<text>.ogg|.mp3)이 있으면 재생하고 true.
func _play_voice_file(text: String, lang: String) -> bool:
	for ext in ["ogg", "mp3"]:
		var path := "res://audio/%s/%s.%s" % [lang, text, ext]
		if ResourceLoader.exists(path):
			var stream := load(path) as AudioStream
			if stream == null:
				continue
			if _voice_player == null:
				_voice_player = _make_player(stream, 0.0)
				_voice_player.bus = GameSettings.VOICE_BUS     # 설정의 [단어 발음] 볼륨을 따른다
				BgmManager.register_voice_player(_voice_player)   # finished → BGM 볼륨 복구
			DisplayServer.tts_stop()
			_speak_token += 1                 # 대기 중인 TTS 요청 취소
			_voice_player.stream = stream
			BgmManager.duck_for_voice()
			_voice_player.play()
			return true
	return false


## iPad 사파리는 사용자 터치 안에서 한 번 말해야 음성 엔진이 풀린다 — [잠수 시작!] 순간에 빈 문장으로 깨워 둔다.
func prime_tts() -> void:
	if not _tts_available():
		return
	if _ko_voice == "":
		_ko_voice = _find_korean_voice()
	if _ko_voice != "":
		DisplayServer.tts_speak(" ", _ko_voice, 0)   # 빈 문자열은 웹에서 무시되므로 공백 한 칸 (볼륨 0)


## 단어 완성 팡파르 "띠리링~"
## SaveManager 의 장비 레벨·친구 캐릭터·3부위 코스튬을 즉시 반영한다 (저장이 바뀔 때마다 자동 호출).
## 처음 불러올 때를 빼고, 옷이나 친구가 바뀌면 play_dressup_reaction() 으로 반짝 통통 반응한다.
func apply_upgrades_and_costume() -> void:
	var lv := {"harpoon": 1, "net": 1, "fins": 1, "forest_net": 1, "forest_bow": 1, "forest_shoes": 1}
	var eq := {"hat": "none", "face": "none", "outfit": "none", "back": "none"}
	var who := "cat"
	if _save:
		for k: String in lv:
			lv[k] = clampi(int(_save.get_level(k)), 1, 3)
		for slot: String in eq:
			eq[slot] = str(_save.equipped_in(slot, environment_mode))   # 테마별 착용 (바다/숲 분리)
		who = str(_save.selected_character)
	harpoon_range = HARPOON_RANGES[lv.harpoon - 1]
	harpoon_speed = HARPOON_SPEEDS[lv.harpoon - 1]
	net_range = NET_RANGES[lv.net - 1]
	_fin_mult = FIN_SPEED_MULTS[lv.fins - 1]
	forest_net_range = FOREST_NET_RANGES[lv.forest_net - 1]
	bow_range = BOW_RANGES[lv.forest_bow - 1]
	bow_speed = BOW_SPEEDS[lv.forest_bow - 1]
	_shoe_mult = SHOE_SPEED_MULTS[lv.forest_shoes - 1]
	speed_mult = _shoe_mult if is_forest() else _fin_mult
	if _bow:
		_bow.texture = _factory.create_forest_gear_texture("bow", lv.forest_bow)
	var changed := eq != equipped_costumes or who != character
	equipped_costumes = eq
	if who != character:
		character = who
		set_tank_count(tank_count)
	for slot: String in COSTUME_SLOTS:
		var layer: Sprite2D = _slot_sprites[slot]
		var id: String = eq[slot]
		if id == "none":
			layer.visible = false
			continue
		var fit := _is_fit_item(id)                       # 포획 세트: 친구 체형 맞춤 (hat_offset / cape_offset)
		var key := "%s/%s/%s/%s" % [slot, id, environment_mode, character if fit else ""]
		if not _slot_tex.has(key):
			_slot_tex[key] = _factory.create_fit_costume_texture(slot, id, is_forest(), character) if fit \
					else _factory.create_slot_costume_texture(slot, id, is_forest())
		layer.texture = _slot_tex[key]
		# 옷 레이어는 수영 자세용 → 숲 직립 자세에선 숨김 (숲 전용 의상·장식·포획 세트는 직립 버전 텍스처로 표시)
		layer.visible = not (slot == "outfit" and is_forest() and not _FOREST_OUTFITS.has(id) and not fit)
	_apply_cape(str(eq.outfit))
	_sync_layers()
	if changed and _applied_once:
		play_dressup_reaction()
	_applied_once = true


func _is_fit_item(id: String) -> bool:
	return _save != null and bool(_save.is_capture_item(id))


## 망토 본체 프레임을 (친구·바다/숲별로) 만들어 몸 뒤 레이어에 건다. 망토가 아니면 숨긴다.
func _apply_cape(outfit_id: String) -> void:
	if _cape_sprite == null:
		return
	if _save == null or not bool(_save.is_cape(outfit_id)):
		_cape_sprite.visible = false
		_cape_frames = []
		return
	var key := "cape/%s/%s/%s" % [outfit_id, environment_mode, character]
	if not _slot_tex.has(key):
		var frames: Array = []
		for fr in PixelArtFactory.CAPE_FRAMES:
			frames.append(_factory.create_cape_texture(outfit_id, is_forest(), character, fr))
		_slot_tex[key] = frames
	_cape_frames = _slot_tex[key]
	_cape_sprite.texture = _cape_frames[0]
	_cape_sprite.visible = true


## 망토 펄럭임: 숲 = 걷기·대기·채집 속도에 맞춰 프레임 + 1px 들썩임, 바다 = 물속에서 느긋하게 일렁임.
func _update_cape(delta: float) -> void:
	if _cape_sprite == null or not _cape_sprite.visible or _cape_frames.is_empty():
		return
	var move := clampf(velocity.length() / 80.0, 0.0, 1.0)
	var rate := 2.0 + move * 6.0                    # 초당 프레임 (대기 2 → 전속력 8)
	if is_attacking:
		rate = 10.0                                  # 채집·발사 순간엔 휙 펄럭
	if not is_forest():
		rate *= 0.6                                  # 물속은 더 부드럽게
	_cape_phase = fposmod(_cape_phase + delta * rate, float(_cape_frames.size()))
	_cape_sprite.texture = _cape_frames[int(_cape_phase)]
	_cape_sprite.position.y = roundf(sin(_time * (3.0 + move * 4.0)) * 0.6) if is_forest() else 0.0


## 옷을 입거나 친구가 바뀌면: 반짝임과 함께 찌그러졌다 통통 튀어 돌아온다.
func play_dressup_reaction() -> void:
	if _dress_tween:
		_dress_tween.kill()
	_sprite.scale = Vector2.ONE
	var tw := create_tween()
	_dress_tween = tw
	tw.tween_property(_sprite, "scale", Vector2(1.25, 0.8), 0.08)
	tw.tween_property(_sprite, "scale", Vector2(0.88, 1.18), 0.1)
	tw.tween_property(_sprite, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	celebrate(0.35)
	_sfx.play()


## 코스튬 레이어를 본체와 같은 방향으로 (기울기·위치는 자식이라 자동)
func _sync_layers() -> void:
	# 숲: 몸통이 노드 정중앙에 오도록 스프라이트(와 자식 코스튬)를 옮긴다. 반전 시엔 반대로 옮겨 제자리 반전.
	_sprite.position.x = 0.0 if not is_forest() else (FOREST_SHIFT if _sprite.flip_h else -FOREST_SHIFT)
	for slot: String in COSTUME_SLOTS:
		(_slot_sprites[slot] as Sprite2D).flip_h = _sprite.flip_h
	if _cape_sprite:
		_cape_sprite.flip_h = _sprite.flip_h


## 도구의 현재 강화 레벨 ("harpoon" / "net" / 숲 "bugnet" / "bow")
func tool_level(kind: String) -> int:
	kind = {"bugnet": "forest_net", "bow": "forest_bow"}.get(kind, kind)
	return clampi(int(_save.get_level(kind)), 1, 3) if _save else 1


func play_fanfare() -> void:
	_fanfare_sfx.play()


## 고양이 주변에서 금색·흰색 반짝임이 duration 초 동안 피어오른다.
func celebrate(duration: float = 1.5) -> void:
	_celebrate_fx.restart()
	_celebrate_fx.emitting = true
	get_tree().create_timer(duration).timeout.connect(func() -> void: _celebrate_fx.emitting = false)


func _make_celebrate_particles() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.emitting = false
	p.amount = 28
	p.lifetime = 0.8
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 26.0
	p.direction = Vector2.UP
	p.spread = 70.0
	p.gravity = Vector2(0, -20)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 60.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.0
	var g := Gradient.new()
	g.set_color(0, Color("fff27a"))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.5, Color("ffd6ec"))
	p.color_ramp = g
	return p


func _tts_available() -> bool:
	return bool(ProjectSettings.get_setting("audio/general/text_to_speech", false)) \
			and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)


func _find_korean_voice() -> String:
	return _find_voice("ko")


func _find_voice(lang: String) -> String:
	if not _tts_available():
		return ""
	var voices := DisplayServer.tts_get_voices_for_language(lang)
	return voices[0] if voices.size() > 0 else ""


func _make_player(stream: AudioStream, db: float) -> AudioStreamPlayer:
	var pl := AudioStreamPlayer.new()
	pl.stream = stream
	pl.volume_db = db
	add_child(pl)
	return pl


## 목표 지점 쪽으로 작은 황금 기포 HINT_COUNT 개를 차례로 흘려 보낸다.
func show_hint_bubbles(toward: Vector2) -> void:
	var dir := (toward - global_position).normalized()
	if dir == Vector2.ZERO:
		return
	var start := global_position + Vector2(HELMET_CENTER.x * facing, HELMET_CENTER.y)
	var dist := minf(HINT_DIST, global_position.distance_to(toward) - 30.0)
	for i in HINT_COUNT:
		_hints.append({"pos": start, "vel": dir * dist / HINT_TRAVEL, "t": -i * 0.22, "phase": randf() * TAU})


func _update_hints(delta: float) -> void:
	for h in _hints:
		h.t += delta
		if h.t > 0.0:
			var v: Vector2 = h.vel
			h.pos += v * delta + v.orthogonal().normalized() * sin(h.t * 7.0 + float(h.phase)) * 0.6
	_hints = _hints.filter(func(h: Dictionary) -> bool: return h.t < HINT_TRAVEL)


func _process(delta: float) -> void:
	_time += delta
	_update_failsafes(delta)
	# 가만히 있는 시간 (헤엄·조준·도구 사용 중이면 0)
	if is_diving and not is_attacking and target_creature == null and not is_touch_held \
			and velocity.length() < 5.0:
		idle_time += delta
	else:
		idle_time = 0.0
	_update_hints(delta)
	_sync_layers()                            # 코스튬도 본체와 같은 방향을 본다
	if is_diving:
		_update_swim(delta)
		if is_forest():
			_apply_walk_motion(delta)
	elif _entering and is_forest():
		_apply_walk_motion(delta, 1.0)            # 숲길 입장: 총총 걸어 들어간다
	elif not _entering:
		_rest_on_boat(delta)
	_update_cape(delta)
	_update_effects(delta)
	_update_depth_light(delta)
	queue_redraw()


func _update_swim(delta: float) -> void:
	_update_targeting()
	if is_attacking:
		target = position                     # 도구를 쓰는 동안은 제자리
	var to_target := target - position
	var dist := to_target.length()
	# 도착 반경 안에서는 거리에 비례해 원하는 속도를 줄여 부드럽게 감속
	# 데드존: 목표 반경 20px 안이면 더 쫓지 않고 서서히 멈춰 호버링 (손가락 밑 좌우 떨림 방지).
	# 단, 글자 생물에 접근 중일 때는 끝까지 다가가야 사거리에 드므로 데드존을 쓰지 않는다.
	var hovering := dist <= DEADZONE and target_creature == null and _chest_target == null
	var top_y := OceanWorld.current_theme.top_boundary_y
	var desired := Vector2.ZERO
	if not hovering and dist > 1.5:             # dist 가 0 이면 나눗셈이 깨지므로 아주 가까우면 쫓지 않는다
		desired = to_target / dist * MAX_SPEED * speed_mult * minf(1.0, dist / ARRIVE_RADIUS)
	velocity = velocity.move_toward(desired, ACCEL * speed_mult * delta)
	position = _clamp_to_water(position + velocity * delta)
	if position.y <= top_y and velocity.y < 0.0:
		velocity.y = 0.0

	if hovering and is_forest():
		pass                                      # 숲: 자세는 _apply_walk_motion 이 똑바로 고정
	elif hovering:
		# 방향은 그대로 두고, 몸은 천천히 수평으로 돌아와 둥실거린다
		_sprite.rotation = lerp_angle(_sprite.rotation, 0.0, minf(1.0, 3.0 * delta))
	else:
		# 좌우 반전 (작은 흔들림에는 반응하지 않게 여유를 둔다)
		if velocity.x > 8.0:
			facing = 1.0
		elif velocity.x < -8.0:
			facing = -1.0
		_sprite.flip_h = facing < 0.0
		# 몸체 기울기: 아래로 갈 때 머리를 숙이고 위로 갈 때 든다 (최대 ±15도) — 숲은 기울지 않는다
		var tilt := 0.0 if is_forest() else clampf(velocity.y / (MAX_SPEED * speed_mult), -1.0, 1.0) * MAX_TILT * facing
		_sprite.rotation = lerp_angle(_sprite.rotation, tilt, minf(1.0, 8.0 * delta))
	# 헤엄치지 않을 때는 살짝 둥실거린다
	var idle := 1.0 - clampf(velocity.length() / 40.0, 0.0, 1.0)
	_sprite.position.y = roundf(sin(_time * 2.2) * 1.5 * idle)


## 숲 모드: 기울기 대신 걷는 속도에 맞춰 총총 위아래로 튀고, 쉴 땐 살짝 숨 쉬듯 들썩인다.
## (_update_swim 이 정한 좌우 방향·위치·데드존은 그대로 쓰고 몸 자세만 덮어쓴다)
func _apply_walk_motion(_delta: float, move_override: float = -1.0) -> void:
	_sprite.rotation = 0.0                        # 수영 기울기 없이 항상 똑바로 선 자세
	_sprite.flip_h = facing < 0.0
	var move := move_override if move_override >= 0.0 else clampf(velocity.length() / 60.0, 0.0, 1.0)
	var hop := -absf(sin(_time * HOP_FREQ)) * HOP_HEIGHT * move
	var breathe := sin(_time * 2.2) * 1.0 * (1.0 - move)
	_sprite.position.y = roundf(hop + breathe)


## 보트 위 대기: 보트와 같은 박자로 출렁이며 제자리에 머문다.
func _rest_on_boat(delta: float) -> void:
	if is_forest():                               # 숲 캠프: 공터에 서서 숨 쉬듯 들썩인다
		position = CAMP_SPOT
		target = position
		velocity = Vector2.ZERO
		_apply_walk_motion(delta, 0.0)
		return
	position = BOAT_SPOT + Vector2(0, roundf(sin(_time * 1.6) * 1.5))
	target = position
	velocity = Vector2.ZERO
	_sprite.rotation = lerp_angle(_sprite.rotation, 0.0, minf(1.0, 8.0 * delta))
	_sprite.position.y = 0.0


func _update_effects(delta: float) -> void:
	for r in _ripples:
		r.t += delta
	_ripples = _ripples.filter(func(r: Dictionary) -> bool: return r.t < RIPPLE_TIME)

	_update_dust(delta)
	# 헤엄치는 동안 헬멧 위쪽에서 기포 발생 (숲 모드는 기포 대신 흙먼지)
	if not is_forest() and velocity.length() > 25.0 and position.y > SURFACE_Y + 8.0:
		_bubble_timer -= delta
		if _bubble_timer <= 0.0:
			_bubble_timer = BUBBLE_INTERVAL * randf_range(0.7, 1.3)
			var offset := HELMET_TOP.rotated(_sprite.rotation)
			offset.x *= facing
			_bubbles.append({
				"pos": position + offset + Vector2(randf_range(-2, 2), 0),
				"speed": randf_range(38.0, 60.0),
				"phase": randf() * TAU,
				"size": 2.0 if randf() < 0.7 else 3.0,
			})
	else:
		_bubble_timer = 0.0

	for b in _bubbles:
		var spd: float = b.speed
		var ph: float = b.phase
		b.pos += Vector2(sin(_time * 5.0 + ph) * 12.0, -spd) * delta
	# 수면(Y=140)에 닿으면 사라진다
	_bubbles = _bubbles.filter(func(b: Dictionary) -> bool: return b.pos.y > SURFACE_Y)


## 숲 모드: 걷는 동안 뒷발 쪽에서 풀잎·흙먼지·반짝이가 톡톡 튀어 오르다 떨어진다.
func _update_dust(delta: float) -> void:
	if is_forest() and ((is_diving and velocity.length() > 25.0) or _entering):
		_dust_timer -= delta
		if _dust_timer <= 0.0:
			_dust_timer = DUST_INTERVAL * randf_range(0.7, 1.3)
			_dust.append({
				"pos": position + Vector2(FOOT.x * facing + randf_range(-3, 3), FOOT.y),
				"vel": Vector2(-facing * randf_range(10, 35), randf_range(-45, -20)),
				"t": 0.0,
				"c": DUST_COLORS[randi() % DUST_COLORS.size()],
			})
	else:
		_dust_timer = 0.0
	for d in _dust:
		d.t += delta
		var v: Vector2 = d.vel
		v.y += 120.0 * delta                    # 살짝 튀었다가 떨어진다
		d.vel = v
		d.pos += v * delta
	_dust = _dust.filter(func(d: Dictionary) -> bool: return d.t < DUST_LIFE)


## 5번째 행(심해 야광 해구)에 들어가면 화면을 심해색으로 어둡게 하고 헬멧 라이트를 켠다.
func _update_depth_light(delta: float) -> void:
	var goal := 1.0 if _in_trench() else 0.0
	_deep_blend = move_toward(_deep_blend, goal, delta / DEEP_FADE_TIME)
	_apply_depth_light()


func _in_trench() -> bool:
	# 심해 야광 해구 조명은 확장팩 전용: 확장팩이 열렸고 Y ≥ 2048 일 때만 (조명 코드는 그대로 보존)
	return not is_forest() and OceanWorld.is_deep_sea(position)


func _apply_depth_light() -> void:
	var k := smoothstep(0.0, 1.0, _deep_blend)
	if _canvas_mod:
		_canvas_mod.color = Color.WHITE.lerp(DEEP_COLOR, k)
	if _light:
		_light.enabled = k > 0.001
		_light.energy = _light_energy * k
		# 라이트는 헬멧 유리 중심을 따라간다 (좌우 반전·둥실거림 반영)
		var bob := _sprite.position.y if _sprite else 0.0
		_light.position = Vector2(HELMET_CENTER.x * facing, HELMET_CENTER.y + bob)


## 이동 가능 범위: 현재 활성 맵(OceanWorld.active_bounds) 안쪽, 테마 상단 경계(top_boundary_y) ~ 바닥 50px 위
func _clamp_to_water(p: Vector2) -> Vector2:
	var hi := _water_max()
	return Vector2(clampf(p.x, BODY_MARGIN, hi.x), clampf(p.y, OceanWorld.current_theme.top_boundary_y, hi.y))


func _water_max() -> Vector2:
	var b := OceanWorld.active_bounds
	return Vector2(b.end.x - BODY_MARGIN, b.end.y - FLOOR_MARGIN)


# ───────────────────────── 이펙트 그리기 (월드 좌표 → 로컬) ─────────────────────────

func _draw() -> void:
	# 손가락 유도: 손가락 위치에 맥동하는 픽셀 링(파란 그림자 + 흰 점) + 다이버~손가락 사이 작은 물방울 3개
	if is_touch_held:
		var finger := _clamp_to_water(_held_world)
		var pulse := 0.5 + 0.5 * sin(_time * 6.0)
		var ring_r := 11.0 + pulse * 4.0
		var fl := finger - global_position
		for i in 16:
			var q := (fl + Vector2.from_angle(TAU * i / 16.0) * ring_r).round()
			draw_rect(Rect2(q - Vector2(1, 0), Vector2(3, 3)), Color(0.1, 0.35, 0.6, 0.35))
			draw_rect(Rect2(q - Vector2(1, 1), Vector2(3, 3)), Color(1.0, 1.0, 1.0, 0.6 + 0.3 * pulse))
		draw_rect(Rect2(fl.round() - Vector2(1, 1), Vector2(3, 3)), Color(1, 1, 1, 0.5))
		var helmet := Vector2(HELMET_CENTER.x * facing, HELMET_CENTER.y)
		if fl.distance_to(helmet) > 50.0:
			for k in 3:
				var t := (k + 1) / 4.0 + fmod(_time * 0.25, 0.25)
				var q := helmet.lerp(fl, t).round() - Vector2(2, 2)
				var bc := Color(0.92, 0.99, 1.0, 0.8)
				draw_rect(Rect2(q + Vector2(1, 0), Vector2(3, 1)), bc)      # 속이 빈 5x5 물방울
				draw_rect(Rect2(q + Vector2(1, 4), Vector2(3, 1)), bc)
				draw_rect(Rect2(q + Vector2(0, 1), Vector2(1, 3)), bc)
				draw_rect(Rect2(q + Vector2(4, 1), Vector2(1, 3)), bc)
				draw_rect(Rect2(q + Vector2(1, 1), Vector2(1, 1)), Color(1, 1, 1, 0.9))
	# 길잡이 황금 기포: 7x7 도트 방울 (진한 금색 테 + 밝은 노랑 속 + 흰 반짝임) — 밝은 물에서도 눈에 띄게
	for h in _hints:
		var t: float = h.t
		if t <= 0.0:
			continue
		var a := minf(1.0, t / 0.2) * (1.0 - pow(t / HINT_TRAVEL, 3.0))
		var hp: Vector2 = h.pos
		var o := (hp - global_position).round() - Vector2(3, 3)
		var rim := Color(0.72, 0.45, 0.05, a)
		var fill := Color(1.0, 0.86, 0.2, a)
		draw_rect(Rect2(o + Vector2(2, 0), Vector2(3, 1)), rim)
		draw_rect(Rect2(o + Vector2(2, 6), Vector2(3, 1)), rim)
		draw_rect(Rect2(o + Vector2(0, 2), Vector2(1, 3)), rim)
		draw_rect(Rect2(o + Vector2(6, 2), Vector2(1, 3)), rim)
		draw_rect(Rect2(o + Vector2(1, 1), Vector2(1, 1)), rim)
		draw_rect(Rect2(o + Vector2(5, 1), Vector2(1, 1)), rim)
		draw_rect(Rect2(o + Vector2(1, 5), Vector2(1, 1)), rim)
		draw_rect(Rect2(o + Vector2(5, 5), Vector2(1, 1)), rim)
		draw_rect(Rect2(o + Vector2(1, 2), Vector2(5, 3)), fill)
		draw_rect(Rect2(o + Vector2(2, 1), Vector2(3, 5)), fill)
		draw_rect(Rect2(o + Vector2(2, 2), Vector2(1, 1)), Color(1, 1, 1, a))
	# 숲 나비채 휘두른 궤적: 뒤로 갈수록 옅어지는 연두·흰 도트
	for i in _sweep.size():
		var a := float(i + 1) / _sweep.size()
		var q := (_sweep[i] - global_position).round()
		draw_rect(Rect2(q - Vector2(1, 1), Vector2(3, 3)), Color(0.6, 0.9, 0.4, 0.5 * a))
		draw_rect(Rect2(q, Vector2(1, 1)), Color(1, 1, 1, 0.8 * a))
	# 숲 풀잎·흙먼지·반짝이 (2x2 도트, 수명 끝에 옅어진다)
	for d in _dust:
		var dc: Color = d.c
		dc.a = 1.0 - float(d.t) / DUST_LIFE
		var dp: Vector2 = d.pos
		draw_rect(Rect2((dp - global_position).round(), Vector2(2, 2)), dc)
	# 버블 작살 밧줄 (앞발 → 작살 꼬리)
	if _harpoon and _harpoon.visible:
		var a := to_local(_hand_global())
		var b := to_local(_harpoon.global_position - Vector2.from_angle(_harpoon.rotation) * 10.0)
		draw_line(a, b, ROPE_COLOR, 1.0)
	for r in _ripples:
		var t: float = r.t / RIPPLE_TIME
		var a := 1.0 - t
		var p: Vector2 = r.pos
		var e := 1.0 - pow(1.0 - t, 3.0)   # ease-out 으로 퍼짐
		_pixel_ring(p, 4.0 + e * 20.0, Color(1, 1, 1, a))
		if t > 0.12:
			_pixel_ring(p, 2.0 + e * 11.0, Color(0.75, 0.95, 1.0, a * 0.85))

	for b in _bubbles:
		var bp: Vector2 = b.pos
		var sz: float = b.size
		# 수면 가까이에서 옅어진다
		var a := clampf((bp.y - SURFACE_Y) / 24.0, 0.0, 1.0)
		var lp := (bp - global_position).round()
		if sz > 2.0:
			# 큰 기포는 속이 빈 3x3 링
			var c := Color(1, 1, 1, a * 0.9)
			draw_rect(Rect2(lp + Vector2(1, 0), Vector2(1, 1)), c)
			draw_rect(Rect2(lp + Vector2(0, 1), Vector2(1, 1)), c)
			draw_rect(Rect2(lp + Vector2(2, 1), Vector2(1, 1)), c)
			draw_rect(Rect2(lp + Vector2(1, 2), Vector2(1, 1)), c)
		else:
			draw_rect(Rect2(lp, Vector2(2, 2)), Color(1, 1, 1, a))


## 2px 도트로 찍는 원형 링
func _pixel_ring(world_center: Vector2, radius: float, c: Color) -> void:
	var center := world_center - global_position
	var steps := maxi(12, int(radius * 1.6))
	var drawn := {}
	for i in steps:
		var ang := TAU * i / steps
		var q := (center + Vector2(cos(ang), sin(ang) * 0.6) * radius).snapped(Vector2(2, 2))
		if drawn.has(q):
			continue
		drawn[q] = true
		draw_rect(Rect2(q, Vector2(2, 2)), c)
