extends Node
## 학습 발음 전용 재생 큐 (Autoload "VoiceManager"). 음절·단어·도감 발음은 모두 여기로만 낸다.
##
##   speak(text, lang, opts)   — 큐 뒤에 붙인다. 앞 발음을 끊지 않고 끝난 뒤 순서대로 또렷하게 읽는다.
##       opts: source  (String) 같은 버튼 id. 같은 source 가 재생·대기 중이면 큐를 비우고 즉시 새로 읽는다.
##             group   (String) cancel_group() 으로 한 번에 지울 묶음 (예: 도감 이어 읽기)
##             delay   (float)  이 항목을 읽기 전 쉼 (포획 효과음 직후 0.1초 등)
##             pitch   (float)  음 높이 배율 (오답 = 0.85 차분한 톤)
##             on_start(Callable) 읽기 시작할 때 (하이라이트 등)
##   cue(stream, opts)         — 큐 안에서 짧은 효과음(축하 차임)을 순서대로 울린다.
##   clear() / cancel_group(g) / is_busy() / wait_idle(max)
##
## 재생 원본: VoiceMap(scripts/voice_map.gd)에 등록된 res://audio/<lang>/<file>.ogg 녹음(Voice 버스), 없으면 DisplayServer TTS.
## 발음이 나는 동안 BgmManager 덕킹(0.2) + 효과음(SFX) 버스를 살짝(SFX_DUCK_DB) 낮춘다.

const SPEAK_LEAD := 0.06          # tts_stop 직후 바로 말하면 사파리가 앞소리를 삼킨다
const ITEM_GAP := 0.12            # 발음과 발음 사이 쉼 (뭉개지지 않게)
const MAX_PENDING := 6            # 너무 많이 쌓이면 가장 오래된 낱개 발음부터 버린다 (묶음 항목은 지키기)
const BASE_RATE := 0.9            # TTS 기본 속도 × 설정 voice_speed (0.85 천천히 / 1.0 보통)
const BASE_PITCH := 1.05
const SFX_DUCK_DB := -6.0
const SFX_DUCK_IN := 0.12
const SFX_DUCK_OUT := 0.35
const SLOW_CACHE := 120           # 1초에 64KB → 많아야 10MB 안팎
const MIN_TTS_TIME := 0.35        # 이보다 일찍 tts_is_speaking()=false 면 아직 시작 전으로 본다

enum { IDLE, WAIT, PLAYING, GAP }

var _queue: Array[Dictionary] = []
var _cur := {}
var _phase := IDLE
var _t := 0.0
var _elapsed := 0.0
var _fail_t := 0.0
var _utt_seq := 0
var _utt_ended := -1
var _player: AudioStreamPlayer
var _cue_player: AudioStreamPlayer
var _voices := {}                 # lang → voice id
var _sfx_tween: Tween
var _chime: AudioStream
var _slow := {}                   # 녹음 파일 경로 → 천천히 버전 (_slow_voice)
var _streams := {}                # 녹음 파일 경로 → AudioStream (null = 불러오기 실패, 다시 시도하지 않음)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	_player.name = "VoicePlayer"
	_player.bus = GameSettings.VOICE_BUS
	add_child(_player)
	_cue_player = AudioStreamPlayer.new()
	_cue_player.name = "VoiceCue"
	_cue_player.bus = GameSettings.VOICE_BUS          # 차임도 학습 음성 묶음 (SFX 덕킹에 묻히지 않게)
	add_child(_cue_player)
	if _tts_available():
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED, _on_utt_end)
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_CANCELED, _on_utt_end)


# ───────────────────────── 공개 API ─────────────────────────

func speak(text: String, lang: String = "ko", opts: Dictionary = {}) -> void:
	text = text.strip_edges()
	if text.is_empty():
		return
	if text.unicode_at(0) < 0x80:
		lang = "en"                                   # 알파벳(영어 글자·단어)은 영어로 읽는다
	var item := opts.duplicate()
	item["text"] = text
	item["lang"] = lang
	_enqueue(item)


## 큐 안에서 울리는 짧은 효과음 (단어 완성 차임 등)
func cue(stream: AudioStream, opts: Dictionary = {}) -> void:
	if stream == null:
		return
	var item := opts.duplicate()
	item["cue"] = stream
	_enqueue(item)


## 대기 중인 것도, 지금 읽는 것도 모두 멈춘다.
func clear() -> void:
	_queue.clear()
	_stop_current()
	_phase = IDLE
	_cur = {}
	_release_duck()


func cancel_group(group: String) -> void:
	_queue = _queue.filter(func(it: Dictionary) -> bool: return str(it.get("group", "")) != group)
	if str(_cur.get("group", "")) == group and _phase != IDLE:
		_stop_current()
		_phase = GAP
		_t = SPEAK_LEAD


func is_busy() -> bool:
	return _phase != IDLE or not _queue.is_empty()


func is_speaking_now() -> bool:
	return _phase == PLAYING


## 큐가 빌 때까지 (최대 max_time 초) 기다린다.
func wait_idle(max_time: float = 6.0) -> void:
	var t := 0.0
	while is_busy() and t < max_time:
		await get_tree().process_frame
		t += get_process_delta_time()


## iPad 사파리는 사용자 터치 안에서 한 번 말해야 음성 엔진이 풀린다.
func prime() -> void:
	var v := _voice_for("ko")
	if v != "":
		DisplayServer.tts_speak(" ", v, 0)             # 빈 문자열은 웹에서 무시되므로 공백 한 칸 (볼륨 0)


## 단어 완성 축하 차임 (한 번만 합성)
func word_chime() -> AudioStream:
	if _chime == null:
		_chime = AudioFactory.new().create_word_chime_sound()
	return _chime


## 단어 완성: (앞 글자 발음이 끝난 뒤) 차임 → 완성 단어 전체 → 다른 언어 뜻. lang 은 이번 판 학습 언어.
func speak_word_complete(ko_word: String, en_word: String, lang: String) -> void:
	var main := en_word if lang == "en" and en_word != "" else ko_word
	var other := ko_word if main == en_word else en_word
	cue(word_chime(), {"group": "complete", "delay": 0.05})
	speak(main, "en" if main == en_word else "ko", {"group": "complete"})
	if other != "":
		speak(other, "ko" if main == en_word else "en", {"group": "complete", "delay": 0.2})


func speed() -> float:
	return float(GameSettings.get_value("voice_speed"))


# ───────────────────────── 큐 처리 ─────────────────────────

func _enqueue(item: Dictionary) -> void:
	var src := str(item.get("source", ""))
	if src != "":
		var same := func(it: Dictionary) -> bool: return str(it.get("source", "")) == src
		if _phase != IDLE and same.call(_cur):
			# 같은 버튼을 다시 눌렀다 → 지금 읽던 것을 끊고 즉시 새로 읽는다 (다른 대기 발음은 그대로)
			_stop_current()
			_queue = _queue.filter(func(it: Dictionary) -> bool: return not same.call(it))
			_queue.push_front(item)
			_cur = {}
			_phase = GAP
			_t = SPEAK_LEAD
			return
		var at := _queue.find_custom(same)
		if at >= 0:
			_queue[at] = item                             # 아직 대기 중이면 그 자리에서 새 요청으로 바꾼다
			return
	_queue.append(item)
	while _queue.size() > MAX_PENDING:
		var drop := _queue.find_custom(func(it: Dictionary) -> bool: return str(it.get("group", "")) == "")
		if drop < 0:
			break
		_queue.remove_at(drop)
	if _phase == IDLE:
		_next()


func _next() -> void:
	if _queue.is_empty():
		_cur = {}
		_phase = IDLE
		_release_duck()
		return
	_cur = _queue.pop_front()
	_phase = WAIT
	_t = float(_cur.get("delay", 0.0))


func _process(delta: float) -> void:
	match _phase:
		WAIT:
			_t -= delta
			if _t <= 0.0:
				_begin(_cur)
		PLAYING:
			_elapsed += delta
			_fail_t -= delta
			if _item_done():
				_phase = GAP
				_t = ITEM_GAP
		GAP:
			_t -= delta
			if _t <= 0.0:
				_next()


func _begin(item: Dictionary) -> void:
	_elapsed = 0.0
	_phase = PLAYING
	var cb: Variant = item.get("on_start")
	if cb is Callable and (cb as Callable).is_valid():
		(cb as Callable).call()
	if item.has("cue"):
		_cue_player.stream = item.cue
		_cue_player.play()
		_fail_t = minf((item.cue as AudioStream).get_length(), 2.0) + 0.1
		item["mode"] = "cue"
		return
	_duck()
	var text: String = item.text
	var lang: String = item.lang
	var pitch := float(item.get("pitch", 1.0))
	var stream := _voice_file(text, lang)
	if stream:
		if _tts_available():
			DisplayServer.tts_stop()
		_player.stream = stream
		# 녹음은 pitch_scale 로 늦추면 음높이까지 내려가므로 속도는 _voice_file 이 맞춘다 (여기선 오답 톤 pitch 만)
		_player.pitch_scale = clampf(pitch, 0.5, 1.5)
		_player.play()
		_fail_t = stream.get_length() / _player.pitch_scale + 0.3
		item["mode"] = "file"
		return
	var voice := _voice_for(lang)
	var vol := GameSettings.tts_volume()
	if voice == "" or vol <= 0:
		_fail_t = 0.0                                  # 읽을 수 없음 → 바로 다음 항목
		item["mode"] = "none"
		return
	_utt_seq += 1
	item["utt"] = _utt_seq
	item["mode"] = "tts"
	var rate := BASE_RATE * speed()
	# 대략 길이 추정 (끝 신호를 못 받아도 다음으로 넘어가게): 글자당 0.28초(한글) / 0.09초(영문)
	var per := 0.09 if lang == "en" else 0.28
	_fail_t = (0.6 + text.length() * per) / rate + 0.8
	DisplayServer.tts_speak(" " + text, voice, vol, BASE_PITCH * pitch, rate, _utt_seq, false)


func _item_done() -> bool:
	if _fail_t <= 0.0:
		return true
	match str(_cur.get("mode", "")):
		"cue":
			return not _cue_player.playing
		"file":
			return not _player.playing
		"tts":
			if _utt_ended == int(_cur.get("utt", -2)):
				return true
			return _elapsed > MIN_TTS_TIME and not DisplayServer.tts_is_speaking()
	return true


func _stop_current() -> void:
	if _player.playing:
		_player.stop()
	if _cue_player.playing:
		_cue_player.stop()
	if _tts_available() and str(_cur.get("mode", "")) == "tts":
		DisplayServer.tts_stop()


func _on_utt_end(id: int) -> void:
	_utt_ended = id


# ───────────────────────── 덕킹 ─────────────────────────

func _duck() -> void:
	BgmManager.duck_for_voice()
	_tween_sfx(SFX_DUCK_DB, SFX_DUCK_IN)


func _release_duck() -> void:
	_tween_sfx(0.0, SFX_DUCK_OUT)


func _tween_sfx(to_db: float, time: float) -> void:
	if is_equal_approx(GameSettings.sfx_duck_db, to_db):
		return
	if _sfx_tween:
		_sfx_tween.kill()
	_sfx_tween = create_tween()
	_sfx_tween.tween_property(GameSettings, "sfx_duck_db", to_db, time)


# ───────────────────────── 음원 ─────────────────────────

## 녹음 파일(VoiceMap 에 등록된 .ogg)을 먼저 쓴다. 등록이 없거나 불러오지 못하면 null → 기본 TTS.
## 속도 설정이 1.0 미만(0.85 천천히)이면 그 녹음을 음높이 그대로 늘려 쓴다 (VoiceStretch).
func _voice_file(text: String, lang: String) -> AudioStream:
	var path := VoiceMap.path_for(text, lang)
	var normal := _load_voice(path)
	if normal == null or speed() >= 0.95:
		return normal
	return _slow_voice(path, normal)


## 천천히 버전은 처음 재생할 때 만들어 SLOW_CACHE 개까지 담아 둔다 (가장 오래 안 쓴 것부터 버린다).
func _slow_voice(path: String, normal: AudioStream) -> AudioStream:
	var s: AudioStream = _slow.get(path)
	if s == null:
		var t0 := Time.get_ticks_usec()
		s = VoiceStretch.slow(normal, speed())
		if s == null:
			return normal
		DebugInput.trace("slow voice %s: %.2fs in %.1fms" % [path.get_file(), s.get_length(), (Time.get_ticks_usec() - t0) / 1000.0])
	_slow.erase(path)
	_slow[path] = s
	if _slow.size() > SLOW_CACHE:
		_slow.erase(_slow.keys()[0])
	return s


func _load_voice(path: String) -> AudioStream:
	if path == "":
		return null
	if _streams.has(path):
		return _streams[path]
	var s: AudioStream = load(path) as AudioStream if ResourceLoader.exists(path) else null
	_streams[path] = s
	return s


func _voice_for(lang: String) -> String:
	if not _tts_available():
		return ""
	var v: String = _voices.get(lang, "")
	if v == "":                                        # 웹은 음성 목록이 늦게 채워질 수 있어 다시 찾는다
		var list := DisplayServer.tts_get_voices_for_language(lang)
		if list.size() > 0:
			v = list[0]
			_voices[lang] = v
	return v


func _tts_available() -> bool:
	return bool(ProjectSettings.get_setting("audio/general/text_to_speech", false)) \
			and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)
