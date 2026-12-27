class_name ParentReport
extends Control
## 부모님 화면 (설정 → [부모님 화면]): 최근 7일 학습량, 익힌 정도, 이번 주 새 단어, 자주 헷갈리는 글자, 집에서 해 볼 말.
## 모두 이 기기에 저장된 기록(SaveManager)만 읽는다. 언어는 지금 고른 학습 언어를 따른다.

const PANEL := Vector2(540, 470)
const DAYS := 7
const WORDS_SHOWN := 14
const BAR_H := 56.0

var hud: Node
var save: Node
var _panel: Control
var _title: Label
var _body: Label
var _bars: Control


func setup(hud_node: Node, save_node: Node) -> void:
	hud = hud_node
	save = save_node
	name = "ParentReport"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	draw.connect(func() -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.05, 0.12, 0.7)))
	gui_input.connect(func(_e: InputEvent) -> void: accept_event())
	resized.connect(_center)
	_panel = Control.new()
	_panel.size = PANEL
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.draw.connect(func() -> void:
		hud._draw_wood_panel(_panel, Rect2i(Vector2i.ZERO, Vector2i(PANEL)))
		hud._px(_panel, 12, 50, int(PANEL.x) - 24, int(PANEL.y) - 62, Color(0.98, 0.94, 0.84)))
	add_child(_panel)
	_title = hud._make_label("", hud.FONT_L, Color("fff3d6"), hud.C_WOOD_EDGE, 4)
	_title.position = Vector2(20, 8)
	_title.size = Vector2(440, 36)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_panel.add_child(_title)
	var close: Button = hud._make_button(Vector2(38, 38))
	close.name = "ParentClose"
	close.position = Vector2(PANEL.x - 48, 6)
	close.draw.connect(func() -> void:
		hud._draw_wood_panel(close, Rect2i(0, 0, 38, 38))
		for i in 12:
			hud._px(close, 12 + i, 12 + i, 3, 3, Color("fff3d6"))
			hud._px(close, 23 - i, 12 + i, 3, 3, Color("fff3d6")))
	close.pressed.connect(func() -> void: visible = false)
	_panel.add_child(close)
	_bars = Control.new()
	_bars.position = Vector2(24, 58)
	_bars.size = Vector2(PANEL.x - 48, BAR_H + 42)
	_bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bars.draw.connect(_draw_bars)
	_panel.add_child(_bars)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(24, 164)
	scroll.size = Vector2(PANEL.x - 48, PANEL.y - 180)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(scroll)
	_body = hud._make_label("", 15, hud.C_TEXT_DARK, Color.WHITE, 0)
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(scroll.size.x - 14, 0)
	_body.add_theme_constant_override("line_spacing", 5)
	scroll.add_child(_body)


func _center() -> void:
	_panel.position = ((size - PANEL) * 0.5).round().max(Vector2.ZERO)


func open() -> void:
	var lang: String = hud._learning_lang()
	_title.text = hud.tr_ui("parent.title." + lang)
	_body.text = report_text(lang)
	visible = true
	_center()
	get_parent().move_child(self, -1)
	_bars.queue_redraw()


func _shown(word: String, lang: String) -> String:
	return WordDatabase.english_for(word) if lang == "en" else word


func report_text(lang: String) -> String:
	var day: int = save.today()
	var sum := {}
	for i in DAYS:
		var row: Dictionary = save.day_log(day - i, lang)
		for k: String in row:
			sum[k] = int(sum.get(k, 0)) + int(row[k])
	var learned: Array = save.learned_words(lang)
	var fresh: Array = learned.filter(func(w: String) -> bool: return save.word_stat(w, lang).first > day - DAYS)
	var stars: int = save.star_count(lang)
	var known := learned.filter(func(w: String) -> bool: return save.is_known(w, lang) and not save.is_mastered(w, lang)).size()
	var due := learned.filter(func(w: String) -> bool: return save.is_due(w, lang))
	var lines: Array[String] = []
	lines.append(hud.tr_ui("parent.week") % [int(sum.new), int(sum.again), int(sum.quiz_ok), int(sum.quiz_ok) + int(sum.quiz_no)])
	lines.append(hud.tr_ui("parent.play") % [int(sum.write), int(sum.say), int(sum.story)])
	lines.append(hud.tr_ui("parent.level") % [learned.size() - known - stars, known, stars])
	lines.append(hud.tr_ui("parent.due") % due.size())
	if BackupPanel.available():
		lines.append(hud.tr_ui("parent.backup") % hud._backup.last_text())
	lines.append("")
	lines.append(hud.tr_ui("parent.home"))
	# 복습할 단어 → 이번 주 단어 순서로 하나 골라, 그림책·산책에서 바로 쓸 수 있는 말을 건넨다
	var pick: Array = due + fresh
	if pick.is_empty():
		lines.append(hud.tr_ui("parent.tip.start"))
	else:
		var with_sentence := pick.filter(func(w: String) -> bool: return SentenceDatabase.has(w))
		var word: String = with_sentence[0] if not with_sentence.is_empty() else pick[0]
		lines.append(hud.tr_ui("parent.tip.find") % _shown(word, lang))
		if SentenceDatabase.has(word):
			lines.append(hud.tr_ui("parent.tip.say") % SentenceDatabase.text(word, lang))
	lines.append("")
	lines.append(hud.tr_ui("parent.words"))
	var names := fresh.slice(-WORDS_SHOWN).map(func(w: String) -> String: return _shown(w, lang))
	lines.append(", ".join(PackedStringArray(names)) if not names.is_empty() else hud.tr_ui("parent.none"))
	lines.append("")
	lines.append(hud.tr_ui("parent.mixed"))
	var pairs: Array = save.top_confusions(lang, 5)
	if pairs.is_empty():
		lines.append(hud.tr_ui("parent.none"))
	else:
		lines.append(", ".join(PackedStringArray(pairs.map(func(p: Array) -> String: return hud.tr_ui("parent.pair") % p))))
	return "\n".join(PackedStringArray(lines))


## 최근 7일 막대: 아래 초록 = 새 단어, 위 파랑 = 다시 푼 단어
func _draw_bars() -> void:
	var lang: String = hud._learning_lang()
	var day: int = save.today()
	var rows: Array = []
	var top := 5
	for i in DAYS:
		var row: Dictionary = save.day_log(day - DAYS + 1 + i, lang)
		rows.append(row)
		top = maxi(top, row.new + row.again)
	var font := _body.get_theme_font("font")
	var step := _bars.size.x / DAYS
	for i in DAYS:
		var x := int(i * step + step * 0.5) - 16
		var hn := int(BAR_H * rows[i].new / top)
		var ha := int(BAR_H * rows[i].again / top)
		var base := int(BAR_H) + 16
		hud._px(_bars, x, base, 32, 2, hud.C_CARD_SHADE)
		hud._px(_bars, x, base - hn, 32, hn, hud.C_GREEN)
		hud._px(_bars, x, base - hn - ha, 32, ha, hud.C_BTN_BLUE)
		var total: int = rows[i].new + rows[i].again
		if total > 0:
			_bars.draw_string(font, Vector2(x, base - hn - ha - 3), str(total), HORIZONTAL_ALIGNMENT_CENTER, 32, 12, hud.C_TEXT_DARK)
		# 1970-01-01 은 목요일 → (날 번호 + 4) % 7 = 일요일부터의 요일
		var wd: String = hud.tr_ui("parent.weekdays").split(" ")[(day - DAYS + 1 + i + 4) % 7]
		_bars.draw_string(font, Vector2(x - 8, base + 17), hud.tr_ui("parent.today") if i == DAYS - 1 else wd,
				HORIZONTAL_ALIGNMENT_CENTER, 48, 12, hud.C_TEXT_DARK)
