class_name CatDiver
extends Node2D
## 고양이 다이버 — 원터치 수중 이동, 방향 버튼 연속 유영, 물결 링·기포 이펙트,
## 싱글/더블 탱크 외형 교체, 심해 야광 해구 헬멧 라이트 연출,
## 보트 대기(is_diving == false) ↔ 입수(start_dive) ↔ 복귀(return_to_boat) 순환.

const SURFACE_Y := 140.0
const MIN_Y := 145.0           # 수면 부력 제한: 이보다 위(하늘)로는 못 올라간다
const WORLD_W := 3415.0
const WORLD_H := 2560.0
const BODY_MARGIN := 24.0      # 월드 가장자리 여유 (스프라이트 절반)

const MAX_SPEED := 170.0
const ACCEL := 320.0           # 가속·감속 정도
const ARRIVE_RADIUS := 90.0    # 이 거리 안에서부터 감속
const MAX_TILT := deg_to_rad(15.0)

const RIPPLE_TIME := 0.5
const BUBBLE_INTERVAL := 0.22
const HELMET_TOP := Vector2(9, -13)   # 스프라이트 중심 기준 헬멧 꼭대기 (오른쪽을 볼 때)
const HELMET_CENTER := Vector2(9, -1) # 스프라이트 중심 기준 헬멧 유리 중심 (오른쪽을 볼 때)
const EDGE_EPS := 0.5          # 경계에 이만큼 붙으면 그 방향으로 더 못 간다고 본다

# 보트 대기·입수 위치 (보트는 OceanWorld.BOAT_POS 340,135 에서 sin(t*1.6)*1.5 로 출렁인다)
const BOAT_SPOT := Vector2(340, 122)
const DIVE_SPOT := Vector2(340, 240)

# 심해 야광 해구(5번째 행) 조명 연출 — 바이옴 판정은 OceanWorld.get_biome_at()
const DEEP_COLOR := Color("182442")
const DEEP_FADE_TIME := 1.2    # 밝기 전환에 걸리는 시간(초)

## 입수를 시작할 때 / 보트로 돌아왔을 때 (OceanWorld 가 글자 생물 스폰·정리에 쓴다)
signal dive_started
signal returned_to_boat

@export var tank_count := 1
@export var canvas_modulate_path: NodePath = ^"../CanvasModulate"

var target := Vector2.ZERO
var velocity := Vector2.ZERO
var facing := 1.0              # 1 = 오른쪽, -1 = 왼쪽

var _factory := PixelArtFactory.new()
var _textures := {}            # tank_count → ImageTexture 캐시
var _sprite: Sprite2D
var _sfx: AudioStreamPlayer
var _ripples: Array[Dictionary] = []   # {pos: Vector2, t: float}
var _bubbles: Array[Dictionary] = []   # {pos: Vector2, speed: float, phase: float, size: float}
var _bubble_timer := 0.0
var _time := 0.0
var _swim_dir := Vector2.ZERO  # 방향 버튼으로 연속 유영 중인 방향 (정규화, 없으면 ZERO)

## true = 수중 조작 가능, false = 보트 위 대기 (터치 이동·방향 버튼 무시)
var is_diving := false
var _entering := false         # 입수 연출(트윈) 진행 중
var _dive_tween: Tween
var _splash_sfx: AudioStreamPlayer

@onready var _light: PointLight2D = get_node_or_null(^"HelmetLight") as PointLight2D
var _canvas_mod: CanvasModulate
var _light_energy := 1.0       # 씬에 설정된 라이트 최대 밝기
var _deep_blend := 0.0         # 0 = 원래 밝기, 1 = 심해 어둠 + 헬멧 라이트


func _ready() -> void:
	_sprite = Sprite2D.new()
	add_child(_sprite)
	_sfx = AudioStreamPlayer.new()
	_sfx.stream = _factory.create_bubble_sound()
	_sfx.volume_db = -4.0
	add_child(_sfx)
	_splash_sfx = AudioStreamPlayer.new()
	_splash_sfx.stream = _factory.create_splash_sound()
	_splash_sfx.volume_db = -2.0
	add_child(_splash_sfx)
	set_tank_count(tank_count)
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


## 싱글(1)/더블(2) 탱크 외형을 즉시 교체한다.
func set_tank_count(count: int) -> void:
	tank_count = clampi(count, 1, 2)
	if not _textures.has(tank_count):
		_textures[tank_count] = _factory.create_cat_diver_texture(tank_count)
	if _sprite:
		_sprite.texture = _textures[tank_count]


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
	# 터치 (마우스 좌클릭은 project.godot 의 터치 에뮬레이션으로 함께 들어온다)
	var touch := event as InputEventScreenTouch
	if touch and touch.pressed and is_diving:
		var world_pos: Vector2 = get_canvas_transform().affine_inverse() * touch.position
		move_to(world_pos)
		get_viewport().set_input_as_handled()


## 월드 좌표를 목표 지점으로 정하고 물결 링·물방울 소리를 낸다.
func move_to(world_pos: Vector2) -> void:
	if not is_diving:
		return
	target = _clamp_to_water(world_pos)
	_ripples.append({"pos": target.round(), "t": 0.0})
	_sfx.play()


## HUD 방향 버튼용: 누르고 있는 동안 dir 방향으로 계속 헤엄친다. ZERO 를 주면 멈춘다.
func set_swim_direction(dir: Vector2) -> void:
	if not is_diving:
		_swim_dir = Vector2.ZERO
		return
	var d := dir.normalized() if dir != Vector2.ZERO else Vector2.ZERO
	if d == _swim_dir:
		return
	var was_swimming := _swim_dir != Vector2.ZERO
	_swim_dir = d
	if d == Vector2.ZERO:
		# 손을 떼면 관성으로 조금만 미끄러지다 멈춘다
		target = _clamp_to_water(position + velocity * 0.3)
	elif not was_swimming:
		_sfx.play()


## 현재 위치에서 dir 방향(상하좌우 단위 벡터)으로 더 이동할 수 있는지 (수면·월드 경계 검사)
func can_move(dir: Vector2) -> bool:
	if not is_diving:
		return false
	if dir.x < 0.0 and position.x <= BODY_MARGIN + EDGE_EPS:
		return false
	if dir.x > 0.0 and position.x >= WORLD_W - BODY_MARGIN - EDGE_EPS:
		return false
	if dir.y < 0.0 and position.y <= MIN_Y + EDGE_EPS:
		return false
	if dir.y > 0.0 and position.y >= WORLD_H - BODY_MARGIN - EDGE_EPS:
		return false
	return true


## 보트에서 폴짝 뛰어 "풍덩" 입수한 뒤 수중(DIVE_SPOT)까지 내려가고, 도착하면 조작을 켠다.
func start_dive() -> void:
	if is_diving or _entering:
		return
	_entering = true
	dive_started.emit()
	_swim_dir = Vector2.ZERO
	velocity = Vector2.ZERO
	facing = 1.0
	_sprite.flip_h = false
	_sprite.position = Vector2.ZERO
	position = BOAT_SPOT
	if _dive_tween:
		_dive_tween.kill()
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


## 보트 위로 즉시 돌아와 대기 상태가 된다 (심해 조명도 낮 밝기로 초기화).
func return_to_boat() -> void:
	if _dive_tween:
		_dive_tween.kill()
		_dive_tween = null
	_entering = false
	is_diving = false
	_swim_dir = Vector2.ZERO
	velocity = Vector2.ZERO
	position = BOAT_SPOT
	target = position
	facing = 1.0
	_sprite.flip_h = false
	_sprite.rotation = 0.0
	_sprite.position = Vector2.ZERO
	_ripples.clear()
	_bubbles.clear()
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


func _process(delta: float) -> void:
	_time += delta
	if is_diving:
		_update_swim(delta)
	elif not _entering:
		_rest_on_boat(delta)
	_update_effects(delta)
	_update_depth_light(delta)
	queue_redraw()


func _update_swim(delta: float) -> void:
	# 방향 버튼 유영: 감속 반경보다 먼 곳을 계속 목표로 잡아 최고 속도를 유지
	if _swim_dir != Vector2.ZERO:
		target = _clamp_to_water(position + _swim_dir * (ARRIVE_RADIUS + 20.0))
	var to_target := target - position
	var dist := to_target.length()
	# 도착 반경 안에서는 거리에 비례해 원하는 속도를 줄여 부드럽게 감속
	var desired := Vector2.ZERO
	if dist > 1.5:
		desired = to_target / dist * MAX_SPEED * minf(1.0, dist / ARRIVE_RADIUS)
	velocity = velocity.move_toward(desired, ACCEL * delta)
	position = _clamp_to_water(position + velocity * delta)
	if position.y <= MIN_Y and velocity.y < 0.0:
		velocity.y = 0.0

	# 좌우 반전 (작은 흔들림에는 반응하지 않게 여유를 둔다)
	if velocity.x > 8.0:
		facing = 1.0
	elif velocity.x < -8.0:
		facing = -1.0
	_sprite.flip_h = facing < 0.0

	# 몸체 기울기: 아래로 갈 때 머리를 숙이고 위로 갈 때 든다 (최대 ±15도)
	var tilt := clampf(velocity.y / MAX_SPEED, -1.0, 1.0) * MAX_TILT * facing
	_sprite.rotation = lerp_angle(_sprite.rotation, tilt, minf(1.0, 8.0 * delta))
	# 헤엄치지 않을 때는 살짝 둥실거린다
	var idle := 1.0 - clampf(velocity.length() / 40.0, 0.0, 1.0)
	_sprite.position.y = roundf(sin(_time * 2.2) * 1.5 * idle)


## 보트 위 대기: 보트와 같은 박자로 출렁이며 제자리에 머문다.
func _rest_on_boat(delta: float) -> void:
	position = BOAT_SPOT + Vector2(0, roundf(sin(_time * 1.6) * 1.5))
	target = position
	velocity = Vector2.ZERO
	_sprite.rotation = lerp_angle(_sprite.rotation, 0.0, minf(1.0, 8.0 * delta))
	_sprite.position.y = 0.0


func _update_effects(delta: float) -> void:
	for r in _ripples:
		r.t += delta
	_ripples = _ripples.filter(func(r: Dictionary) -> bool: return r.t < RIPPLE_TIME)

	# 헤엄치는 동안 헬멧 위쪽에서 기포 발생
	if velocity.length() > 25.0 and position.y > SURFACE_Y + 8.0:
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


## 5번째 행(심해 야광 해구)에 들어가면 화면을 심해색으로 어둡게 하고 헬멧 라이트를 켠다.
func _update_depth_light(delta: float) -> void:
	var goal := 1.0 if _in_trench() else 0.0
	_deep_blend = move_toward(_deep_blend, goal, delta / DEEP_FADE_TIME)
	_apply_depth_light()


func _in_trench() -> bool:
	var b := OceanWorld.get_biome_at(position)
	return b.id == OceanWorld.Biome.TRENCH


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


func _clamp_to_water(p: Vector2) -> Vector2:
	return Vector2(
		clampf(p.x, BODY_MARGIN, WORLD_W - BODY_MARGIN),
		clampf(p.y, MIN_Y, WORLD_H - BODY_MARGIN))


# ───────────────────────── 이펙트 그리기 (월드 좌표 → 로컬) ─────────────────────────

func _draw() -> void:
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
