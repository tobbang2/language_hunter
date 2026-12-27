class_name LearningPlay
extends Control
## 캠프 [놀이] 탭: 탐험에서 만난 단어를 다른 방법으로 다시 만난다. 아래 넷은 3개 중 하나를 누르는 퀴즈.
##   listen   소리 듣고 → 그림 고르기          read   글자 읽고 → 그림 고르기 (고르기 전에는 읽어 주지 않는다)
##   build    한글: ㄱ + ㅏ + ㄴ = 간 / 영어: 단어의 첫소리 글자 고르기
##   sentence 짧은 문장의 빈칸에 들어갈 단어 고르기
##   write 따라 쓰기   say 따라 말하기   story 그림 이야기 → 각각 자기 화면이 있다 (_activities)
## 틀려도 벌점은 없다. 고른 것이 무엇인지 들려주고 다시 고르게 한다.
## 그리기 도구(라벨·버튼·단어 그림)는 HUD 것을 빌려 쓴다.

const ACTIVITIES := ["write", "say", "story"]      # 따로 만든 화면 (TracePlay / SayPlay / StoryPlay)
const MODES := ["write", "say", "story", "listen", "read", "build", "sentence"]
const ROUND := 5
const CHOICES := 3
const CHOICE_SIZE := Vector2(150, 104)
const CHOICE_Y := 168.0
const NEXT_WAIT := 0.7
const VOICE_GROUP := "play"
## 글자 만들기: 소리가 또렷이 다른 받침만 (ㄱㄴㄹㅁㅂㅇ)
const FINALS := [1, 4, 8, 16, 17, 21]
## 영어 첫소리: 글자 이름과 소리가 어긋나는 시작은 뺀다
const EN_ODD_STARTS := ["SH", "CH", "TH", "WH", "PH", "KN", "WR", "CE", "CI", "CY", "GE", "GI", "GY", "GH", "TS", "EY", "X"]
const EN_SHORT_VOWEL := ["APPLE", "ANT", "AXE", "ANCHOR", "EGG", "ELEPHANT", "ELF", "OTTER", "OCTOPUS", "OSTRICH", "UMBRELLA"]
const EN_SAME_SOUND := {"C": "KQS", "K": "CQ", "Q": "CK", "S": "CZ", "Z": "S", "G": "J", "J": "G", "V": "F", "F": "V", "I": "EY", "E": "I", "Y": "I"}

var hud: Node                            # HudController (그리기 도구)
var save: Node
var world: OceanWorld
var recent: Array[String] = []           # 방금 탐험에서 완성한 단어 (먼저 낸다)

var _home: Control
var _game: Control
var _cards := {}                         # mode → {card, title, sub}
var _prompt: Control
var _prompt_label: Label
var _choice_btns: Array[Button] = []
var _backs: Array[Button] = []
var _end_label: Label
var _again: Button
var _activities := {}                    # mode → 화면
var _mode := ""
var _words: Array[String] = []           # 이번 판 문제 단어
var _index := 0
var _first_try := 0                      # 한 번에 맞힌 문제 수
var _missed := false
var _locked := false                     # 정답 뒤 다음 문제로 넘어가는 중
var _done := false
var _choices: Array = []                 # listen/read/sentence: 단어 id, build: 자모 번호 또는 알파벳
var _answer: Variant = null
var _wrong: Array[int] = []
var _syllable := ""                      # build(한글): 만들 글자
var _syl_at := 0
var _jamo: Array[int] = []
var _step := 0
var _gen := 0                            # 나가기·다음 문제 뒤에 늦게 끝난 기다림을 버린다
var _rng := RandomNumberGenerator.new()


func setup(hud_node: Node, save_node: Node, world_node: OceanWorld) -> void:
	hud = hud_node
	save = save_node
	world = world_node
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.randomize()
	_build_home()
	_build_game()
	for a: Array in [["write", TracePlay.new()], ["say", SayPlay.new()], ["story", StoryPlay.new()]]:
		a[1].name = "Activity_" + a[0]
		add_child(a[1])
		a[1].setup(self)
		_activities[a[0]] = a[1]
	show_home()


func _lang() -> String:
	return hud._learning_lang()


# ───────────────────────── 고르기 화면 ─────────────────────────

func _build_home() -> void:
	_home = Control.new()
	_home.size = size
	_home.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_home)
	for i in MODES.size():
		var mode: String = MODES[i]
		var top := i < ACTIVITIES.size()
		var n := ACTIVITIES.size() if top else MODES.size() - ACTIVITIES.size()
		var sz := Vector2(floorf((size.x - 24.0 - (n - 1) * 8.0) / n), 130)
		var card: Button = hud._make_button(sz)
		card.name = "Play_" + mode
		card.position = Vector2(12 + (i if top else i - ACTIVITIES.size()) * (sz.x + 8), 4.0 if top else sz.y + 12.0)
		card.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		card.draw.connect(_draw_mode_card.bind(card, mode))
		card.pressed.connect(start.bind(mode))
		var title: Label = hud._make_label("", 18 if top else 15, hud.C_TEXT_DARK, Color(1, 1, 1, 0.6), 3)
		title.position = Vector2(2, 68)
		title.size = Vector2(sz.x - 4, 24)
		card.add_child(title)
		var sub: Label = hud._make_label("", 12, Color("7a4a22"), Color(1, 1, 1, 0), 0)
		sub.position = Vector2(6, 92)
		sub.size = Vector2(sz.x - 12, 34)
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		card.add_child(sub)
		_home.add_child(card)
		_cards[mode] = {"card": card, "title": title, "sub": sub}


func show_home() -> void:
	_gen += 1
	_mode = ""
	VoiceManager.cancel_group(VOICE_GROUP)
	for a: Control in _activities.values():
		a.close()
	_home.visible = true
	_game.visible = false
	refresh()


## 언어·학습 기록이 바뀌면 카드 문구와 잠금 표시를 다시 맞춘다
func refresh() -> void:
	if _cards.is_empty():
		return
	for mode: String in MODES:
		var key := "play." + mode + (".en" if mode == "build" and _lang() == "en" else "")
		var open := is_open(mode)
		_cards[mode].title.text = hud.tr_ui(key)
		_cards[mode].sub.text = hud.tr_ui(key + ".sub" if open else "play.locked")
		_cards[mode].card.queue_redraw()


## 탐험에서 돌아온 뒤 아직 안 한 퀴즈가 있나 (탭·카드의 표시)
func has_new() -> bool:
	return not recent.is_empty()


func _draw_mode_card(card: Button, mode: String) -> void:
	var w := int(card.size.x)
	var h := int(card.size.y)
	var open := is_open(mode)
	if mode == "listen" and has_new():
		hud._px(card, -2, -2, w + 4, h + 4, hud.C_GOLD)
	hud._px(card, 0, 0, w, h, hud.C_WOOD_EDGE)
	hud._px(card, 2, 2, w - 4, h - 4, hud.C_CARD_ON if open else hud.C_CARD_SHADE)
	var cx := w >> 1
	var en := _lang() == "en"
	match mode:
		"write":
			_draw_tile(card, Rect2i(cx - 30, 8, 58, 56), "", 10)
			for st in LetterStrokes.strokes("S" if en else "가"):
				var pts := PackedVector2Array()
				for p in st:
					pts.append(Vector2(cx - 28, 9) + p * 54.0)
				card.draw_polyline(pts, TracePlay.C_INK, 5.0)
			for i in 9:                                  # 연필
				hud._px(card, cx + 26 + i * 3, 46 - i * 3, 7, 7, Color("f0b84a") if i > 1 else hud.C_TEXT_DARK)
		"say":
			_draw_word(card, "고래", Rect2(cx - 64, 10, 54, 54))
			card.draw_circle(Vector2(cx + 28, 37), 25.0, hud.C_WOOD_EDGE)
			card.draw_circle(Vector2(cx + 28, 37), 23.0, SayPlay.C_MIC)
			for r: Rect2i in [Rect2i(23, 20, 10, 18), Rect2i(16, 32, 3, 8), Rect2i(37, 32, 3, 8), Rect2i(19, 40, 18, 3), Rect2i(26, 43, 4, 7)]:
				hud._px(card, cx + r.position.x, r.position.y, r.size.x, r.size.y, Color.WHITE)
		"story":
			for side in 2:                               # 펼친 책
				hud._px(card, cx - 62 + side * 62, 10, 62, 52, hud.C_WOOD_EDGE)
				hud._px(card, cx - 60 + side * 61, 12, 59, 48, Color.WHITE)
			_draw_word(card, "토끼", Rect2(cx - 52, 15, 42, 42))
			for i in 4:
				hud._px(card, cx + 9, 21 + i * 9, 42 if i < 3 else 26, 3, hud.C_CARD_SHADE)
		"listen":
			hud._draw_speaker(card, Vector2i(cx - 50, 16), 2)
			_draw_word(card, "고래", Rect2(cx, 12, 50, 50))
		"read":
			_draw_tile(card, Rect2i(cx - 56, 16, 54, 42), "WHALE" if en else "고래", 15 if en else 22)
			_draw_word(card, "고래", Rect2(cx + 4, 12, 50, 50))
		"build":
			if en:
				_draw_tile(card, Rect2i(cx - 50, 16, 42, 42), "S", 26)
				_draw_word(card, "해", Rect2(cx, 12, 50, 50))
			else:
				_draw_tile(card, Rect2i(cx - 54, 16, 42, 42), "ㄱ", 26)
				_draw_text(card, "+", Rect2(cx - 12, 16, 24, 42), 20, hud.C_TEXT_DARK)
				_draw_tile(card, Rect2i(cx + 12, 16, 42, 42), "ㅏ", 26)
		"sentence":
			_draw_word(card, "고래", Rect2(cx - 56, 13, 46, 46))
			_draw_tile(card, Rect2i(cx - 8, 20, 62, 32), "BIG!" if en else "커요!", 16)


# ───────────────────────── 문제 화면 ─────────────────────────

func _build_game() -> void:
	_game = Control.new()
	_game.size = size
	_game.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game.draw.connect(_draw_game)
	add_child(_game)
	make_back(_game)
	_prompt = hud._make_button(Vector2(size.x - 24, 120))
	_prompt.name = "PlayPrompt"
	_prompt.position = Vector2(12, 40)
	_prompt.draw.connect(_draw_prompt)
	(_prompt as Button).pressed.connect(_say_prompt)
	_game.add_child(_prompt)
	_prompt_label = hud._make_label("", hud.FONT_S + 1, Color("fff3d6"), hud.C_WOOD_EDGE, 3)
	_prompt_label.position = Vector2(92, 4)
	_prompt_label.size = Vector2(size.x - 210, 30)
	_game.add_child(_prompt_label)
	for i in CHOICES:
		var b: Button = hud._make_button(CHOICE_SIZE)
		b.name = "Choice%d" % i
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		b.position = Vector2(_choice_x(i), CHOICE_Y)
		b.draw.connect(_draw_choice.bind(b, i))
		b.pressed.connect(_on_choice.bind(i))
		_game.add_child(b)
		_choice_btns.append(b)
	var end := make_end(_game)
	_end_label = end[0]
	_again = end[1]
	_again.pressed.connect(func() -> void: start(_mode))


# ── 놀이 화면들이 함께 쓰는 조각 ──

## [그만하기]
func make_back(parent: Control, action: Callable = show_home) -> void:
	var back: Button = hud._shop_button(Vector2(12, 2), Vector2(76, 34))
	back.name = "PlayBack"
	back.pressed.connect(action)
	parent.add_child(back)
	_backs.append(back)


## 끝 화면의 [칭찬 글, 다시 버튼]
func make_end(parent: Control) -> Array:
	var lb: Label = hud._make_label("", 24, Color("fff27a"), hud.C_WOOD_EDGE, 5)
	lb.position = Vector2(12, 120)
	lb.size = Vector2(size.x - 24, 70)
	parent.add_child(lb)
	var b: Button = hud._shop_button(Vector2(roundf(size.x * 0.5) - 80, 206), Vector2(160, 48))
	b.name = "PlayAgain"
	parent.add_child(b)
	return [lb, b]


## 한 판을 마쳤다: 칭찬 + 보상
func finish_activity(lb: Label, again: Button, text: String, again_text: String = "") -> void:
	recent.clear()
	var got: int = save.claim_play_reward(hud._theme_id())
	lb.text = text
	if got > 0:
		lb.text += "\n" + hud.tr_ui("play.reward") % [hud._cur_name(), got]
	hud._set_shop_button(again, again_text if again_text != "" else hud.tr_ui("play.again"), "green", false)
	hud._sfx_fanfare.play()
	hud._refresh_dex()
	hud._redraw_tabs()


## 진행 점 (오른쪽 위) + 끝 화면 별
func draw_dots(ci: Control, count: int, at: int, done: bool, show_stars: bool = true) -> void:
	for i in count:
		var c: Color = hud.C_GOLD if i < at or done else (hud.C_CARD_ON if i == at else hud.C_WOOD_GRAIN)
		hud._px(ci, int(size.x) - 14 - (count - i) * 20, 12, 14, 14, hud.C_WOOD_EDGE)
		hud._px(ci, int(size.x) - 12 - (count - i) * 20, 14, 10, 10, c)
	if done and show_stars:
		for i in 3:
			hud._draw_star(ci, Vector2(size.x * 0.5 + (i - 1) * 70.0, 78.0 if i != 1 else 68.0), 26.0)


func draw_arrow(ci: CanvasItem, c: Vector2, dir: float) -> void:
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-10 * dir, -16), c + Vector2(14 * dir, 0), c + Vector2(-10 * dir, 16)]), Color.WHITE)


## 발음이 끝나고 잠깐 쉰 뒤 true. 그 사이 화면을 나갔으면 false.
func wait_next() -> bool:
	var gen := _gen
	await VoiceManager.wait_idle(6.0)
	await get_tree().create_timer(NEXT_WAIT).timeout
	return gen == _gen


func cancel_waits() -> void:
	_gen += 1
	VoiceManager.cancel_group(VOICE_GROUP)


func is_open(mode: String) -> bool:
	return not StoryPlay.open_stories(save, _lang()).is_empty() if mode == "story" else not _pool(mode).is_empty()


func _choice_x(i: int) -> float:
	return roundf((size.x - CHOICE_SIZE.x * CHOICES - 24.0) * 0.5 + i * (CHOICE_SIZE.x + 12.0))


func start(mode: String) -> void:
	if not is_open(mode):
		hud._deny(_cards[mode].card)
		return
	for back in _backs:
		hud._set_shop_button(back, hud.tr_ui("play.back"), "blue", false)
	_gen += 1
	_mode = mode
	if _activities.has(mode):
		_home.visible = false
		hud._sfx_pop.play()
		_activities[mode].open()
		return
	var pool := _pool(mode)
	_words = _pick_words(pool)
	_index = 0
	_first_try = 0
	_done = false
	_home.visible = false
	_game.visible = true
	hud._sfx_pop.play()
	_show_question()


## 이 놀이에 낼 수 있는 배운 단어
func _pool(mode: String) -> Array[String]:
	var out: Array[String] = []
	if save == null:
		return out
	for w: String in save.learned_words(_lang()):
		if mode == "write" and not TracePlay.can_write(w, _lang()):
			continue
		if mode == "sentence" and not SentenceDatabase.has(w):
			continue
		if mode == "build" and (not first_sound_ok(w) if _lang() == "en" else build_spots(w).is_empty()):
			continue
		out.append(w)
	return out


## 방금 탐험한 단어 → 복습 날이 된 단어 → 나머지 순서로 최대 count 개
func _pick_words(pool: Array[String], count: int = ROUND) -> Array[String]:
	var lang := _lang()
	pool.shuffle()
	var rank := func(w: String) -> int: return 0 if recent.has(w) else (1 if save.is_due(w, lang) else 2)
	var out: Array[String] = []
	for r in 3:
		for w in pool:
			if out.size() < count and rank.call(w) == r:
				out.append(w)
	out.shuffle()
	return out


## 단어에서 글자 만들기로 낼 수 있는 글자 자리 (받침이 없거나 FINALS 인 글자)
static func build_spots(word: String) -> Array[int]:
	var out: Array[int] = []
	for i in word.length():
		var j := WordDatabase.split_syllable(word[i])
		if not j.is_empty() and (j[2] == 0 or FINALS.has(j[2])):
			out.append(i)
	return out


static func first_sound_ok(word: String) -> bool:
	var en := WordDatabase.english_for(word).to_upper()
	if en == "":
		return false
	if "AEIOU".contains(en[0]):
		return EN_SHORT_VOWEL.has(en)
	return not EN_ODD_STARTS.any(func(p: String) -> bool: return en.begins_with(p))


func _show_question() -> void:
	_gen += 1
	_missed = false
	_locked = false
	_step = 0
	var word := _words[_index]
	if _mode == "build" and _lang() == "ko":
		var spots := build_spots(word)
		_syl_at = spots[_rng.randi() % spots.size()]
		_syllable = word[_syl_at]
		_jamo = WordDatabase.split_syllable(_syllable)
	_make_choices()
	_prompt_label.text = hud.tr_ui("play." + _mode + (".en" if _mode == "build" and _lang() == "en" else "") + ".ask")
	_refresh_game()
	_say_prompt()


func _make_choices() -> void:
	var word := _words[_index]
	_wrong.clear()
	if _mode != "build":
		_answer = word
		_choices = [word] + _other_words(word)
	elif _lang() == "en":
		_answer = WordDatabase.english_for(word).to_upper()[0]
		var same: String = EN_SAME_SOUND.get(_answer, "")
		var letters := Array("BCDFGHKLMNPRSTVW".split(""))
		letters = letters.filter(func(c: String) -> bool: return c != _answer and not same.contains(c))
		letters.shuffle()
		_choices = [_answer] + letters.slice(0, CHOICES - 1)
	else:
		_answer = _jamo[_step]
		var from: Array = [WordDatabase.BASE_ONSETS, WordDatabase.BASE_VOWELS, FINALS][_step]
		var others := from.filter(func(v: int) -> bool: return v != _answer)
		others.shuffle()
		_choices = [_answer] + others.slice(0, CHOICES - 1)
	_choices.shuffle()


## 헷갈리지 않는 보기 두 개: 그림 갈래가 서로 다른 단어로. 배운 단어를 먼저 쓴다.
func _other_words(word: String) -> Array:
	var lang := _lang()
	var known: Array = save.learned_words(lang)
	known.shuffle()
	var more: Array = WordDatabase.get_words(0, "", lang).map(func(w: Dictionary) -> String: return w.word)
	more.shuffle()
	var cats: Array[String] = [WordDatabase.category_of(word)]
	# 한글은 같은 글자 수의 보기로 (글자 수만 세어 맞히지 않게)
	var out: Array = []
	for same_len in [true, false]:
		for w: String in known + more:
			if out.size() >= CHOICES - 1:
				return out
			var cat := WordDatabase.category_of(w)
			if cats.has(cat) or (same_len and w.length() != word.length()):
				continue
			if WordDatabase.english_for(w).length() > 9 and lang == "en":
				continue
			cats.append(cat)
			out.append(w)
	return out


func _shown(word: String) -> String:
	return WordDatabase.english_for(word) if _lang() == "en" else word


func _speak(text: String, delay: float = 0.0) -> void:
	VoiceManager.speak(text, _lang(), {"group": VOICE_GROUP, "delay": delay})


## 문제 듣기 (문제판을 누르면 다시). read 는 읽기 놀이라 답을 고르기 전에는 읽어 주지 않는다.
func _say_prompt() -> void:
	if _mode == "" or _done or _locked:
		return
	VoiceManager.cancel_group(VOICE_GROUP)
	var word := _words[_index]
	match _mode:
		"listen":
			_speak(_shown(word), 0.2)
		"build":
			_speak(_shown(word), 0.2)
			if _lang() == "ko" and word.length() > 1:
				_speak(_syllable, 0.25)
		"sentence":
			_speak(SentenceDatabase.text(word, _lang()), 0.2)
		"read":
			if not _missed:
				hud._pop(_prompt)
			else:
				_speak(_shown(word), 0.1)      # 한 번 틀린 뒤에는 소리로 도와준다


func _on_choice(i: int) -> void:
	if _locked or _done or _wrong.has(i) or i >= _choices.size():
		return
	VoiceManager.cancel_group(VOICE_GROUP)
	if _choices[i] == _answer:
		_on_right(i)
	else:
		_on_wrong(i)


func _on_wrong(i: int) -> void:
	_missed = true
	_wrong.append(i)
	hud._sfx_no.play()
	var pick: Variant = _choices[i]
	if _mode != "build":
		_speak(_shown(pick), 0.15)                     # 고른 것이 무엇인지 들려준다
	elif _lang() == "en":
		save.record_confusion(_answer, pick, "en")
		_speak(pick, 0.15)
	else:                                              # 그 자모로 만들면 어떤 소리가 나는지 → 정답 소리와 비교
		var j := _jamo.duplicate()
		j[_step] = pick
		var made := WordDatabase.join_syllable(j[0], j[1], j[2])
		save.record_confusion(_syllable, made, "ko")
		_speak(made, 0.15)
		_speak(_syllable, 0.35)
	_refresh_game()


func _on_right(i: int) -> void:
	hud._sfx_happy.play()
	hud._pop(_choice_btns[i])
	var word := _words[_index]
	if _mode == "build" and _lang() == "ko":
		_step += 1
		if _step < 2 or (_step == 2 and _jamo[2] > 0):
			if _step == 2:
				_speak(WordDatabase.join_syllable(_jamo[0], _jamo[1]), 0.1)
				_speak(_syllable, 0.35)
			else:
				_speak(_syllable, 0.1)
			_make_choices()
			_refresh_game()
			return
	_locked = true
	if not _missed:
		_first_try += 1
	save.record_quiz(word, _lang(), not _missed, _mode == "listen" or _mode == "read")
	if _mode == "build":
		_speak(_syllable if _lang() == "ko" else str(_answer), 0.1)
		if _lang() == "en" or word.length() > 1:
			_speak(_shown(word), 0.25)
	elif _mode == "sentence":
		_speak(SentenceDatabase.text(word, _lang()), 0.1)
	else:
		_speak(_shown(word), 0.1)
	_refresh_game()
	if not await wait_next():
		return
	_index += 1
	if _index < _words.size():
		_show_question()
	else:
		_finish()


func _finish() -> void:
	_done = true
	finish_activity(_end_label, _again, hud.tr_ui("play.end") % [_first_try, _words.size()])
	_prompt_label.text = ""
	_refresh_game()


func _refresh_game() -> void:
	_prompt.visible = not _done
	_end_label.visible = _done
	_again.visible = _done
	for i in _choice_btns.size():
		_choice_btns[i].visible = not _done and i < _choices.size()
		_choice_btns[i].queue_redraw()
	_prompt.queue_redraw()
	_game.queue_redraw()


# ───────────────────────── 그리기 ─────────────────────────

func _draw_game() -> void:
	draw_dots(_game, _words.size(), _index, _done)


func _draw_prompt() -> void:
	if _mode == "" or _words.is_empty() or _index >= _words.size():
		return
	var w := int(_prompt.size.x)
	var h := int(_prompt.size.y)
	hud._px(_prompt, 0, 0, w, h, hud.C_WOOD_EDGE)
	hud._px(_prompt, 2, 2, w - 4, h - 4, hud.C_CARD_ON)
	var word := _words[_index]
	var cx := w >> 1
	if _mode != "read" or _missed:
		hud._draw_speaker(_prompt, Vector2i(w - 34, 10), 1)       # 누르면 다시 들을 수 있다
	match _mode:
		"listen":
			if _locked:
				_draw_text(_prompt, _shown(word), Rect2(0, 0, w, h), 48, hud.C_TEXT_DARK)
			else:
				hud._draw_speaker(_prompt, Vector2i(cx - 38, 20), 4)
		"read":
			_draw_text(_prompt, _shown(word), Rect2(0, 0, w, h), 56, hud.C_TEXT_DARK)
		"build":
			_draw_word(_prompt, word, Rect2(20, 18, 84, 84))
			if _lang() == "en":
				_draw_first_sound(word, w)
			else:
				_draw_jamo_row(w)
		"sentence":
			_draw_word(_prompt, word, Rect2(16, 18, 84, 84))
			_draw_sentence(word, w)


## [S] U N  — 첫 글자 칸이 비어 있다
func _draw_first_sound(word: String, w: int) -> void:
	var en := WordDatabase.english_for(word).to_upper()
	var step := minf(44.0, (w - 170.0) / en.length())
	var x := 116.0 + maxf(0.0, (w - 170.0 - step * en.length()) * 0.5)
	for i in en.length():
		var r := Rect2(x + i * step, 34, step - 4, 52)
		if i == 0:
			_draw_tile(_prompt, Rect2i(r), str(_answer) if _locked else "?", int(step * 0.72), _locked)
		else:
			_draw_text(_prompt, en[i], r, int(step * 0.72), hud.C_TEXT_DARK)


## ㄱ + ㅏ (+ ㄴ) = 간 : 맞힌 자모가 차례로 채워지고, 오른쪽 칸에 지금까지 만든 글자가 보인다
func _draw_jamo_row(w: int) -> void:
	var n := 3 if _jamo[2] > 0 else 2
	var tile := 56
	var gap := 26
	var x := 116 + ((w - 160 - (n + 1) * tile - n * gap) >> 1)
	for i in n:
		var got := i < _step
		_draw_tile(_prompt, Rect2i(x, 32, tile, tile), _jamo_text(i, _jamo[i]) if got else ("?" if i == _step else ""), 32, got)
		_draw_text(_prompt, "+" if i < n - 1 else "=", Rect2(x + tile, 32, gap, tile), 22, hud.C_TEXT_DARK)
		x += tile + gap
	var made := ""
	if _step == 1:
		made = _jamo_text(0, _jamo[0])
	elif _step >= 2:
		made = WordDatabase.join_syllable(_jamo[0], _jamo[1], _jamo[2] if _step >= n else 0)
	_draw_tile(_prompt, Rect2i(x, 32, tile, tile), made, 34, _locked)


static func _jamo_text(step: int, v: int) -> String:
	return [WordDatabase.CHO[v] if step == 0 else "", WordDatabase.JUNG[v] if step == 1 else "",
			WordDatabase.JONG[v - 1] if step == 2 else ""][step]


func _draw_sentence(word: String, w: int) -> void:
	draw_sentence(_prompt, word, Rect2(112, 0, w - 156, 120), 30, _locked)


## 문장을 r 가운데에 한 줄로. 목표 단어는 칸으로 (filled = 단어를 보여 준다)
func draw_sentence(ci: CanvasItem, word: String, r: Rect2, fs: int, filled: bool) -> void:
	var p := SentenceDatabase.parts(word, _lang())
	var font: Font = hud.LEARN_FONT
	var blank := func(s: int) -> float: return maxf(s * (1.2 if filled else 2.4), font.get_string_size(p[1], HORIZONTAL_ALIGNMENT_LEFT, -1, s).x + 16.0)
	var wide := func(s: int) -> float:
		return font.get_string_size(p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s).x + blank.call(s) \
				+ font.get_string_size(p[2] + ".", HORIZONTAL_ALIGNMENT_LEFT, -1, s).x + 8.0
	while fs > 16 and wide.call(fs) > r.size.x:
		fs -= 1
	var x := r.position.x + maxf(0.0, (r.size.x - wide.call(fs)) * 0.5)
	var w0 := font.get_string_size(p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var mid := r.position.y + r.size.y * 0.5
	var y := mid + fs * 0.36
	ci.draw_string(font, Vector2(x, y), p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, hud.C_TEXT_DARK)
	var bw: float = blank.call(fs)
	_draw_tile(ci, Rect2i(int(x + w0), int(mid - fs * 0.8), int(bw), int(fs * 1.6)), p[1] if filled else "", fs, filled)
	ci.draw_string(font, Vector2(x + w0 + bw + 4, y), p[2] + ".", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, hud.C_TEXT_DARK)


func _draw_choice(b: Button, i: int) -> void:
	if i >= _choices.size():
		return
	var w := int(b.size.x)
	var h := int(b.size.y)
	var off := _wrong.has(i)
	var right: bool = _locked and _choices[i] == _answer
	hud._px(b, 0, 0, w, h, hud.C_WOOD_EDGE)
	hud._px(b, 2, 2, w - 4, h - 4, hud.C_SLOT_DONE if right else (hud.C_BTN_GRAY if off else hud.C_CARD))
	hud._px(b, 2, h - 6, w - 4, 4, hud.C_CARD_SHADE if not off and not right else Color(0, 0, 0, 0.15))
	var col: Color = Color(1, 1, 1, 0.55) if off else hud.C_TEXT_DARK
	match _mode:
		"listen", "read":
			_draw_word(b, _choices[i], Rect2((w - 84) * 0.5, 8, 84, 84), Color(1, 1, 1, 0.45) if off else Color.WHITE)
		"build":
			_draw_text(b, str(_choices[i]) if _lang() == "en" else _jamo_text(mini(_step, 2), int(_choices[i])) if not _locked
					else _last_jamo(i), Rect2(0, 0, w, h - 4), 54, col)
		"sentence":
			var t := _shown(_choices[i])
			_draw_text(b, t.to_lower() if _lang() == "en" else t, Rect2(4, 0, w - 8, h - 4), 34, col)


## 마지막 자모까지 맞힌 뒤에는 _step 이 하나 앞서 있다
func _last_jamo(i: int) -> String:
	return _jamo_text(_step - 1, int(_choices[i]))


func _draw_word(ci: CanvasItem, word: String, r: Rect2, tint: Color = Color.WHITE) -> void:
	var tex: Texture2D = hud._dex_tex(hud._dex_icons, word)
	if tex:
		ci.draw_texture_rect(tex, r, false, tint)


func _draw_tile(ci: CanvasItem, r: Rect2i, text: String, font_size: int, on: bool = false) -> void:
	hud._px(ci, r.position.x, r.position.y, r.size.x, r.size.y, Color("16424a"))
	hud._px(ci, r.position.x + 2, r.position.y + 2, r.size.x - 4, r.size.y - 4, hud.C_SLOT_DONE if on else Color.WHITE)
	_draw_text(ci, text, Rect2(r), font_size, hud.C_TEXT_DARK)


## 칸 가운데 글자 (넘치면 줄인다)
func _draw_text(ci: CanvasItem, text: String, r: Rect2, font_size: int, col: Color) -> void:
	if text == "":
		return
	var font: Font = hud.LEARN_FONT
	var sz := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	while font_size > 10 and sz.x > r.size.x - 6:
		font_size -= 1
		sz = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var y := r.position.y + (r.size.y - sz.y) * 0.5 + font.get_ascent(font_size)
	ci.draw_string(font, Vector2(r.position.x + (r.size.x - sz.x) * 0.5, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)
