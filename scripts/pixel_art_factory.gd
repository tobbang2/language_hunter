class_name PixelArtFactory
extends RefCounted
## 외부 이미지·오디오 파일 없이 코드로 도트 텍스처와 효과음을 만드는 팩토리.

const SPRITE_SIZE := 48

# 고양이 다이버 팔레트
const C_OUTLINE := Color("10203a")
const C_SUIT := Color("2f6fd6")
const C_SUIT_DARK := Color("1f4a9e")
const C_SUIT_LIGHT := Color("6fa8ff")
const C_FIN := Color("ffd23f")
const C_FIN_DARK := Color("d9a21b")
const C_TANK := Color("ffd84a")
const C_TANK_LIGHT := Color("fff3a8")
const C_TANK_DARK := Color("c9961a")
const C_STRAP := Color("3a3f4a")
const C_METAL := Color("9aa7b8")
const C_METAL_DARK := Color("5d6878")
const C_FUR := Color("f0932b")
const C_FUR_DARK := Color("c2611a")
const C_FUR_LIGHT := Color("ffe2b8")
const C_EAR_IN := Color("ffa8b8")
const C_EYE := Color("1a1a2e")
const C_GLASS := Color(0.75, 0.93, 1.0, 0.30)
const C_GLASS_RIM := Color(0.88, 0.97, 1.0, 0.95)
const C_GLINT := Color(1.0, 1.0, 1.0, 0.85)


# ───────────────────────── 고양이 다이버 텍스처 ─────────────────────────

## 오른쪽을 보고 수평으로 헤엄치는 48x48 고양이 다이버. tank_count 는 1(싱글) 또는 2(더블).
func create_cat_diver_texture(tank_count: int) -> ImageTexture:
	var img := Image.create(SPRITE_SIZE, SPRITE_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	_draw_tanks(img, clampi(tank_count, 1, 2))

	# 오리발 (뒤쪽 = 왼쪽 끝)
	_rect(img, 1, 19, 6, 7, C_FIN)
	_rect(img, 1, 29, 6, 7, C_FIN)
	_rect(img, 1, 19, 2, 7, C_FIN_DARK)
	_rect(img, 1, 29, 2, 7, C_FIN_DARK)
	# 다리
	_rect(img, 7, 21, 7, 4, C_SUIT)
	_rect(img, 7, 30, 7, 4, C_SUIT)
	_rect(img, 7, 24, 7, 1, C_SUIT_DARK)
	_rect(img, 7, 33, 7, 1, C_SUIT_DARK)
	# 몸통 (잠수복)
	_rect(img, 13, 20, 11, 14, C_SUIT)
	_rect(img, 12, 21, 1, 12, C_SUIT)
	_rect(img, 13, 31, 11, 3, C_SUIT_DARK)
	_rect(img, 14, 23, 9, 2, C_SUIT_LIGHT)  # 가슴 줄무늬
	# 헬멧 목 링(황동빛 금속)
	_rect(img, 22, 19, 3, 14, C_METAL)
	_rect(img, 22, 19, 1, 14, C_METAL_DARK)

	# 유리 헬멧 — 먼저 은은한 유리색을 깔고 그 안에 얼굴을 그린다
	var hc := Vector2i(33, 23)
	_disc(img, hc.x, hc.y, 11, C_GLASS)
	_draw_cat_face(img, hc)
	_ring(img, hc.x, hc.y, 11, C_GLASS_RIM)
	# 유리 반사광 (좌상단 호)
	for p in [Vector2i(27, 15), Vector2i(28, 14), Vector2i(29, 13), Vector2i(30, 13),
			Vector2i(26, 17), Vector2i(26, 16)]:
		_blend(img, p.x, p.y, C_GLINT)
	_blend(img, 39, 29, C_GLINT)

	# 앞으로 뻗은 팔과 고양이 앞발 (헬멧 앞에 그려야 보인다)
	_rect(img, 18, 32, 9, 3, C_SUIT)
	_rect(img, 18, 34, 9, 1, C_SUIT_DARK)
	_rect(img, 27, 32, 3, 3, C_FUR)
	_px(img, 29, 34, C_FUR_LIGHT)

	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


func _draw_tanks(img: Image, tank_count: int) -> void:
	if tank_count >= 2:
		# 뒤쪽 탱크: 위로 6px, 오른쪽으로 2px 어긋나게 나란히 (아랫면 그림자가 경계선이 된다)
		_tank(img, 11, 8)
	_tank(img, 9, 14)
	# 고정 스트랩
	var top := 8 if tank_count >= 2 else 14
	for sx in [13, 19]:
		_rect(img, sx, top, 2, 20 - top, C_STRAP)
	# 레귤레이터 밸브 → 헬멧 호스
	_rect(img, 23, 15, 2, 3, C_METAL)
	_px(img, 25, 16, C_METAL_DARK)
	_px(img, 26, 17, C_METAL_DARK)


## 가로로 누운 산소통 하나 (14x6)
func _tank(img: Image, x: int, y: int) -> void:
	_rect(img, x + 1, y, 12, 6, C_TANK)
	_rect(img, x, y + 1, 14, 4, C_TANK)
	_rect(img, x + 1, y + 1, 11, 1, C_TANK_LIGHT)
	_rect(img, x + 1, y + 5, 12, 1, C_TANK_DARK)
	_rect(img, x + 13, y + 1, 1, 4, C_TANK_DARK)


func _draw_cat_face(img: Image, c: Vector2i) -> void:
	# 귀
	for i in 4:
		_rect(img, c.x - 6 + i, c.y - 8 + i, 4 - i, 1, C_FUR)
		_rect(img, c.x + 3, c.y - 8 + i, 4 - i, 1, C_FUR)
	_px(img, c.x - 5, c.y - 6, C_EAR_IN)
	_px(img, c.x + 4, c.y - 6, C_EAR_IN)
	# 머리
	_disc(img, c.x, c.y, 7, C_FUR)
	# 치즈 태비 줄무늬 (이마 3줄 + 볼 양옆)
	_rect(img, c.x - 3, c.y - 7, 1, 3, C_FUR_DARK)
	_rect(img, c.x, c.y - 7, 1, 4, C_FUR_DARK)
	_rect(img, c.x + 3, c.y - 7, 1, 3, C_FUR_DARK)
	_rect(img, c.x - 7, c.y - 1, 2, 1, C_FUR_DARK)
	_rect(img, c.x - 7, c.y + 1, 2, 1, C_FUR_DARK)
	_rect(img, c.x + 6, c.y - 1, 2, 1, C_FUR_DARK)
	_rect(img, c.x + 6, c.y + 1, 2, 1, C_FUR_DARK)
	# 주둥이
	_rect(img, c.x - 3, c.y + 2, 7, 3, C_FUR_LIGHT)
	_rect(img, c.x - 2, c.y + 5, 5, 1, C_FUR_LIGHT)
	# 눈
	_rect(img, c.x - 4, c.y - 2, 2, 3, C_EYE)
	_rect(img, c.x + 3, c.y - 2, 2, 3, C_EYE)
	_px(img, c.x - 4, c.y - 2, Color.WHITE)
	_px(img, c.x + 3, c.y - 2, Color.WHITE)
	# 코·입
	_rect(img, c.x, c.y + 2, 1, 1, C_EAR_IN)
	_px(img, c.x - 1, c.y + 3, C_FUR_DARK)
	_px(img, c.x + 1, c.y + 3, C_FUR_DARK)
	# 수염 (헬멧 안쪽까지)
	for wy in [c.y + 2, c.y + 4]:
		_rect(img, c.x - 9, wy, 3, 1, Color(1, 1, 1, 0.8))
		_rect(img, c.x + 7, wy, 3, 1, Color(1, 1, 1, 0.8))


# ───────────────────────── 글자 생물 ─────────────────────────

## 32x32 분홍 갓 + 하늘빛 촉수 해파리 (물속을 떠다니는 부유형)
func create_jellyfish_texture() -> ImageTexture:
	var img := _blank(32, 32)
	var pink := Color("ff8fc8")
	var sky := Color("8fdcff")
	# 갓: 원을 그린 뒤 아랫부분을 잘라 반구로
	_disc(img, 16, 15, 11, pink)
	img.fill_rect(Rect2i(0, 17, 32, 15), Color(0, 0, 0, 0))
	_rect(img, 5, 15, 22, 2, sky)                       # 갓 테두리
	_disc(img, 12, 9, 2, Color("ffd6ec"))               # 윤기
	_px(img, 11, 8, Color.WHITE)
	_rect(img, 12, 11, 1, 2, C_EYE)                     # 눈
	_rect(img, 19, 11, 1, 2, C_EYE)
	_px(img, 10, 13, Color("ff5fa8"))                   # 볼
	_px(img, 21, 13, Color("ff5fa8"))
	# 물결치는 촉수 5가닥 (하늘색/분홍 번갈아)
	for i in 5:
		var tx := 7 + i * 4 + (1 if i >= 3 else 0)
		for y in range(17, 30 - (i % 2) * 2):
			_px(img, tx + roundi(sin(y * 0.7 + i) * 1.2), y, sky if i % 2 == 0 else pink)
	_outline(img, Color("5a2b6e"))
	return ImageTexture.create_from_image(img)


## 32x24 보라 껍데기 + 노란 줄무늬 바닥 조개 (해저에 붙어 사는 바닥형)
func create_clam_texture() -> ImageTexture:
	var img := _blank(32, 24)
	var purple := Color("9b6bd6")
	var purple_d := Color("6b45a8")
	var yellow := Color("ffd84a")
	# 위 껍데기: 부채꼴 반원
	_disc(img, 16, 14, 12, purple)
	img.fill_rect(Rect2i(0, 15, 32, 9), Color(0, 0, 0, 0))
	for gx: int in [9, 13, 18, 22]:                     # 노란 부채 골 (가장자리일수록 짧게)
		var d := int(absi(16 - gx) / 3.0)
		_rect(img, gx, 5 + d, 1, 9 - d, yellow)
	_rect(img, 7, 3, 3, 1, Color("c9a6ff"))             # 윤기
	# 입 틈 + 진주
	_rect(img, 5, 15, 22, 1, Color("3a1f5c"))
	_disc(img, 16, 16, 2, Color("fff6d8"))
	# 아래 껍데기
	_rect(img, 4, 16, 24, 3, purple)
	_rect(img, 6, 19, 20, 2, purple_d)
	_rect(img, 10, 21, 12, 1, purple_d)
	_rect(img, 8, 17, 16, 1, yellow)
	_rect(img, 10, 17, 1, 1, C_EYE)                     # 눈
	_rect(img, 21, 17, 1, 1, C_EYE)
	_outline(img, Color("2e1748"))
	return ImageTexture.create_from_image(img)


## 26x26 밝은 진주빛 반투명 글자 방울 (음절 글자를 담는다)
func create_letter_orb_texture() -> ImageTexture:
	var img := _blank(26, 26)
	_disc(img, 13, 13, 12, Color(1.0, 0.97, 1.0, 0.55))      # 반투명 몸
	_disc(img, 15, 15, 8, Color(0.86, 0.82, 1.0, 0.25))      # 라벤더빛 진주 광택
	_ring(img, 13, 13, 12, Color(1, 1, 1, 0.95))             # 테두리
	_ring(img, 13, 13, 11, Color(0.8, 0.92, 1.0, 0.45))
	for p in [Vector2i(6, 8), Vector2i(7, 7), Vector2i(8, 6), Vector2i(7, 10)]:
		_px(img, p.x, p.y, Color.WHITE)                      # 반짝임
	_px(img, 19, 19, Color(1.0, 0.85, 0.95, 0.9))
	return ImageTexture.create_from_image(img)


# ───────────────────────── 포획 도구 ─────────────────────────

## 24x8 버블 작살 — 꼬리 물방울(하늘색) + 자루 + 노란 촉. 오른쪽을 향한다.
func create_harpoon_texture() -> ImageTexture:
	var img := _blank(24, 8)
	_ring(img, 3, 4, 2, Color("bff0ff"))                # 꼬리 물방울
	_px(img, 3, 4, Color(0.75, 0.93, 1.0, 0.5))
	_rect(img, 6, 3, 11, 2, Color("8fdcff"))            # 자루
	_rect(img, 6, 3, 11, 1, Color("d6f6ff"))
	for i in 7:                                          # 노란 촉 (삼각형)
		var half := 3 - int(i / 2.0)
		_rect(img, 16 + i, 4 - half, 1, maxi(1, half * 2), Color("ffd84a"))
	_px(img, 17, 3, Color("fff3a8"))
	_outline(img, Color("1b3d5c"))
	return ImageTexture.create_from_image(img)


## 24x24 무지개 테두리 뜰채 — 둥근 테(무지개) + 그물 + 아래로 뻗은 손잡이. 위쪽이 테.
func create_net_texture() -> ImageTexture:
	var img := _blank(24, 24)
	var c := Vector2(12, 9)
	for y in 18:                                         # 그물 (격자 무늬)
		for x in 24:
			var d := Vector2(x, y).distance_to(c)
			if d < 7.5 and (x + y) % 3 == 0:
				img.set_pixel(x, y, Color(1, 1, 1, 0.75))
	for y in 18:                                         # 무지개 테: 각도에 따라 색상환
		for x in 24:
			var d := Vector2(x, y).distance_to(c)
			if d >= 7.5 and d < 9.5:
				var hue := fposmod((Vector2(x, y) - c).angle() / TAU, 1.0)
				img.set_pixel(x, y, Color.from_hsv(hue, 0.75, 1.0))
	_rect(img, 11, 18, 2, 6, Color("a0652f"))            # 손잡이
	_rect(img, 11, 18, 1, 6, Color("c08347"))
	_outline(img, Color("2a1a3a"))
	return ImageTexture.create_from_image(img)


# ───────────────────────── 코스튬 오버레이 ─────────────────────────
# 48x48 투명 레이어. 캐릭터 스프라이트(오른쪽을 보는 48x48, 헬멧 중심 (33,23) 반지름 11,
# 목 링 x 22~24)에 그대로 겹쳐 입는다. 같은 규격의 다른 동물 캐릭터에도 공용.

const COSTUME_HELMET := Vector2i(33, 23)

## costume_id: "crown" / "explorer_hat" / "goggles" / "scarf". 모르는 id 나 "none" 이면 빈 레이어.
func create_costume_texture(costume_id: String) -> ImageTexture:
	var img := _blank(SPRITE_SIZE, SPRITE_SIZE)
	var h := COSTUME_HELMET
	match costume_id:
		"crown":
			# 헬멧 꼭대기(y 12) 위 황금 왕관: 띠 + 뾰족 3개 + 보석
			var gold := Color("ffd23f")
			_rect(img, h.x - 6, 8, 13, 4, gold)
			_rect(img, h.x - 6, 11, 13, 1, Color("c98a12"))
			for i in 3:
				var px := h.x - 6 + i * 6
				_rect(img, px, 5, 1, 3, gold)
				_rect(img, px - 1, 6, 3, 2, gold)
				_px(img, px, 4, Color("fff3a8"))
			_rect(img, h.x - 5, 8, 11, 1, Color("fff3a8"))
			_px(img, h.x - 3, 9, Color("ff4d6d"))
			_px(img, h.x, 9, Color("4dabf7"))
			_px(img, h.x + 3, 9, Color("51cf66"))
		"explorer_hat":
			# 갈색 탐험가 챙모자: 넓은 챙 + 둥근 꼭대기 + 진한 띠
			var brown := Color("a0652f")
			_rect(img, h.x - 11, 11, 23, 2, Color("8a5426"))
			_rect(img, h.x - 7, 5, 15, 6, brown)
			_rect(img, h.x - 6, 4, 13, 1, brown)
			_rect(img, h.x - 7, 9, 15, 2, Color("5a3a22"))
			_rect(img, h.x - 5, 5, 4, 1, Color("c08347"))
			_px(img, h.x + 5, 9, Color("ffd23f"))           # 띠 장식
		"goggles":
			# 무지개빛 별 수경: 두 눈(헬멧 안 고양이 눈) 위 무지개 테 + 끈
			for e in [Vector2i(h.x - 4, h.y - 1), Vector2i(h.x + 3, h.y - 1)]:
				for dy in range(-3, 4):
					for dx in range(-3, 4):
						var d := Vector2(dx, dy).length()
						if d <= 1.6:
							_px(img, e.x + dx, e.y + dy, Color(0.8, 0.95, 1.0, 0.55))
						elif d <= 3.2:
							var hue := fposmod(Vector2(dx, dy).angle() / TAU, 1.0)
							_px(img, e.x + dx, e.y + dy, Color.from_hsv(hue, 0.7, 1.0))
				_px(img, e.x - 1, e.y - 1, Color.WHITE)        # 별 반짝임
			_rect(img, h.x - 1, h.y - 1, 2, 1, Color("ff6bd5"))   # 콧등 다리
			_rect(img, h.x - 11, h.y - 2, 4, 2, Color("9775fa"))  # 뒤로 감기는 끈
		"scarf":
			# 빨간 히어로 머플러: 목 링을 감싸고 뒤로 휘날리는 꼬리
			var red := Color("d9342b")
			var red_d := Color("a01e1a")
			_rect(img, 20, 27, 8, 5, red)
			_rect(img, 20, 31, 8, 1, red_d)
			_rect(img, 21, 28, 6, 1, Color("ff6b5b"))
			for i in 12:                                        # 꼬리 (왼쪽 뒤로 물결)
				var tx := 19 - i
				var ty := 28 + roundi(sin(i * 0.8) * 1.5) + int(i / 4.0)
				_rect(img, tx, ty, 1, 3, red if i % 3 != 2 else red_d)
			_rect(img, 7, 31, 1, 2, Color("ffd23f"))            # 술
	if img.is_invisible():
		return ImageTexture.create_from_image(img)
	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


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

## 16x16 진주 — 흰 바탕에 분홍빛 그늘, 왼쪽 위 하이라이트, 은은한 분홍 반사.
func create_pearl_texture() -> ImageTexture:
	var img := _blank(16, 16)
	_disc(img, 8, 8, 6, Color("fbeef3"))
	for y in 16:                                         # 오른쪽 아래로 갈수록 분홍 그늘
		for x in 16:
			if img.get_pixel(x, y).a > 0.0 and x + y > 18:
				img.set_pixel(x, y, Color("f2cddb") if x + y < 22 else Color("e3b0c6"))
	_rect(img, 5, 4, 2, 2, Color.WHITE)                  # 하이라이트
	_px(img, 4, 6, Color.WHITE)
	_px(img, 10, 11, Color("ffd6e6"))                    # 분홍 반사
	_outline(img, Color("8a5a72"))
	return ImageTexture.create_from_image(img)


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


# ───────────────────────── 조명 텍스처 ─────────────────────────

## 심해 헬멧 라이트(PointLight2D)용 원형 그라데이션.
## 중심은 흰색 알파 1.0, 가장자리로 갈수록 smoothstep 곡선으로 알파 0.0 까지 부드럽게 감쇠한다.
func create_radial_light_texture(size: int = 256) -> ImageTexture:
	size = maxi(size, 2)
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := (size - 1) * 0.5
	var r := size * 0.5
	for y in size:
		for x in size:
			var d := Vector2(x - c, y - c).length() / r
			var a := clampf(1.0 - d, 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)


# ───────────────────────── 픽셀 헬퍼 ─────────────────────────

func _blank(w: int, h: int) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


func _blend(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, img.get_pixel(x, y).blend(c))


func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(0, 0, img.get_width(), img.get_height())), c)


func _disc(img: Image, cx: int, cy: int, r: int, c: Color) -> void:
	for dy in range(-r, r + 1):
		var half := int(sqrt(float(r * r - dy * dy)) + 0.35)
		_rect(img, cx - half, cy + dy, half * 2 + 1, 1, c)


func _ring(img: Image, cx: int, cy: int, r: int, c: Color) -> void:
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var d := sqrt(float(dx * dx + dy * dy))
			if d <= r + 0.35 and d > r - 0.75:
				_px(img, cx + dx, cy + dy, c)


## 실루엣 바깥 1px 을 어두운 외곽선으로 둘러 배경과 구분한다.
func _outline(img: Image, c: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var src := img.duplicate() as Image
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.05:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx >= 0 and ny >= 0 and nx < w and ny < h and src.get_pixel(nx, ny).a > 0.05:
					img.set_pixel(x, y, c)
					break


# ───────────────────────── 효과음 ─────────────────────────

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
