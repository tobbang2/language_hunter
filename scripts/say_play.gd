class_name SayPlay
extends Control
## 따라 말하기: 단어를 듣고 → 마이크에 대고 말하고 → 녹음 목소리와 내 목소리를 이어서 듣는다. 점수는 매기지 않는다.
## 녹음은 web/shell.html 의 lhMic 이 페이지 메모리에만 두고, 다음 단어로 가거나 나가면 지운다. 어디에도 보내지 않는다.
## 마이크를 못 쓰면 (웹이 아니거나 허락하지 않음) 듣고 따라 말하기만 한다.

const WORDS := 4
const MAX_MS := 4000
const C_MIC := Color("e2574c")

enum { LISTEN, ASK, RECORD, WORK, COMPARE, READY }     # READY: 한 번 이상 말해 봤다 → [다음]

var play: LearningPlay
var hud: Node
var _mic: JavaScriptObject
var _card: Button
var _mic_btn: Button
var _mine_btn: Button
var _next_btn: Button
var _hint: Label
var _end: Label
var _again: Button
var _words: Array[String] = []
var _word := 0
var _state := LISTEN
var _said := false
var _has_mine := false                   # 들려줄 내 녹음이 있다
var _no_mic := false
var _level := 0.0
var _t := 0.0
var _take := 0                           # 새로 녹음하면 이전 비교 듣기를 버린다
var _done := false


func setup(owner_play: LearningPlay) -> void:
	play = owner_play
	hud = play.hud
	size = play.size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	if OS.has_feature("web"):
		_mic = JavaScriptBridge.get_interface("lhMic")
	draw.connect(func() -> void: play.draw_dots(self, _words.size(), _word, _done))
	play.make_back(self)
	_card = hud._make_button(Vector2(size.x - 24, 122))
	_card.name = "SayWord"
	_card.position = Vector2(12, 42)
	_card.draw.connect(_draw_card)
	_card.pressed.connect(_listen)
	add_child(_card)
	_hint = hud._make_label("", 16, Color("fff3d6"), hud.C_WOOD_EDGE, 4)
	_hint.position = Vector2(12, 166)
	_hint.size = Vector2(size.x - 24, 24)
	add_child(_hint)
	_mic_btn = _button("SayMic", Vector2((size.x - 104) * 0.5, 192), Vector2(104, 84), _on_mic)
	_mine_btn = _button("SayMine", Vector2(34, 200), Vector2(136, 68), _on_mine)
	_next_btn = _button("SayNext", Vector2(size.x - 170, 200), Vector2(136, 68), _on_next)
	var end := play.make_end(self)
	_end = end[0]
	_again = end[1]
	_again.pressed.connect(open)


func _button(node_name: String, pos: Vector2, sz: Vector2, action: Callable) -> Button:
	var b: Button = hud._make_button(sz)
	b.name = node_name
	b.position = pos
	b.draw.connect(_draw_button.bind(b))
	b.pressed.connect(action)
	add_child(b)
	return b


func open() -> void:
	_words = play._pick_words(play._pool("say"), WORDS)
	_word = 0
	_done = false
	_no_mic = _mic == null or not bool(_mic.supported())
	BgmManager.set_quiet(true)                       # 배경음악이 녹음에 섞이지 않게
	visible = true
	_show_word()


func close() -> void:
	if visible:
		BgmManager.set_quiet(false)
	_clear_mic()
	visible = false


func _clear_mic() -> void:
	_take += 1
	_has_mine = false
	if _mic:
		_mic.clear()


func _show_word() -> void:
	_clear_mic()
	_said = false
	_set_state(LISTEN)
	_listen()


func _listen() -> void:
	if _state == ASK or _state == RECORD or _state == WORK or _done:
		return
	_take += 1
	if _mic:
		_stop_mine()
	VoiceManager.cancel_group(LearningPlay.VOICE_GROUP)
	play._speak(play._shown(_words[_word]), 0.15)
	if _state == COMPARE:
		_set_state(READY)
	if _no_mic and not _said:
		_said = true                                     # 마이크 없이는 듣고 따라 말한 뒤 바로 다음으로
		_set_state(READY)


func _stop_mine() -> void:
	if bool(_mic.playing):
		_mic.play(0.0)                                   # 소리 없이 다시 틀어 앞 재생을 끊는다


func _set_state(s: int) -> void:
	_state = s
	_t = 0.0
	var key := "play.say.go"
	match s:
		ASK: key = "play.say.allow"
		RECORD: key = "play.say.now"
		WORK: key = ""
		COMPARE: key = "play.say.compare"
		READY: key = "play.say.good"
	if _no_mic and not _done:
		key = "play.say.nomic"
	_hint.text = hud.tr_ui(key) if key != "" else ""
	_refresh()


func _refresh() -> void:
	_card.visible = not _done
	_hint.visible = not _done
	_mic_btn.visible = not _done and not _no_mic
	_mine_btn.visible = not _done and not _no_mic and _has_mine and (_state == READY or _state == COMPARE)
	_next_btn.visible = not _done and _said and (_state == READY or _state == COMPARE)
	_end.visible = _done
	_again.visible = _done
	for c: CanvasItem in [_card, _mic_btn, _mine_btn, _next_btn, self]:
		c.queue_redraw()


func _process(delta: float) -> void:
	if not visible or _done or _mic == null or _no_mic:
		return
	_t += delta
	if _state == ASK or _state == RECORD or _state == WORK:
		var s := str(_mic.state)
		if s == "recording":
			if _state != RECORD:
				_set_state(RECORD)
			_level = maxf(float(_mic.level), _level - delta * 2.0)
			_mic_btn.queue_redraw()
		elif s == "working" and _state != WORK:
			_set_state(WORK)
		elif s == "ready":
			_on_recorded()
		elif s == "idle":                                # 앱을 나갔다 와서 녹음이 취소됐다
			_set_state(READY if _said else LISTEN)
		elif s == "silent" or s == "error":
			_set_state(READY if _said else LISTEN)
			_hint.text = hud.tr_ui("play.say." + s)
		elif s == "denied":
			_no_mic = true
			_said = true
			_set_state(READY)


func _on_mic() -> void:
	if _done or _mic == null or _state == ASK or _state == WORK:
		return
	if _state == RECORD:
		_mic.stop()                                      # 다시 누르면 바로 끝낸다
		return
	_take += 1
	VoiceManager.cancel_group(LearningPlay.VOICE_GROUP)
	_level = 0.0
	_has_mine = false
	_mic.start(MAX_MS)
	_set_state(ASK)


func _on_recorded() -> void:
	_has_mine = true
	if not _said:
		_said = true
		hud._save.count_play("say", play._lang())
	hud._sfx_pop.play()
	_set_state(COMPARE)
	_take += 1
	var take := _take
	play._speak(play._shown(_words[_word]), 0.35)
	await VoiceManager.wait_idle(6.0)
	await get_tree().create_timer(0.35).timeout
	if take != _take:
		return
	_play_mine()
	await _mine_ended()
	if take == _take:
		hud._sfx_happy.play()
		_set_state(READY)


func _play_mine() -> void:
	_mic.play(clampf(float(GameSettings.get_value("voice_volume")), 0.0, 1.0) * (0.0 if bool(GameSettings.get_value("muted")) else 1.0))


func _mine_ended() -> void:
	var left := MAX_MS / 1000.0 + 1.0
	while left > 0.0 and bool(_mic.playing):
		await get_tree().process_frame
		left -= get_process_delta_time()


func _on_mine() -> void:
	_take += 1
	VoiceManager.cancel_group(LearningPlay.VOICE_GROUP)
	_play_mine()
	_set_state(READY)


func _on_next() -> void:
	_word += 1
	if _word < _words.size():
		hud._sfx_pop.play()
		_show_word()
		return
	_clear_mic()
	VoiceManager.cancel_group(LearningPlay.VOICE_GROUP)
	BgmManager.set_quiet(false)
	_done = true
	play.finish_activity(_end, _again, hud.tr_ui("play.say.end"))
	_refresh()


# ───────────────────────── 그리기 ─────────────────────────

func _draw_card() -> void:
	if _word >= _words.size():
		return
	var w := int(_card.size.x)
	var h := int(_card.size.y)
	hud._px(_card, 0, 0, w, h, hud.C_WOOD_EDGE)
	hud._px(_card, 2, 2, w - 4, h - 4, hud.C_CARD_ON)
	play._draw_word(_card, _words[_word], Rect2(28, 12, 98, 98))
	play._draw_text(_card, play._shown(_words[_word]), Rect2(136, 0, w - 200, h), 56, hud.C_TEXT_DARK)
	hud._draw_speaker(_card, Vector2i(w - 54, 40), 2)


func _draw_button(b: Button) -> void:
	var w := int(b.size.x)
	var h := int(b.size.y)
	var c := Vector2(w * 0.5, h * 0.5)
	if b == _mic_btn:
		var hot := _state == RECORD
		if hot:
			b.draw_circle(c, 40.0 + minf(_level, 0.6) * 24.0, Color(C_MIC, 0.35))
		b.draw_circle(c, 40.0, hud.C_WOOD_EDGE)
		b.draw_circle(c, 37.0, C_MIC if hot or _state <= ASK or _state == READY else hud.C_BTN_GRAY)
		if _state == LISTEN:                             # 누를 차례라고 알려 주는 테두리
			b.draw_arc(c, 40.0, 0.0, TAU, 32, hud.C_GOLD, 4.0)
		var o := Vector2i(c) - Vector2i(12, 20)          # 마이크 24x40
		if hot:
			hud._px(b, o.x + 2, o.y + 10, 20, 20, Color.WHITE)       # 녹음 중: 멈춤 네모
			return
		for r: Rect2i in [Rect2i(7, 0, 10, 22), Rect2i(6, 2, 12, 18), Rect2i(0, 14, 3, 10), Rect2i(21, 14, 3, 10),
				Rect2i(3, 23, 3, 4), Rect2i(18, 23, 3, 4), Rect2i(6, 26, 12, 3), Rect2i(10, 29, 4, 6), Rect2i(5, 35, 14, 3)]:
			hud._px(b, o.x + r.position.x, o.y + r.position.y, r.size.x, r.size.y, Color.WHITE)
		return
	var green := b == _next_btn
	hud._px(b, 0, 0, w, h, hud.C_WOOD_EDGE)
	hud._px(b, 2, 2, w - 4, h - 4, hud.C_GREEN if green else hud.C_BTN_BLUE)
	hud._px(b, 2, h - 7, w - 4, 5, Color(0, 0, 0, 0.18))
	if green:
		play.draw_arrow(b, c, 1.0)
	else:                                                # 내 얼굴 + 소리 물결
		b.draw_circle(c - Vector2(16, 0), 19.0, hud.C_WOOD_EDGE)
		b.draw_circle(c - Vector2(16, 0), 17.0, Color("ffd9b0"))
		hud._px(b, int(c.x) - 23, int(c.y) - 6, 4, 5, hud.C_TEXT_DARK)
		hud._px(b, int(c.x) - 12, int(c.y) - 6, 4, 5, hud.C_TEXT_DARK)
		hud._px(b, int(c.x) - 20, int(c.y) + 5, 8, 5, C_MIC)
		for i in 3:
			hud._px(b, int(c.x) + 12 + i * 8, int(c.y) - 5 - i * 5, 3, 10 + i * 10, Color.WHITE)
