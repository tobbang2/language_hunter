class_name LetterCreature
extends Area2D
## 음절 글자 방울을 든 바다 생물 (방법 B: 글자와 생물을 분리해 두었다가 조립).
## - "floating": 해파리 — 물속에서 사인파로 부드럽게 오르내린다. 노드 위치 = 몸 중심. 도구: 버블 작살.
## - "bottom": 조개 — 바위 위에 붙어 가끔 살짝 들썩인다. 노드 위치 = 몸 바닥 중앙. 도구: 무지개 뜰채.
## 자식 노드는 모두 _ready() 에서 코드로 만든다. 텍스처는 종류별로 한 번만 만들어 공유한다.
## 터치 판정은 CatDiver 가 GROUP 의 생물들에 touch_distance() 로 직접 묻는다.

const GROUP := "letter_creatures"
const FONT_SIZE := 24          # Galmuri11 은 12px 격자 → 24px 에서 또렷
const ORB_SCALE := 2.0         # 26px 방울을 2배(52px)로 키워 24px 글자를 넉넉히 담는다
const FLOAT_AMP := 6.0
const FLOAT_SPEED := 1.6
# 유아 손가락용 넉넉한 터치 판정 (방울 반지름 26 보다 크게)
const ORB_TOUCH_R := 34.0
const BODY_TOUCH_R := 28.0
## 오답 방울이 다이버 머리 위에 머무는 시간 (이때 "퐁" 터진다) 과 머리 위 위치
const WRONG_HOLD_TIME := 1.2
const WRONG_LIFT := Vector2(0, -64)

@export_enum("floating", "bottom") var creature_type := "floating"
@export var syllable := "가":
	set(v):
		syllable = v
		if _label:
			_label.text = v
## 정답 음절인지 (스폰할 때 정해진다)
var is_correct := false
## 포획되어 사라지는 중이면 true (더 이상 터치·명중 대상이 아니다)
var captured := false

static var _tex := {}          # "jelly" / "clam" / "orb" → ImageTexture

var _visual: Node2D            # 몸 + 방울 (유영 오프셋을 받는다)
var _body: Sprite2D
var _body_center := Vector2.ZERO
var _orb_group: Node2D         # 방울 + 글자 (튕김 애니메이션을 받는다)
var _orb_home := Vector2.ZERO
var _label: Label
var _bounce: Tween
var _push: Tween
var _targeted := false
var _t := 0.0
var _phase := 0.0


func _ready() -> void:
	add_to_group(GROUP)
	_phase = randf() * TAU
	_t = randf() * 10.0
	var factory := PixelArtFactory.new()
	if _tex.is_empty():
		_tex["jelly"] = factory.create_jellyfish_texture()
		_tex["clam"] = factory.create_clam_texture()
		_tex["orb"] = factory.create_letter_orb_texture()

	_visual = Node2D.new()
	add_child(_visual)

	_body = Sprite2D.new()
	if creature_type == "bottom":
		_body.texture = _tex["clam"]
		_body_center = Vector2(0, -12)           # 32x24, 바닥이 노드 위치
		_orb_home = Vector2(0, -52)
	else:
		_body.texture = _tex["jelly"]
		_orb_home = Vector2(0, -42)              # 32x32 갓 위
	_body.position = _body_center
	_visual.add_child(_body)

	_orb_group = Node2D.new()
	_orb_group.position = _orb_home
	_visual.add_child(_orb_group)
	var orb := Sprite2D.new()
	orb.texture = _tex["orb"]
	orb.scale = Vector2(ORB_SCALE, ORB_SCALE)
	_orb_group.add_child(orb)

	# 음절 글자: 검은 외곽선으로 어떤 배경(밝은 여울~어두운 심해)에서도 선명하게
	_label = Label.new()
	_label.text = syllable
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.size = Vector2(48, 40)
	_label.position = -_label.size * 0.5
	_label.pivot_offset = _label.size * 0.5
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	_orb_group.add_child(_label)

	# 판정 영역 (방울 원 + 몸 원) — touch_distance() 와 같은 크기
	for spec in [[_orb_home, ORB_TOUCH_R], [_body_center, BODY_TOUCH_R]]:
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = spec[1]
		shape.shape = circle
		shape.position = spec[0]
		add_child(shape)
	input_pickable = true


func _process(delta: float) -> void:
	_t += delta
	# 튕김·밀려남·간격 조정 뒤에도 항상 수면 아래 바닷속 안전 경계 안에
	position = OceanWorld.clamp_safe(position)
	if creature_type == "bottom":
		# 대부분 가만히 있다가 가끔 1~2px 들썩
		var hop := pow(maxf(0.0, sin(_t * 2.4 + _phase)), 12.0)
		_visual.position = Vector2(0, -roundf(hop * 2.0))
	else:
		_visual.position = Vector2(
			roundf(sin(_t * 0.7 + _phase) * 3.0),
			roundf(sin(_t * FLOAT_SPEED + _phase) * FLOAT_AMP))
	if _targeted:
		queue_redraw()


# ───────────────────────── 판정 ─────────────────────────

## 월드 좌표 p 가 판정 영역 안이면 0 이하 (작을수록 중심에 가깝다). 포획 중이면 INF.
func touch_distance(p: Vector2) -> float:
	if captured:
		return INF
	var base := global_position + _visual.position
	return minf(p.distance_to(base + _orb_home) - ORB_TOUCH_R,
			p.distance_to(base + _body_center) - BODY_TOUCH_R)


## 간격 계산용 기준점 (방울과 몸 사이 가운데, 유영 오프셋 제외)
func layout_point() -> Vector2:
	return global_position + (_orb_home + _body_center) * 0.5


## 간격 유지용 미세 이동. 조개는 바위에서 떨어지지 않게 옆으로만 움직인다.
func nudge(v: Vector2) -> void:
	if captured:
		return
	if creature_type == "bottom":
		v.y = 0.0
	position = OceanWorld.clamp_safe(position + v)


## 도구가 겨눌 지점 (몸 중심, 유영 오프셋 포함)
func get_aim_point() -> Vector2:
	return global_position + _visual.position + _body_center


func set_targeted(on: bool) -> void:
	_targeted = on and not captured
	queue_redraw()


## 조준 링: 생물 전체를 감싸는 은은한 점선 원이 천천히 돌며 깜빡인다.
func _draw() -> void:
	if not _targeted:
		return
	var center := _visual.position + (_orb_home + _body_center) * 0.5
	var radius := (_body_center.y - _orb_home.y) * 0.5 + 34.0
	var a := 0.35 + 0.25 * sin(_t * 5.0)
	var col := Color(1.0, 0.95, 0.55, a)
	var n := 20
	for i in n:
		if i % 2 == 1:
			continue
		var ang := TAU * i / n + _t * 0.8
		var q := (center + Vector2.from_angle(ang) * radius).round()
		draw_rect(Rect2(q - Vector2(1, 1), Vector2(3, 3)), col)


# ───────────────────────── 반응 ─────────────────────────

## 오답일 때: 방울이 고무공처럼 찌그러졌다 튀어 오른 뒤 통통 튀며 제자리로, 좌우로 흔들림.
func play_bounce_back() -> void:
	if _bounce:
		_bounce.kill()
	_orb_group.position = _orb_home
	_orb_group.scale = Vector2.ONE
	_orb_group.rotation = 0.0
	var tw := create_tween()
	_bounce = tw
	tw.tween_property(_orb_group, "scale", Vector2(1.3, 0.7), 0.07)
	tw.tween_property(_orb_group, "scale", Vector2(0.85, 1.2), 0.08)
	tw.parallel().tween_property(_orb_group, "position", _orb_home + Vector2(0, -18), 0.12) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_orb_group, "position", _orb_home, 0.5) \
			.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_orb_group, "scale", Vector2.ONE, 0.5) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_method(_wobble, 0.0, 1.0, 0.6)
	tw.tween_callback(func() -> void: _orb_group.rotation = 0.0)


func _wobble(k: float) -> void:
	_orb_group.rotation = sin(k * TAU * 3.0) * 0.3 * (1.0 - k)


## 오답일 때: from(다이버) 반대쪽으로 살짝 밀려난다. 조개는 바위에서 떨어지지 않게 옆으로 조금만.
func push_away(from: Vector2) -> void:
	var dir := (global_position - from).normalized()
	var dist := 28.0
	if creature_type == "bottom":
		dir = Vector2(1.0 if dir.x >= 0.0 else -1.0, 0.0)
		dist = 10.0
	if _push:
		_push.kill()
	_push = create_tween()
	_push.tween_property(self, "position", OceanWorld.clamp_safe(position + dir * dist).round(), 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## 정답일 때: 반짝임을 터뜨리고 글자 방울이 to(다이버) 쪽으로 쏙 빨려 들어간 뒤 생물이 사라진다.
func play_capture(to: Node2D) -> void:
	if captured:
		return
	captured = true
	set_targeted(false)
	remove_from_group(GROUP)
	if _bounce:
		_bounce.kill()
	if _push:
		_push.kill()
	var start := _orb_group.global_position
	_sparkle(start)
	_orb_group.top_level = true
	_orb_group.global_position = start
	_orb_group.rotation = 0.0
	var suck := func(k: float) -> void:
		var dest := start
		if is_instance_valid(to):
			dest = to.global_position + Vector2(0, -4)
		_orb_group.global_position = start.lerp(dest, k * k)
		_orb_group.scale = Vector2.ONE * (1.0 - 0.75 * k)
	var finish := func() -> void:
		if is_instance_valid(to):
			_sparkle(to.global_position + Vector2(0, -4))
		queue_free()
	var tw := create_tween()
	tw.tween_method(suck, 0.0, 1.0, 0.4)
	tw.parallel().tween_property(_body, "modulate:a", 0.0, 0.3)
	tw.tween_callback(finish)


## 오답 포획: 글자 방울이 다이버 머리 위로 떠올라 잠깐 머문 뒤(발음 비교) 퐁 터지며 사라진다.
func play_wrong_pop(to: Node2D) -> void:
	if captured:
		return
	captured = true
	set_targeted(false)
	remove_from_group(GROUP)
	if _bounce:
		_bounce.kill()
	if _push:
		_push.kill()
	var start := _orb_group.global_position
	_orb_group.top_level = true
	_orb_group.global_position = start
	_orb_group.rotation = 0.0
	var head := func() -> Vector2:
		return to.global_position + WRONG_LIFT if is_instance_valid(to) else start
	var lift := func(k: float) -> void:
		_orb_group.global_position = start.lerp(head.call(), 1.0 - pow(1.0 - k, 3.0)).round()
		_orb_group.scale = Vector2.ONE * (1.0 - 0.15 * k)
	var hold := func(k: float) -> void:            # 머리 위에서 둥실 (다이버를 따라간다)
		_orb_group.global_position = (head.call() + Vector2(0, -sin(k * PI * 2.0) * 3.0)).round()
	var pop := func() -> void:
		_sparkle(_orb_group.global_position)
		queue_free()
	var tw := create_tween()
	tw.tween_method(lift, 0.0, 1.0, 0.35)
	tw.parallel().tween_property(_body, "modulate:a", 0.0, 0.35)
	tw.tween_method(hold, 0.0, 1.0, WRONG_HOLD_TIME - 0.5)
	tw.tween_property(_orb_group, "scale", Vector2.ONE * 1.35, 0.15).set_trans(Tween.TRANS_BACK)
	tw.tween_callback(pop)


## 단어가 완성되어 남은 방해 생물이 물러날 때: 더 이상 터치되지 않고 서서히 투명해지며 사라진다.
func fade_out(duration: float = 0.6) -> void:
	if captured:
		return
	captured = true
	set_targeted(false)
	remove_from_group(GROUP)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, duration)
	tw.parallel().tween_property(self, "position:y", position.y - 10.0, duration)
	tw.tween_callback(queue_free)


## 노랑→흰색으로 사라지는 사각 도트 반짝임 (부모 레이어에 붙여 생물이 사라져도 끝까지 보인다)
func _sparkle(at: Vector2) -> void:
	var host := get_parent()
	if host == null:
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 16
	p.lifetime = 0.6
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 110.0
	p.damping_min = 60.0
	p.damping_max = 90.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.0
	var g := Gradient.new()
	g.set_color(0, Color("ffe066"))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.4, Color.WHITE)
	p.color_ramp = g
	host.add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)
