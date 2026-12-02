extends CanvasLayer
## 탐험 HUD
## - 좌측 상단: 현재 바이옴 이름 목재 뱃지 + 장착 탱크 개수 아이콘
## - 우측 상단: 90x90 5x5 목재 미니맵 (깜빡이는 빨간 점 = 다이버 위치)
## - 화면 4면 가장자리: 반투명 물방울 방향 버튼 (누르고 있는 동안 연속 유영)
## 빈 배경은 MOUSE_FILTER_IGNORE 라 바닷속 터치 이동을 막지 않고, 방향 버튼만 입력을 받는다.
## 바이옴 이름·미니맵 칸 색은 모두 OceanWorld.get_biome_at() 결과만 쓴다.

const WORLD_SIZE := Vector2(OceanWorld.WORLD_W, OceanWorld.WORLD_H)
const GRID := OceanWorld.GRID
const CELL := Vector2(OceanWorld.CELL_W, OceanWorld.CELL_H)   # 그리드 1칸 = 화면 1장 크기
const MARGIN := 8.0

# 목재 패널 팔레트
const C_WOOD_EDGE := Color("3a2210")
const C_WOOD := Color("9c6533")
const C_WOOD_LIGHT := Color("c48a4e")
const C_WOOD_GRAIN := Color("7a4a22")
const C_NAIL := Color("e3d6bb")
# 조개 아이콘
const C_SHELL := Color("ffd6c9")
const C_SHELL_DARK := Color("e88f8f")
# 탱크 아이콘
const C_TANK := Color("ffd84a")
const C_TANK_LIGHT := Color("fff3a8")
const C_TANK_DARK := Color("c9961a")
const C_METAL := Color("9aa7b8")

const BADGE_H := 30
const MAP_SIZE := 90
const MAP_BORDER := 5
const MAP_CELL := 16                     # (90 - 5*2) / 5
const ARROW_SIZE := 40

@export var diver_path: NodePath = ^"../CatDiver"

var _diver: CatDiver
var _biome := -1
var _tanks := 0
var _time := 0.0

var _root: Control
var _badge: Control
var _badge_label: Label
var _minimap: Control
var _arrows: Array[TextureButton] = []
var _arrow_dirs: Array[Vector2] = []
var _map_colors: Array[Color] = []      # 5x5 미니맵 칸 색 (get_biome_at 으로 채움)


func _ready() -> void:
	layer = 10
	_diver = get_node_or_null(diver_path) as CatDiver

	# 화면 전체를 덮는 루트 — 입력은 통과시킨다
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_build_badge()
	_build_minimap()
	_build_arrows()


func _process(delta: float) -> void:
	_time += delta
	if _diver == null:
		return
	var pos := _diver.global_position

	# 바이옴 뱃지
	var biome := OceanWorld.get_biome_at(pos)
	var b: int = biome.id
	var t := _diver.tank_count
	if b != _biome or t != _tanks:
		_biome = b
		_tanks = t
		_badge_label.text = biome.name
		_layout_badge()

	# 방향 버튼: 경계 방향은 비활성화 + 서서히 숨김, 눌린 버튼 방향을 합쳐 유영
	var dir := Vector2.ZERO
	for i in _arrows.size():
		var btn := _arrows[i]
		var d := _arrow_dirs[i]
		var ok := _diver.can_move(d)
		btn.disabled = not ok
		btn.modulate.a = move_toward(btn.modulate.a, 1.0 if ok else 0.0, delta * 6.0)
		btn.visible = btn.modulate.a > 0.01
		if ok and btn.is_pressed():
			dir += d
	_diver.set_swim_direction(dir)

	_minimap.queue_redraw()


# ───────────────────────── 바이옴 뱃지 ─────────────────────────

func _build_badge() -> void:
	_badge = Control.new()
	_badge.position = Vector2(MARGIN, MARGIN)
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.draw.connect(_draw_badge)
	_root.add_child(_badge)

	_badge_label = Label.new()
	_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge_label.add_theme_font_size_override("font_size", 15)
	_badge_label.add_theme_color_override("font_color", Color("fff3d6"))
	_badge_label.add_theme_color_override("font_outline_color", C_WOOD_EDGE)
	_badge_label.add_theme_constant_override("outline_size", 4)
	_badge.add_child(_badge_label)


## 글자 길이·탱크 개수에 맞춰 뱃지 크기를 다시 잡는다.
## [여백 8][조개 14][6][바이옴 이름][8][탱크 아이콘 n개][여백 8]
func _layout_badge() -> void:
	var ls := _badge_label.get_minimum_size()
	_badge_label.size = ls
	_badge_label.position = Vector2(28, roundf((BADGE_H - ls.y) * 0.5))
	var w := 28 + int(ceilf(ls.x)) + 8 + _tanks * 9 - 1 + 8
	_badge.size = Vector2(w, BADGE_H)
	_badge.queue_redraw()


func _draw_badge() -> void:
	var w := int(_badge.size.x)
	_draw_wood_panel(_badge, Rect2i(0, 0, w, BADGE_H))
	_draw_shell(_badge, Vector2i(8, 8))
	var tx := w - 8 - (_tanks * 9 - 1)
	for i in _tanks:
		_draw_tank_icon(_badge, Vector2i(tx + i * 9, 8))


## 나뭇결이 있는 도트 목재 판자 + 네 귀퉁이 못
func _draw_wood_panel(ci: CanvasItem, r: Rect2i) -> void:
	_px(ci, r.position.x, r.position.y, r.size.x, r.size.y, C_WOOD_EDGE)
	var x := r.position.x + 1
	var y := r.position.y + 1
	var w := r.size.x - 2
	var h := r.size.y - 2
	_px(ci, x, y, w, h, C_WOOD)
	_px(ci, x, y, w, 1, C_WOOD_LIGHT)
	_px(ci, x, y + h - 1, w, 1, C_WOOD_GRAIN)
	# 나뭇결 (위치 고정 패턴)
	var gy := y + 4
	var row := 0
	while gy < y + h - 3:
		var gx := x + 6 + (row * 13) % 17
		while gx < x + w - 8:
			_px(ci, gx, gy, 5 + (gx * 7 + row * 3) % 6, 1, C_WOOD_GRAIN)
			gx += 18 + (gx + row) % 9
		gy += 5
		row += 1
	# 못
	for p in [Vector2i(x + 2, y + 2), Vector2i(x + w - 4, y + 2),
			Vector2i(x + 2, y + h - 4), Vector2i(x + w - 4, y + h - 4)]:
		_px(ci, p.x, p.y, 2, 2, C_NAIL)
		_px(ci, p.x + 1, p.y + 1, 1, 1, C_WOOD_GRAIN)


## 14x13 가리비 조개
func _draw_shell(ci: CanvasItem, o: Vector2i) -> void:
	var rows := [[5, 4], [3, 8], [2, 10], [1, 12], [0, 14], [0, 14], [0, 14], [1, 12], [2, 10]]
	for i in rows.size():
		var rw: Array = rows[i]
		_px(ci, o.x + rw[0] - 1, o.y + i, rw[1] + 2, 1, C_WOOD_EDGE)
	_px(ci, o.x + 4, o.y - 1, 6, 1, C_WOOD_EDGE)
	for i in rows.size():
		var rw: Array = rows[i]
		_px(ci, o.x + rw[0], o.y + i, rw[1], 1, C_SHELL)
	# 부채꼴 골
	for gx in [3, 6, 9]:
		_px(ci, o.x + gx + 1, o.y + 2, 1, 7, C_SHELL_DARK)
	# 경첩
	_px(ci, o.x + 4, o.y + 9, 6, 3, C_WOOD_EDGE)
	_px(ci, o.x + 5, o.y + 9, 4, 2, C_SHELL_DARK)


## 8x14 노란 산소 탱크
func _draw_tank_icon(ci: CanvasItem, o: Vector2i) -> void:
	_px(ci, o.x + 2, o.y - 1, 4, 3, C_WOOD_EDGE)
	_px(ci, o.x + 3, o.y, 2, 2, C_METAL)
	_px(ci, o.x, o.y + 2, 8, 12, C_WOOD_EDGE)
	_px(ci, o.x + 1, o.y + 3, 6, 10, C_TANK)
	_px(ci, o.x + 2, o.y + 4, 1, 7, C_TANK_LIGHT)
	_px(ci, o.x + 1, o.y + 12, 6, 1, C_TANK_DARK)
	_px(ci, o.x + 6, o.y + 4, 1, 8, C_TANK_DARK)


# ───────────────────────── 미니맵 ─────────────────────────

func _build_minimap() -> void:
	_minimap = Control.new()
	_minimap.size = Vector2(MAP_SIZE, MAP_SIZE)
	_minimap.position = Vector2(_screen_size().x - MARGIN - MAP_SIZE, MARGIN)
	_minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_minimap.draw.connect(_draw_minimap)
	_root.add_child(_minimap)
	# 칸 중심 좌표의 바이옴 대표 물색 = 월드 배경과 같은 색
	for gy in GRID:
		for gx in GRID:
			var b := OceanWorld.get_biome_at(Vector2((gx + 0.5) * CELL.x, (gy + 0.5) * CELL.y))
			_map_colors.append(b.color)


func _draw_minimap() -> void:
	# 갈색 목재 테두리 (바깥 외곽선 1 + 나무 3 + 안쪽 외곽선 1)
	_draw_wood_panel(_minimap, Rect2i(0, 0, MAP_SIZE, MAP_SIZE))
	var inner := MAP_BORDER
	var area := MAP_CELL * GRID
	_px(_minimap, inner - 1, inner - 1, area + 2, area + 2, C_WOOD_EDGE)

	# 5x5 칸 — 바이옴 대표 색
	for gy in GRID:
		for gx in GRID:
			var c := _map_colors[gy * GRID + gx]
			if (gx + gy) % 2 == 1:
				c = c.darkened(0.08)      # 칸 구분용 체크 무늬
			_px(_minimap, inner + gx * MAP_CELL, inner + gy * MAP_CELL, MAP_CELL, MAP_CELL, c)
	# 하늘 띠 (Y 0~140)
	var sky_h := int(roundf(140.0 / WORLD_SIZE.y * area))
	_px(_minimap, inner, inner, area, sky_h, Color("d6f2ff"))
	# 심해의 야광 점
	for p in [Vector2i(7, 70), Vector2i(23, 75), Vector2i(41, 69), Vector2i(58, 76), Vector2i(72, 71)]:
		_px(_minimap, inner + p.x, inner + p.y, 1, 1, Color("7df9ff"))

	if _diver == null:
		return
	# 다이버 위치 — 깜빡이는 빨간 픽셀 점 (외곽선 포함 4x4)
	if fmod(_time, 0.7) < 0.45:
		var pos := _diver.global_position
		var mx := inner + int(clampf(pos.x / WORLD_SIZE.x, 0.0, 1.0) * (area - 1))
		var my := inner + int(clampf(pos.y / WORLD_SIZE.y, 0.0, 1.0) * (area - 1))
		_px(_minimap, mx - 2, my - 2, 4, 4, Color("3a0a0a"))
		_px(_minimap, mx - 1, my - 1, 2, 2, Color("ff2e2e"))


# ───────────────────────── 방향 버튼 ─────────────────────────

func _build_arrows() -> void:
	var s := _screen_size()
	var half := ARROW_SIZE * 0.5
	var specs := [
		[Vector2.UP, Vector2(roundf(s.x * 0.5 - half), 6)],
		[Vector2.DOWN, Vector2(roundf(s.x * 0.5 - half), s.y - 6 - ARROW_SIZE)],
		[Vector2.LEFT, Vector2(6, roundf(s.y * 0.5 - half))],
		[Vector2.RIGHT, Vector2(s.x - 6 - ARROW_SIZE, roundf(s.y * 0.5 - half))],
	]
	for spec in specs:
		var d: Vector2 = spec[0]
		var btn := TextureButton.new()
		btn.texture_normal = _make_bubble_texture(d, false)
		btn.texture_pressed = _make_bubble_texture(d, true)
		btn.position = spec[1]
		btn.size = Vector2(ARROW_SIZE, ARROW_SIZE)
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.focus_mode = Control.FOCUS_NONE
		_root.add_child(btn)
		_arrows.append(btn)
		_arrow_dirs.append(d)


## 반투명 물방울 원 + 방향 화살표 텍스처
func _make_bubble_texture(dir: Vector2, pressed: bool) -> ImageTexture:
	var n := ARROW_SIZE
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := (n - 1) * 0.5
	var r := n * 0.5 - 1.0
	var fill := Color(0.72, 0.92, 1.0, 0.55 if pressed else 0.30)
	var rim := Color(0.92, 0.99, 1.0, 0.9)
	for y in n:
		for x in n:
			var d := Vector2(x - c, y - c).length()
			if d <= r - 1.5:
				img.set_pixel(x, y, fill)
			elif d <= r + 0.2:
				img.set_pixel(x, y, rim)
	# 왼쪽 위 반사광 호
	for deg in range(200, 256, 7):
		var p := Vector2(c, c) + Vector2.from_angle(deg_to_rad(deg)) * (r - 5.0)
		img.set_pixel(int(p.x), int(p.y), Color(1, 1, 1, 0.9))

	# 위쪽 화살표를 그린 뒤 방향에 맞게 돌린다
	var arrow := Image.create(n, n, false, Image.FORMAT_RGBA8)
	arrow.fill(Color(0, 0, 0, 0))
	var col := C_TANK if pressed else Color.WHITE
	for i in 12:
		var hw := int(i * 0.7)
		var cx := n >> 1
		arrow.fill_rect(Rect2i(cx - hw - 1, 13 + i, hw * 2 + 2, 1), col)
	_outline(arrow, Color(0.06, 0.2, 0.36, 0.9))
	if dir == Vector2.RIGHT:
		arrow.rotate_90(CLOCKWISE)
	elif dir == Vector2.LEFT:
		arrow.rotate_90(COUNTERCLOCKWISE)
	elif dir == Vector2.DOWN:
		arrow.rotate_180()
	img.blend_rect(arrow, Rect2i(0, 0, n, n), Vector2i.ZERO)
	return ImageTexture.create_from_image(img)


func _outline(img: Image, c: Color) -> void:
	var src := img.duplicate() as Image
	for y in img.get_height():
		for x in img.get_width():
			if src.get_pixel(x, y).a > 0.05:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx >= 0 and ny >= 0 and nx < img.get_width() and ny < img.get_height() \
						and src.get_pixel(nx, ny).a > 0.05:
					img.set_pixel(x, y, c)
					break


# ───────────────────────── 헬퍼 ─────────────────────────

func _px(ci: CanvasItem, x: int, y: int, w: int, h: int, c: Color) -> void:
	ci.draw_rect(Rect2(x, y, w, h), c)


func _screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size
