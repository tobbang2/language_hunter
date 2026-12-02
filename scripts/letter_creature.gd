class_name LetterCreature
extends Area2D
## 음절 글자 방울을 든 바다 생물 (방법 B: 글자와 생물을 분리해 두었다가 조립).
## - "floating": 해파리 — 물속에서 사인파로 부드럽게 오르내린다. 노드 위치 = 몸 중심.
## - "bottom": 조개 — 바위 위에 붙어 가끔 살짝 들썩인다. 노드 위치 = 몸 바닥 중앙.
## 자식 노드는 모두 _ready() 에서 코드로 만든다. 텍스처는 종류별로 한 번만 만들어 공유한다.

const FONT_SIZE := 24          # Galmuri11 은 12px 격자 → 24px 에서 또렷
const ORB_SCALE := 2.0         # 26px 방울을 2배(52px)로 키워 24px 글자를 넉넉히 담는다
const FLOAT_AMP := 6.0
const FLOAT_SPEED := 1.6

@export_enum("floating", "bottom") var creature_type := "floating"
@export var syllable := "가":
	set(v):
		syllable = v
		if _label:
			_label.text = v
## 정답 음절인지 (스폰할 때 정해진다)
var is_correct := false

static var _tex := {}          # "jelly" / "clam" / "orb" → ImageTexture

var _visual: Node2D            # 몸 + 방울 (유영 오프셋을 받는다)
var _orb_group: Node2D         # 방울 + 글자 (튕김 애니메이션을 받는다)
var _orb_home := Vector2.ZERO
var _label: Label
var _bounce: Tween
var _t := 0.0
var _phase := 0.0


func _ready() -> void:
	_phase = randf() * TAU
	_t = randf() * 10.0
	var factory := PixelArtFactory.new()
	if _tex.is_empty():
		_tex["jelly"] = factory.create_jellyfish_texture()
		_tex["clam"] = factory.create_clam_texture()
		_tex["orb"] = factory.create_letter_orb_texture()

	_visual = Node2D.new()
	add_child(_visual)

	var body := Sprite2D.new()
	if creature_type == "bottom":
		body.texture = _tex["clam"]
		body.position = Vector2(0, -12)          # 32x24, 바닥이 노드 위치
		_orb_home = Vector2(0, -52)
	else:
		body.texture = _tex["jelly"]
		_orb_home = Vector2(0, -42)              # 32x32 갓 위
	_visual.add_child(body)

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

	# 나중 단계의 터치 판정용 (방울 + 몸을 덮는 원)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 30.0
	shape.shape = circle
	shape.position = _orb_home * 0.6
	add_child(shape)
	input_pickable = true


func _process(delta: float) -> void:
	_t += delta
	if creature_type == "bottom":
		# 대부분 가만히 있다가 가끔 1~2px 들썩
		var hop := pow(maxf(0.0, sin(_t * 2.4 + _phase)), 12.0)
		_visual.position = Vector2(0, -roundf(hop * 2.0))
	else:
		_visual.position = Vector2(
			roundf(sin(_t * 0.7 + _phase) * 3.0),
			roundf(sin(_t * FLOAT_SPEED + _phase) * FLOAT_AMP))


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
