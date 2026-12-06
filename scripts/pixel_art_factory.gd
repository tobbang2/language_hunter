class_name PixelArtFactory
extends RefCounted
## 외부 이미지·오디오 파일 없이 코드로 도트 텍스처와 효과음을 만드는 팩토리.

const SPRITE_SIZE := 64
## 64x64 다이버 기준점 (오른쪽을 보고 수평으로 헤엄치는 그림). 코스튬 오버레이도 같은 좌표에 그린다.
const HELMET_C := Vector2i(45, 30)   # 유리 헬멧 중심
const HELMET_R := 14
const HEAD_R := 10
const EYE_L := Vector2i(40, 27)      # 왼쪽 눈 (2x3) 왼쪽 위
const EYE_R := Vector2i(49, 27)
## 캐릭터별 털 팔레트: [기본, 그늘, 밝은 주둥이, 귀 안쪽/볼]
const CHAR_PAL := {
	"cat": [Color("f0932b"), Color("c2611a"), Color("ffe2b8"), Color("ffa8b8")],
	"rabbit": [Color("f4f1ec"), Color("c9c2bb"), Color("ffffff"), Color("ffb3c6")],
	"otter": [Color("8a5a3c"), Color("5e3a22"), Color("e9cba7"), Color("d98f7a")],
	"koala": [Color("9aa3ad"), Color("6e7781"), Color("dfe4ea"), Color("f2c5d0")],
	"bear": [Color("a0652f"), Color("6b4423"), Color("e0b883"), Color("e89a8a")],
}

# 다이버 공용 팔레트 (털 색은 CHAR_PAL)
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
const C_EYE := Color("1a1a2e")
const C_GLASS := Color(0.75, 0.93, 1.0, 0.30)
const C_GLASS_RIM := Color(0.88, 0.97, 1.0, 0.95)
const C_GLINT := Color(1.0, 1.0, 1.0, 0.85)


# ───────────────────────── 다이버 텍스처 (64x64, 5종 캐릭터) ─────────────────────────

## 오른쪽을 보고 수평으로 헤엄치는 64x64 동물 다이버. char_id: cat/rabbit/otter/koala/bear, tank_count: 1 또는 2.
func create_diver_texture(char_id: String, tank_count: int) -> ImageTexture:
	var pal: Array = CHAR_PAL.get(char_id, CHAR_PAL["cat"])
	var img := _blank(SPRITE_SIZE, SPRITE_SIZE)
	_draw_tanks(img, clampi(tank_count, 1, 2))
	# 오리발 · 다리 · 몸통 (파란 잠수복)
	for fy in [26, 39]:
		_rect(img, 1, fy, 8, 9, C_FIN)
		_rect(img, 1, fy, 2, 9, C_FIN_DARK)
	for ly in [28, 40]:
		_rect(img, 9, ly, 10, 5, C_SUIT)
		_rect(img, 9, ly + 4, 10, 1, C_SUIT_DARK)
	_rect(img, 17, 26, 15, 19, C_SUIT)
	_rect(img, 16, 28, 1, 15, C_SUIT)
	_rect(img, 17, 41, 15, 4, C_SUIT_DARK)
	_rect(img, 19, 30, 12, 3, C_SUIT_LIGHT)
	# 헬멧 목 링
	_rect(img, 30, 24, 4, 20, C_METAL)
	_rect(img, 30, 24, 1, 20, C_METAL_DARK)
	# 유리 헬멧 + 얼굴
	var hc := HELMET_C
	_disc(img, hc.x, hc.y, HELMET_R, C_GLASS)
	_draw_face(img, char_id, pal)
	_ring(img, hc.x, hc.y, HELMET_R, C_GLASS_RIM)
	for p in [Vector2i(37, 20), Vector2i(38, 19), Vector2i(39, 18), Vector2i(40, 18), Vector2i(36, 22), Vector2i(36, 21)]:
		_blend(img, p.x, p.y, C_GLINT)
	_blend(img, 52, 38, C_GLINT)
	# 앞으로 뻗은 팔 + 털 앞발 (헬멧 앞에)
	_rect(img, 24, 43, 12, 4, C_SUIT)
	_rect(img, 24, 46, 12, 1, C_SUIT_DARK)
	_rect(img, 36, 43, 4, 4, pal[0])
	_px(img, 38, 45, pal[2])
	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


## (호환) 고양이 다이버
func create_cat_diver_texture(tank_count: int) -> ImageTexture:
	return create_diver_texture("cat", tank_count)


func _draw_tanks(img: Image, tank_count: int) -> void:
	if tank_count >= 2:
		_tank(img, 15, 9)                    # 뒤쪽 탱크 (위로 8px, 오른쪽으로 3px)
	_tank(img, 12, 17)
	var top := 9 if tank_count >= 2 else 17
	for sx in [17, 25]:                      # 고정 스트랩
		_rect(img, sx, top, 2, 26 - top, C_STRAP)
	_rect(img, 31, 19, 3, 4, C_METAL)        # 레귤레이터 → 헬멧 호스
	_px(img, 34, 21, C_METAL_DARK)
	_px(img, 35, 22, C_METAL_DARK)


## 가로로 누운 산소통 하나 (20x8)
func _tank(img: Image, x: int, y: int) -> void:
	_rect(img, x + 1, y, 18, 8, C_TANK)
	_rect(img, x, y + 1, 20, 6, C_TANK)
	_rect(img, x + 2, y + 1, 15, 2, C_TANK_LIGHT)
	_rect(img, x + 1, y + 7, 18, 1, C_TANK_DARK)
	_rect(img, x + 19, y + 1, 1, 6, C_TANK_DARK)


## 헬멧 안 얼굴: 귀(캐릭터별) → 머리 → 주둥이 → 눈·코·입·볼 → 캐릭터별 장식
func _draw_face(img: Image, char_id: String, pal: Array) -> void:
	var c := HELMET_C
	var fur: Color = pal[0]
	var dark: Color = pal[1]
	var light: Color = pal[2]
	var inner: Color = pal[3]
	match char_id:
		"rabbit":                            # 길쭉하게 선 두 귀
			for ex in [c.x - 6, c.x + 3]:
				_rect(img, ex, c.y - 15, 4, 8, fur)
				_rect(img, ex + 1, c.y - 14, 2, 6, inner)
		"koala":                             # 크고 둥근 복슬 귀
			for ex in [c.x - 9, c.x + 9]:
				_disc(img, ex, c.y - 6, 4, fur)
				_disc(img, ex, c.y - 6, 2, light)
		"otter":                             # 작고 둥근 귀
			for ex in [c.x - 8, c.x + 8]:
				_disc(img, ex, c.y - 8, 2, dark)
		"bear":                              # 둥근 곰 귀
			for ex in [c.x - 7, c.x + 7]:
				_disc(img, ex, c.y - 8, 3, fur)
				_disc(img, ex, c.y - 8, 1, inner)
		_:                                   # 고양이: 뾰족한 세모 귀
			for i in 5:
				_rect(img, c.x - 9 + i, c.y - 12 + i, 5 - i, 1, fur)
				_rect(img, c.x + 5, c.y - 12 + i, 5 - i, 1, fur)
			_px(img, c.x - 8, c.y - 10, inner)
			_px(img, c.x + 6, c.y - 10, inner)
	_disc(img, c.x, c.y, HEAD_R, fur)
	# 주둥이 (수달은 넓게)
	if char_id == "otter":
		_rect(img, c.x - 6, c.y + 1, 13, 6, light)
	else:
		_rect(img, c.x - 4, c.y + 2, 9, 4, light)
		_rect(img, c.x - 3, c.y + 6, 7, 1, light)
	# 눈 (2x3 + 반짝임)
	for e: Vector2i in [EYE_L, EYE_R]:
		_rect(img, e.x, e.y, 2, 3, C_EYE)
		_px(img, e.x, e.y, Color.WHITE)
	# 코·입
	if char_id == "koala":
		_rect(img, c.x - 1, c.y, 3, 4, Color("2b2b33"))
	elif char_id == "otter" or char_id == "bear":
		_rect(img, c.x - 1, c.y + 2, 3, 2, Color("2b2b33"))
	else:
		_rect(img, c.x, c.y + 2, 1, 1, inner)
	_px(img, c.x - 1, c.y + 4, dark)
	_px(img, c.x + 1, c.y + 4, dark)
	# 볼
	_rect(img, c.x - 8, c.y + 2, 2, 1, inner)
	_rect(img, c.x + 7, c.y + 2, 2, 1, inner)
	# 캐릭터별 장식
	match char_id:
		"cat":                               # 이마 줄무늬 + 수염
			for sx in [c.x - 3, c.x, c.x + 3]:
				_rect(img, sx, c.y - 10, 1, 4 if sx == c.x else 3, dark)
			for wy in [c.y + 3, c.y + 5]:
				_rect(img, c.x - 13, wy, 4, 1, Color(1, 1, 1, 0.8))
				_rect(img, c.x + 10, wy, 4, 1, Color(1, 1, 1, 0.8))
		"otter":                             # 수염
			for wy in [c.y + 3, c.y + 5]:
				_rect(img, c.x - 12, wy, 4, 1, Color(1, 1, 1, 0.7))
				_rect(img, c.x + 9, wy, 4, 1, Color(1, 1, 1, 0.7))
		"rabbit":                            # 앞니
			_rect(img, c.x, c.y + 5, 1, 2, Color.WHITE)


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


# ───────────────────────── 3부위 코스튬 오버레이 (64x64) ─────────────────────────
# 다이버와 같은 64x64 투명 캔버스·같은 기준점(HELMET_C, EYE_L/R)에 그려 그대로 겹쳐 입는다.
# 5종 캐릭터 모두 같은 규격이라 어떤 친구에게도 맞는다. 레이어 순서: outfit → face → hat.

## slot: "hat" / "face" / "outfit". 모르는 id·"none" 이면 빈 레이어.
func create_slot_costume_texture(slot: String, item_id: String) -> ImageTexture:
	var img := _blank(SPRITE_SIZE, SPRITE_SIZE)
	var c := HELMET_C
	var outline := true
	match [slot, item_id]:
		["hat", "crown"]:                    # 헬멧 위 황금 왕관 + 보석
			var gold := Color("ffd23f")
			_rect(img, c.x - 8, 11, 17, 5, gold)
			_rect(img, c.x - 8, 15, 17, 1, Color("c98a12"))
			_rect(img, c.x - 7, 11, 15, 1, Color("fff3a8"))
			for i in 3:
				var px := c.x - 8 + i * 8
				_rect(img, px, 7, 1, 4, gold)
				_rect(img, px - 1, 8, 3, 3, gold)
				_px(img, px, 6, Color("fff3a8"))
			_rect(img, c.x - 4, 12, 2, 2, Color("ff4d6d"))
			_rect(img, c.x, 12, 2, 2, Color("4dabf7"))
			_rect(img, c.x + 4, 12, 2, 2, Color("51cf66"))
		["hat", "explorer_hat"]:             # 넓은 챙 + 둥근 꼭대기 + 진한 띠
			_rect(img, c.x - 15, 14, 31, 3, Color("8a5426"))
			_rect(img, c.x - 9, 5, 19, 9, Color("a0652f"))
			_rect(img, c.x - 8, 4, 17, 1, Color("a0652f"))
			_rect(img, c.x - 9, 11, 19, 3, Color("5a3a22"))
			_rect(img, c.x - 7, 6, 5, 1, Color("c08347"))
			_rect(img, c.x + 6, 11, 2, 2, Color("ffd23f"))
		["hat", "gat"]:                      # 한국 전통 갓: 아주 넓은 얇은 챙 + 높은 원통 + 구슬 갓끈
			var black := Color(0.1, 0.1, 0.13, 0.95)
			_rect(img, c.x - 18, 15, 37, 2, Color(0.12, 0.12, 0.15, 0.85))
			_rect(img, c.x - 6, 3, 13, 12, black)
			_rect(img, c.x - 5, 2, 11, 1, black)
			_rect(img, c.x - 5, 4, 1, 9, Color(0.35, 0.35, 0.42, 0.9))   # 윤기
			_rect(img, c.x - 6, 12, 13, 1, Color(0.25, 0.25, 0.3, 0.95))
			for k in 8:                                                  # 갓끈 (호박 구슬)
				_rect(img, c.x + 12 - k, 18 + k * 3, 2, 2, Color("d9a441"))
		["face", "goggles"]:                 # 무지개빛 별 수경
			for e: Vector2i in [EYE_L, EYE_R]:
				var ec := e + Vector2i(1, 1)
				for dy in range(-4, 5):
					for dx in range(-4, 5):
						var d := Vector2(dx, dy).length()
						if d <= 2.2:
							_px(img, ec.x + dx, ec.y + dy, Color(0.8, 0.95, 1.0, 0.5))
						elif d <= 4.2:
							_px(img, ec.x + dx, ec.y + dy, Color.from_hsv(fposmod(Vector2(dx, dy).angle() / TAU, 1.0), 0.7, 1.0))
				_px(img, ec.x - 1, ec.y - 2, Color.WHITE)
			_rect(img, c.x - 1, c.y - 2, 3, 1, Color("ff6bd5"))
			_rect(img, c.x - 14, c.y - 3, 6, 2, Color("9775fa"))
		["face", "heart_glasses"]:           # 하트 선글라스
			var red := Color("ff4d8d")
			for e: Vector2i in [EYE_L, EYE_R]:
				var hx := e.x - 3
				var hy := e.y - 2
				_rect(img, hx, hy, 3, 2, red)
				_rect(img, hx + 5, hy, 3, 2, red)
				_rect(img, hx - 1, hy + 1, 10, 3, red)
				_rect(img, hx, hy + 4, 8, 1, red)
				_rect(img, hx + 1, hy + 5, 6, 1, red)
				_rect(img, hx + 2, hy + 6, 4, 1, red)
				_rect(img, hx + 3, hy + 7, 2, 1, red)
				_px(img, hx + 1, hy + 1, Color("ffd0e0"))
			_rect(img, c.x - 1, c.y - 2, 3, 1, Color("3a1f2e"))
			_rect(img, c.x - 14, c.y - 2, 5, 1, Color("3a1f2e"))
		["face", "blush"]:                   # 반짝이 볼터치 (부드럽게 — 외곽선 없이)
			outline = false
			for bx in [c.x - 9, c.x + 6]:
				_rect(img, bx, c.y + 2, 4, 2, Color(1.0, 0.45, 0.6, 0.85))
				_px(img, bx + 1, c.y + 2, Color(1, 0.8, 0.88, 0.95))
			for st in [Vector2i(c.x - 12, c.y - 1), Vector2i(c.x + 11, c.y + 6), Vector2i(c.x + 9, c.y - 2)]:
				_px(img, st.x, st.y, Color("fff27a"))
				_px(img, st.x - 1, st.y, Color(1, 1, 1, 0.9))
				_px(img, st.x + 1, st.y, Color(1, 1, 1, 0.9))
				_px(img, st.x, st.y - 1, Color(1, 1, 1, 0.9))
				_px(img, st.x, st.y + 1, Color(1, 1, 1, 0.9))
		["outfit", "scarf"]:                 # 빨간 히어로 머플러 (목에 감고 뒤로 휘날림)
			var red := Color("d9342b")
			var red_d := Color("a01e1a")
			# 헬멧과 몸이 만나는 목(링 x 30~33, y 24~)을 감싸고, 등 위로 길게 휘날린다
			_rect(img, 28, 24, 8, 8, red)
			_rect(img, 28, 31, 8, 1, red_d)
			_rect(img, 29, 25, 6, 1, Color("ff6b5b"))
			for i in 16:
				var tx := 27 - i
				var ty := 25 + roundi(sin(i * 0.7) * 2.0) - int(i / 6.0)
				_rect(img, tx, ty, 1, 4, red if i % 3 != 2 else red_d)
			_rect(img, 11, 22, 1, 3, Color("ffd23f"))
		["outfit", "turtle_shell"]:          # 거북이 등껍질 백팩 (등 위 초록 돔 + 육각 무늬)
			var green := Color("5aa344")
			for dy in range(-9, 4):
				var half := int(sqrt(maxf(0.0, 1.0 - pow(dy / 9.5, 2.0))) * 13.0)
				_rect(img, 23 - half, 24 + dy, half * 2 + 1, 1, green)
			_rect(img, 11, 27, 25, 2, Color("c9b45a"))
			for hx in [16, 23, 30]:
				_rect(img, hx - 2, 18, 5, 1, Color("2f5f2a"))
				_rect(img, hx - 3, 19, 1, 4, Color("2f5f2a"))
				_rect(img, hx + 3, 19, 1, 4, Color("2f5f2a"))
				_rect(img, hx - 2, 23, 5, 1, Color("2f5f2a"))
			_rect(img, 14, 16, 4, 1, Color("8fd07a"))
		["outfit", "angel_wings"]:           # 등에서 위·뒤로 펼친 하얀 천사 날개
			for i in 6:
				var wx := 22 - i * 3
				var wy := 4 + i * 3
				_rect(img, wx, wy, 14 - i, 3, Color.WHITE)
				_rect(img, wx, wy + 2, 14 - i, 1, Color("d6e4f0"))
			_rect(img, 20, 20, 8, 5, Color.WHITE)
			_px(img, 24, 6, Color("fff8c0"))
		["outfit", "hanbok_vest"]:           # 푸른 전통 쾌자: 몸을 덮는 소매 없는 긴 조끼 + 흰 동정 + 붉은 고름
			var jade := Color("2a8fa0")
			var jade_d := Color("1b5e6b")
			_rect(img, 15, 25, 18, 21, jade)           # 몸판
			for i in 6:                                # 뒤로 길게 늘어진 자락
				_rect(img, 14 - i, 30 + i, 2, 16 - i * 2, jade)
			_rect(img, 15, 25, 18, 1, jade_d)
			_rect(img, 15, 44, 18, 2, jade_d)          # 단
			_rect(img, 27, 25, 2, 20, jade_d)          # 앞섶 선
			_rect(img, 28, 25, 4, 3, Color("f4f1ec"))  # 흰 동정(깃)
			_rect(img, 25, 33, 3, 2, Color("d9342b"))  # 고름 매듭
			_rect(img, 24, 35, 2, 6, Color("d9342b"))
			_rect(img, 27, 35, 1, 5, Color("b8241c"))
			_rect(img, 17, 27, 6, 1, Color("5fc0cf"))  # 윤기
		# ── 오마주 스페셜 코스튬 (메이플스토리·던전앤파이터 풍) ──
		["hat", "orange_mushroom"]:          # 주황버섯 갓: 주황 둥근 갓 + 흰 물방울 무늬
			_dome(img, c.x, 16, 14, 12, Color("f08a24"))
			_rect(img, c.x - 14, 15, 29, 2, Color("c4560f"))
			_rect(img, c.x - 9, 6, 6, 1, Color("ffb85c"))
			for d: Vector2i in [Vector2i(-7, 10), Vector2i(1, 7), Vector2i(7, 11), Vector2i(-1, 12)]:
				_rect(img, c.x + d.x, d.y, 3, 3, Color.WHITE)
		["hat", "pink_bean"]:                # 핑크빈 후드: 분홍 후드 + 쫑긋 귀 + 노란 뿔
			_dome(img, c.x, 16, 13, 9, Color("ff8fbf"))
			_rect(img, c.x - 13, 15, 27, 2, Color("d9588f"))
			for ex in [c.x - 11, c.x + 6]:   # 귀
				_rect(img, ex, 3, 5, 6, Color("ff8fbf"))
				_rect(img, ex + 1, 4, 3, 4, Color("ffd0e4"))
			_rect(img, c.x - 1, 2, 3, 4, Color("ffd23f"))   # 뿔
			_rect(img, c.x, 0, 1, 2, Color("ffd23f"))
			_rect(img, c.x - 6, 9, 4, 1, Color("ffc2dd"))
		["hat", "yeti"]:                     # 예티 인형탈: 하얀 털 후드 + 파란 뿔
			var fur := Color("f4f8ff")
			_dome(img, c.x, 17, 14, 12, fur)
			for fx in range(c.x - 13, c.x + 14, 4):     # 삐죽삐죽 털 가장자리
				_rect(img, fx, 17, 3, 2, fur)
			_rect(img, c.x - 14, 16, 29, 1, Color("c5d3ea"))
			for hx in [c.x - 7, c.x + 5]:    # 파란 뿔
				_rect(img, hx, 2, 3, 6, Color("3d9bff"))
				_rect(img, hx + 1, 0, 1, 2, Color("3d9bff"))
				_rect(img, hx, 3, 1, 3, Color("9ccfff"))
			_rect(img, c.x - 8, 9, 5, 1, Color("c5d3ea"))
		["hat", "danjin_jar"]:               # 단진 항아리: 황토색 항아리 + 눈구멍 2개
			var clay := Color("c98a3c")
			_rect(img, c.x - 8, 3, 17, 3, Color("a86b24"))    # 아가리
			_rect(img, c.x - 7, 2, 15, 1, Color("a86b24"))
			_rect(img, c.x - 10, 6, 21, 10, clay)
			_rect(img, c.x - 11, 9, 23, 5, clay)
			_rect(img, c.x - 9, 6, 3, 8, Color("e3a85a"))      # 윤기
			_rect(img, c.x - 10, 15, 21, 1, Color("8a5420"))
			for ex in [c.x - 5, c.x + 3]:                      # 눈구멍
				_rect(img, ex, 8, 4, 5, Color("2a1608"))
				_rect(img, ex + 1, 9, 1, 1, Color("ffe08a"))
			_rect(img, c.x + 6, 5, 1, 4, Color("8a5420"))      # 금
		["hat", "warrior_band"]:             # 무사 머리띠: 이마를 두른 하얀 띠 + 뒤로 뻗은 매듭 끈
			_rect(img, c.x - 8, 21, 17, 3, Color.WHITE)
			_rect(img, c.x - 8, 23, 17, 1, Color("c9d3e0"))
			_rect(img, c.x - 11, 20, 4, 5, Color.WHITE)         # 매듭
			_rect(img, c.x - 10, 22, 2, 2, Color("c9d3e0"))
			for i in 11:                                        # 휘날리는 끈 두 가닥
				_rect(img, c.x - 12 - i, 20 + roundi(sin(i * 0.6) * 2.0) - i / 6, 1, 2, Color.WHITE)
				_rect(img, c.x - 12 - i, 23 + roundi(sin(i * 0.6 + 1.5) * 2.0) + i / 5, 1, 2, Color("e6ecf4"))
		["hat", "mage_hat"]:                 # 마도학자 마녀모자: 진보라 큰 뾰족모자 + 별 + 금 띠
			var pur := Color("4b1f8f")
			_rect(img, c.x - 17, 15, 35, 3, Color("35166b"))    # 넓은 챙
			for i in 15:                                        # 뾰족한 원뿔 (끝이 뒤로 살짝 휘어짐)
				var half := maxi(1, int((15 - i) * 0.62))
				_rect(img, c.x - half - i / 5, 15 - i, half * 2 + 1, 1, pur)
			_rect(img, c.x - 10, 12, 21, 3, Color("ffd23f"))    # 금 띠
			_rect(img, c.x + 1, 12, 3, 3, Color("fff3a8"))      # 버클
			_rect(img, c.x - 5, 6, 1, 3, Color("ffe066"))       # 별
			_rect(img, c.x - 6, 7, 3, 1, Color("ffe066"))
			_rect(img, c.x + 3, 3, 1, 3, Color("fff3a8"))
			_rect(img, c.x + 2, 4, 3, 1, Color("fff3a8"))
		["outfit", "mage_cape"]:             # 마도학자 별빛망토: 등 뒤로 흐르는 보라 망토 + 별
			var cape := Color("3a1c7a")
			for i in 22:
				var x := 31 - i
				_rect(img, x, 24 + i / 5, 1, 10 + i / 2, cape if i % 5 != 4 else Color("5a34b0"))
			_rect(img, 28, 24, 6, 3, Color("ffd23f"))           # 목 걸쇠
			_rect(img, 30, 26, 2, 3, Color("fff3a8"))
			for s: Vector2i in [Vector2i(22, 34), Vector2i(15, 42), Vector2i(24, 46), Vector2i(11, 36)]:
				_rect(img, s.x, s.y - 1, 1, 3, Color("ffe066"))
				_rect(img, s.x - 1, s.y, 3, 1, Color("ffe066"))
		["outfit", "snail_shell"]:           # 달팽이 등껍질: 빨간 소용돌이 껍질
			var sc := Vector2i(21, 26)
			_disc(img, sc.x, sc.y, 10, Color("d9342b"))
			_ring(img, sc.x, sc.y, 7, Color("ff8a5c"))
			_ring(img, sc.x, sc.y, 4, Color("8f1d18"))
			_disc(img, sc.x, sc.y, 1, Color("ffd0a8"))
			_rect(img, sc.x - 10, sc.y + 7, 6, 3, Color("f4c27a"))   # 몸통 살색 받침
		["face", "gunner_goggles"]:          # 거너 고글과 머플러: 이마 위 비행사 고글 + 붉은 머플러
			for gx in [c.x - 7, c.x + 2]:
				_rect(img, gx, 19, 7, 6, Color("7a4a1e"))       # 가죽 테
				_rect(img, gx + 1, 20, 5, 4, Color("7fe0f0"))   # 렌즈
				_rect(img, gx + 1, 20, 2, 1, Color.WHITE)
			_rect(img, c.x - 14, 21, 7, 2, Color("5a3414"))     # 머리 뒤로 가는 끈
			var red := Color("c8262e")
			_rect(img, 28, 24, 8, 7, red)                       # 목에 두른 머플러
			_rect(img, 28, 27, 8, 1, Color("f2f2f2"))
			_rect(img, 28, 30, 8, 1, Color("8f1a20"))
			for i in 13:                                        # 뒤로 휘날리는 꼬리
				_rect(img, 27 - i, 26 + roundi(sin(i * 0.7) * 2.0), 1, 4, red if i % 4 != 3 else Color("f2f2f2"))
		_:
			return ImageTexture.create_from_image(img)
	if outline:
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


# ───────────────────────── 장식 바다생물 · 보물상자 ─────────────────────────

## 중층 장식 생물 (오른쪽을 본다). kind: "fish"(variant 0~2 색), "turtle", "seahorse",
## "ray"(variant 0/1 = 날개 펄럭임 프레임), "clownfish". 글자 방울이 없는 작은 순수 장식이다.
func create_sea_life_texture(kind: String, variant: int = 0) -> ImageTexture:
	var img: Image
	match kind:
		"turtle":                            # 20x14 아기 바다거북
			img = _blank(20, 14)
			_disc(img, 9, 7, 5, Color("7cc95a"))
			_rect(img, 5, 5, 9, 1, Color("4f8f3a"))
			_rect(img, 8, 3, 1, 8, Color("4f8f3a"))
			_rect(img, 15, 5, 4, 4, Color("b8e09a"))         # 머리
			_px(img, 17, 6, C_EYE)
			_rect(img, 4, 11, 4, 2, Color("b8e09a"))         # 지느러미발
			_rect(img, 11, 11, 4, 2, Color("b8e09a"))
			_rect(img, 1, 6, 3, 2, Color("b8e09a"))
		"seahorse":                          # 12x18 작은 해마
			img = _blank(12, 18)
			var orange := Color("ff9f6b")
			_rect(img, 4, 1, 5, 4, orange)                   # 머리
			_rect(img, 9, 3, 3, 2, orange)                   # 주둥이
			_px(img, 6, 2, C_EYE)
			_rect(img, 3, 5, 5, 6, orange)                   # 몸
			_rect(img, 4, 6, 2, 4, Color("ffc2d4"))          # 배 (분홍빛)
			_rect(img, 4, 11, 3, 3, orange)
			_rect(img, 5, 14, 2, 2, orange)                  # 말린 꼬리
			_rect(img, 3, 15, 2, 2, orange)
			_px(img, 2, 7, Color("ffd0b0"))                  # 등지느러미
		"ray":                               # 24x12 얼룩 가오리 (2프레임)
			img = _blank(24, 12)
			var blue := Color("4a7fc0")
			var up := variant == 0
			for i in 9:
				var half := 9 - i
				var yy := 6 - (1 if up and i < 5 else 0) + (1 if not up and i < 5 else 0)
				_rect(img, 3 + i, yy - int(half / 2.0), 1, half + 1, blue)
				_rect(img, 20 - i, yy - int(half / 2.0), 1, half + 1, blue)
			_rect(img, 11, 3, 3, 6, blue)
			_rect(img, 0, 6, 4, 1, Color("2f5f99"))          # 꼬리
			for p in [Vector2i(8, 5), Vector2i(15, 6), Vector2i(11, 7), Vector2i(17, 4)]:
				_px(img, p.x, p.y, Color("bfe9ff"))          # 하늘색 물방울 무늬
			_px(img, 14, 4, C_EYE)
		"clownfish":                         # 14x9 흰동가리
			img = _blank(14, 9)
			_disc(img, 7, 4, 4, Color("ff7a1a"))
			_rect(img, 3, 2, 8, 5, Color("ff7a1a"))
			_rect(img, 0, 2, 3, 5, Color("ff7a1a"))          # 꼬리
			for sx in [4, 8]:
				_rect(img, sx, 1, 1, 7, Color.WHITE)         # 하얀 세로 줄무늬
			_px(img, 11, 3, C_EYE)
		_:                                   # 12x8 열대어 (노랑·산호색·하늘색)
			img = _blank(12, 8)
			var col: Color = [Color("ffd23f"), Color("ff8a7a"), Color("7fd8ff")][clampi(variant, 0, 2)]
			_disc(img, 6, 4, 3, col)
			_rect(img, 3, 2, 6, 4, col)
			_rect(img, 0, 2, 3, 4, col.darkened(0.15))       # 꼬리
			_rect(img, 5, 1, 2, 1, col.lightened(0.3))
			_px(img, 9, 3, C_EYE)
	_outline(img, Color(0.06, 0.13, 0.25, 0.85))
	return ImageTexture.create_from_image(img)


## 28x22 보물상자. opened=true 면 뚜껑이 열리고 금화가 보인다.
func create_chest_texture(opened: bool) -> ImageTexture:
	var img := _blank(28, 22)
	var wood := Color("8a5426")
	var gold := Color("ffd23f")
	_rect(img, 2, 10, 24, 11, wood)                      # 몸통
	_rect(img, 2, 10, 24, 2, gold)
	_rect(img, 2, 19, 24, 2, Color("5a3a22"))
	_rect(img, 12, 12, 4, 5, gold)                       # 자물쇠
	if opened:
		_rect(img, 4, 7, 20, 4, Color("ffe066"))         # 금화 더미
		for x in [6, 11, 16, 21]:
			_px(img, x, 7, Color("fff3a8"))
		_rect(img, 3, 0, 22, 5, wood)                    # 뒤로 젖힌 뚜껑
		_rect(img, 3, 4, 22, 1, gold)
	else:
		_rect(img, 2, 3, 24, 8, wood)                    # 둥근 뚜껑
		_rect(img, 4, 1, 20, 2, wood)
		_rect(img, 2, 8, 24, 2, gold)
		_rect(img, 13, 3, 2, 6, gold)
		_rect(img, 5, 3, 4, 1, Color("b07040"))
	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


## 잔잔한 8초 수중 BGM 루프: 오르골·마림바 느낌 펜타토닉 멜로디 + 부드러운 낮은 음. LOOP_FORWARD.
## 각 음을 자기 구간에만 더해(빠름) 8초를 넘친 꼬리는 처음으로 감아 이음새 없이 반복된다.
func create_underwater_bgm() -> AudioStreamWAV:
	var rate := 22050
	var total := rate * 8
	var buf := PackedFloat32Array()
	buf.resize(total)
	# C 장조 펜타토닉 (C5 D5 E5 G5 A5 C6), 0.5초 간격 16음
	var scale := [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5]
	var melody := [0, 2, 4, 2, 3, 1, 2, -1, 0, 2, 4, 5, 4, 2, 3, -1]
	var notes: Array = []                                # [시작초, Hz, 길이, 볼륨]
	for i in melody.size():
		if melody[i] >= 0:
			notes.append([i * 0.5, scale[melody[i]], 1.4, 0.16])
	for b in [[0.0, 130.81], [2.0, 110.0], [4.0, 130.81], [6.0, 98.0]]:   # 낮은 음 C3 A2 C3 G2
		notes.append([b[0], b[1], 2.4, 0.09])
	for n in notes:
		var start := int(float(n[0]) * rate)
		var length := int(float(n[2]) * rate)
		var f: float = n[1]
		var vol: float = n[3]
		for k in length:
			var t := float(k) / rate
			var env := minf(1.0, t / 0.01) * exp(-t * (4.0 if f > 400.0 else 1.6))
			var s := (sin(TAU * f * t) + 0.25 * sin(TAU * f * 4.0 * t) * exp(-t * 8.0)) * env * vol
			buf[(start + k) % total] += s                # 넘친 꼬리는 처음으로 (끊김 없는 루프)
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in total:
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var wav := _make_wav(data, rate)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = total
	return wav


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

# ───────────────────────── 단어 스티커 아이콘 (28x28) ─────────────────────────

const WORD_ICON_SIZE := 28
const ICON_EDGE := Color("16324a")


## 단어(word_key)에 어울리는 28x28 도트 그림. WordDatabase 에 새 단어를 추가해도 에러 없이
## 그림이 아직 없는 단어는 노란 별빛 스티커로 대신 보여 준다.
func create_word_icon(word_key: String) -> ImageTexture:
	var img := _blank(WORD_ICON_SIZE, WORD_ICON_SIZE)
	match word_key:
		"가":                                 # 바닷가: 파도 + 모래 + 조가비
			_rect(img, 2, 5, 24, 11, Color("3ab4e0"))
			_rect(img, 2, 9, 24, 2, Color("8fe0ff"))
			_rect(img, 2, 14, 24, 2, Color.WHITE)
			_rect(img, 2, 16, 24, 8, Color("f2d58a"))
			_rect(img, 2, 22, 24, 2, Color("d9b45a"))
			_disc(img, 19, 20, 2, Color("ffb3c6"))
			_px(img, 7, 19, Color("c98a3c"))
			_px(img, 10, 21, Color("c98a3c"))
		"나":                                 # 나 = 고양이 얼굴
			_rect(img, 4, 3, 6, 8, Color("f0932b"))
			_rect(img, 18, 3, 6, 8, Color("f0932b"))
			_rect(img, 6, 5, 2, 4, Color("ffa8b8"))
			_rect(img, 20, 5, 2, 4, Color("ffa8b8"))
			_disc(img, 14, 15, 10, Color("f0932b"))
			_rect(img, 9, 20, 10, 5, Color("ffe2b8"))
			_rect(img, 8, 12, 3, 4, C_EYE)
			_rect(img, 17, 12, 3, 4, C_EYE)
			_px(img, 8, 12, Color.WHITE)
			_px(img, 17, 12, Color.WHITE)
			_rect(img, 13, 18, 3, 2, Color("ff7b9c"))
		"다":                                 # 다 = 모두: 알록달록 진주 더미
			for p: Array in [[9, 20, "ffb3c6"], [19, 20, "8fd7ff"], [14, 13, "fff27a"], [5, 21, "b9a6ff"], [23, 21, "9be8b0"]]:
				_disc(img, p[0], p[1], 4, Color(p[2]))
				_px(img, p[0] - 2, p[1] - 2, Color.WHITE)
		"소":                                 # 소: 얼룩소 얼굴
			_rect(img, 3, 6, 4, 3, Color("fff3d6"))
			_rect(img, 21, 6, 4, 3, Color("fff3d6"))
			_rect(img, 2, 8, 5, 4, Color("f4f1ec"))
			_rect(img, 21, 8, 5, 4, Color("f4f1ec"))
			_rect(img, 7, 4, 14, 14, Color("f4f1ec"))
			_rect(img, 7, 4, 5, 5, Color("3a3f4a"))
			_rect(img, 17, 11, 4, 4, Color("3a3f4a"))
			_rect(img, 8, 11, 2, 3, C_EYE)
			_rect(img, 18, 8, 2, 2, C_EYE)
			_rect(img, 6, 17, 16, 8, Color("ffb3c6"))
			_rect(img, 9, 20, 2, 3, Color("c2506f"))
			_rect(img, 17, 20, 2, 3, Color("c2506f"))
		"물":                                 # 물방울
			_dome(img, 14, 13, 5, 9, Color("3ab4e0"))
			_disc(img, 14, 18, 8, Color("3ab4e0"))
			_rect(img, 9, 15, 3, 6, Color("a8e8ff"))
			_rect(img, 18, 20, 3, 3, Color("1f86b8"))
		"배":                                 # 돛단배
			_rect(img, 14, 3, 2, 17, Color("6b4423"))
			_rect(img, 16, 4, 9, 11, Color.WHITE)
			_rect(img, 5, 8, 9, 11, Color("f4f1ec"))
			_rect(img, 16, 14, 9, 1, Color("c9d3e0"))
			_rect(img, 3, 20, 22, 4, Color("d9342b"))
			_rect(img, 5, 24, 18, 1, Color("a01e1a"))
			_rect(img, 3, 20, 22, 1, Color("ff7b6b"))
		"바다":                               # 바다: 해와 파도
			_disc(img, 20, 7, 4, Color("ffd23f"))
			_rect(img, 2, 12, 24, 14, Color("3ab4e0"))
			_rect(img, 2, 17, 24, 4, Color("2a8cc4"))
			_rect(img, 2, 22, 24, 4, Color("1f6aa5"))
			for x in [4, 12, 20]:
				_rect(img, x, 13, 5, 1, Color.WHITE)
				_rect(img, x + 4, 18, 4, 1, Color("8fe0ff"))
		"고래":                               # 고래
			_disc(img, 12, 16, 9, Color("3d7bd6"))
			_rect(img, 3, 16, 18, 8, Color("3d7bd6"))
			_rect(img, 4, 20, 16, 5, Color("e6f0ff"))
			_rect(img, 20, 10, 3, 6, Color("3d7bd6"))
			_rect(img, 22, 7, 4, 4, Color("3d7bd6"))
			_rect(img, 24, 5, 2, 3, Color("3d7bd6"))
			_rect(img, 7, 13, 2, 2, C_EYE)
			_rect(img, 9, 5, 2, 4, Color("a8e8ff"))
			_rect(img, 6, 3, 2, 3, Color("a8e8ff"))
			_rect(img, 12, 3, 2, 3, Color("a8e8ff"))
		"상어":                               # 상어
			_rect(img, 3, 13, 22, 9, Color("8a98ab"))
			_rect(img, 5, 11, 16, 2, Color("8a98ab"))
			_rect(img, 4, 19, 20, 4, Color("e6edf5"))
			for i in 6:
				_rect(img, 12 + i, 12 - i, 1, i + 1, Color("8a98ab"))
			_rect(img, 24, 10, 3, 5, Color("8a98ab"))
			_rect(img, 24, 21, 3, 4, Color("8a98ab"))
			_rect(img, 6, 15, 2, 2, C_EYE)
			for i in 4:
				_px(img, 4 + i * 2, 21, Color.WHITE)
			_rect(img, 3, 20, 1, 2, Color("c0392b"))
		"문어":                               # 문어
			_dome(img, 14, 14, 9, 11, Color("b86ad9"))
			_rect(img, 5, 13, 18, 5, Color("b86ad9"))
			for x in [5, 10, 15, 20]:
				_rect(img, x, 17, 3, 8, Color("b86ad9"))
			_rect(img, 3, 22, 3, 3, Color("b86ad9"))
			_rect(img, 22, 22, 3, 3, Color("b86ad9"))
			_rect(img, 9, 10, 4, 5, Color.WHITE)
			_rect(img, 16, 10, 4, 5, Color.WHITE)
			_rect(img, 11, 12, 2, 3, C_EYE)
			_rect(img, 17, 12, 2, 3, C_EYE)
			_rect(img, 8, 4, 5, 1, Color("e0a8f2"))
		"조개":                               # 조개 (부채꼴 껍데기 + 진주)
			_dome(img, 14, 20, 11, 15, Color("ffb3c6"))
			_rect(img, 4, 19, 20, 5, Color("e88aa8"))
			for x in [7, 11, 14, 17, 21]:
				_rect(img, x, 9, 1, 11, Color("e88aa8"))
			_rect(img, 9, 7, 4, 1, Color("ffd9e4"))
			_disc(img, 14, 22, 2, Color.WHITE)
		"새우":                               # 새우
			for p: Array in [[19, 7, 5], [20, 12, 5], [17, 17, 5], [12, 20, 4], [7, 18, 3]]:
				_disc(img, p[0], p[1], p[2], Color("ff8a5c"))
			_rect(img, 3, 17, 4, 6, Color("ff8a5c"))
			_rect(img, 1, 21, 5, 3, Color("ff8a5c"))
			_rect(img, 19, 5, 2, 2, C_EYE)
			_rect(img, 23, 2, 1, 4, Color("ffb89a"))
			_rect(img, 25, 3, 1, 5, Color("ffb89a"))
			_rect(img, 17, 9, 6, 1, Color("d9552a"))
			_rect(img, 17, 14, 6, 1, Color("d9552a"))
		"게살":                               # 게(살): 빨간 꽃게
			_disc(img, 14, 17, 9, Color("e0402f"))
			_rect(img, 5, 17, 18, 6, Color("e0402f"))
			_rect(img, 3, 6, 6, 6, Color("ff6a50"))
			_rect(img, 19, 6, 6, 6, Color("ff6a50"))
			_rect(img, 5, 11, 2, 6, Color("e0402f"))
			_rect(img, 21, 11, 2, 6, Color("e0402f"))
			_rect(img, 5, 6, 2, 3, Color("16324a"))
			_rect(img, 21, 6, 2, 3, Color("16324a"))
			_rect(img, 10, 11, 3, 4, Color.WHITE)
			_rect(img, 16, 11, 3, 4, Color.WHITE)
			_rect(img, 11, 12, 2, 3, C_EYE)
			_rect(img, 17, 12, 2, 3, C_EYE)
			_rect(img, 3, 24, 4, 2, Color("e0402f"))
			_rect(img, 21, 24, 4, 2, Color("e0402f"))
		"거북":                               # 거북이
			_dome(img, 14, 20, 10, 12, Color("4a9e3a"))
			_rect(img, 4, 19, 20, 3, Color("7a5a2a"))
			for p: Array in [[10, 13], [17, 13], [13, 9]]:
				_rect(img, p[0], p[1], 3, 3, Color("8fd07a"))
			_rect(img, 22, 14, 5, 5, Color("a8d96a"))
			_px(img, 25, 15, C_EYE)
			_rect(img, 5, 22, 5, 4, Color("a8d96a"))
			_rect(img, 18, 22, 5, 4, Color("a8d96a"))
			_rect(img, 1, 20, 3, 2, Color("a8d96a"))
		"가오리":                             # 가오리: 마름모 몸 + 긴 꼬리
			for dy in range(-8, 9):
				var half := int((1.0 - absf(dy) / 9.0) * 12.0)
				_rect(img, 14 - half, 12 + dy, half * 2 + 1, 1, Color("5a7bd6"))
			_rect(img, 13, 19, 2, 8, Color("3d58a8"))
			_rect(img, 10, 10, 3, 3, Color.WHITE)
			_rect(img, 16, 10, 3, 3, Color.WHITE)
			_rect(img, 11, 11, 2, 2, C_EYE)
			_rect(img, 17, 11, 2, 2, C_EYE)
			_rect(img, 12, 16, 5, 2, Color("e6edff"))
		"해파리":                             # 해파리
			_dome(img, 14, 15, 11, 12, Color("ff9ed0"))
			_rect(img, 4, 14, 20, 2, Color("e0609e"))
			_rect(img, 8, 6, 5, 1, Color("ffd0e8"))
			for x in [6, 10, 14, 18, 22]:
				_rect(img, x, 16, 1, 8 + (x % 3), Color("ff9ed0"))
			_rect(img, 10, 10, 2, 2, C_EYE)
			_rect(img, 17, 10, 2, 2, C_EYE)
		"바지락":                             # 바지락: 회갈색 줄무늬 조개
			_disc(img, 14, 16, 10, Color("a89a86"))
			for r in [4, 7]:
				_ring(img, 14, 16, r, Color("6e6354"))
			_rect(img, 4, 18, 20, 7, Color("cfc4b0"))
			_rect(img, 4, 18, 20, 1, Color("6e6354"))
			_rect(img, 9, 9, 4, 1, Color("e6dccb"))
		"소라게":                             # 소라게: 소라껍데기 + 빨간 다리
			_disc(img, 11, 12, 8, Color("f2b56a"))
			_ring(img, 11, 12, 5, Color("c9783a"))
			_ring(img, 11, 12, 2, Color("c9783a"))
			_rect(img, 5, 18, 22, 4, Color("e85a3a"))
			_rect(img, 18, 11, 6, 8, Color("e85a3a"))
			_rect(img, 18, 7, 2, 4, Color("e85a3a"))
			_rect(img, 22, 7, 2, 4, Color("e85a3a"))
			_px(img, 18, 7, Color.WHITE)
			_px(img, 22, 7, Color.WHITE)
			for x in [6, 11, 16, 21]:
				_rect(img, x, 22, 2, 3, Color("c2331a"))
		"달팽이":                             # 달팽이
			_rect(img, 3, 20, 23, 5, Color("b8d96a"))
			_rect(img, 21, 12, 5, 9, Color("b8d96a"))
			_rect(img, 21, 8, 1, 5, Color("b8d96a"))
			_rect(img, 25, 8, 1, 5, Color("b8d96a"))
			_px(img, 21, 7, C_EYE)
			_px(img, 25, 7, C_EYE)
			_disc(img, 11, 13, 8, Color("c97a3a"))
			_ring(img, 11, 13, 5, Color("7a4a1e"))
			_ring(img, 11, 13, 2, Color("7a4a1e"))
			_rect(img, 6, 7, 4, 1, Color("e0a86a"))
		"복어찜":                             # 복어찜: 접시 위 복어 + 김
			_rect(img, 3, 21, 22, 3, Color("f4f1ec"))
			_rect(img, 5, 24, 18, 1, Color("c9d3e0"))
			_disc(img, 14, 14, 7, Color("f2c94c"))
			_rect(img, 10, 18, 9, 3, Color("fff3a8"))
			for p: Array in [[14, 5], [7, 8], [21, 8], [4, 14], [24, 14]]:
				_rect(img, p[0], p[1], 1, 2, Color("c9961a"))
			_rect(img, 10, 11, 3, 3, Color.WHITE)
			_rect(img, 16, 11, 3, 3, Color.WHITE)
			_rect(img, 11, 12, 2, 2, C_EYE)
			_rect(img, 17, 12, 2, 2, C_EYE)
			_rect(img, 13, 17, 3, 1, Color("c2331a"))
		"사자":                               # 사자: 갈기
			_disc(img, 14, 14, 13, Color("c97a1e"))
			_disc(img, 14, 15, 9, Color("f2b84a"))
			_rect(img, 10, 18, 8, 5, Color("ffe2b8"))
			_rect(img, 9, 12, 3, 3, C_EYE)
			_rect(img, 17, 12, 3, 3, C_EYE)
			_rect(img, 13, 17, 3, 2, Color("3a2a1a"))
		"판다":                               # 판다: 흑백 얼굴
			_disc(img, 6, 7, 4, Color("23232b"))
			_disc(img, 22, 7, 4, Color("23232b"))
			_disc(img, 14, 15, 11, Color.WHITE)
			_rect(img, 7, 11, 5, 6, Color("23232b"))
			_rect(img, 16, 11, 5, 6, Color("23232b"))
			_rect(img, 9, 13, 2, 2, Color.WHITE)
			_rect(img, 17, 13, 2, 2, Color.WHITE)
			_rect(img, 12, 19, 4, 3, Color("23232b"))
		"하마":                               # 하마: 큰 입
			_disc(img, 14, 13, 11, Color("9a8bc0"))
			_rect(img, 3, 15, 22, 10, Color("9a8bc0"))
			_rect(img, 4, 18, 20, 7, Color("ffb3c6"))
			_rect(img, 8, 17, 3, 3, Color("23232b"))
			_rect(img, 17, 17, 3, 3, Color("23232b"))
			_rect(img, 6, 3, 4, 4, Color("9a8bc0"))
			_rect(img, 18, 3, 4, 4, Color("9a8bc0"))
			_rect(img, 8, 9, 3, 3, C_EYE)
			_rect(img, 17, 9, 3, 3, C_EYE)
		"여우":                               # 여우: 뾰족귀 주황
			for i in 8:
				_rect(img, 3 + i, 2 + (7 - i), 1, i + 1, Color("f08a24"))
				_rect(img, 24 - i, 2 + (7 - i), 1, i + 1, Color("f08a24"))
			_disc(img, 14, 14, 10, Color("f08a24"))
			_rect(img, 5, 17, 18, 8, Color("fff3e0"))
			_rect(img, 14, 22, 1, 1, Color("fff3e0"))
			_rect(img, 8, 12, 3, 3, C_EYE)
			_rect(img, 17, 12, 3, 3, C_EYE)
			_rect(img, 13, 20, 3, 3, C_EYE)
		"오리":                               # 오리: 노란 오리
			_disc(img, 13, 18, 9, Color("ffd23f"))
			_rect(img, 3, 17, 5, 5, Color("ffd23f"))
			_disc(img, 17, 9, 6, Color("ffd23f"))
			_rect(img, 21, 9, 6, 3, Color("f28a1e"))
			_rect(img, 18, 7, 2, 2, C_EYE)
			_rect(img, 9, 17, 8, 4, Color("f0b81e"))
		"버스":                               # 버스: 노란 버스
			_rect(img, 2, 6, 24, 16, Color("ffc21f"))
			_rect(img, 4, 8, 5, 5, Color("a8e8ff"))
			_rect(img, 11, 8, 5, 5, Color("a8e8ff"))
			_rect(img, 18, 8, 6, 5, Color("a8e8ff"))
			_rect(img, 2, 16, 24, 2, Color("d9342b"))
			_disc(img, 8, 22, 3, Color("23232b"))
			_disc(img, 20, 22, 3, Color("23232b"))
			_px(img, 8, 22, Color("cccccc"))
			_px(img, 20, 22, Color("cccccc"))
		"택시":                               # 택시: 노랑 세단 + 지붕등
			_rect(img, 11, 3, 6, 3, Color.WHITE)
			_rect(img, 8, 6, 12, 6, Color("ffd23f"))
			_rect(img, 2, 12, 24, 9, Color("ffd23f"))
			_rect(img, 10, 7, 3, 4, Color("a8e8ff"))
			_rect(img, 15, 7, 3, 4, Color("a8e8ff"))
			for x in range(2, 26, 4):
				_rect(img, x, 17, 2, 2, C_EYE)
			_disc(img, 8, 22, 3, Color("23232b"))
			_disc(img, 20, 22, 3, Color("23232b"))
		"보트":                               # 보트: 빨간 모터보트
			_rect(img, 3, 14, 22, 2, Color.WHITE)
			_rect(img, 10, 7, 8, 7, Color("f4f1ec"))
			_rect(img, 12, 9, 4, 3, Color("a8e8ff"))
			_rect(img, 2, 16, 24, 5, Color("d9342b"))
			_rect(img, 4, 21, 20, 2, Color("a01e1a"))
			_rect(img, 2, 24, 24, 2, Color("3ab4e0"))
		"기차":                               # 기차: 증기기관차
			_rect(img, 3, 11, 14, 9, Color("3d7bd6"))
			_rect(img, 16, 6, 9, 14, Color("d9342b"))
			_rect(img, 18, 8, 5, 4, Color("a8e8ff"))
			_rect(img, 5, 6, 4, 5, C_EYE)
			_rect(img, 5, 3, 2, 2, Color("e6edf5"))
			_rect(img, 2, 20, 24, 2, C_EYE)
			for x in [7, 14, 21]:
				_disc(img, x, 22, 3, Color("f2c94c"))
		"트럭":                               # 트럭: 짐칸 + 운전석
			_rect(img, 2, 6, 15, 14, Color("4a9e3a"))
			_rect(img, 17, 11, 9, 9, Color("d9342b"))
			_rect(img, 20, 13, 4, 3, Color("a8e8ff"))
			_rect(img, 2, 18, 24, 2, C_EYE)
			_disc(img, 7, 22, 3, Color("23232b"))
			_disc(img, 21, 22, 3, Color("23232b"))
		"자동차":                             # 자동차: 빨간 승용차
			_rect(img, 8, 6, 12, 7, Color("e0402f"))
			_rect(img, 10, 8, 3, 4, Color("a8e8ff"))
			_rect(img, 15, 8, 3, 4, Color("a8e8ff"))
			_rect(img, 2, 13, 24, 8, Color("e0402f"))
			_rect(img, 2, 15, 3, 2, Color("fff27a"))
			_rect(img, 23, 15, 3, 2, Color("fff27a"))
			_disc(img, 8, 22, 3, Color("23232b"))
			_disc(img, 20, 22, 3, Color("23232b"))
		"자전거":                             # 자전거: 두 바퀴
			_ring(img, 7, 19, 5, Color("23232b"))
			_ring(img, 21, 19, 5, Color("23232b"))
			_rect(img, 7, 12, 8, 2, Color("3d7bd6"))
			_rect(img, 13, 12, 2, 8, Color("3d7bd6"))
			_rect(img, 15, 12, 6, 2, Color("3d7bd6"))
			_rect(img, 20, 8, 2, 11, Color("3d7bd6"))
			_rect(img, 19, 7, 5, 2, C_EYE)
			_rect(img, 5, 10, 5, 2, C_EYE)
		"비행기":                             # 비행기: 위에서 본 기체
			_rect(img, 12, 2, 5, 24, Color("e6edf5"))
			_rect(img, 3, 11, 23, 4, Color("3d7bd6"))
			_rect(img, 8, 22, 13, 3, Color("3d7bd6"))
			_rect(img, 13, 4, 3, 3, Color("a8e8ff"))
		"사과":                               # 사과
			_disc(img, 10, 16, 8, Color("e0302f"))
			_disc(img, 18, 16, 8, Color("e0302f"))
			_rect(img, 10, 10, 9, 12, Color("e0302f"))
			_rect(img, 14, 3, 2, 6, Color("6b4423"))
			_rect(img, 16, 4, 6, 4, Color("4a9e3a"))
			_rect(img, 7, 12, 2, 4, Color("ff8a7a"))
		"포도":                               # 포도: 보라 송이
			for p: Array in [[8, 11], [14, 11], [20, 11], [11, 17], [17, 17], [14, 23]]:
				_disc(img, p[0], p[1], 4, Color("8a4ad0"))
				_px(img, p[0] - 2, p[1] - 2, Color("d9b8ff"))
			_rect(img, 14, 2, 2, 5, Color("6b4423"))
			_rect(img, 16, 3, 6, 3, Color("4a9e3a"))
		"딸기":                               # 딸기
			for dy in 17:
				var half := int((1.0 - float(dy) / 18.0) * 11.0) + 1
				_rect(img, 14 - half, 8 + dy, half * 2, 1, Color("e0302f"))
			_rect(img, 7, 5, 14, 4, Color("4a9e3a"))
			_rect(img, 13, 3, 2, 3, Color("4a9e3a"))
			for p: Array in [[9, 12], [14, 12], [18, 14], [11, 17], [16, 19], [13, 23]]:
				_px(img, p[0], p[1], Color("fff27a"))
		"수박":                               # 수박 반쪽
			_dome(img, 14, 22, 12, 17, Color("2e8b3a"))
			_dome(img, 14, 21, 10, 14, Color("ff5a6a"))
			_rect(img, 3, 21, 22, 3, Color("2e8b3a"))
			_rect(img, 5, 21, 18, 1, Color("f4f1ec"))
			for p: Array in [[9, 17], [14, 14], [19, 17], [14, 19]]:
				_rect(img, p[0], p[1], 2, 2, C_EYE)
		"레몬":                               # 레몬
			_disc(img, 14, 14, 9, Color("ffe14a"))
			_rect(img, 2, 12, 5, 4, Color("ffe14a"))
			_rect(img, 21, 12, 5, 4, Color("ffe14a"))
			_rect(img, 9, 8, 4, 2, Color("fff7a8"))
			_rect(img, 14, 3, 6, 3, Color("4a9e3a"))
		"망고":                               # 망고
			_disc(img, 13, 15, 9, Color("ff9a2a"))
			_rect(img, 5, 13, 19, 8, Color("f2742a"))
			_disc(img, 17, 11, 7, Color("ffb23a"))
			_rect(img, 10, 10, 3, 3, Color("ffd27a"))
			_rect(img, 20, 3, 2, 4, Color("6b4423"))
			_rect(img, 14, 3, 6, 3, Color("4a9e3a"))
		"호랑이":                             # 호랑이: 줄무늬 얼굴
			_rect(img, 3, 3, 5, 6, Color("f08a24"))
			_rect(img, 20, 3, 5, 6, Color("f08a24"))
			_disc(img, 14, 15, 11, Color("f08a24"))
			_rect(img, 8, 19, 12, 6, Color("fff3e0"))
			for x in [13, 8, 19]:
				_rect(img, x, 5, 2, 4, C_EYE)
			_rect(img, 3, 13, 3, 2, C_EYE)
			_rect(img, 22, 13, 3, 2, C_EYE)
			_rect(img, 8, 12, 3, 3, Color("fff27a"))
			_rect(img, 17, 12, 3, 3, Color("fff27a"))
			_px(img, 9, 13, C_EYE)
			_px(img, 18, 13, C_EYE)
			_rect(img, 12, 19, 4, 2, Color("ff7b9c"))
		"코알라":                             # 코알라: 둥근 귀 + 큰 코
			_disc(img, 5, 8, 5, Color("9aa3ad"))
			_disc(img, 23, 8, 5, Color("9aa3ad"))
			_disc(img, 5, 8, 2, Color("e6edf5"))
			_disc(img, 23, 8, 2, Color("e6edf5"))
			_disc(img, 14, 15, 10, Color("9aa3ad"))
			_rect(img, 8, 12, 3, 3, C_EYE)
			_rect(img, 17, 12, 3, 3, C_EYE)
			_rect(img, 11, 15, 6, 7, Color("3a3f4a"))
		"개구리":                             # 개구리: 튀어나온 눈
			_disc(img, 8, 7, 5, Color("5cc04a"))
			_disc(img, 20, 7, 5, Color("5cc04a"))
			_disc(img, 8, 7, 3, Color.WHITE)
			_disc(img, 20, 7, 3, Color.WHITE)
			_rect(img, 8, 6, 2, 3, C_EYE)
			_rect(img, 20, 6, 2, 3, C_EYE)
			_rect(img, 3, 11, 22, 13, Color("5cc04a"))
			_rect(img, 5, 17, 18, 2, Color("2e8b3a"))
			_rect(img, 5, 21, 18, 2, Color("ff8aa0"))
		"복숭아":                             # 복숭아: 분홍 + 잎
			_disc(img, 10, 16, 8, Color("ffb09a"))
			_disc(img, 18, 16, 8, Color("ffb09a"))
			_rect(img, 10, 9, 9, 14, Color("ffb09a"))
			_rect(img, 14, 9, 1, 14, Color("ff8a7a"))
			_rect(img, 8, 13, 3, 4, Color("ffd9cc"))
			_rect(img, 14, 3, 2, 4, Color("6b4423"))
			_rect(img, 16, 3, 7, 4, Color("4a9e3a"))
		"바나나":                             # 바나나: 초승달 모양
			for dy in range(0, 17):
				var cx := 6 + int(pow(float(dy) / 16.0, 1.8) * 16.0)
				_rect(img, cx - 2, 5 + dy, 6, 1, Color("ffe14a"))
			_rect(img, 18, 18, 8, 5, Color("ffe14a"))
			_rect(img, 3, 3, 4, 4, Color("6b4423"))
			_rect(img, 24, 22, 2, 2, Color("6b4423"))
			_rect(img, 8, 9, 2, 8, Color("fff7a8"))
		_:                                    # 폴백: 별빛 스티커
			_disc(img, 14, 14, 6, Color("ffd23f"))
			for i in 5:
				var a := -PI / 2.0 + i * TAU / 5.0
				for k in range(5, 12):
					_rect(img, 14 + roundi(cos(a) * k) - 1, 14 + roundi(sin(a) * k) - 1, 3, 3, Color("ffd23f"))
			_rect(img, 11, 9, 3, 3, Color("fff3a8"))
			_rect(img, 12, 13, 1, 1, C_EYE)
			_rect(img, 16, 13, 1, 1, C_EYE)
	_outline(img, ICON_EDGE)
	return ImageTexture.create_from_image(img)


## 텍스처의 불투명 부분을 한 색으로 칠한 실루엣 (grow 픽셀만큼 사방으로 부풀림).
## 도감: 미획득 = 검은 실루엣, 획득 = 흰 스티커 테두리.
func create_silhouette(tex: Texture2D, color: Color, grow: int = 0) -> ImageTexture:
	var src := tex.get_image()
	var out := _blank(src.get_width() + grow * 2, src.get_height() + grow * 2)
	for y in src.get_height():
		for x in src.get_width():
			if src.get_pixel(x, y).a < 0.05:
				continue
			for dy in range(-grow, grow + 1):
				for dx in range(-grow, grow + 1):
					_px(out, x + grow + dx, y + grow + dy, color)
	return ImageTexture.create_from_image(out)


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


func _dome(img: Image, cx: int, base_y: int, rx: int, h: int, c: Color) -> void:
	## 가로 반지름 rx, 높이 h 의 반타원 돔 (base_y 가 밑변)
	for dy in h:
		var half := int(sqrt(maxf(0.0, 1.0 - pow(float(h - 1 - dy) / h, 2.0) * 1.0)) * rx)
		_rect(img, cx - half, base_y - 1 - (h - 1 - dy), half * 2 + 1, 1, c)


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
