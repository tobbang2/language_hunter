class_name AudioFactory
extends RefCounted
## 효과음(SFX)과 테마 BGM을 코드로 합성하는 팩토리 (16bit 모노 WAV).

## "따라란!" — 장비 강화·코스튬 구매. 솔·시·레·솔이 빠르게 오르고 반짝이는 고음이 남는다.
func create_upgrade_sound() -> AudioStreamWAV:
	var notes := [[0.0, 783.99], [0.06, 987.77], [0.12, 1174.7], [0.18, 1568.0]]
	var lvl := func(t: float) -> float:
		var s := 0.0
		for n in notes:
			var lt: float = t - float(n[0])
			if lt < 0.0:
				continue
			var f: float = n[1]
			var env := minf(1.0, lt / 0.004) * exp(-lt * (9.0 if f < 1500.0 else 4.0))
			# 사각파 느낌(홀수 배음)으로 게임스러운 소리
			s += (sin(TAU * f * lt) + 0.33 * sin(TAU * f * 3.0 * lt) + 0.2 * sin(TAU * f * 5.0 * lt)) * env * 0.2
		var sp := t - 0.24                                  # 마지막 반짝임
		if sp > 0.0:
			s += sin(TAU * 3136.0 * sp) * exp(-sp * 10.0) * 0.08
		return s
	return _synth(0.6, lvl)


# ───────────────────────── 보상 ─────────────────────────


## "띠리링~" — 단어 완성. 도·미·솔이 차례로 올라간 뒤 높은 도 3화음이 살짝 떨리며 울린다.
func create_fanfare_sound() -> AudioStreamWAV:
	# [시작(s), 주파수, 길이(s), 볼륨]
	var notes := [
		[0.00, 523.25, 0.16, 0.20], [0.09, 659.25, 0.16, 0.20], [0.18, 783.99, 0.18, 0.20],
		[0.30, 1046.5, 0.75, 0.16], [0.30, 1318.5, 0.75, 0.13], [0.30, 1568.0, 0.75, 0.12],
	]
	var fan := func(t: float) -> float:
		var s := 0.0
		for n in notes:
			var lt: float = t - float(n[0])
			var dur: float = n[2]
			if lt < 0.0 or lt > dur:
				continue
			var f: float = n[1] * (1.0 + 0.004 * sin(TAU * 6.0 * lt) * minf(1.0, lt * 4.0))
			var env := minf(1.0, lt / 0.006) * (1.0 - lt / dur) * (1.0 - lt / dur)
			# 사인 + 홀수 배음 → 밝은 금관 느낌
			var w := sin(TAU * f * lt) + 0.35 * sin(TAU * f * 3.0 * lt) + 0.15 * sin(TAU * f * 5.0 * lt)
			s += w * env * float(n[3])
		return s
	return _synth(1.1, fan)


# ───────────────────────── 장식 바다생물 · 보물상자 ─────────────────────────


## 바다 BGM 캐시 — 16초 합성은 한 번만 (테마 전환 때 멈칫하지 않게)
static var _ocean_bgm_cache: AudioStreamWAV


## 햇살 가득한 바닷가 마을을 산책하는 듯한 밝고 경쾌한 16초 바다 BGM 루프 (오리지널 곡). LOOP_FORWARD.
## F 장조, 120 BPM 4/4 (마디 2초 × 8): F – Dm – B♭ – C – F – Am – B♭ – C7 (C7 이 다시 F 로 돌아간다)
## 스타카토 베이스(근음-5도 바운스) + 플럭 아르페지오 + 마림바·벨 주선율, 후반 4마디는 플루트가 한 옥타브 아래로 겹친다.
## 모든 음은 0 에서 시작해 0 으로 끝나는 엔벨로프로 원형 버퍼에 더해지므로(넘친 꼬리는 처음으로 감김)
## 루프 끝 → 시작이 하나의 연속 파형이 되어 "틱" 없이 반복된다.
func create_ocean_bgm() -> AudioStreamWAV:
	if _ocean_bgm_cache:
		return _ocean_bgm_cache
	var rate := 22050
	var total := rate * 16
	var buf := PackedFloat32Array()
	buf.resize(total)
	var beat := 0.5                                    # 120 BPM
	var hz := func(m: int) -> float: return 440.0 * pow(2.0, (m - 69) / 12.0)
	# 마디별 [베이스 근음, 아르페지오 3음] (MIDI, F3 = 53)
	var bars := [
		[41, [53, 57, 60]], [38, [50, 53, 57]], [46, [50, 53, 58]], [48, [52, 55, 60]],
		[41, [53, 57, 60]], [45, [52, 57, 60]], [46, [50, 53, 58]], [48, [52, 55, 58]],
	]
	for i in bars.size():
		var t0 := i * 4.0 * beat
		var root: int = bars[i][0]
		var c: Array = bars[i][1]
		# 1) 통통 튀는 스타카토 베이스: 근-5-근-5 + 마지막 반 박 옥타브 위로 튕김
		for q in [[0.0, root], [1.0, root + 7], [2.0, root], [3.0, root + 7], [3.5, root + 12]]:
			_add_ocean_note(buf, rate, t0 + float(q[0]) * beat, hz.call(q[1]), 0.22, 0.30, "bass")
		# 2) 부드러운 플럭 아르페지오 (8분음표)
		var arp := [c[0], c[1], c[2], c[1], c[0] + 12, c[2], c[1], c[2]]
		for k in arp.size():
			_add_ocean_note(buf, rate, t0 + k * beat * 0.5, hz.call(arp[k]), 0.42, 0.07, "pluck")
	# 3) 주선율 [박, MIDI, 길이(박)] — 마림바 + 따뜻한 벨
	var melody := [
		[0, 72, .5], [.5, 77, .5], [1, 76, .5], [1.5, 77, .5], [2, 81, 1], [3, 79, .5], [3.5, 77, .5],
		[4, 74, 1], [5, 77, .5], [5.5, 76, .5], [6, 74, 1.5], [7.5, 72, .5],
		[8, 70, .5], [8.5, 74, .5], [9, 77, 1], [10, 79, .5], [10.5, 77, .5], [11, 74, 1],
		[12, 76, 1.5], [13.5, 74, .5], [14, 72, 1], [15, 67, .5], [15.5, 69, .5],
		[16, 72, .5], [16.5, 77, .5], [17, 81, .5], [17.5, 84, .5], [18, 81, 1], [19, 79, .5], [19.5, 81, .5],
		[20, 79, 1], [21, 76, .5], [21.5, 77, .5], [22, 76, 1], [23, 72, 1],
		[24, 74, .5], [24.5, 77, .5], [25, 79, 1], [26, 81, .5], [26.5, 79, .5], [27, 77, .5], [27.5, 74, .5],
		[28, 76, 1], [29, 79, 1], [30, 76, .5], [30.5, 74, .5], [31, 72, 1],
	]
	for n in melody:
		var st := float(n[0]) * beat
		var f: float = hz.call(n[1])
		_add_ocean_note(buf, rate, st, f, maxf(0.7, float(n[2]) * beat + 0.3), 0.20, "mallet")
		if float(n[0]) >= 16.0:                        # 후반: 플루트가 한 옥타브 아래로 받쳐 준다
			_add_ocean_note(buf, rate, st, f * 0.5, float(n[2]) * beat + 0.08, 0.07, "flute")
	# 봉우리 정규화 (최대 0.7)
	var peak := 0.001
	for v in buf:
		peak = maxf(peak, absf(v))
	var g := 0.7 / peak
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in total:
		data.encode_s16(i * 2, int(clampf(buf[i] * g, -1.0, 1.0) * 32767.0))
	var wav := _make_wav(data, rate)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = total
	_ocean_bgm_cache = wav
	return wav


## 바다 BGM 전용 음색 (숲 BGM 의 _add_note 와 분리). 모든 음은 짧은 어택으로 0 에서 시작하고
## 끝 30~60ms 에서 0 으로 닫혀 원형 버퍼 이음새·음 경계에 클릭이 생기지 않는다.
## kind: "bass" 스타카토 / "pluck" 플럭 / "mallet" 마림바+벨 / "flute" 부드러운 숨결
func _add_ocean_note(buf: PackedFloat32Array, rate: int, start: float, f: float, dur: float, vol: float, kind: String) -> void:
	var total := buf.size()
	var s0 := int(start * rate)
	var n := int(dur * rate)
	var w := TAU * f / rate
	for k in n:
		var t := float(k) / rate
		var s: float
		match kind:
			"bass":
				s = (sin(w * k) + 0.35 * sin(2.0 * w * k)) * minf(1.0, t / 0.005) * exp(-t * 7.0) \
						* (1.0 - smoothstep(dur - 0.04, dur, t))
			"pluck":
				s = (sin(w * k) + 0.45 * sin(2.0 * w * k) * exp(-t * 14.0) + 0.2 * sin(3.0 * w * k) * exp(-t * 20.0)) \
						* minf(1.0, t / 0.003) * exp(-t * 7.5) * (1.0 - smoothstep(dur - 0.04, dur, t))
			"mallet":
				var marimba := sin(w * k) + 0.3 * sin(4.0 * w * k) * exp(-t * 28.0)
				var bell := 0.22 * sin(3.0 * w * k) * exp(-t * 5.0) + 0.06 * sin(5.4 * w * k) * exp(-t * 12.0)
				s = (marimba + bell) * minf(1.0, t / 0.002) * exp(-t * 4.2) * (1.0 - smoothstep(dur - 0.06, dur, t))
			_:
				var env := minf(1.0, t / 0.05) * (1.0 - smoothstep(dur - 0.08, dur, t))
				var ph := w * k + 0.004 * f / 5.5 * sin(TAU * 5.5 * t) * minf(1.0, t * 2.0)
				s = (sin(ph) + 0.12 * sin(2.0 * ph)) * env
		buf[(s0 + k) % total] += s * vol


## 숲 BGM 캐시 — 합성이 무거워(16초) 한 번만 만든다 (아이패드 사파리에서 테마 전환 때 멈칫하지 않게)
static var _forest_bgm_cache: AudioStreamWAV


## 몽환적인 16초 숲 BGM 루프 (서정적인 동화풍 숲 마을 느낌). 리듬·타악·고음 비트 없이
## 하프/오르골 아르페지오(3/4 박자, 마이너→메이저 진행) 위로 부드러운 플루트 선율이 흐른다. LOOP_FORWARD.
## 진행 (마디당 2초): Am – F – C – G – Dm – Am – F – E (E 장화음이 다시 Am 으로 자연스럽게 돌아간다)
## 모든 음은 원형 버퍼에 더해 16초를 넘친 꼬리가 처음으로 감기고, 끝 64샘플을 시작 샘플에 이어지게 보정해 "틱" 없이 반복된다.
func create_forest_bgm() -> AudioStreamWAV:
	if _forest_bgm_cache:
		return _forest_bgm_cache
	var rate := 16000                                  # 최고음 ~A5 + 배음 → 16kHz 로 충분 (합성 시간 절약)
	var total := rate * 16
	var buf := PackedFloat32Array()
	buf.resize(total)
	var beat := 2.0 / 3.0                              # 3/4 박자, 마디 2초
	var hz := func(m: int) -> float: return 440.0 * pow(2.0, (m - 69) / 12.0)
	# [근음, 3음, 5음] MIDI (A3 = 57)
	var chords := [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62],
		[50, 53, 57], [57, 60, 64], [53, 57, 60], [52, 56, 59]]
	# 1) 하프/오르골 아르페지오: 마디마다 근-5-8-10-8-5 를 반 박씩 (부드럽게 뜯고 길게 울림)
	for bar in chords.size():
		var c: Array = chords[bar]
		var arp := [c[0], c[2], c[0] + 12, c[1] + 12, c[0] + 12, c[2]]
		for i in arp.size():
			_add_note(buf, rate, bar * 2.0 + i * beat * 0.5, hz.call(arp[i]), 1.3, 0.075, "harp")
	# 2) 베이스 패드: 근음 한 옥타브 아래를 마디 내내 은은하게
	for bar in chords.size():
		_add_note(buf, rate, bar * 2.0, hz.call(int(chords[bar][0]) - 12), 2.3, 0.06, "pad")
	# 3) 플루트 선율 [박, MIDI, 길이(박)] — A 마이너, 마지막 G#4 가 첫 A4 로 이어진다
	var melody := [
		[0, 69, 1], [1, 72, 1], [2, 76, 1],          # Am: A4 C5 E5
		[3, 77, 2], [5, 76, 1],                      # F : F5 — E5
		[6, 76, 1], [7, 74, 1], [8, 72, 1],          # C : E5 D5 C5
		[9, 74, 3],                                  # G : D5 ———
		[12, 77, 1], [13, 76, 1], [14, 74, 1],       # Dm: F5 E5 D5
		[15, 72, 2], [17, 76, 1],                    # Am: C5 — E5
		[18, 81, 1.5], [19.5, 79, 0.5], [20, 77, 1], # F : A5 G5 F5
		[21, 76, 2], [23, 68, 1],                    # E : E5 — G#4
	]
	for n in melody:
		_add_note(buf, rate, float(n[0]) * beat, hz.call(n[1]), float(n[2]) * beat + 0.25, 0.11, "flute")
	# 봉우리 정규화 (최대 0.7) + 루프 이음새 보정: 끝 샘플들이 시작 샘플로 매끄럽게 이어지도록 오차를 나눠 흡수
	var peak := 0.001
	for v in buf:
		peak = maxf(peak, absf(v))
	var g := 0.7 / peak
	var seam := 64
	var err := buf[0] - (2.0 * buf[total - 1] - buf[total - 2])
	for i in seam:
		buf[total - seam + i] += err * float(i + 1) / seam * 0.5
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in total:
		data.encode_s16(i * 2, int(clampf(buf[i] * g, -1.0, 1.0) * 32767.0))
	var wav := _make_wav(data, rate)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = total
	_forest_bgm_cache = wav
	return wav


## 원형 버퍼에 음 하나를 더한다 (넘친 꼬리는 처음으로 감아 루프 이음새가 없다).
## kind: "harp" 뜯는 소리 / "flute" 숨결 어택 + 비브라토 / "pad" 느린 사인 장음
func _add_note(buf: PackedFloat32Array, rate: int, start: float, f: float, dur: float, vol: float, kind: String) -> void:
	var total := buf.size()
	var s0 := int(start * rate)
	var n := int(dur * rate)
	var w := TAU * f / rate
	for k in n:
		var t := float(k) / rate
		var s: float
		match kind:
			"harp":
				s = (sin(w * k) + 0.22 * sin(2.0 * w * k) * exp(-t * 6.0)) * minf(1.0, t / 0.004) * exp(-t * 2.6)
			"flute":
				var env := minf(1.0, t / 0.09) * (1.0 - smoothstep(dur - 0.3, dur, t))
				var ph := w * k + 0.005 * f / 5.0 * sin(TAU * 5.0 * t) * minf(1.0, t * 1.5)   # 늦게 들어오는 비브라토
				s = (sin(ph) + 0.1 * sin(3.0 * ph)) * env                                      # 사인 + 약한 홀수 배음(삼각파 느낌)
			_:
				s = sin(w * k) * minf(1.0, t / 0.4) * (1.0 - smoothstep(dur - 0.5, dur, t))
		buf[(s0 + k) % total] += s * vol


# ───────────────────────── 조명 텍스처 ─────────────────────────


## "뽀글" — 주파수가 빠르게 올라가는 짧은 사인파 블립 두 개.
func create_bubble_sound() -> AudioStreamWAV:
	var rate := 22050
	var blips := [
		# [시작(s), 길이(s), 시작 Hz, 끝 Hz, 볼륨]
		[0.0, 0.075, 520.0, 1250.0, 0.55],
		[0.085, 0.065, 760.0, 1750.0, 0.38],
	]
	var total := int(rate * 0.16)
	var data := PackedByteArray()
	data.resize(total * 2)
	var phases := [0.0, 0.0]
	for i in total:
		var t := float(i) / rate
		var s := 0.0
		for b in blips.size():
			var bl: Array = blips[b]
			var start: float = bl[0]
			var dur: float = bl[1]
			var lt := t - start
			if lt < 0.0 or lt > dur:
				continue
			var k := lt / dur
			# 지수형 주파수 상승 + 빠른 어택 / 부드러운 감쇠
			var f0: float = bl[2]
			var f1: float = bl[3]
			var freq := f0 * pow(f1 / f0, k)
			phases[b] += TAU * freq / rate
			var env := minf(1.0, lt / 0.004) * pow(1.0 - k, 2.0)
			var vol: float = bl[4]
			s += sin(phases[b]) * env * vol
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))

	return _make_wav(data, rate)


## "풍덩" — 입수 물보라. 아래로 떨어지는 사인 "풍" + 물보라 노이즈 "쏴" + 뒤따르는 경쾌한 뽀글 블립.
func create_splash_sound() -> AudioStreamWAV:
	var rate := 22050
	var total := int(rate * 0.7)
	var data := PackedByteArray()
	data.resize(total * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7                     # 매번 같은 소리
	var blips := [
		# [시작(s), 길이(s), 시작 Hz, 끝 Hz, 볼륨]
		[0.13, 0.06, 620.0, 1500.0, 0.30],
		[0.22, 0.05, 900.0, 1900.0, 0.22],
		[0.31, 0.07, 520.0, 1300.0, 0.26],
		[0.43, 0.05, 1050.0, 2200.0, 0.16],
	]
	var phases := [0.0, 0.0, 0.0, 0.0]
	var plunk_phase := 0.0
	var lp := 0.0                    # 노이즈 저역 통과 상태
	var floor_lp := 0.0              # 아주 낮은 대역(빼서 웅웅거림 제거)
	for i in total:
		var t := float(i) / rate
		var s := 0.0
		# 1) 풍 — 320Hz → 95Hz 로 떨어지는 둥근 사인
		if t < 0.22:
			var k := t / 0.22
			plunk_phase += TAU * 320.0 * pow(95.0 / 320.0, k) / rate
			s += sin(plunk_phase) * minf(1.0, t / 0.004) * pow(1.0 - k, 1.5) * 0.6
		# 2) 쏴 — 대역을 좁힌 노이즈, 빠른 어택 + 지수 감쇠 + 살짝 출렁임
		var n := rng.randf_range(-1.0, 1.0)
		lp += (n - lp) * 0.35
		floor_lp += (lp - floor_lp) * 0.04
		var env := minf(1.0, t / 0.015) * exp(-t * 7.0) * (0.75 + 0.25 * sin(t * 90.0))
		s += (lp - floor_lp) * env * 0.9
		# 3) 뽀글 — 주파수가 올라가는 짧은 블립들
		for b in blips.size():
			var bl: Array = blips[b]
			var start: float = bl[0]
			var dur: float = bl[1]
			var lt := t - start
			if lt < 0.0 or lt > dur:
				continue
			var kk := lt / dur
			var f0: float = bl[2]
			var f1: float = bl[3]
			phases[b] += TAU * f0 * pow(f1 / f0, kk) / rate
			var vol: float = bl[4]
			s += sin(phases[b]) * minf(1.0, lt / 0.004) * pow(1.0 - kk, 2.0) * vol
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))
	return _make_wav(data, rate)


## "띠링" — 정답 포획. 도·미·솔·도(C6 E6 G6 C7)가 빠르게 올라가는 맑은 차임 (배음 섞인 사인 + 긴 여운).
func create_capture_sound() -> AudioStreamWAV:
	var notes := [[0.0, 1046.5], [0.07, 1318.5], [0.14, 1568.0], [0.21, 2093.0]]
	var chime := func(t: float) -> float:
		var s := 0.0
		for n in notes:
			var lt: float = t - float(n[0])
			if lt < 0.0:
				continue
			var f: float = n[1]
			var env := minf(1.0, lt / 0.003) * exp(-lt * 6.0)
			s += (sin(TAU * f * lt) + 0.3 * sin(TAU * f * 2.0 * lt) + 0.12 * sin(TAU * f * 3.0 * lt)) * env * 0.22
		return s
	return _synth(0.75, chime)


## 숲 출발·보물 바구니: 살랑이는 산들바람(부드러운 노이즈) 위로 맑은 윈드차임이 또르르.
func create_forest_chime_sound() -> AudioStreamWAV:
	var notes := [[0.05, 1318.5], [0.16, 1760.0], [0.27, 1568.0], [0.38, 2093.0], [0.5, 2637.0]]
	var lp := [0.0]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var breeze := func(t: float) -> float:
		lp[0] = lerpf(lp[0], rng.randf_range(-1.0, 1.0), 0.04)          # 저역 통과 → 바람 소리
		var s: float = lp[0] * 0.5 * sin(PI * clampf(t / 1.1, 0.0, 1.0))
		for n in notes:
			var lt: float = t - float(n[0])
			if lt < 0.0:
				continue
			var f: float = n[1]
			s += (sin(TAU * f * lt) + 0.25 * sin(TAU * f * 2.76 * lt)) * minf(1.0, lt / 0.003) * exp(-lt * 4.5) * 0.17
		return s
	return _synth(1.1, breeze)


## "통~" — 오답 튕김. 낮은 음이 고무공처럼 살짝 올라가며 떨리다(비브라토) 잦아든다.
func create_bounce_sound() -> AudioStreamWAV:
	var phase := [0.0]
	var boing := func(t: float) -> float:
		var f := 190.0 + 90.0 * (1.0 - exp(-t * 18.0)) + 18.0 * sin(TAU * 11.0 * t) * exp(-t * 4.0)
		phase[0] += TAU * f / 22050.0
		var env := minf(1.0, t / 0.005) * exp(-t * 7.5)
		return (sin(phase[0]) + 0.25 * sin(phase[0] * 2.0)) * env * 0.7
	return _synth(0.45, boing)


## 길이(초)와 시간→샘플 함수로 16bit 모노 22050Hz 효과음을 만든다.
func _synth(duration: float, sample: Callable) -> AudioStreamWAV:
	var rate := 22050
	var total := int(rate * duration)
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in total:
		var s: float = sample.call(float(i) / rate)
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))
	return _make_wav(data, rate)


func _make_wav(data: PackedByteArray, rate: int) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav
