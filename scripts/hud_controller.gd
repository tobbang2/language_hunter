extends CanvasLayer
## 탐험 HUD
## - 좌측 상단: 현재 바이옴 이름 목재 뱃지 + 장착 탱크 개수 아이콘
## - 우측 상단: 90x90 5x5 목재 미니맵 (깜빡이는 빨간 점 = 다이버 위치)
## - 화면 4면 가장자리: 반투명 물방울 방향 버튼 (누르고 있는 동안 연속 유영)
## - 미니맵 아래: [보트 복귀] 버튼
## - 우측 하단: 방금 쓴 자동 도구(버블 작살 / 무지개 뜰채) 뱃지
## - 출항 전 해상 캠프 오버레이: 싱글/더블 탱크 카드 + [잠수 시작!] (시작 시·보트 복귀 시 표시)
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
# 캠프 카드·버튼
const C_CARD := Color("f3e2bd")
const C_CARD_ON := Color("fff6dc")
const C_CARD_SHADE := Color("d9c08e")
const C_HILITE := Color("fff27a")
const C_TEXT_DARK := Color("4a2a12")
const C_GREEN := Color("3fae49")
const C_GREEN_LIGHT := Color("7bd67a")
const C_GREEN_DARK := Color("23762c")
const C_GREEN_EDGE := Color("123d17")

const BADGE_H := 30
const MAP_SIZE := 90
const MAP_BORDER := 5
const MAP_CELL := 16                     # (90 - 5*2) / 5
const ARROW_SIZE := 40
# Galmuri11 도트 폰트는 12px 격자라 12·24px 에서만 또렷하다
const FONT_S := 12
const FONT_L := 24
const RETURN_SIZE := Vector2(90, 30)
const TOOL_SIZE := Vector2(120, 32)
const TOOL_NAMES := {"harpoon": "버블 작살", "net": "무지개 뜰채"}
const PANEL_SIZE := Vector2(440, 300)
const CARD_SIZE := Vector2(170, 150)
const START_SIZE := Vector2(220, 48)
const CARD_INFO := [
	# [탱크 수, 이름, 설명]
	[1, "싱글 탱크", "1단어 짧은 탐험"],
	[2, "더블 탱크", "3단어 긴 탐험"],
]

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
var _return_btn: Button
var _camp: Control                      # 해상 캠프 오버레이 (패널 + 카드 + 시작 버튼)
var _camp_panel: Control
var _cards: Array[Button] = []
var _start_btn: Button
var _tool_badge: Control                # 우측 하단 도구 뱃지
var _tool_label: Label
var _tool_icons := {}                   # "harpoon"/"net" → ImageTexture
var _tool_kind := ""                    # 마지막으로 쓴 도구 ("" = 아직 없음)
var _tool_pop: Tween
var _diving_ui := false                 # true = 수중 HUD(미니맵·화살표·복귀 버튼) 표시 중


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
	_build_return_button()
	_build_tool_badge()
	_build_camp()
	if _diver:
		_diver.tool_used.connect(_on_tool_used)
	_set_diving_ui(false)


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
		for card in _cards:
			card.queue_redraw()

	if not _diving_ui:
		return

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
	_badge_label.add_theme_font_size_override("font_size", FONT_S)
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


## 8x14 노란 산소 탱크 (sc = 도트 확대 배율)
func _draw_tank_icon(ci: CanvasItem, o: Vector2i, sc: int = 1) -> void:
	for r in [[2, -1, 4, 3, C_WOOD_EDGE], [3, 0, 2, 2, C_METAL], [0, 2, 8, 12, C_WOOD_EDGE],
			[1, 3, 6, 10, C_TANK], [2, 4, 1, 7, C_TANK_LIGHT], [1, 12, 6, 1, C_TANK_DARK],
			[6, 4, 1, 8, C_TANK_DARK]]:
		_px(ci, o.x + r[0] * sc, o.y + r[1] * sc, r[2] * sc, r[3] * sc, r[4])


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


# ───────────────────────── 보트 복귀 버튼 ─────────────────────────

func _build_return_button() -> void:
	_return_btn = _make_button(RETURN_SIZE)
	_return_btn.position = Vector2(_screen_size().x - MARGIN - MAP_SIZE, MARGIN + MAP_SIZE + 6)
	_return_btn.draw.connect(_draw_return_button)
	_return_btn.pressed.connect(_on_return_pressed)
	var lb := _make_label("보트 복귀", FONT_S, Color("fff3d6"), C_WOOD_EDGE, 4)
	lb.size = RETURN_SIZE
	_return_btn.add_child(lb)
	_root.add_child(_return_btn)


func _draw_return_button() -> void:
	var r := Rect2i(Vector2i.ZERO, Vector2i(RETURN_SIZE))
	_draw_wood_panel(_return_btn, r)
	if _return_btn.get_draw_mode() == BaseButton.DRAW_PRESSED:
		_px(_return_btn, 1, 1, r.size.x - 2, r.size.y - 2, Color(0, 0, 0, 0.25))


func _on_return_pressed() -> void:
	if _diver == null:
		return
	_diver.reset_lighting()      # 심해 어둠 → 낮 시간 밝기
	_diver.return_to_boat()
	_set_diving_ui(false)


# ───────────────────────── 도구 뱃지 ─────────────────────────

func _build_tool_badge() -> void:
	var f := PixelArtFactory.new()
	_tool_icons = {"harpoon": f.create_harpoon_texture(), "net": f.create_net_texture()}
	var s := _screen_size()
	_tool_badge = Control.new()
	_tool_badge.size = TOOL_SIZE
	_tool_badge.pivot_offset = TOOL_SIZE * 0.5
	_tool_badge.position = Vector2(s.x - MARGIN - TOOL_SIZE.x, s.y - MARGIN - TOOL_SIZE.y)
	_tool_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tool_badge.draw.connect(_draw_tool_badge)
	_tool_label = _make_label("", FONT_S, Color("fff3d6"), C_WOOD_EDGE, 4)
	_tool_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_tool_label.position = Vector2(40, 0)
	_tool_label.size = Vector2(TOOL_SIZE.x - 44, TOOL_SIZE.y)
	_tool_badge.add_child(_tool_label)
	_root.add_child(_tool_badge)


func _draw_tool_badge() -> void:
	_draw_wood_panel(_tool_badge, Rect2i(Vector2i.ZERO, Vector2i(TOOL_SIZE)))
	var tex: Texture2D = _tool_icons.get(_tool_kind)
	if tex:
		var ts := tex.get_size()
		var at := (Vector2(22, TOOL_SIZE.y * 0.5) - ts * 0.5).round()
		_tool_badge.draw_texture(tex, at)


func _on_tool_used(kind: String) -> void:
	_tool_kind = kind
	_tool_label.text = TOOL_NAMES.get(kind, "")
	_tool_badge.visible = _diving_ui
	_tool_badge.queue_redraw()
	# 바뀔 때마다 살짝 통! 커졌다 돌아온다
	if _tool_pop:
		_tool_pop.kill()
	_tool_badge.scale = Vector2(1.15, 1.15)
	_tool_pop = create_tween()
	_tool_pop.tween_property(_tool_badge, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ───────────────────────── 해상 캠프 오버레이 ─────────────────────────

func _build_camp() -> void:
	var s := _screen_size()
	_camp = Control.new()
	_camp.set_anchors_preset(Control.PRESET_FULL_RECT)
	_camp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_camp)

	# 화면 아래쪽 중앙 목재 패널 (위쪽의 보트·다이버가 가려지지 않게)
	_camp_panel = Control.new()
	_camp_panel.size = PANEL_SIZE
	_camp_panel.position = Vector2(roundf((s.x - PANEL_SIZE.x) * 0.5), s.y - PANEL_SIZE.y - 14)
	_camp_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_camp_panel.draw.connect(_draw_camp_panel)
	_camp.add_child(_camp_panel)

	var title := _make_label("어떤 탐험을 떠날까요?", FONT_L, Color("fff3d6"), C_WOOD_EDGE, 5)
	title.position = Vector2(0, 10)
	title.size = Vector2(PANEL_SIZE.x, 30)
	_camp_panel.add_child(title)

	# 탱크 선택 카드 2장
	for i in CARD_INFO.size():
		var info: Array = CARD_INFO[i]
		var n: int = info[0]
		var card := _make_button(CARD_SIZE)
		card.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS   # 닿는 즉시 반응
		card.position = Vector2(40 + i * (CARD_SIZE.x + 20), 46)
		card.draw.connect(_draw_card.bind(card, n))
		card.pressed.connect(_on_card_pressed.bind(n))
		var name_lb := _make_label(info[1], FONT_L, C_TEXT_DARK, Color(1, 1, 1, 0.6), 3)
		name_lb.position = Vector2(0, 78)
		name_lb.size = Vector2(CARD_SIZE.x, 30)
		card.add_child(name_lb)
		var sub_lb := _make_label(info[2], FONT_S, Color("7a4a22"), Color(1, 1, 1, 0), 0)
		sub_lb.position = Vector2(0, 114)
		sub_lb.size = Vector2(CARD_SIZE.x, 20)
		card.add_child(sub_lb)
		_camp_panel.add_child(card)
		_cards.append(card)

	# 잠수 시작 버튼
	_start_btn = _make_button(START_SIZE)
	_start_btn.position = Vector2(roundf((PANEL_SIZE.x - START_SIZE.x) * 0.5),
			PANEL_SIZE.y - START_SIZE.y - 16)
	_start_btn.draw.connect(_draw_start_button)
	_start_btn.pressed.connect(_on_start_pressed)
	var go_lb := _make_label("잠수 시작!", FONT_L, Color.WHITE, C_GREEN_EDGE, 5)
	go_lb.size = START_SIZE
	_start_btn.add_child(go_lb)
	_camp_panel.add_child(_start_btn)


func _draw_camp_panel() -> void:
	_draw_wood_panel(_camp_panel, Rect2i(Vector2i.ZERO, Vector2i(PANEL_SIZE)))
	# 제목 아래 가로 판자 이음새
	_px(_camp_panel, 8, 40, int(PANEL_SIZE.x) - 16, 1, C_WOOD_GRAIN)
	_px(_camp_panel, 8, 41, int(PANEL_SIZE.x) - 16, 1, C_WOOD_LIGHT)


func _draw_card(card: Button, n: int) -> void:
	var selected := _diver != null and _diver.tank_count == n
	var pressed := card.get_draw_mode() == BaseButton.DRAW_PRESSED
	var w := int(CARD_SIZE.x)
	var h := int(CARD_SIZE.y)
	var dy := 2 if pressed else 0
	# 선택 강조: 밝은 노란 테두리 3px
	if selected:
		_px(card, -3, -3 + dy, w + 6, h + 6, C_HILITE)
	_px(card, 0, dy, w, h, C_WOOD_EDGE)
	_px(card, 1, 1 + dy, w - 2, h - 2, C_CARD_ON if selected else C_CARD)
	_px(card, 1, h - 4 + dy, w - 2, 3, C_CARD_SHADE)
	if not selected:
		_px(card, 1, 1 + dy, w - 2, h - 2, Color(0.2, 0.1, 0.0, 0.12))   # 선택 안 된 카드는 살짝 어둡게
	# 노란 산소통 그림 (3배 확대)
	var sc := 3
	var tank_w := 8 * sc
	var gap := 10
	var total := n * tank_w + (n - 1) * gap
	var x0 := (w - total) >> 1
	for i in n:
		_draw_tank_icon(card, Vector2i(x0 + i * (tank_w + gap), 22 + dy), sc)


func _draw_start_button() -> void:
	var pressed := _start_btn.get_draw_mode() == BaseButton.DRAW_PRESSED
	var w := int(START_SIZE.x)
	var h := int(START_SIZE.y)
	_px(_start_btn, 0, 0, w, h, C_GREEN_EDGE)
	if pressed:
		_px(_start_btn, 1, 1, w - 2, h - 2, C_GREEN_DARK)
		_px(_start_btn, 1, 3, w - 2, h - 4, C_GREEN)
	else:
		_px(_start_btn, 1, 1, w - 2, h - 2, C_GREEN)
		_px(_start_btn, 1, 1, w - 2, 3, C_GREEN_LIGHT)
		_px(_start_btn, 1, h - 5, w - 2, 4, C_GREEN_DARK)


func _on_card_pressed(n: int) -> void:
	if _diver == null:
		return
	_diver.set_tank_count(n)    # 등 뒤 산소통 즉시 교체 → 뱃지 탱크 표시는 _process 에서 갱신
	for card in _cards:
		card.queue_redraw()


func _on_start_pressed() -> void:
	if _diver == null:
		return
	_set_diving_ui(true)
	_diver.start_dive()


## 수중 HUD(미니맵·화살표·복귀 버튼)와 캠프 오버레이를 서로 바꿔 보여 준다.
func _set_diving_ui(on: bool) -> void:
	_diving_ui = on
	_minimap.visible = on
	_return_btn.visible = on
	_tool_badge.visible = on and _tool_kind != ""
	_camp.visible = not on
	for btn in _arrows:
		btn.modulate.a = 0.0     # 입수가 끝나 can_move() 가 참이 되면 서서히 나타난다
		btn.visible = false
	if _diver and not on:
		_diver.set_swim_direction(Vector2.ZERO)
	for card in _cards:
		card.queue_redraw()


# ───────────────────────── 헬퍼 ─────────────────────────

## 그림은 draw 시그널로 직접 그리는 납작한 버튼 (터치만 받고 포커스는 받지 않는다)
func _make_button(sz: Vector2) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.size = sz
	return b


func _make_label(text: String, font_size: int, color: Color, outline: Color, outline_size: int) -> Label:
	var lb := Label.new()
	lb.text = text
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lb.add_theme_font_size_override("font_size", font_size)
	lb.add_theme_color_override("font_color", color)
	if outline_size > 0:
		lb.add_theme_color_override("font_outline_color", outline)
		lb.add_theme_constant_override("outline_size", outline_size)
	return lb


func _px(ci: CanvasItem, x: int, y: int, w: int, h: int, c: Color) -> void:
	ci.draw_rect(Rect2(x, y, w, h), c)


func _screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size
