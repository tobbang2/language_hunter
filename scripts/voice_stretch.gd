class_name VoiceStretch
extends RefCounted
## 녹음을 음높이는 그대로 두고 천천히 늘린다 (WSOLA). 느린 녹음 파일을 따로 내려받지 않아도 되게 처음 재생할 때 만든다.
## 짧은 조각(FRAME)을 겹쳐 이어 붙이되, 바로 앞 조각과 파형이 가장 잘 맞는 자리를 SEARCH 안에서 찾아 붙인다.
## 만든 결과는 평범한 AudioStreamWAV 라서 버스 효과를 못 쓰는 웹(샘플 재생)에서도 그대로 울린다.

const RATE := 32000               # 녹음 원본의 샘플링 (convert_voice.sh)
const HOP := 480                  # 조각 간격 15ms, 조각 길이는 두 배 (30ms)
const SEARCH := 200               # 붙일 자리를 앞뒤로 찾는 범위 (약 6ms: 목소리 한 주기의 절반 이상)
const COARSE := 8
const FINE_SKIP := 5


static func slow(src: AudioStream, speed: float) -> AudioStreamWAV:
	var x := decode(src)
	if x.is_empty():
		return null
	return to_wav(stretch(x, speed))


## 압축을 풀어 모노 샘플로. mix_audio 는 기기 출력 속도로 섞으므로 배율을 주어 원본 샘플링에 맞춘다.
static func decode(src: AudioStream) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var pb := src.instantiate_playback()
	if pb == null:
		return out
	pb.start(0.0)
	var frames := pb.mix_audio(AudioServer.get_mix_rate() / RATE, int(src.get_length() * RATE))
	pb.stop()
	out.resize(frames.size())
	for i in frames.size():
		out[i] = frames[i].x
	return out


static func stretch(x: PackedFloat32Array, speed: float) -> PackedFloat32Array:
	var n := x.size()
	var y := PackedFloat32Array()
	if n < HOP * 4:
		return x
	var steps := int(n / speed / HOP)
	y.resize(steps * HOP)
	var fade := PackedFloat32Array()
	fade.resize(HOP)
	for i in HOP:
		fade[i] = 0.5 - 0.5 * cos(PI * (i + 0.5) / HOP)
	for i in HOP:
		y[i] = x[i]
	var at := 0                                       # 지금 조각이 원본에서 시작한 자리
	for k in range(1, steps):
		var tail := at + HOP                          # 앞 조각을 그대로 이으면 나올 소리
		if tail + HOP > n:
			y.resize(k * HOP)
			break
		var want := int(k * HOP * speed)
		var lo := maxi(0, want - SEARCH)
		var hi := mini(n - HOP * 2, want + SEARCH)
		at = tail if hi <= lo else _best(x, tail, lo, hi)
		if at + HOP > n:
			y.resize(k * HOP)
			break
		var o := k * HOP
		for i in HOP:
			var f := fade[i]
			y[o + i] = x[tail + i] * (1.0 - f) + x[at + i] * f
	return y


## x[tail..] 와 파형이 가장 닮은 시작 자리 (lo~hi): 성기게 훑고 그 둘레만 촘촘히
static func _best(x: PackedFloat32Array, tail: int, lo: int, hi: int) -> int:
	var best := _scan(x, tail, lo, hi, COARSE, COARSE)
	return _scan(x, tail, maxi(lo, best - COARSE + 1), mini(hi, best + COARSE - 1), 1, FINE_SKIP)


static func _scan(x: PackedFloat32Array, tail: int, lo: int, hi: int, step: int, skip: int) -> int:
	var best := lo
	var best_score := -INF
	for c in range(lo, hi + 1, step):
		var dot := 0.0
		var power := 1e-6
		for i in range(0, HOP, skip):
			var b := x[c + i]
			dot += x[tail + i] * b
			power += b * b
		var score := dot / sqrt(power)
		if score > best_score:
			best_score = score
			best = c
	return best


static func to_wav(y: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(y.size() * 2)
	for i in y.size():
		data.encode_s16(i * 2, int(clampf(y[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
