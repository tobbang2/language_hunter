extends Node
## 게임 진행 저장 (Autoload "SaveManager" — class_name 을 두면 싱글턴 이름과 충돌하므로 두지 않는다).
## user://save_data.json 에 JSON 으로 저장한다. 웹 빌드에서는 user:// 가 브라우저 저장소(IndexedDB)라
## iPad 사파리에서도 그대로 유지된다. 값이 바뀌는 즉시 저장하며, 임시 파일에 쓴 뒤 바꿔치기해
## 쓰는 도중 꺼져도 이전 저장이 깨지지 않게 한다.
## 테스트용: 실행 인자 `-- --save-path=<경로>` 로 저장 파일 위치를 바꿀 수 있다.

const DEFAULT_PATH := "user://save_data.json"
const SAVE_VERSION := 1
const DEFAULT_UPGRADES := {"harpoon": 1, "net": 1, "fins": 1}

signal pearls_changed(total: int)
signal words_changed(unlocked: Array[String])

var save_path := DEFAULT_PATH
var total_pearls := 0
var unlocked_words: Array[String] = []        # 완성한 단어 (WordDatabase 에 있는 것만)
var equipped_costume := "none"                # Step 3-2 연동용
var selected_character := "cat"               # Step 3-3 연동용
var upgrade_levels: Dictionary = DEFAULT_UPGRADES.duplicate()   # Step 3-2 연동용


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--save-path="):
			save_path = arg.trim_prefix("--save-path=")
	load_data()


# ───────────────────────── 진행 API ─────────────────────────

func add_pearls(n: int) -> void:
	if n <= 0:
		return
	total_pearls += n
	save_data()
	pearls_changed.emit(total_pearls)


## 단어를 도감에 등록한다. 새로 등록됐으면 true.
func unlock_word(word: String) -> bool:
	if unlocked_words.has(word) or WordDatabase.get_word(word).is_empty():
		return false
	unlocked_words.append(word)
	save_data()
	words_changed.emit(unlocked_words)
	return true


func is_unlocked(word: String) -> bool:
	return unlocked_words.has(word)


# ───────────────────────── 파일 ─────────────────────────

func save_data() -> bool:
	var data := {
		"version": SAVE_VERSION,
		"total_pearls": total_pearls,
		"unlocked_words": unlocked_words,
		"equipped_costume": equipped_costume,
		"selected_character": selected_character,
		"upgrade_levels": upgrade_levels,
	}
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("저장 실패: %s (%s)" % [tmp, error_string(FileAccess.get_open_error())])
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	if DirAccess.rename_absolute(tmp, save_path) != OK:
		# 바꿔치기가 안 되는 환경이면 직접 덮어쓴다
		var g := FileAccess.open(save_path, FileAccess.WRITE)
		if g == null:
			push_warning("저장 실패: %s" % save_path)
			return false
		g.store_string(JSON.stringify(data, "\t"))
		g.close()
	return true


## 저장 파일을 읽는다. 없거나 깨졌으면 기본값으로 시작한다 (값마다 형식을 확인해 받아들인다).
func load_data() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("저장 파일을 읽을 수 없어 새로 시작합니다: %s" % save_path)
		return
	var d: Dictionary = parsed
	total_pearls = maxi(0, int(d.get("total_pearls", 0)))
	unlocked_words.clear()
	var words: Variant = d.get("unlocked_words", [])
	if words is Array:
		for w: Variant in words:
			if w is String and not unlocked_words.has(w) and not WordDatabase.get_word(w).is_empty():
				unlocked_words.append(w)
	equipped_costume = str(d.get("equipped_costume", "none"))
	selected_character = str(d.get("selected_character", "cat"))
	upgrade_levels = DEFAULT_UPGRADES.duplicate()
	var up: Variant = d.get("upgrade_levels", {})
	if up is Dictionary:
		for k: String in upgrade_levels:
			if (up as Dictionary).has(k):
				upgrade_levels[k] = maxi(1, int(up[k]))
