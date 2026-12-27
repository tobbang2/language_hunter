class_name BackupPanel
extends Node
## 학습 기록 백업 (설정 → [학습 기록 백업]). 창은 web/shell.html 의 lhBackup 이 HTML 로 띄우고,
## 여기서는 백업 내용을 만들고, 고른 파일이 맞는지 확인하고, 되살린 뒤 화면을 새로 연다.

var hud: Node
var save: Node
var _js: JavaScriptObject
var _cb: JavaScriptObject                # 참조를 들고 있어야 살아 있다
var _picked := {}                        # 확인을 기다리는 백업


static func available() -> bool:
	return OS.has_feature("web")


func setup(hud_node: Node, save_node: Node) -> void:
	hud = hud_node
	save = save_node
	if available():
		_js = JavaScriptBridge.get_interface("lhBackup")
		_cb = JavaScriptBridge.create_callback(_on_js)


func open() -> void:
	if _js == null:
		return
	_picked = {}
	var text := {"last": hud.tr_ui("backup.last") % last_text()}
	for k: String in ["title", "info", "save", "load", "close", "cancel", "saved", "do"]:
		text[k] = hud.tr_ui("backup." + k)
	_js.open(JSON.stringify(text), "hangul-explorer-%s.txt" % Time.get_date_string_from_system(), save.make_backup(), _cb)


## 마지막 백업이 언제인지 (부모님 화면에도 쓴다)
func last_text() -> String:
	if save.last_backup_day <= 0:
		return hud.tr_ui("backup.never")
	var ago: int = save.today() - save.last_backup_day
	return hud.tr_ui("backup.today") if ago <= 0 else hud.tr_ui("backup.ago") % ago


func _on_js(args: Array) -> void:
	match str(args[0]):
		"saved":
			save.mark_backup()
		"file":
			_picked = save.read_backup(str(args[1]))
			if _picked.is_empty():
				_js.message(hud.tr_ui("backup.bad"))
			else:
				var day := Time.get_date_string_from_unix_time(int(_picked.day) * 86400)
				_js.confirm(hud.tr_ui("backup.ask") % [day, _picked.words, save.unlocked_words.size()])
		"restore":
			if _picked.is_empty() or not save.restore_backup(_picked):
				_js.message(hud.tr_ui("backup.fail"))
				return
			_picked = {}
			get_tree().reload_current_scene.call_deferred()
