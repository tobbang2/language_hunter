class_name StoryPlay
extends Control
## 그림 이야기: 배운 단어가 나오는 짧은 문장 4~5개를 그림과 함께 읽는다. 끝나면 문장 하나를 다시 듣고 맞는 그림을 고른다.
## 이야기 단어를 StoryDatabase.NEED 개 배우면 그 이야기가 열린다.

const COLS := 4
const CARD := Vector2(128, 76)
const SCENE_H := 168.0
const CHOICES := 3

var play: LearningPlay
var hud: Node
var _shelf: Control
var _cards: Array[Button] = []
var _titles: Array[Label] = []
var _scene: Button
var _line: Button
var _prev: Button
var _next: Button
var _picks: Array[Button] = []
var _ask: Label
var _replay: Button                      # 물음 다시 듣기
var _end: Label
var _again: Button
var _id := ""
var _page := 0
var _t := 0.0
var _asking := false                     # 마지막 물음
var _choices: Array[String] = []
var _answer := ""
var _wrong: Array[int] = []
var _busy := false
var _done := false


func setup(owner_play: LearningPlay) -> void:
	play = owner_play
	hud = play.hud
	size = play.size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	draw.connect(func() -> void:
		if _id != "":
			play.draw_dots(self, StoryDatabase.STORIES[_id].pages.size(), _page, _asking or _done, _done))
	play.make_back(self, _on_back)
	_shelf = Control.new()
	_shelf.size = size
	_shelf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shelf)
	var ids: Array = StoryDatabase.STORIES.keys()
	for i in ids.size():
		var b: Button = hud._make_button(CARD)
		b.name = "Story_" + ids[i]
		b.position = Vector2(12 + (i % COLS) * (CARD.x + 8), 42 + floori(i / float(COLS)) * (CARD.y + 5))
		b.draw.connect(_draw_cover.bind(b, ids[i]))
		b.pressed.connect(_start.bind(ids[i], b))
		var lb: Label = hud._make_label("", 13, hud.C_TEXT_DARK, Color.WHITE, 0)
		lb.position = Vector2(2, CARD.y - 24)
		lb.size = Vector2(CARD.x - 4, 20)
		b.add_child(lb)
		_shelf.add_child(b)
		_cards.append(b)
		_titles.append(lb)
	_scene = hud._make_button(Vector2(size.x - 24, SCENE_H))
	_scene.name = "StoryScene"
	_scene.position = Vector2(12, 40)
	_scene.clip_contents = true
	_scene.draw.connect(_draw_scene)
	_scene.pressed.connect(_say_page)
	add_child(_scene)
	_line = hud._make_button(Vector2(size.x - 164, 64))
	_line.name = "StoryLine"
	_line.position = Vector2(82, 214)
	_line.draw.connect(_draw_line)
	_line.pressed.connect(_say_page)
	add_child(_line)
	_prev = _arrow("StoryPrev", 12.0, -1)
	_next = _arrow("StoryNext", size.x - 74.0, 1)
	_ask = hud._make_label("", 16, Color("fff3d6"), hud.C_WOOD_EDGE, 4)
	_ask.position = Vector2(92, 4)
	_ask.size = Vector2(size.x - 210, 30)
	add_child(_ask)
	_replay = hud._make_button(Vector2(96, 66))
	_replay.name = "StoryReplay"
	_replay.position = Vector2((size.x - 96.0) * 0.5, 44)
	_replay.draw.connect(func() -> void:
		hud._px(_replay, 0, 0, 96, 66, hud.C_WOOD_EDGE)
		hud._px(_replay, 2, 2, 92, 62, hud.C_CARD_ON)
		hud._draw_speaker(_replay, Vector2i(30, 13), 2))
	_replay.pressed.connect(_say_page)
	add_child(_replay)
	for i in CHOICES:
		var b: Button = hud._make_button(Vector2(160, 150))
		b.name = "StoryPick%d" % i
		b.position = Vector2(roundf((size.x - 504.0) * 0.5) + i * 172.0, 124)
		b.draw.connect(_draw_pick.bind(b, i))
		b.pressed.connect(_on_pick.bind(i))
		add_child(b)
		_picks.append(b)
	var end := play.make_end(self)
	_end = end[0]
	_again = end[1]
	_again.pressed.connect(open)


func _arrow(node_name: String, x: float, dir: int) -> Button:
	var b: Button = hud._make_button(Vector2(62, 64))
	b.name = node_name
	b.position = Vector2(x, 214)
	b.draw.connect(func() -> void:
		hud._px(b, 0, 0, 62, 64, hud.C_WOOD_EDGE)
		hud._px(b, 2, 2, 58, 60, hud.C_GREEN if dir > 0 else hud.C_BTN_BLUE)
		hud._px(b, 2, 57, 58, 5, Color(0, 0, 0, 0.18))
		play.draw_arrow(b, Vector2(31, 31), dir))
	b.pressed.connect(_turn.bind(dir))
	add_child(b)
	return b


static func known_words(save: Node, id: String, lang: String) -> int:
	return StoryDatabase.words(id).filter(func(w: String) -> bool: return save.is_learned(w, lang)).size()


static func open_stories(save: Node, lang: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in StoryDatabase.STORIES:
		if known_words(save, id, lang) >= StoryDatabase.NEED:
			out.append(id)
	return out


## 책장
func open() -> void:
	_id = ""
	_asking = false
	_done = false
	visible = true
	var en: bool = play._lang() == "en"
	var ids: Array = StoryDatabase.STORIES.keys()
	for i in ids.size():
		_titles[i].text = str(StoryDatabase.STORIES[ids[i]].title[1 if en else 0])
		_cards[i].queue_redraw()
	_refresh()


func close() -> void:
	visible = false
	_id = ""


func _on_back() -> void:
	if _id == "":
		play.show_home()
	else:
		play.cancel_waits()
		open()


func _start(id: String, card: Button) -> void:
	if known_words(hud._save, id, play._lang()) < StoryDatabase.NEED:
		hud._deny(card)
		return
	hud._sfx_pop.play()
	_id = id
	_page = 0
	_busy = false
	_show_page()


func _word() -> String:
	return StoryDatabase.STORIES[_id].pages[_page][0]


func _show_page() -> void:
	_t = 0.0
	_refresh()
	_say_page()


func _say_page() -> void:
	if _id == "" or _done or _busy:
		return
	VoiceManager.cancel_group(LearningPlay.VOICE_GROUP)
	play._speak(SentenceDatabase.text(_answer if _asking else _word(), play._lang()), 0.2)


func _turn(dir: int) -> void:
	if _page + dir < 0:
		return
	hud._sfx_pop.play()
	if _page + dir < StoryDatabase.STORIES[_id].pages.size():
		_page += dir
		_show_page()
	else:
		_ask_question()


func _ask_question() -> void:
	_asking = true
	_wrong.clear()
	_choices = StoryDatabase.words(_id)
	_choices.shuffle()
	_choices.resize(CHOICES)
	_answer = _choices[randi() % CHOICES]
	_refresh()
	_say_page()


func _on_pick(i: int) -> void:
	if _busy or _done or _wrong.has(i):
		return
	VoiceManager.cancel_group(LearningPlay.VOICE_GROUP)
	if _choices[i] != _answer:
		_wrong.append(i)
		hud._sfx_no.play()
		play._speak(play._shown(_choices[i]), 0.15)          # 고른 것이 무엇인지 → 물음을 한 번 더
		play._speak(SentenceDatabase.text(_answer, play._lang()), 0.4)
		_refresh()
		return
	_busy = true
	hud._sfx_happy.play()
	hud._pop(_picks[i])
	_refresh()
	if not await play.wait_next():
		return
	_busy = false
	_asking = false
	_done = true
	hud._save.finish_story(_id, play._lang())
	play.finish_activity(_end, _again, hud.tr_ui("play.story.end"), hud.tr_ui("play.story.more"))
	_refresh()


func _refresh() -> void:
	var reading := _id != "" and not _asking and not _done
	_shelf.visible = _id == ""
	_scene.visible = reading
	_line.visible = reading
	_prev.visible = reading and _page > 0
	_next.visible = reading
	_ask.text = hud.tr_ui("play.story.pick") if _id == "" else (hud.tr_ui("play.story.ask") if _asking else "")
	_replay.visible = _asking
	for b in _picks:
		b.visible = _asking
		b.queue_redraw()
	_end.visible = _done
	_again.visible = _done
	_scene.queue_redraw()
	_line.queue_redraw()
	queue_redraw()


func _process(delta: float) -> void:
	if visible and _scene.visible:
		_t += delta
		_scene.queue_redraw()


# ───────────────────────── 그리기 ─────────────────────────

func _draw_cover(b: Button, id: String) -> void:
	var lang := play._lang()
	var known := known_words(hud._save, id, lang)
	var on := known >= StoryDatabase.NEED
	var w := int(CARD.x)
	var h := int(CARD.y)
	hud._px(b, 0, 0, w, h, hud.C_WOOD_EDGE)
	hud._px(b, 2, 2, w - 4, h - 4, hud.C_CARD_ON if on else hud.C_CARD_SHADE)
	_backdrop(b, StoryDatabase.STORIES[id].scene, Rect2i(4, 4, w - 8, h - 30), 0.0)
	var words := StoryDatabase.words(id)
	for i in 2:
		play._draw_word(b, words[i + 1], Rect2(w * 0.5 - 46 + i * 48, 5, 42, 42), Color.WHITE if on else Color(0, 0, 0, 0.55))
	if not on:                                           # 아직: 배운 단어 수만큼 켜지는 점
		for i in StoryDatabase.NEED:
			hud._px(b, w - 32 + i * 13, 7, 11, 11, hud.C_WOOD_EDGE)
			hud._px(b, w - 30 + i * 13, 9, 7, 7, hud.C_GOLD if i < known else Color.WHITE)
	elif hud._save.is_story_done(id, lang):
		hud._draw_star(b, Vector2(w - 13, 14), 8.0)


func _draw_scene() -> void:
	if _id == "":
		return
	var story: Dictionary = StoryDatabase.STORIES[_id]
	var w := _scene.size.x
	hud._px(_scene, 0, 0, int(w), int(SCENE_H), hud.C_WOOD_EDGE)
	_backdrop(_scene, story.scene, Rect2i(3, 3, int(w) - 6, int(SCENE_H) - 6), _t)
	# 앞에서 나온 친구들은 작게 남아 이야기를 함께한다
	for i in _page:
		var x := 22.0 + i * 54.0 if i < 2 else w - 70.0 - (i - 2) * 54.0
		play._draw_word(_scene, story.pages[i][0], Rect2(x, SCENE_H - 58 + sin(_t * 2.0 + i) * 2.0, 48, 48))
	var s := 112.0
	var at := Vector2((w - s) * 0.5, 26)
	var size_now := s
	var k := minf(_t / 0.9, 1.0)
	match str(story.pages[_page][1]):
		"bob": at.y += sin(_t * 2.2) * 8.0
		"hop": at.y -= absf(sin(_t * 3.4)) * 20.0 - 8.0
		"slide": at.x = lerpf(30.0, w - s - 30.0, 0.5 - 0.5 * cos(minf(_t * 0.7, PI)))
		"fall": at.y = lerpf(-s, 26.0, ease(k, 0.4)) + sin(_t * 2.0) * 3.0
		"grow": size_now = s * lerpf(0.4, 1.0, ease(k, 0.3))
	at += Vector2(s - size_now, s - size_now) * 0.5
	play._draw_word(_scene, _word(), Rect2(at, Vector2(size_now, size_now)))
	hud._draw_speaker(_scene, Vector2i(int(w) - 34, 12), 1)


func _draw_line() -> void:
	if _id == "":
		return
	var w := int(_line.size.x)
	var h := int(_line.size.y)
	hud._px(_line, 0, 0, w, h, hud.C_WOOD_EDGE)
	hud._px(_line, 2, 2, w - 4, h - 4, hud.C_CARD_ON)
	play.draw_sentence(_line, _word(), Rect2(8, 0, w - 16, h), 30, true)


func _draw_pick(b: Button, i: int) -> void:
	if i >= _choices.size():
		return
	var w := int(b.size.x)
	var h := int(b.size.y)
	var off := _wrong.has(i)
	hud._px(b, 0, 0, w, h, hud.C_WOOD_EDGE)
	hud._px(b, 2, 2, w - 4, h - 4, hud.C_SLOT_DONE if _busy and _choices[i] == _answer else (hud.C_BTN_GRAY if off else hud.C_CARD))
	play._draw_word(b, _choices[i], Rect2((w - 116) * 0.5, (h - 116) * 0.5, 116, 116), Color(1, 1, 1, 0.45) if off else Color.WHITE)


## 배경: 하늘·땅 색과 몇 가지 도트 소품
func _backdrop(ci: CanvasItem, kind: String, r: Rect2i, t: float) -> void:
	var sky: Color = {"sea": Color("5cb8dc"), "forest": Color("bfe8f5"), "rain": Color("9fb4c4"), "night": Color("27305e"),
		"road": Color("bfe3f7"), "room": Color("f6dfb8"), "snow": Color("cfe2f0"), "park": Color("bfe8f5")}[kind]
	var ground: Color = {"sea": Color("e6d3a0"), "forest": Color("6fb35a"), "rain": Color("6d9b62"), "night": Color("3b4a7d"),
		"road": Color("8d949c"), "room": Color("c48a4e"), "snow": Color("ffffff"), "park": Color("8ccf6a")}[kind]
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	var line := y + int(h * 0.78)
	hud._px(ci, x, y, w, h, sky)
	hud._px(ci, x, line, w, y + h - line, ground)
	var u := maxi(1, h / 40)                              # 소품 도트 크기
	match kind:
		"sea":
			for i in 4:
				hud._px(ci, x + w * (i * 2 + 1) / 9, line - u * (5 + i % 3 * 3), u * 2, u * (5 + i % 3 * 3), Color("4f9e6a"))
				var up := int(fmod(t * 14.0 + i * 37.0, h * 0.75))
				hud._px(ci, x + w * (i * 2 + 2) / 9, line - up, u * 2, u * 2, Color(1, 1, 1, 0.55))
		"forest", "park":
			for i in 5 if kind == "forest" else 2:
				var tx := x + w * (i * 2 + 1) / (10 if kind == "forest" else 4) - u * 4
				hud._px(ci, tx + u * 3, line - u * 7, u * 2, u * 8, Color("8a5a30"))
				hud._px(ci, tx, line - u * 17, u * 8, u * 11, Color("4d9a4a"))
				hud._px(ci, tx + u, line - u * 19, u * 6, u * 2, Color("4d9a4a"))
		"rain", "snow":
			for i in 26 if h > 80 else 8:
				var fall := int(fmod(t * (90.0 if kind == "rain" else 22.0) + i * 53.0, h * 0.78))
				hud._px(ci, x + (i * 97) % w, y + fall, u if kind == "rain" else u * 2, u * 3 if kind == "rain" else u * 2, Color(1, 1, 1, 0.75))
		"night":
			for i in 14 if h > 80 else 6:
				hud._px(ci, x + (i * 83 + 17) % w, y + (i * 31 + 5) % int(h * 0.6), u, u, Color("fff3a8", 0.6 + 0.4 * sin(t * 2.0 + i)))
		"road":
			for i in 7:
				hud._px(ci, x + w * i / 7 + u, line + (y + h - line) / 2, w / 12, u, Color("fff3a8"))
			hud._px(ci, x, line - u * 2, w, u * 2, Color("7dbb62"))
		"room":
			hud._px(ci, x + w / 12, y + h / 8, w / 7, h / 3, Color("8a5a30"))
			hud._px(ci, x + w / 12 + u, y + h / 8 + u, w / 7 - u * 2, h / 3 - u * 2, Color("bfe8f5"))
			hud._px(ci, x, line, w, u, Color("9c6533"))
