class_name LetterCreature
extends Area2D
## 음절 글자 방울을 든 바다 생물 (방법 B: 글자와 생물을 분리해 두었다가 조립).
## - "floating": 해파리 — 물속에서 사인파로 부드럽게 오르내린다. 노드 위치 = 몸 중심. 도구: 버블 작살.
## - "bottom": 조개 — 바위 위에 붙어 가끔 살짝 들썩인다. 노드 위치 = 몸 바닥 중앙. 도구: 무지개 뜰채.
## 숲 테마(forest = true)에서는 같은 두 타입이 숲 생물로 바뀐다 (판정·도구 흐름은 공통):
## - "floating": 글자 나비 — 날개를 팔랑이며 사인파로 날고, 아래에 이슬방울 글자를 매단다. 노드 위치 = 몸 중심.
## - "bottom": 글자 다람쥐 — 꼬리를 흔들며 통통 뛰다 멈춰 서서 황금 도토리 글자를 든다. 노드 위치 = 발 중앙.
## 자식 노드는 모두 _ready() 에서 코드로 만든다. 텍스처는 종류별로 한 번만 만들어 공유한다.
## 터치 판정은 CatDiver 가 GROUP 의 생물들에 touch_distance() 로 직접 묻는다.

const GROUP := "letter_creatures"
const FONT_SIZE := 30          # 나눔스퀘어라운드 ExtraBold (MSDF) — 유아가 한 글자씩 또렷이 읽도록 크게
const LEARN_FONT: FontVariation = preload("res://fonts/learn_font.tres")
const ORB_SCALE := 2.0         # 26px 방울을 2배(52px)로 키워 24px 글자를 넉넉히 담는다
const FLOAT_AMP := 6.0
const FLOAT_SPEED := 1.6
# 유아 손가락용 넉넉한 터치 판정 (방울 반지름 26 보다 크게)
const ORB_TOUCH_R := 34.0
const BODY_TOUCH_R := 28.0
## 오답 방울이 다이버 머리 위에 머무는 시간 (이때 "퐁" 터진다) 과 머리 위 위치
const WRONG_HOLD_TIME := 1.2
const WRONG_LIFT := Vector2(0, -64)
## 숲 정답 포획: 잡은 글자를 머리 위로 들어 올려 보여 주는 시간 → 그 뒤 상단 단어판 쪽으로 날아간다
const CAPTURE_LIFT_TIME := 0.45
const FOREST_SCALE := 1.5      # 20px 대 숲 생물을 해파리·조개 크기로
const BUTTERFLY_SPEED := 26.0
const SQUIRREL_SPEED := 70.0
const SQUIRREL_CYCLE := 2.2
## 글자 뱃지(말풍선): 크림 화이트 알약 + 짙은 네이비 테두리 + 생물을 가리키는 꼬리
const BADGE_BG := Color(1.0, 0.992, 0.969, 0.95)   # #FFFDF7, 95%
const BADGE_BORDER := Color("1e293b")
const BADGE_TEXT := Color("1a202c")
const BADGE_MIN_W := 52.0
const BADGE_TAIL := 8.0        # 꼬리 길이 (뱃지 아래로 튀어나오는 px)
## 뱃지 윗부분이 플레이 영역 상단 위로 이만큼까지만 올라가도 된다 (상단 단어판에 가리지 않게)
const BADGE_TOP_ALLOW := 30.0
const DRIFT_SPEED := 9.0       # 해파리가 플레이 영역 안을 천천히 떠도는 속도 (px/초)    # 0.5초 통통 뛰기 + 나머지 멈춰 서서 도토리 들기

@export_enum("floating", "bottom") var creature_type := "floating"
@export var syllable := "가":
	set(v):
		syllable = v
		if _label:
			_label.text = v
			_layout_badge.call_deferred()
## 정답 음절인지 (스폰할 때 정해진다)
var is_correct := false
## 숲 생물(나비·다람쥐)로 그릴지 — 스폰할 때 OceanWorld 가 정한다
var forest := false
## 포획되어 사라지는 중이면 true (더 이상 터치·명중 대상이 아니다)
var captured := false

static var _tex := {}          # "jelly" / "clam" / "orb" → ImageTexture

var _visual: Node2D            # 몸 + 방울 (유영 오프셋을 받는다)
var _body: Sprite2D
var _body_center := Vector2.ZERO
var _orb_group: Node2D         # 방울 + 글자 (튕김 애니메이션을 받는다)
var _orb_home := Vector2.ZERO
var _label: Label
var _badge: PanelContainer
var _tail: Node2D
var _top_pad := 0.0            # 뱃지가 잘리지 않도록 플레이 영역 상단에 더하는 여백
var _bounce: Tween
var _push: Tween
var _targeted := false
var _t := 0.0
var _phase := 0.0
var _dir := 1.0                # 숲 생물 이동 방향
var _drift := Vector2.ZERO     # 해파리 배회 속도 (playable_rect 안에서 선회·반사)
var _wing := 0                 # 나비 날개 색 (0 노랑 / 1 분홍 / 2 하늘)


func _ready() -> void:
	add_to_group(GROUP)
	_phase = randf() * TAU
	_t = randf() * 10.0
	var factory := PixelArtFactory.new()
	if _tex.is_empty():
		_tex["jelly"] = factory.create_jellyfish_texture()
		_tex["clam"] = factory.create_clam_texture()
		_tex["orb"] = factory.create_letter_orb_texture()
		for c in 3:
			for up in [true, false]:
				_tex["fly%d%s" % [c, up]] = factory.create_butterfly_texture(c, up)
		_tex["squirrel0"] = factory.create_squirrel_texture(0)
		_tex["squirrel1"] = factory.create_squirrel_texture(1)
		_tex["dew"] = factory.create_dewdrop_orb_texture()
		_tex["acorn"] = factory.create_acorn_orb_texture()
	_dir = 1.0 if randf() < 0.5 else -1.0
	_wing = randi() % 3

	_visual = Node2D.new()
	add_child(_visual)

	_body = Sprite2D.new()
	if forest:
		_body.scale = Vector2.ONE * FOREST_SCALE
		if creature_type == "bottom":
			_body.texture = _tex["squirrel0"]
			_body_center = Vector2(0, -14)       # 20x18 x1.5, 발이 노드 위치
			_orb_home = Vector2(0, -60)          # 머리 위 말풍선
		else:
			_body.texture = _tex["fly%d%s" % [_wing, true]]
			_orb_home = Vector2(0, -46)          # 날개 위 말풍선
	elif creature_type == "bottom":
		_body.texture = _tex["clam"]
		_body_center = Vector2(0, -12)           # 32x24, 바닥이 노드 위치
		_orb_home = Vector2(0, -58)
	else:
		_body.texture = _tex["jelly"]
		_orb_home = Vector2(0, -50)              # 32x32 갓 위 말풍선
	_body.position = _body_center
	_visual.add_child(_body)

	_orb_group = Node2D.new()
	_orb_group.position = _orb_home
	_visual.add_child(_orb_group)
	_build_badge()
	_top_pad = maxf(0.0, -_orb_home.y + 24.0 - BADGE_TOP_ALLOW)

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
	if not forest and creature_type == "floating" and not captured:
		_update_drift(delta)
	# 튕김·밀려남·간격 조정 뒤에도 항상 플레이 영역(playable_rect) 안에
	position = OceanWorld.clamp_safe(position, _top_pad)
	if forest:
		_update_forest_motion(delta)
	elif creature_type == "bottom":
		# 대부분 가만히 있다가 가끔 1~2px 들썩
		var hop := pow(maxf(0.0, sin(_t * 2.4 + _phase)), 12.0)
		_visual.position = Vector2(0, -roundf(hop * 2.0))
	else:
		_visual.position = Vector2(
			roundf(sin(_t * 0.7 + _phase) * 3.0),
			roundf(sin(_t * FLOAT_SPEED + _phase) * FLOAT_AMP))
	if _targeted or forest:
		queue_redraw()


## 해파리 배회: 완충 구간에선 중앙 쪽으로 부드럽게 선회(soft steering), 경계를 넘으면 반사 + 클램프(hard clamp).
func _update_drift(delta: float) -> void:
	if _drift == Vector2.ZERO:
		_drift = Vector2.from_angle(randf() * TAU) * DRIFT_SPEED
	if _push and _push.is_running():
		return                                   # 넉백 트윈 중엔 트윈이 위치를 정한다
	_drift = _drift.rotated(sin(_t * 0.4 + _phase) * 0.25 * delta)   # 살짝 구불구불
	_drift = OceanWorld.steer_in_playable(position, _drift, delta, _top_pad)
	_drift = _drift.normalized() * DRIFT_SPEED
	var res := OceanWorld.bounce_in_playable(position + _drift * delta, _drift, _top_pad)
	position = res[0]
	_drift = res[1]


## 나비: 가로로 천천히 날며 사인파로 오르내리고 날개를 팔랑인다.
## 다람쥐: 0.5초 통통 뛰어 옮겨 간 뒤 멈춰 서서 도토리를 들고 꼬리를 흔든다.
func _update_forest_motion(delta: float) -> void:
	if captured:
		return
	var r := OceanWorld.playable_rect(_top_pad)
	if creature_type == "bottom":
		var cyc := fmod(_t + _phase, SQUIRREL_CYCLE)
		if cyc < 0.5:
			position.x += _dir * SQUIRREL_SPEED * delta
			_visual.position = Vector2(0, -roundf(sin(cyc / 0.5 * PI) * 9.0))
			_body.texture = _tex["squirrel1"]
		else:
			_visual.position = Vector2.ZERO
			_body.texture = _tex["squirrel0"]
			_body.rotation = sin(_t * 9.0) * 0.04            # 꼬리 살랑 (몸 전체 미세 흔들림)
			if cyc + delta >= SQUIRREL_CYCLE and randf() < 0.35:
				_dir = -_dir                                  # 가끔 방향을 바꾼다
		_body.flip_h = _dir < 0.0
	else:
		position.x += _dir * BUTTERFLY_SPEED * delta
		_visual.position = Vector2(roundf(sin(_t * 0.9 + _phase) * 4.0),
				roundf(sin(_t * 1.8 + _phase) * 12.0))
		_body.texture = _tex["fly%d%s" % [_wing, fmod(_t * 7.0 + _phase, 2.0) < 1.0]]
	# 완충 구간(경계 안쪽 PLAY_SOFT_BAND)에서 바깥쪽으로 가고 있으면 미리 중앙 쪽으로 돌아선다
	var band := OceanWorld.PLAY_SOFT_BAND * (0.5 + 0.5 * fmod(_phase, 1.0))
	if (position.x <= r.position.x + band and _dir < 0.0) or (position.x >= r.end.x - band and _dir > 0.0):
		_dir = -_dir
	position = position.clamp(r.position, r.end)    # 하드 클램프


# ───────────────────────── 글자 뱃지 ─────────────────────────

## 크림 화이트 알약 뱃지 + 짙은 차콜 글자 + 아래쪽 말풍선 꼬리. 글자 수만큼 가로로 늘어난다.
## 터치는 CatDiver 가 touch_distance() 로 직접 판정하므로 뱃지 노드는 입력을 전혀 받지 않는다.
func _build_badge() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = BADGE_BG
	sb.set_corner_radius_all(24)
	sb.set_border_width_all(3)
	sb.border_color = BADGE_BORDER
	sb.shadow_color = Color(0.06, 0.09, 0.16, 0.35)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 2)
	sb.content_margin_left = 13
	sb.content_margin_right = 13
	sb.content_margin_top = 4
	sb.content_margin_bottom = 5
	sb.anti_aliasing = true

	_badge = PanelContainer.new()
	_badge.name = "LetterBadge"
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.custom_minimum_size = Vector2(BADGE_MIN_W, 44)   # 정수 픽셀 높이 (흐림 방지)
	_badge.add_theme_stylebox_override("panel", sb)
	_orb_group.add_child(_badge)

	_label = Label.new()
	_label.text = syllable
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_override("font", LEARN_FONT)
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", BADGE_TEXT)
	_label.add_theme_constant_override("outline_size", 0)      # 밝은 배경 위라 외곽선 없이 획을 또렷하게
	_label.add_theme_constant_override("shadow_outline_size", 0)
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	_badge.add_child(_label)

	# 말풍선 꼬리: 네이비 삼각형 위에 크림 삼각형을 얹어 테두리 이음새를 덮는다
	_tail = Node2D.new()
	_tail.name = "BadgeTail"
	var edge := Polygon2D.new()
	edge.color = BADGE_BORDER
	edge.polygon = PackedVector2Array([Vector2(-8, -4), Vector2(8, -4), Vector2(0, BADGE_TAIL + 1)])
	var fill := Polygon2D.new()
	fill.color = Color(BADGE_BG, 1.0)
	fill.polygon = PackedVector2Array([Vector2(-5, -4), Vector2(5, -4), Vector2(0, BADGE_TAIL - 3)])
	_tail.add_child(edge)
	_tail.add_child(fill)
	_orb_group.add_child(_tail)
	_badge.resized.connect(_layout_badge)
	_layout_badge()


## 뱃지를 _orb_group 원점 중심에 맞추고 꼬리를 아래 가운데에 붙인다 (글자 길이가 바뀌어도 다시 맞춤).
func _layout_badge() -> void:
	if _badge == null:
		return
	_badge.reset_size()
	var sz := _badge.get_combined_minimum_size().max(_badge.size)
	_badge.position = (-sz * 0.5).round()
	_badge.pivot_offset = sz * 0.5
	_tail.position = Vector2(0, roundf(sz.y * 0.5))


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
	position = OceanWorld.clamp_safe(position + v, _top_pad)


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
	tw.parallel().tween_property(_orb_group, "position:y", _orb_home.y - 18.0, 0.12) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_orb_group, "position:y", _orb_home.y, 0.5) \
			.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_orb_group, "scale", Vector2.ONE, 0.5) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_method(_wobble, 0.0, 1.0, 0.6)
	tw.tween_callback(func() -> void:
		_orb_group.rotation = 0.0
		_orb_group.position = _orb_home)
	# 붉은 점멸: 뱃지·글자가 두 번 분홍빛으로 깜빡인다
	_orb_group.modulate = Color.WHITE
	var fl := create_tween()
	for i in 2:
		fl.tween_property(_orb_group, "modulate", Color(1.0, 0.55, 0.55), 0.08)
		fl.tween_property(_orb_group, "modulate", Color.WHITE, 0.14)


func _wobble(k: float) -> void:
	_orb_group.rotation = sin(k * TAU * 3.0) * 0.3 * (1.0 - k)
	_orb_group.position.x = _orb_home.x + roundf(sin(k * TAU * 5.0) * 5.0 * (1.0 - k))   # 좌우 흔들림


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
	# 경계 밖으로 밀려나면 경계에서 반사된 지점으로 (구석에 갇히지 않게) — 배회 방향도 튕겨 나간 쪽으로
	var dest := OceanWorld.reflect_into_playable(position + dir * dist, _top_pad)
	if creature_type == "bottom":
		dest.y = position.y
	if dir != Vector2.ZERO:
		_drift = (dest - position).normalized() * DRIFT_SPEED if dest != position else -dir * DRIFT_SPEED
		_dir = 1.0 if dest.x >= position.x else -1.0
	_push.tween_property(self, "position", dest.round(), 0.35) \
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
	if forest:
		_play_lift_to_board(tw, start, to)
		return
	tw.tween_method(suck, 0.0, 1.0, 0.4)
	tw.parallel().tween_property(_body, "modulate:a", 0.0, 0.3)
	tw.tween_callback(finish)


## 숲 정답 포획: 잠자리채로 떠낸 글자 방울을 머리 위로 0.45초 들어 올렸다가 화면 상단 단어판 쪽으로 쏙 날려 보낸다.
func _play_lift_to_board(tw: Tween, start: Vector2, to: Node2D) -> void:
	var head := func() -> Vector2:
		return to.global_position + WRONG_LIFT if is_instance_valid(to) else start
	var lift := func(k: float) -> void:
		var e := minf(1.0, k / 0.45)                  # 앞부분에 쑥 올라가고 나머지는 둥실
		_orb_group.global_position = (start.lerp(head.call(), 1.0 - pow(1.0 - e, 3.0))
				+ Vector2(0, -sin(k * PI) * 3.0)).round()
	var board_from := [Vector2.ZERO]
	var fly := func(k: float) -> void:
		var vp := get_viewport()
		var board: Vector2 = vp.get_canvas_transform().affine_inverse() * Vector2(vp.get_visible_rect().size.x * 0.5, 24.0)
		_orb_group.global_position = (board_from[0] as Vector2).lerp(board, k * k).round()
		_orb_group.scale = Vector2.ONE * (1.0 - 0.6 * k)
	tw.tween_method(lift, 0.0, 1.0, CAPTURE_LIFT_TIME)
	tw.parallel().tween_property(_body, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func() -> void:
		board_from[0] = _orb_group.global_position
		_sparkle(_orb_group.global_position))
	tw.tween_method(fly, 0.0, 1.0, 0.35)
	tw.tween_callback(queue_free)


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
