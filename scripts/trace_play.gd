class_name TracePlay
extends Control
## 따라 쓰기: 배운 단어를 한 글자씩 획순대로 손가락으로 따라 그린다.
## 벗어나거나 손을 떼도 벌점 없이 그 자리에서 이어 쓴다. 움직이는 점이 지금 쓸 획과 방향을 보여 준다.

const WORDS := 3
const PAD := 232.0                       # 쓰기 판 한 변
const TOLERANCE := 0.12                  # 획에서 이만큼 벗어나도 따라간다 (판 크기 비율)
const GRAB := 0.17                       # 이만큼 가까이 대면 이어 쓰기 시작
const LOOK := 9                          # 한 번에 앞서 볼 점 수 (겹치는 획을 건너뛰지 않게)
const DEMO_SPEED := 0.45                 # 안내 점 빠르기 (판 크기/초)
const C_GUIDE := Color("d9c9a3")
const C_NOW := Color("f0b84a")
const C_INK := Color("2f7fd0")

var play: LearningPlay
var hud: Node
var _pad: Control
var _side: Button
var _end: Label
var _again: Button
var _words: Array[String] = []
var _word := 0
var _letter := 0                         # 단어 안의 몇 번째 글자
var _strokes: Array[PackedVector2Array] = []
var _stroke := 0
var _at := 0                             # 지금 획에서 따라온 점
var _held := false                       # 손가락이 판에 있다
var _follow := false                     # 획을 따라가는 중
var _last := Vector2.ZERO
var _demo := 0.0
var _busy := false                       # 글자를 다 써서 읽어 주는 중
var _done := false


func setup(owner_play: LearningPlay) -> void:
	play = owner_play
	hud = play.hud
	size = play.size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	draw.connect(func() -> void: play.draw_dots(self, _words.size(), _word, _done))
	play.make_back(self)
	_side = hud._make_button(Vector2(size.x - PAD - 40, 196))
	_side.name = "TraceWord"
	_side.position = Vector2(12, 44)
	_side.draw.connect(_draw_side)
	_side.pressed.connect(func() -> void:
		if not _busy:
			VoiceManager.cancel_group(LearningPlay.VOICE_GROUP)
			play._speak(_shown()))
	add_child(_side)
	_pad = Control.new()
	_pad.name = "TracePad"
	_pad.position = Vector2(size.x - PAD - 14, 40)
	_pad.size = Vector2(PAD, PAD)
	_pad.mouse_filter = Control.MOUSE_FILTER_STOP
	_pad.gui_input.connect(_on_pad)
	_pad.draw.connect(_draw_pad)
	add_child(_pad)
	var end := play.make_end(self)
	_end = end[0]
	_again = end[1]
	_again.pressed.connect(open)


## 쓸 수 있는 배운 단어 (짧은 단어만)
static func can_write(word: String, lang: String) -> bool:
	var t := WordDatabase.english_for(word) if lang == "en" else word
	if t == "" or t.length() > (5 if lang == "en" else 3):
		return false
	for c in t:
		if LetterStrokes.UPPER.has(c.to_upper()) != (lang == "en") or (lang == "ko" and WordDatabase.split_syllable(c).is_empty()):
			return false
	return true


func open() -> void:
	_words = play._pick_words(play._pool("write"), WORDS)
	_word = 0
	_letter = 0
	_done = false
	visible = true
	play._speak(_shown(), 0.2)
	_load_letter()


func close() -> void:
	visible = false
	_held = false
	_follow = false


func _shown() -> String:
	return play._shown(_words[_word])


func _text() -> String:
	return _shown().to_upper()


func _load_letter() -> void:
	_strokes = LetterStrokes.strokes(_text()[_letter])
	_stroke = 0
	_busy = false
	_next_stroke()


func _next_stroke() -> void:
	_at = 0
	_demo = 0.0
	_follow = false
	_refresh()


func _refresh() -> void:
	_pad.visible = not _done
	_side.visible = not _done
	_end.visible = _done
	_again.visible = _done
	_pad.queue_redraw()
	_side.queue_redraw()
	queue_redraw()


func _process(delta: float) -> void:
	if not visible or _done or _busy or _follow:
		return
	_demo += delta
	_pad.queue_redraw()


# ───────────────────────── 손가락 ─────────────────────────

## 터치는 Godot 이 마우스 이벤트로도 보내 준다 → 첫 손가락만 따라가므로 손바닥이 닿아도 튀지 않는다.
func _on_pad(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_held = e.pressed
		_follow = false
		_last = e.position / PAD
		if e.pressed:
			_grab(_last)
		_pad.accept_event()
	elif e is InputEventMouseMotion and _held:
		var to: Vector2 = e.position / PAD
		var steps := maxi(1, ceili(_last.distance_to(to) / 0.025))   # 빠르게 그어도 중간을 건너뛰지 않게
		for i in range(1, steps + 1):
			_move(_last.lerp(to, i / float(steps)))
		_last = to
		_pad.accept_event()


func _grab(p: Vector2) -> void:
	if not _busy and not _done and p.distance_to(_strokes[_stroke][_at]) <= GRAB:
		_follow = true
		_move(p)


func _move(p: Vector2) -> void:
	if _busy or _done:
		return
	if not _follow:
		_grab(p)
		return
	var pts := _strokes[_stroke]
	var best := _at
	var near := INF
	for i in range(_at, mini(pts.size(), _at + LOOK + 1)):
		var d := p.distance_to(pts[i])
		if d < near:
			near = d
			best = i
	if near > TOLERANCE * 2.0:
		_follow = false                                  # 멀리 벗어났다 → 돌아오면 이어서
		_demo = 0.0
	elif near <= TOLERANCE and best > _at:
		_at = best
		_pad.queue_redraw()
		if (pts.size() - 1 - _at) <= mini(3, floori(pts.size() * 0.2)):
			_finish_stroke()


func _finish_stroke() -> void:
	_stroke += 1
	if _stroke < _strokes.size():
		hud._sfx_pop.play()
		_next_stroke()
		return
	_busy = true
	_follow = false
	_held = false
	hud._sfx_happy.play()
	hud._pop(_pad)
	var lang := play._lang()
	hud._save.count_play("write", lang)
	play._speak(_text()[_letter], 0.1)
	var last := _letter + 1 >= _text().length()
	if last and _text().length() > 1:
		play._speak(_shown(), 0.25)
	_refresh()
	if not await play.wait_next():
		return
	_letter += 1
	if last:
		_letter = 0
		_word += 1
		if _word >= _words.size():
			_done = true
			play.finish_activity(_end, _again, hud.tr_ui("play.write.end"))
			_refresh()
			return
		play._speak(_shown(), 0.1)
	_load_letter()


# ───────────────────────── 그리기 ─────────────────────────

func _draw_side() -> void:
	if _words.is_empty() or _word >= _words.size():
		return
	var w := int(_side.size.x)
	var h := int(_side.size.y)
	hud._px(_side, 0, 0, w, h, hud.C_WOOD_EDGE)
	hud._px(_side, 2, 2, w - 4, h - 4, hud.C_CARD_ON)
	hud._draw_speaker(_side, Vector2i(w - 34, 10), 1)
	play._draw_word(_side, _words[_word], Rect2((w - 100) * 0.5, 12, 100, 100))
	var t := _text()
	var cell := minf(64.0, (w - 24.0) / t.length())
	var x := (w - cell * t.length()) * 0.5
	for i in t.length():
		var wrote := i < _letter or (i == _letter and _busy)
		if i == _letter:
			hud._px(_side, int(x + i * cell), 122, int(cell) - 4, 62, hud.C_GOLD)
		play._draw_tile(_side, Rect2i(int(x + i * cell) + 2, 124, int(cell) - 8, 58), t[i], int(cell * 0.62), wrote)


func _draw_pad() -> void:
	hud._px(_pad, 0, 0, int(PAD), int(PAD), hud.C_WOOD_EDGE)
	hud._px(_pad, 3, 3, int(PAD) - 6, int(PAD) - 6, Color("fffdf5"))
	for i in range(8, int(PAD) - 8, 12):                 # 공책처럼 가운데 점선
		hud._px(_pad, i, int(PAD * 0.5), 6, 1, Color("e6dcc2"))
		hud._px(_pad, int(PAD * 0.5), i, 1, 6, Color("e6dcc2"))
	if _strokes.is_empty() or _words.is_empty() or _word >= _words.size():
		return
	var wide := LetterStrokes.width(_text()[_letter]) * PAD
	for i in _strokes.size():
		if i >= _stroke:
			_line(_strokes[i], wide, C_NOW.lerp(C_GUIDE, 0.55) if i == _stroke else C_GUIDE)
	for i in _strokes.size():
		if i < _stroke:
			_line(_strokes[i], wide, C_INK)
	if _stroke >= _strokes.size():
		return
	var pts := _strokes[_stroke]
	if _at > 0:
		_line(pts.slice(0, _at + 1), wide, C_INK)
	# 이어 쓸 자리 (번호) + 갈 길을 보여 주는 점
	var spot := pts[_at] * PAD
	if not _follow:
		var left := (pts.size() - 1 - _at) * LetterStrokes.STEP
		var t := fmod(_demo * DEMO_SPEED, left + 0.35)
		var ghost := pts[mini(pts.size() - 1, _at + int(t / LetterStrokes.STEP))] * PAD
		_pad.draw_circle(ghost, wide * 0.55, Color(1, 0.55, 0.2, 0.85))
	_pad.draw_circle(spot, 13.0, hud.C_WOOD_EDGE)
	_pad.draw_circle(spot, 11.0, hud.C_GREEN)
	play._draw_text(_pad, str(_stroke + 1), Rect2(spot - Vector2(13, 13), Vector2(28, 26)), 16, Color.WHITE)


func _line(pts: PackedVector2Array, wide: float, col: Color) -> void:
	var at := PackedVector2Array()
	for p in pts:
		at.append(p * PAD)
	if at.size() >= 2:
		_pad.draw_polyline(at, col, wide)
	for p in at:                                         # 끝과 꺾인 곳을 둥글게
		_pad.draw_circle(p, wide * 0.5, col)
