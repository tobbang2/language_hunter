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
	# 아기 동물 친구 (도감 보상)
	"baby_fox": [Color("f07a2a"), Color("b8521a"), Color("fff6ea"), Color("ffb3a0")],
	"baby_tiger": [Color("f7a531"), Color("c46f17"), Color("fff3dc"), Color("ffb0a0")],
	"baby_lion": [Color("f2bf5e"), Color("b9822e"), Color("fff0cc"), Color("ffb0a0")],
	"baby_quokka": [Color("b07a4f"), Color("7d5233"), Color("e8c9a0"), Color("f4a0a0")],
	"baby_penguin": [Color("2a3550"), Color("161d30"), Color("ffffff"), Color("ffb3c6")],
	"baby_panda": [Color("f6f6f2"), Color("2b2b33"), Color("ffffff"), Color("ffb3c6")],
}
## 포획 보상 모자·망토를 친구 체형에 맞추는 값 (64x64 텍스처 픽셀).
## hat_offset: 숲(직립·헬멧 없음)에서 모자를 머리에 얹는 이동 — 바다는 모든 친구가 같은 유리 헬멧 위에 쓴다.
## cape_offset: 망토 목 고정점 이동 (바다·숲 공통). cape_len: 망토 길이 배율.
##  · 사자: 모자를 갈기 꼭대기(y≈17)에 얹고, 망토 고정점을 갈기 아래·뒤로 내려 갈기 뒤에서 이어지게
##  · 펭귄: 지느러미를 가리지 않는 짧은 미니 망토 (0.6배)
##  · 수달·펭귄: 머리가 작고 귀가 낮아 모자를 1px 더 내린다
const CHAR_FIT := {
	"cat": {"hat_offset": Vector2i(0, 3), "cape_offset": Vector2i.ZERO, "cape_len": 1.0},
	"rabbit": {"hat_offset": Vector2i(0, 3), "cape_offset": Vector2i.ZERO, "cape_len": 1.0},
	"otter": {"hat_offset": Vector2i(0, 4), "cape_offset": Vector2i.ZERO, "cape_len": 1.0},
	"koala": {"hat_offset": Vector2i(0, 3), "cape_offset": Vector2i.ZERO, "cape_len": 1.0},
	"bear": {"hat_offset": Vector2i(0, 3), "cape_offset": Vector2i.ZERO, "cape_len": 1.0},
	"baby_fox": {"hat_offset": Vector2i(0, 3), "cape_offset": Vector2i.ZERO, "cape_len": 1.0},
	"baby_tiger": {"hat_offset": Vector2i(0, 3), "cape_offset": Vector2i.ZERO, "cape_len": 1.0},
	"baby_lion": {"hat_offset": Vector2i(0, 0), "cape_offset": Vector2i(-1, 2), "cape_len": 0.9},
	"baby_quokka": {"hat_offset": Vector2i(0, 3), "cape_offset": Vector2i.ZERO, "cape_len": 1.0},
	"baby_penguin": {"hat_offset": Vector2i(0, 4), "cape_offset": Vector2i(0, 1), "cape_len": 0.6},
	"baby_panda": {"hat_offset": Vector2i(0, 3), "cape_offset": Vector2i.ZERO, "cape_len": 1.0},
}
## 숲 직립 자세에서 귀를 모자 위에 다시 그려 양옆으로 쫑긋 보이게 할 친구 / 귀가 모자를 뚫고 위로 솟는 친구
const EAR_OVER_HAT := ["cat", "baby_fox"]
const EAR_THROUGH_HAT := ["rabbit"]
## 망토 색: 겉감 · 그늘(바깥 주름) · 안감/밑단 · 걸쇠 — 같은 세트 모자와 색을 맞췄다
const CAPE_STYLE := {
	"traveler_cape": [Color("4f9a4a"), Color("35703a"), Color("e8c27a"), Color("8a5426")],
	"starlight_cape": [Color("2b3a8c"), Color("1d2766"), Color("ffd23f"), Color("ffe066")],
	"petal_cape": [Color("ff9fc0"), Color("e8709a"), Color("ffd6e4"), Color("e8455a")],
	"marine_cape": [Color("2f6fd6"), Color("1f4a9e"), Color("ffffff"), Color("ffd23f")],
	"velvet_cape": [Color("c0233a"), Color("8a1628"), Color("fff6ea"), Color("ffd23f")],
}
const CAPE_FRAMES := 4                 # 펄럭임 프레임 수 (CatDiver·옷장이 시간에 따라 돌린다)
const C_STRIPE := Color("5a3216")      # 아기 호랑이 줄무늬
const C_MANE := Color("9c5a22")        # 아기 사자 갈기
const C_MANE_LIGHT := Color("c27a34")
const C_BEAK := Color("ffc83d")        # 아기 펭귄 부리
const C_BEAK_DARK := Color("d99a1a")

# 다이버 공용 팔레트 (털 색은 CHAR_PAL)
const C_OUTLINE := Color("10203a")
const C_SUIT := Color("2f6fd6")
const C_SUIT_DARK := Color("1f4a9e")
const C_SUIT_LIGHT := Color("6fa8ff")
const C_FIN := Color("ffd23f")
const C_FIN_DARK := Color("d9a21b")
const C_BOOT := Color("8a5a34")       # 숲 모드 장화
const C_BOOT_DARK := Color("5e3b20")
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

## 오른쪽을 보고 수평으로 헤엄치는 64x64 동물 다이버. char_id: SaveManager.CHARACTERS (기본 5종 + 아기 동물 6종), tank_count: 1 또는 2.
## gear = false (숲 모드): 산소통·헬멧 목 링·유리 헬멧을 빼고 오리발 대신 작은 장화 — 귀와 머리 코스튬이 그대로 드러난다.
func create_diver_texture(char_id: String, tank_count: int, gear: bool = true) -> ImageTexture:
	var pal: Array = CHAR_PAL.get(char_id, CHAR_PAL["cat"])
	var img := _blank(SPRITE_SIZE, SPRITE_SIZE)
	if not gear:
		return _create_upright_explorer(img, char_id, pal)
	if gear:
		_draw_tanks(img, clampi(tank_count, 1, 2))
	# 오리발(숲: 장화) · 다리 · 몸통 (파란 잠수복)
	for fy in [26, 39]:
		if gear:
			_rect(img, 1, fy, 8, 9, C_FIN)
			_rect(img, 1, fy, 2, 9, C_FIN_DARK)
		else:
			_rect(img, 4, fy + 1, 5, 7, C_BOOT)
			_rect(img, 4, fy + 1, 1, 7, C_BOOT_DARK)
	for ly in [28, 40]:
		_rect(img, 9, ly, 10, 5, C_SUIT)
		_rect(img, 9, ly + 4, 10, 1, C_SUIT_DARK)
	_rect(img, 17, 26, 15, 19, C_SUIT)
	_rect(img, 16, 28, 1, 15, C_SUIT)
	_rect(img, 17, 41, 15, 4, C_SUIT_DARK)
	_rect(img, 19, 30, 12, 3, C_SUIT_LIGHT)
	if gear:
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
	else:
		_rect(img, 31, 34, 4, 9, pal[0])     # 헬멧 대신 털 목
		_draw_face(img, char_id, pal)
	# 앞으로 뻗은 팔 + 털 앞발 (헬멧 앞에)
	_rect(img, 24, 43, 12, 4, C_SUIT)
	_rect(img, 24, 46, 12, 1, C_SUIT_DARK)
	_rect(img, 36, 43, 4, 4, pal[0])
	_px(img, 38, 45, pal[2])
	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


## 숲 탐험가: 똑바로 선 직립 자세 (머리는 HELMET_C 그대로 → 모자·얼굴 코스튬이 같은 자리에 맞는다)
## 꼬리(뒤) → 장화·다리 → 파란 탐험복 몸통 → 머리 → 앞으로 내민 팔
func _create_upright_explorer(img: Image, char_id: String, pal: Array) -> ImageTexture:
	var fur: Color = pal[0]
	var dark: Color = pal[1]
	if char_id == "cat":                                 # 살랑 올라간 꼬리
		for i in 9:
			_rect(img, 33 - int(i * 0.5), 50 - i, 2, 2, fur)
		_rect(img, 28, 40, 3, 2, dark)
	elif char_id == "rabbit" or char_id == "bear" or char_id == "koala":
		_disc(img, 36, 50, 2, pal[2])                    # 동그란 꼬리
	elif char_id == "otter":
		_rect(img, 31, 52, 6, 3, dark)
	elif char_id == "baby_fox":                          # 복슬 꼬리 + 하얀 꼬리 끝
		_rect(img, 32, 44, 6, 9, fur)
		_rect(img, 30, 40, 6, 6, fur)
		_rect(img, 29, 37, 5, 4, pal[2])
	elif char_id == "baby_tiger":                        # 줄무늬 꼬리
		for i in 9:
			_rect(img, 33 - int(i * 0.5), 50 - i, 2, 2, C_STRIPE if i % 3 == 1 else fur)
	elif char_id == "baby_lion":                         # 가는 꼬리 + 갈기색 꼬리술
		for i in 7:
			_rect(img, 34 - int(i * 0.5), 51 - i, 2, 2, fur)
		_disc(img, 30, 43, 2, C_MANE)
	elif char_id == "baby_quokka" or char_id == "baby_penguin":
		_rect(img, 33, 51, 5, 3, dark)                   # 짧은 꼬리
	elif char_id == "baby_panda":
		_disc(img, 36, 50, 2, fur)
	for lx in [39, 47]:                                  # 다리 + 장화
		_rect(img, lx, 52, 5, 6, C_SUIT_DARK)
		_rect(img, lx - 1, 58, 7, 5, C_BOOT)
		_rect(img, lx - 1, 58, 1, 5, C_BOOT_DARK)
		_rect(img, lx + 3, 61, 3, 2, C_BOOT_DARK)
	_rect(img, 37, 40, 16, 13, C_SUIT)                   # 몸통
	_rect(img, 37, 50, 16, 2, C_SUIT_DARK)
	_rect(img, 39, 42, 3, 6, C_SUIT_LIGHT)
	_rect(img, 41, 46, 8, 1, Color("ffd23f"))            # 노란 허리띠
	_rect(img, 43, 39, 5, 3, fur)                        # 목
	_draw_face(img, char_id, pal)
	_rect(img, 50, 42, 4, 7, C_SUIT)                     # 앞으로 내민 팔 + 털 앞발
	_rect(img, 53, 44, 4, 4, fur)
	_px(img, 55, 46, pal[2])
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
	_draw_ears(img, char_id, pal)
	_disc(img, c.x, c.y, HEAD_R, fur)
	if char_id == "baby_quokka":                         # 통통한 볼 (얼굴 아래쪽을 옆으로 넓힌다)
		_disc(img, c.x - 6, c.y + 4, 5, fur)
		_disc(img, c.x + 6, c.y + 4, 5, fur)
	if char_id == "baby_penguin":                        # 하트 모양 하얀 얼굴
		_disc(img, c.x - 3, c.y + 1, 5, light)
		_disc(img, c.x + 4, c.y + 1, 5, light)
		_rect(img, c.x - 5, c.y + 3, 11, 4, light)
	elif char_id == "baby_panda":                        # 동그란 눈 주변 까만 무늬
		for e: Vector2i in [EYE_L, EYE_R]:
			_disc(img, e.x + 1, e.y + 1, 3, dark)
	# 주둥이 (수달은 넓게)
	if char_id == "otter":
		_rect(img, c.x - 6, c.y + 1, 13, 6, light)
	elif char_id == "baby_penguin":
		pass
	else:
		_rect(img, c.x - 4, c.y + 2, 9, 4, light)
		_rect(img, c.x - 3, c.y + 6, 7, 1, light)
	# 눈 (2x3 + 반짝임). 판다는 까만 무늬 위라 반짝임을 하나 더.
	for e: Vector2i in [EYE_L, EYE_R]:
		_rect(img, e.x, e.y, 2, 3, C_EYE)
		_px(img, e.x, e.y, Color.WHITE)
		if char_id == "baby_panda":
			_px(img, e.x + 1, e.y + 1, Color.WHITE)
	# 코·입
	if char_id == "koala":
		_rect(img, c.x - 1, c.y, 3, 4, Color("2b2b33"))
	elif char_id in ["otter", "bear", "baby_panda", "baby_lion", "baby_quokka"]:
		_rect(img, c.x - 1, c.y + 2, 3, 2, Color("2b2b33"))
	elif char_id == "baby_fox":
		_rect(img, c.x - 1, c.y + 2, 3, 1, Color("2b2b33"))
	elif char_id == "baby_penguin":                      # 작은 노란 부리
		_rect(img, c.x - 2, c.y + 2, 5, 2, C_BEAK)
		_rect(img, c.x - 1, c.y + 4, 3, 1, C_BEAK_DARK)
	else:
		_rect(img, c.x, c.y + 2, 1, 1, inner)
	if char_id == "baby_quokka":                         # 활짝 웃는 입
		_rect(img, c.x - 2, c.y + 5, 5, 1, dark)
		_px(img, c.x - 3, c.y + 4, dark)
		_px(img, c.x + 3, c.y + 4, dark)
		_rect(img, c.x - 1, c.y + 6, 3, 1, Color("e86a7a"))
	elif char_id != "baby_penguin":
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
		"baby_tiger":                        # 이마 王 줄무늬 + 볼 줄무늬
			for sx in [c.x - 3, c.x, c.x + 3]:
				_rect(img, sx, c.y - 10, 1, 3 if sx == c.x else 2, C_STRIPE)
			_rect(img, c.x - 2, c.y - 6, 5, 1, C_STRIPE)
			for sy in [c.y - 2, c.y + 1]:
				_rect(img, c.x - 10, sy, 3, 1, C_STRIPE)
				_rect(img, c.x + 8, sy, 3, 1, C_STRIPE)
		"baby_fox":                          # 하얀 볼털 (양옆으로 삐죽)
			for side: int in [-1, 1]:
				var bx := c.x + side * 8
				_rect(img, bx - 1, c.y + 2, 3, 3, light)
				_px(img, bx + side * 2, c.y + 3, light)


## 캐릭터별 귀 (얼굴보다 먼저 그려 머리 뒤에 놓인다). 포획 세트 모자는 EAR_OVER_HAT 친구의 귀를 모자 위에 한 번 더 그린다.
func _draw_ears(img: Image, char_id: String, pal: Array) -> void:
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
		"baby_fox":                          # 크고 뾰족한 여우 귀 — 끝은 y=c.y-13 (헬멧·모자 챙 안쪽) 이라 모자에 깔끔히 덮인다
			for i in 6:
				_rect(img, c.x - 10 + i, c.y - 13 + i, 6 - i, 1, fur)
				_rect(img, c.x + 5, c.y - 13 + i, 6 - i, 1, fur)
			for i in 3:
				_rect(img, c.x - 8 + i, c.y - 10 + i, 3 - i, 1, inner)
				_rect(img, c.x + 6, c.y - 10 + i, 3 - i, 1, inner)
			_px(img, c.x - 10, c.y - 13, dark)
			_px(img, c.x + 10, c.y - 13, dark)
		"baby_tiger":                        # 동글 귀 + 귀 안 크림색
			for ex in [c.x - 7, c.x + 7]:
				_disc(img, ex, c.y - 8, 3, fur)
				_disc(img, ex, c.y - 8, 1, light)
		"baby_lion":                         # 몽실몽실 갈기: 머리 뒤 동그란 송이 (반지름 13 → 헬멧 안, 모자 챙 아래)
			_disc(img, c.x, c.y, 12, C_MANE)
			for k in 10:
				var a := TAU * k / 10.0
				_disc(img, c.x + roundi(cos(a) * 11.0), c.y + roundi(sin(a) * 10.5), 2, C_MANE if k % 2 else C_MANE_LIGHT)
			for ex in [c.x - 7, c.x + 7]:      # 갈기 위로 살짝 보이는 둥근 귀
				_disc(img, ex, c.y - 8, 2, fur)
		"baby_quokka":                       # 작고 둥근 귀
			for ex in [c.x - 7, c.x + 7]:
				_disc(img, ex, c.y - 8, 2, fur)
				_px(img, ex, c.y - 8, inner)
		"baby_panda":                        # 까만 동그란 귀
			for ex in [c.x - 7, c.x + 7]:
				_disc(img, ex, c.y - 8, 3, dark)
		"baby_penguin":                      # 귀 없음
			pass
		_:                                   # 고양이: 뾰족한 세모 귀
			for i in 5:
				_rect(img, c.x - 9 + i, c.y - 12 + i, 5 - i, 1, fur)
				_rect(img, c.x + 5, c.y - 12 + i, 5 - i, 1, fur)
			_px(img, c.x - 8, c.y - 10, inner)
			_px(img, c.x + 6, c.y - 10, inner)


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


## 24x24 숲 나비채 — 둥근 연두 테 + 성긴 하얀 망사 + 긴 나무 손잡이. 위쪽이 테 (뜰채와 같은 규격·회전축).
func create_butterfly_net_texture() -> ImageTexture:
	var img := _blank(24, 24)
	var c := Vector2(12, 8)
	for y in 17:
		for x in 24:
			var d := Vector2(x, y).distance_to(c)
			if d < 7.0 and (x % 2 == 0 or y % 2 == 0):
				img.set_pixel(x, y, Color(1, 1, 1, 0.55))
			elif d >= 7.0 and d < 8.6:
				img.set_pixel(x, y, Color("9be15d") if y < 8 else Color("6cbf3a"))
	_rect(img, 11, 16, 2, 8, Color("c08347"))
	_rect(img, 11, 16, 1, 8, Color("e0a96a"))
	_outline(img, Color("1f3a12"))
	return ImageTexture.create_from_image(img)


# ───────────────────────── 3부위 코스튬 오버레이 (64x64) ─────────────────────────
# 다이버와 같은 64x64 투명 캔버스·같은 기준점(HELMET_C, EYE_L/R)에 그려 그대로 겹쳐 입는다.
# 5종 캐릭터 모두 같은 규격이라 어떤 친구에게도 맞는다. 레이어 순서: outfit → face → hat.

## slot: "hat" / "face" / "outfit". 모르는 id·"none" 이면 빈 레이어.
## upright = true 면 숲 직립 자세용 (몸통·등 위치가 달라 숲 의상·장식만 다르게 그린다).
func create_slot_costume_texture(slot: String, item_id: String, upright: bool = false) -> ImageTexture:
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
		# ── 숲 테마 오마주 (메이플스토리·던전앤파이터 풍) ──
		["hat", "green_mushroom"]:           # 초록버섯 갓: 선명한 초록 둥근 갓 + 연두 물방울 무늬
			_dome(img, c.x, 16, 14, 12, Color("2fa04a"))
			_rect(img, c.x - 14, 15, 29, 2, Color("1b6a30"))
			_rect(img, c.x - 9, 6, 6, 1, Color("6fd77f"))
			for d: Vector2i in [Vector2i(-7, 10), Vector2i(1, 7), Vector2i(7, 11), Vector2i(-1, 12)]:
				_rect(img, c.x + d.x, d.y, 3, 3, Color("b8f26a"))
				_px(img, c.x + d.x, d.y, Color("e6ffb0"))
		["hat", "slime_hat"]:                # 슬라임 모자: 말랑 연두 슬라임 + 더듬이 방울 + 검은 눈 점
			var gel := Color("8fe05a")
			_dome(img, c.x, 17, 12, 11, gel)
			_rect(img, c.x - 13, 15, 27, 3, gel)               # 퍼진 밑단
			_rect(img, c.x - 13, 17, 27, 1, Color("5fb83a"))
			_rect(img, c.x - 8, 8, 4, 1, Color("d4ffa8"))      # 윤기
			_px(img, c.x - 9, 9, Color("d4ffa8"))
			_rect(img, c.x, 3, 1, 4, Color("5fb83a"))          # 더듬이
			_disc(img, c.x, 3, 2, gel)
			_px(img, c.x - 1, 2, Color("d4ffa8"))
			_rect(img, c.x - 5, 11, 2, 2, Color("1a2a14"))     # 검은 눈 점
			_rect(img, c.x + 3, 11, 2, 2, Color("1a2a14"))
		["outfit", "fairy_tunic"]:           # 숲의 요정 튜닉: 에메랄드 옷 + 나뭇잎 깃 + 황금 허리띠
			var em := Color("14a870")
			var em_d := Color("0c6e4a")
			var leaf := Color("7be08a")
			var gold := Color("ffd23f")
			if upright:
				_rect(img, 37, 41, 16, 10, em)
				_rect(img, 37, 50, 16, 1, em_d)
				for lx in range(37, 53, 4):                    # 나뭇잎 모양 밑단
					_rect(img, lx, 51, 3, 2, em)
					_px(img, lx + 1, 53, em_d)
				_rect(img, 37, 46, 16, 2, gold)                # 황금 허리띠
				_rect(img, 44, 46, 3, 2, Color("fff3a8"))
				for lx in [40, 43, 46, 49]:                    # 나뭇잎 깃
					_rect(img, lx, 39, 2, 3, leaf)
					_px(img, lx, 41, Color("3fae5a"))
			else:
				_rect(img, 17, 26, 15, 18, em)
				_rect(img, 17, 43, 15, 1, em_d)
				for ly in range(26, 44, 4):                    # 나뭇잎 모양 밑단
					_rect(img, 15, ly, 2, 3, em)
				_rect(img, 23, 26, 2, 18, gold)                # 황금 허리띠
				_rect(img, 23, 33, 2, 3, Color("fff3a8"))
				for ly in [24, 27, 30, 33]:                    # 헬멧 목에 두른 나뭇잎 깃
					_rect(img, 28, ly, 4, 2, leaf)
				_rect(img, 29, 26, 2, 1, Color("3fae5a"))
		["back", "fairy_wings"]:             # 요정 날개: 반투명 하늘빛 + 연금색 테두리 나비 날개 (몸 뒤 레이어)
			outline = false
			var sky := Color(0.62, 0.86, 1.0, 0.72)
			var sky_l := Color(0.85, 0.96, 1.0, 0.8)
			var edge := Color("e0b04a")
			var parts: Array = [[30, 36, 11, 9], [28, 48, 7, 6]] if upright else [[14, 8, 11, 8], [6, 19, 6, 6]]
			for pt: Array in parts:
				_ellipse(img, pt[0], pt[1], pt[2], pt[3], sky, edge)
				_ellipse(img, pt[0] - 2, pt[1] - 2, pt[2] / 2, pt[3] / 2, sky_l, Color(0, 0, 0, 0))
				_px(img, pt[0] + 2, pt[1] + 1, Color.WHITE)
				_px(img, pt[0] - 3, pt[1] + 2, Color.WHITE)
		# ── 바다·숲 재화별 오마주 8종 ──
		["hat", "pirate_hat"]:               # 해적 선장 모자: 검은 삼각모 + 금테 + 닻 무늬 (메이플 노틸러스풍)
			var blk := Color("26262f")
			var gold := Color("e8b030")
			_rect(img, c.x - 9, 4, 19, 10, blk)
			_rect(img, c.x - 6, 2, 13, 3, blk)
			_rect(img, c.x - 16, 13, 33, 4, blk)               # 넓은 챙
			_rect(img, c.x - 17, 10, 4, 4, blk)                # 양끝 위로 접힌 뿔
			_rect(img, c.x + 14, 10, 4, 4, blk)
			_rect(img, c.x - 16, 16, 33, 1, gold)              # 금테
			_rect(img, c.x - 8, 5, 4, 1, Color("5a5a6a"))      # 윤기
			_rect(img, c.x, 5, 1, 7, Color("f4f1ec"))          # 닻 기둥
			_rect(img, c.x - 2, 7, 5, 1, Color("f4f1ec"))      # 닻 가로대
			_rect(img, c.x - 3, 10, 1, 2, Color("f4f1ec"))     # 닻 갈고리
			_rect(img, c.x + 3, 10, 1, 2, Color("f4f1ec"))
			_rect(img, c.x - 2, 12, 5, 1, Color("f4f1ec"))
			_px(img, c.x, 4, Color("f4f1ec"))
		["hat", "aqua_crown"]:               # 물방울 왕관: 하늘빛 금속 띠 + 투명한 물방울 보석 3개 (아쿠아로드풍)
			var band := Color("6fc7e8")
			var gem := Color(0.62, 0.9, 1.0, 0.92)
			_rect(img, c.x - 9, 13, 19, 4, band)
			_rect(img, c.x - 9, 16, 19, 1, Color("3a8fb8"))
			_rect(img, c.x - 8, 13, 17, 1, Color("d6f4ff"))
			for g: Array in [[0, 3, 4], [-7, 7, 3], [7, 7, 3]]:       # [x 오프셋, 꼭대기 y, 반지름]
				var gx: int = c.x + g[0]
				var gy: int = g[1]
				var r: int = g[2]
				for i in r:                                         # 뾰족한 위쪽
					_rect(img, gx - i / 2, gy + i, i + 1 if i % 2 == 0 else i, 1, gem)
				_disc(img, gx, gy + r + r / 2, r, gem)
				_px(img, gx - 1, gy + r + 1, Color.WHITE)
				_px(img, gx, gy + r * 2, Color("3a8fb8"))
		["outfit", "mermaid_suit"]:          # 인어 비늘 의상: 에메랄드·보라 물고기 비늘 + 조가비 장식
			var rg: Rect2i = Rect2i(37, 41, 16, 11) if upright else Rect2i(15, 25, 18, 20)
			_rect(img, rg.position.x, rg.position.y, rg.size.x, rg.size.y, Color("1fa87a"))
			var rows := int(ceil(rg.size.y / 3.0))
			for r in rows:
				for k in int(ceil(rg.size.x / 4.0)) + 1:
					var sx: int = rg.position.x + k * 4 - (2 if r % 2 == 1 else 0)
					var sy: int = rg.position.y + r * 3
					var col := Color("7a56d6") if (k + r) % 2 == 0 else Color("3fd6a0")
					for dx in 4:                                    # 아래가 둥근 비늘 한 장
						var xx := sx + dx
						if xx < rg.position.x or xx >= rg.end.x:
							continue
						_px(img, xx, sy + (1 if dx == 0 or dx == 3 else 2), col)
						_px(img, xx, sy, col)
						if sy + 1 < rg.end.y:
							_px(img, xx, sy + 1, col)
					_px(img, sx + 1, sy, Color("d6fff0") if col.g > 0.7 else Color("c9b6ff"))
			_rect(img, rg.position.x, rg.end.y - 1, rg.size.x, 1, Color("1a6a52"))
			if upright:
				_disc(img, 40, 43, 2, Color("ffb3c6"))              # 조가비
			else:
				_disc(img, 26, 27, 2, Color("ffb3c6"))
				for i in 4:                                         # 지느러미 같은 뒷자락
					_rect(img, 12 - i, 38 + i * 2, 3, 3, Color("7a56d6"))
		["back", "sea_turtle_shell"]:        # 바다거북 등껍질: 초록 육각 무늬 껍질 + 노란 테두리 (등 뒤 레이어)
			var sh: Vector2i = Vector2i(31, 46) if upright else Vector2i(19, 29)
			var rx := 8 if upright else 11
			var ry := 10 if upright else 10
			_ellipse(img, sh.x, sh.y, rx, ry, Color("3a9f56"), Color("d9c15a"))
			for hx: Vector2i in ([Vector2i(0, -5), Vector2i(-4, 2), Vector2i(4, 2)] if upright else [Vector2i(-5, -3), Vector2i(2, -3), Vector2i(-1, 4)]):
				_rect(img, sh.x + hx.x - 2, sh.y + hx.y - 2, 5, 5, Color("6cc46a"))
				_rect(img, sh.x + hx.x - 1, sh.y + hx.y - 2, 3, 1, Color("a8e88a"))
			_rect(img, sh.x - rx + 2, sh.y, rx * 2 - 3, 1, Color("1f6a38"))
		["hat", "horned_cap"]:               # 뿔버섯 갓: 진갈색 갓 + 뾰족한 뿔 두 개 (메이플 뿔버섯풍)
			_dome(img, c.x, 16, 14, 11, Color("5a3418"))
			_rect(img, c.x - 14, 15, 29, 2, Color("34200e"))
			_rect(img, c.x - 9, 7, 6, 1, Color("8a5a30"))
			for d: Vector2i in [Vector2i(-8, 11), Vector2i(0, 9), Vector2i(7, 12)]:
				_rect(img, c.x + d.x, d.y, 3, 2, Color("c48a4e"))
			for sgn in [-1, 1]:                                     # 좌우 뿔: 넓은 밑동 → 뾰족한 끝
				var hx: int = c.x + sgn * 6
				_rect(img, hx - 2, 5, 5, 3, Color("f3e3b8"))
				_rect(img, hx + sgn * 1 - 1, 3, 3, 2, Color("f3e3b8"))
				_rect(img, hx + sgn * 2, 1, 2, 2, Color("f3e3b8"))
				_rect(img, hx - 2, 7, 5, 1, Color("c9a86a"))
		["hat", "pepe_hood"]:                # 페페 펭귄 후드: 파란 후드 + 흰 얼굴 + 주황 부리 + 미니 노란 왕관 (메이플 페페풍)
			_dome(img, c.x, 17, 13, 12, Color("3f8fe0"))
			_rect(img, c.x - 13, 15, 27, 2, Color("2a5fb0"))
			_rect(img, c.x - 8, 9, 17, 7, Color("f4f1ec"))
			_rect(img, c.x - 5, 10, 2, 2, C_EYE)
			_rect(img, c.x + 4, 10, 2, 2, C_EYE)
			_rect(img, c.x - 2, 12, 6, 3, Color("ffa21f"))
			_rect(img, c.x - 1, 15, 4, 1, Color("e07a10"))
			_rect(img, c.x - 5, 3, 11, 3, Color("ffd23f"))          # 미니 왕관
			for kx in [-5, 0, 4]:
				_rect(img, c.x + kx, 1, 2, 3, Color("ffd23f"))
			_px(img, c.x + 1, 4, Color("ff4d6d"))
		["outfit", "archer_tunic"]:          # 숲의 궁수 튜닉: 초록 사냥꾼 옷 + 갈색 허리띠 + 화살통 끈 (헤네시스 궁수풍)
			var gr := Color("3f9a3a")
			var gr_d := Color("2a6a28")
			var br := Color("7a4a22")
			if upright:
				_rect(img, 37, 41, 16, 10, gr)
				_rect(img, 37, 50, 16, 1, gr_d)
				for lx in range(37, 53, 4):                    # 톱니 밑단
					_rect(img, lx, 51, 3, 2, gr)
				_rect(img, 37, 46, 16, 2, br)
				_rect(img, 44, 46, 3, 2, Color("ffd23f"))
				for i in 9:                                    # 화살통 끈 (어깨 → 허리)
					_rect(img, 39 + i, 41 + i, 2, 2, br)
				_rect(img, 33, 44, 4, 8, br)                   # 뒤로 삐죽 나온 화살통
				_rect(img, 34, 42, 1, 2, Color("f4f1ec"))
				_rect(img, 36, 42, 1, 2, Color("d9342b"))
			else:
				_rect(img, 15, 25, 18, 19, gr)
				_rect(img, 15, 43, 18, 1, gr_d)
				for ly in range(25, 43, 4):
					_rect(img, 13, ly, 2, 3, gr)
				_rect(img, 22, 25, 2, 19, br)                  # 허리띠(몸 방향)
				_rect(img, 22, 33, 3, 3, Color("ffd23f"))
				for i in 12:                                   # 화살통 끈
					_rect(img, 16 + i, 26 + i, 2, 2, br)
				_rect(img, 9, 24, 4, 12, br)                   # 화살통
				_rect(img, 9, 21, 1, 3, Color("f4f1ec"))
				_rect(img, 12, 21, 1, 3, Color("d9342b"))
		["back", "acorn_pack"]:              # 왕도토리 배낭: 통통한 황금 도토리 + 갈색 모자 + 멜빵 (등 뒤 레이어)
			var ac: Vector2i = Vector2i(30, 47) if upright else Vector2i(18, 30)
			_ellipse(img, ac.x, ac.y + 2, 7, 8, Color("e8b030"), Color("c98a12"))
			_rect(img, ac.x - 4, ac.y - 2, 2, 4, Color("fff0a0"))   # 윤기
			_ellipse(img, ac.x, ac.y - 5, 8, 4, Color("8a5a2b"), Color("5a3418"))
			_rect(img, ac.x - 4, ac.y - 7, 4, 1, Color("c48a4e"))
			_rect(img, ac.x, ac.y - 11, 2, 3, Color("5a3418"))      # 꼭지
			_rect(img, ac.x - 3, ac.y + 6, 7, 1, Color("c98a12"))
		# ── 동물 코스튬 세트 (머리 후드/귀 + 등 뒤 꼬리·장식) — 바다·숲 자세 모두 같은 머리 좌표, 등 장식만 직립 좌표 분리 ──
		["hat", "bear_hood"]:                # 곰돌이 후드: 갈색 후드 + 동그란 귀 + 주둥이 얼굴
			var br := Color("a0652f")
			_dome(img, c.x, 17, 13, 12, br)
			_rect(img, c.x - 13, 15, 27, 2, Color("6b4423"))
			for sgn in [-1, 1]:
				_disc(img, c.x + sgn * 10, 6, 3, br)
				_disc(img, c.x + sgn * 10, 6, 1, Color("e89a8a"))
			_px(img, c.x - 4, 9, C_EYE)
			_px(img, c.x + 4, 9, C_EYE)
			_ellipse(img, c.x, 12, 3, 2, Color("e0b883"), Color(0, 0, 0, 0))
			_rect(img, c.x - 1, 11, 2, 1, Color("3a1f10"))
		["hat", "bunny_ears"]:               # 토끼 귀 머리띠: 분홍 머리띠 + 길쭉한 흰 귀 (한쪽은 살짝 접힘)
			_rect(img, c.x - 12, 14, 25, 2, Color("ff8fc8"))
			_rect(img, c.x - 8, 1, 4, 13, Color("f4f1ec"))
			_rect(img, c.x - 7, 3, 2, 10, Color("ffb3c6"))
			_rect(img, c.x + 4, 5, 4, 9, Color("f4f1ec"))
			_rect(img, c.x + 5, 7, 2, 7, Color("ffb3c6"))
			_rect(img, c.x + 6, 2, 4, 4, Color("f4f1ec"))           # 접힌 귀 끝
			_px(img, c.x + 7, 4, Color("ffb3c6"))
			_disc(img, c.x + 10, 14, 2, Color("ff5fa8"))            # 리본
		["hat", "dino_hood"]:                # 아기 공룡 후드: 연두 후드 + 주황 등가시 + 큰 눈 + 하얀 이빨
			var gr := Color("6fd46a")
			_dome(img, c.x, 17, 14, 12, gr)
			_rect(img, c.x - 14, 15, 29, 2, Color("3f9a3a"))
			for k in 5:
				var sx := c.x - 10 + k * 5
				var sy := 5 if k in [1, 2, 3] else 8
				_rect(img, sx, sy - 2, 3, 2, Color("ffb347"))
				_px(img, sx + 1, sy - 3, Color("ffb347"))
			for sgn in [-1, 1]:
				_disc(img, c.x + sgn * 5, 10, 2, Color.WHITE)
				_px(img, c.x + sgn * 5, 10, C_EYE)
			for tx in range(c.x - 11, c.x + 12, 3):
				_px(img, tx, 17, Color.WHITE)
		["hat", "shark_hood"]:               # 아기 상어 후드: 파란 후드 + 우뚝 등지느러미 + 톱니 이빨
			var bl := Color("5b9bd5")
			_dome(img, c.x, 17, 14, 12, bl)
			_rect(img, c.x - 12, 12, 25, 4, Color("dbeeff"))       # 하얀 배 쪽 띠
			_rect(img, c.x - 14, 15, 29, 2, Color("2f6fb0"))
			for k in 6:                                              # 지느러미 (뒤로 기운 삼각형)
				_rect(img, c.x - 3 + (k >> 1), k, 6 - k, 1, Color("3f7fc0"))
			for tx in range(c.x - 11, c.x + 12, 3):
				_px(img, tx, 16, Color.WHITE)
				_px(img, tx + 1, 17, Color.WHITE)
			_px(img, c.x - 6, 9, C_EYE)
			_px(img, c.x + 6, 9, C_EYE)
		["back", "honey_pack"]:              # 곰돌이 꿀단지 배낭: 통통한 꿀단지 + 흘러내린 꿀 (등 뒤 레이어)
			var hp: Vector2i = Vector2i(30, 47) if upright else Vector2i(18, 30)
			_ellipse(img, hp.x, hp.y + 1, 7, 7, Color("e8b030"), Color("c98a12"))
			_rect(img, hp.x - 6, hp.y - 6, 13, 3, Color("8a5426"))
			_rect(img, hp.x - 5, hp.y - 7, 11, 1, Color("c48a4e"))
			_rect(img, hp.x - 3, hp.y - 3, 2, 4, Color("ffe680"))   # 꿀 방울
			_px(img, hp.x - 2, hp.y + 2, Color("ffe680"))
			_rect(img, hp.x - 4, hp.y + 1, 9, 3, Color("fff3d6"))   # 라벨
			_rect(img, hp.x - 1, hp.y + 2, 3, 1, Color("c98a12"))
		["back", "bunny_tail"]:              # 토끼 솜꼬리: 동글동글 흰 솜뭉치
			var bt: Vector2i = Vector2i(35, 50) if upright else Vector2i(13, 36)
			_disc(img, bt.x, bt.y, 4, Color("f4f1ec"))
			_disc(img, bt.x - 1, bt.y - 1, 2, Color.WHITE)
			_px(img, bt.x + 2, bt.y + 2, Color("ffd6e0"))
		["back", "dino_tail"]:               # 아기 공룡 꼬리: 연두 꼬리 + 주황 가시 (몸 뒤로 쭉)
			var pts: Array = ([Vector2i(36, 50), Vector2i(32, 53), Vector2i(28, 56), Vector2i(25, 58)] if upright
					else [Vector2i(15, 36), Vector2i(11, 38), Vector2i(7, 40), Vector2i(3, 41)])
			for k in pts.size():
				var pt: Vector2i = pts[k]
				_disc(img, pt.x, pt.y, 3 - (k >> 1), Color("6fd46a"))
				_rect(img, pt.x - 1, pt.y - 4 + (k >> 1), 2, 2, Color("ffb347"))
		["back", "shark_fin"]:               # 아기 상어 등지느러미: 등 위로 솟은 파란 지느러미
			if upright:
				for k in 7:
					_rect(img, 33 - k, 40 + k, 2 + k, 1, Color("3f7fc0"))
				_rect(img, 27, 47, 8, 1, Color("2f6fb0"))
			else:
				for k in 8:
					_rect(img, 20 - (k >> 1), 17 + k, 2 + k, 1, Color("3f7fc0"))
				_px(img, 20, 17, Color("dbeeff"))
		_:
			return ImageTexture.create_from_image(img)
	if outline:
		_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


# ───────────────────────── 포획 보상 모자·망토 (친구 체형 맞춤) ─────────────────────────

## 포획 세트의 앞쪽 레이어: hat = 모자 (+ 숲에서 귀 보정), outfit = 망토 목 걸쇠·깃.
## 망토 본체는 create_cape_texture() 로 몸 뒤 레이어에 따로 그린다 (산소통·헬멧·지느러미를 덮지 않는다).
func create_fit_costume_texture(slot: String, item_id: String, upright: bool, char_id: String) -> ImageTexture:
	var img := _blank(SPRITE_SIZE, SPRITE_SIZE)
	var fit: Dictionary = CHAR_FIT.get(char_id, CHAR_FIT["cat"])
	var pal: Array = CHAR_PAL.get(char_id, CHAR_PAL["cat"])
	if slot == "hat":
		var off: Vector2i = fit.hat_offset if upright else Vector2i.ZERO
		var cx := HELMET_C.x + off.x
		var b := 17 + off.y                               # 모자 밑단(챙) 맨 아래 줄
		_draw_fit_hat(img, item_id, cx, b)
		if upright and EAR_THROUGH_HAT.has(char_id):     # 토끼: 모자 구멍으로 긴 귀가 쏙
			for ex in [HELMET_C.x - 6, HELMET_C.x + 3]:
				var top := b - 13
				_rect(img, ex, top, 4, HELMET_C.y - 8 - top, pal[0])
				_rect(img, ex + 1, top + 1, 2, HELMET_C.y - 10 - top, pal[3])
				_rect(img, ex, b - 1, 4, 1, pal[1])      # 구멍 테두리 그늘
		elif upright and EAR_OVER_HAT.has(char_id):      # 고양이·여우: 뾰족 귀가 챙 양옆으로
			_draw_ears(img, char_id, pal)
	elif slot == "outfit" and CAPE_STYLE.has(item_id):
		var st: Array = CAPE_STYLE[item_id]
		var off: Vector2i = fit.cape_offset
		var n := Vector2i(45, 39) + off if upright else Vector2i(31, 23) + off   # 목 앞 걸쇠 자리
		if upright:
			_rect(img, n.x - 5, n.y, 11, 3, st[0])           # 어깨를 감싼 깃
			_rect(img, n.x - 5, n.y + 2, 11, 1, st[1])
		else:
			_rect(img, n.x - 3, n.y - 1, 6, 5, st[0])
			_rect(img, n.x - 3, n.y + 3, 6, 1, st[1])
		_draw_cape_clasp(img, item_id, n, st)
	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


## 세트별 모자 (cx = 가운데, b = 챙 맨 아래 줄). 앞(오른쪽)을 보는 옆모습, 뒤쪽 = 왼쪽.
func _draw_fit_hat(img: Image, id: String, cx: int, b: int) -> void:
	match id:
		"tiny_explorer_hat":                    # 깃털 탐험가 모자: 모래색 + 초록 띠(여행자 망토) + 빨간 깃털
			_rect(img, cx - 11, b - 2, 23, 3, Color("b08040"))
			_rect(img, cx - 7, b - 10, 15, 8, Color("d9b26f"))
			_rect(img, cx - 6, b - 11, 13, 1, Color("d9b26f"))
			_rect(img, cx - 5, b - 9, 4, 1, Color("f0d79a"))
			_rect(img, cx - 7, b - 5, 15, 3, Color("4f9a4a"))
			_rect(img, cx - 7, b - 3, 15, 1, Color("35703a"))
			for i in 8:                                       # 뒤로 휜 깃털
				_rect(img, cx - 8 - i / 3, b - 5 - i, 2, 1, Color("e8504a") if i < 6 else Color("ffb0a0"))
			_px(img, cx - 7, b - 6, Color("ffd23f"))
		"star_wizard_hat":                      # 별무늬 고깔모자: 남색 고깔 + 금별 + 하얀 방울 (끝이 뒤로 휨)
			_rect(img, cx - 10, b - 2, 21, 3, Color("1d2766"))
			_rect(img, cx - 9, b - 2, 19, 1, Color("ffd23f"))
			for i in 14:
				var half := maxi(0, roundi((13 - i) * 0.6))
				_rect(img, cx - half - i / 4, b - 3 - i, half * 2 + 1, 1, Color("2b3a8c"))
			_disc(img, cx - 4, b - 17, 2, Color("fff6ea"))
			for st: Vector2i in [Vector2i(cx + 2, b - 6), Vector2i(cx - 3, b - 10)]:
				_rect(img, st.x - 1, st.y, 3, 1, Color("ffe066"))
				_rect(img, st.x, st.y - 1, 1, 3, Color("ffe066"))
			_px(img, cx - 5, b - 5, Color("fff3a8"))
		"berry_beret":                          # 딸기 베레모: 빨간 납작 베레 + 씨앗 점 + 초록 꼭지
			_ellipse(img, cx - 1, b - 4, 11, 4, Color("e8455a"), Color(0, 0, 0, 0))
			_rect(img, cx - 8, b - 1, 17, 2, Color("b52b40"))
			_rect(img, cx - 6, b - 7, 5, 1, Color("ff8a9a"))
			for sd: Vector2i in [Vector2i(-6, -4), Vector2i(-2, -6), Vector2i(2, -4), Vector2i(6, -5), Vector2i(-4, -2), Vector2i(4, -2)]:
				_px(img, cx + sd.x, b + sd.y, Color("fff3c4"))
			_rect(img, cx - 1, b - 10, 2, 3, Color("3f8f4a"))   # 꼭지
			_rect(img, cx - 4, b - 9, 3, 1, Color("5cb85c"))
			_rect(img, cx + 1, b - 9, 3, 1, Color("5cb85c"))
		"sailor_cap":                           # 흰색 세일러 모자: 하얀 돔 + 남색 띠 + 뒤로 날리는 리본 + 금 닻
			_dome(img, cx, b - 2, 9, 7, Color("f4f7fb"))
			_rect(img, cx - 6, b - 8, 5, 1, Color("ffffff"))
			_rect(img, cx + 3, b - 6, 5, 2, Color("d5dde8"))
			_rect(img, cx - 10, b - 3, 21, 3, Color("1f3f8f"))
			_rect(img, cx - 10, b - 1, 21, 1, Color("2f6fd6"))
			_rect(img, cx - 13, b - 2, 3, 2, Color("1f3f8f"))   # 리본 꼬리
			_rect(img, cx - 14, b, 2, 3, Color("1f3f8f"))
			_rect(img, cx + 4, b - 3, 1, 3, Color("ffd23f"))    # 닻
			_rect(img, cx + 3, b - 3, 3, 1, Color("ffd23f"))
		"mini_crown":                           # 미니 황금 왕관: 작고 동그란 왕관 + 빨간 보석 (벨벳 망토와 짝)
			var gold := Color("ffd23f")
			_rect(img, cx - 6, b - 4, 13, 4, gold)
			_rect(img, cx - 6, b - 1, 13, 1, Color("c98a12"))
			_rect(img, cx - 5, b - 4, 11, 1, Color("fff3a8"))
			for px in [cx - 6, cx, cx + 6]:
				_rect(img, px, b - 7, 1, 3, gold)
				_disc(img, px, b - 8, 1, Color("fff3a8") if px == cx else gold)
			_rect(img, cx - 1, b - 3, 2, 2, Color("e8455a"))
			_px(img, cx - 4, b - 2, Color("4dabf7"))
			_px(img, cx + 4, b - 2, Color("4dabf7"))


## 망토 목 걸쇠 (세트 장식)
func _draw_cape_clasp(img: Image, id: String, n: Vector2i, st: Array) -> void:
	match id:
		"traveler_cape":                        # 가죽 단추
			_rect(img, n.x - 1, n.y, 3, 2, st[3])
			_px(img, n.x, n.y, Color("e8c27a"))
		"starlight_cape":                       # 금별
			_rect(img, n.x - 1, n.y + 1, 3, 1, st[3])
			_rect(img, n.x, n.y, 1, 3, st[3])
		"petal_cape":                           # 딸기 브로치
			_rect(img, n.x - 1, n.y, 3, 2, st[3])
			_px(img, n.x, n.y + 2, st[3])
			_px(img, n.x, n.y - 1, Color("5cb85c"))
		"marine_cape":                          # 하얀 세일러 깃 매듭 + 금 단추
			_rect(img, n.x - 2, n.y, 5, 1, st[2])
			_px(img, n.x, n.y + 1, st[3])
		"velvet_cape":                          # 금 걸쇠 + 루비
			_rect(img, n.x - 1, n.y, 3, 2, st[3])
			_px(img, n.x, n.y, Color("e8455a"))


## 몸 뒤 망토 (frame 0~CAPE_FRAMES-1 = 펄럭임 위상).
## 바다(수평 헤엄): 목 뒤에서 뒤쪽(왼쪽)·위로 물결치며 흐른다 — 몸·산소통보다 뒤 레이어라 장비를 가리지 않는다.
## 숲(직립): 어깨에서 등 뒤로 늘어져 아래로 갈수록 뒤로 살짝 퍼지고 밑단이 펄럭인다.
func create_cape_texture(item_id: String, upright: bool, char_id: String, frame: int = 0) -> ImageTexture:
	var img := _blank(SPRITE_SIZE, SPRITE_SIZE)
	if not CAPE_STYLE.has(item_id):
		return ImageTexture.create_from_image(img)
	var fit: Dictionary = CHAR_FIT.get(char_id, CHAR_FIT["cat"])
	var off: Vector2i = fit.cape_offset
	var k: float = fit.cape_len
	var ph := TAU * frame / CAPE_FRAMES
	if upright:
		var top := 38 + off.y
		var h := roundi(17.0 * k)
		for j in h + 1:
			var u := float(j) / h
			var left := roundi(36 + off.x - u * 11.0 * k - sin(j * 0.55 - ph) * 1.8 * u)
			var right := 49 + off.x
			for x in range(left, right):
				var cc := _cape_color(item_id, u, float(x - left) / maxf(1.0, right - left), j, x - left)
				if cc.a > 0.0:
					_px(img, x, top + j, cc)
	else:
		# 물속에선 뒤쪽 위로 둥실 떠올라 산소통 위로 물결이 보인다
		var length := roundi(25.0 * k)
		for i in length + 1:
			var u := float(i) / length
			var th := 4.0 + u * 8.0 * k
			var yc := 21.0 + off.y - u * 12.0 * k + sin(i * 0.45 - ph) * 2.2 * u
			var y0 := roundi(yc - th * 0.5)
			var y1 := roundi(yc + th * 0.5)
			for y in range(y0, y1 + 1):
				var cc := _cape_color(item_id, u, float(y - y0) / maxf(1.0, y1 - y0), i, y - y0)
				if cc.a > 0.0:
					_px(img, 31 + off.x - i, y, cc)
	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


## 망토 한 점의 색. u = 목(0)→밑단(1), v = 바깥 주름(0)→몸 쪽(1), a·b = 정수 좌표 (무늬 반복용)
func _cape_color(id: String, u: float, v: float, a: int, b: int) -> Color:
	var st: Array = CAPE_STYLE[id]
	var c: Color = st[1] if v < 0.15 else st[0]
	if v >= 0.15 and v < 0.3 and u > 0.2:
		c = st[0].lightened(0.12)                        # 주름 하이라이트
	match id:
		"traveler_cape":
			if u > 0.88:
				c = st[2]                                  # 모래색 안감 밑단
		"starlight_cape":
			if u > 0.92:
				c = st[2]                                  # 금 테두리
			elif u > 0.15 and (a * 7 + b * 13) % 19 == 0:
				c = Color("ffe066")                        # 별
			elif u > 0.15 and (a * 5 + b * 11) % 29 == 0:
				c = Color("fff6ea")
		"petal_cape":
			if u > 0.9 and b % 4 == 0:
				return Color(0, 0, 0, 0)                   # 꽃잎 물결 밑단
			if u > 0.8:
				c = st[2]
			elif (a * 3 + b * 7) % 23 == 0:
				c = Color("fff0f5")                        # 작은 꽃
		"marine_cape":
			if (u > 0.74 and u < 0.8) or (u > 0.86 and u < 0.92):
				c = st[2]                                  # 하얀 세일러 줄무늬
			elif u >= 0.92:
				c = st[1]
		"velvet_cape":
			if u > 0.82:
				c = Color("2b2b33") if (a + b * 3) % 5 == 0 else st[2]   # 담비털 밑단
			elif u > 0.78:
				c = st[3]                                  # 금실
	return c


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


## 16x16 숲 재화 도토리 아이콘 (진주 아이콘과 같은 크기)
func create_acorn_texture() -> ImageTexture:
	var img := _blank(16, 16)
	_disc(img, 8, 9, 5, Color("c98a4a"))                   # 알맹이
	_disc(img, 9, 10, 3, Color("e0a96a"))
	_rect(img, 8, 14, 1, 1, Color("8a5426"))               # 끝 꼭지
	_rect(img, 2, 4, 12, 4, Color("7a4a22"))               # 깍정이
	for x in range(3, 13, 2):
		_px(img, x, 5, Color("a8703e"))
		_px(img, x + 1, 6, Color("5a3a22"))
	_rect(img, 7, 1, 2, 3, Color("5a3a22"))                # 꼭지
	_px(img, 5, 9, Color.WHITE)                            # 하이라이트
	_px(img, 5, 10, Color("fff0d0"))
	_outline(img, Color("3a2210"))
	return ImageTexture.create_from_image(img)


## 숲 장비 아이콘 (24x24). kind: "bow" / "shoes", lv 1~3 으로 색·장식이 달라진다.
func create_forest_gear_texture(kind: String, lv: int = 1) -> ImageTexture:
	var img := _blank(24, 24)
	match kind:
		"bow":
			var wood: Color = [Color("a8703e"), Color("6cbf3a"), Color("ffd23f")][clampi(lv, 1, 3) - 1]
			for y in range(2, 22):
				var x := 6 + int(round(5.0 * sin(float(y - 2) / 19.0 * PI)))
				_rect(img, x, y, 2, 1, wood)
			_rect(img, 6, 2, 1, 20, Color(1, 1, 1, 0.9))       # 시위
			if lv >= 2:
				_px(img, 12, 10, Color("9be15d"))
				_px(img, 13, 12, Color("9be15d"))
			if lv >= 3:
				_rect(img, 15, 10, 3, 3, Color("fff27a"))       # 별빛
				_px(img, 16, 9, Color.WHITE)
		"shoes":
			var c: Color = [Color("f4f1ec"), Color("8fd3ff"), Color("ffd23f")][clampi(lv, 1, 3) - 1]
			for k in 2:
				var x := 2 + k * 11
				_rect(img, x, 10, 6, 6, c)
				_rect(img, x, 15, 10, 4, c)
				_rect(img, x, 19, 10, 2, Color("5e3b20"))       # 밑창
				_rect(img, x + 1, 11, 4, 1, Color("ff5d73"))     # 끈
			if lv == 2:
				_rect(img, 0, 11, 3, 2, Color.WHITE)            # 날개
				_rect(img, 11, 11, 3, 2, Color.WHITE)
			elif lv >= 3:
				_rect(img, 6, 4, 2, 4, Color("fff27a"))         # 번개
				_rect(img, 5, 7, 3, 2, Color("fff27a"))
	_outline(img, Color("1f3a12"))
	return ImageTexture.create_from_image(img)


## 메인 난이도 버튼용 16x16 아이콘. 바다: 싱글/더블/대형 산소탱크, 숲: 가벼운 힙색/탐험 백팩/대형 캠핑 배낭.
func create_difficulty_icon(theme_id: String, tier: int) -> ImageTexture:
	var img := _blank(16, 16)
	tier = clampi(tier, 1, 3)
	if theme_id == "forest":
		match tier:
			1:                                               # 가벼운 힙색: 납작한 주황 파우치 + 허리끈
				_rect(img, 1, 8, 14, 1, Color("5a3a22"))
				_rect(img, 3, 7, 10, 6, Color("e88f5a"))
				_rect(img, 3, 7, 10, 1, Color("f6b88a"))
				_rect(img, 4, 10, 8, 1, Color("b8653a"))         # 지퍼
				_px(img, 11, 9, Color("ffd23f"))
			2:                                               # 탐험 백팩: 초록 가방 + 앞주머니 + 손잡이
				_rect(img, 6, 2, 4, 1, Color("5a3a22"))
				_rect(img, 3, 3, 10, 11, Color("4caf50"))
				_rect(img, 3, 3, 10, 2, Color("7bd67a"))
				_rect(img, 5, 9, 6, 4, Color("357a38"))
				_px(img, 7, 9, Color("ffd23f"))
				_px(img, 8, 9, Color("ffd23f"))
			3:                                               # 대형 캠핑 배낭: 큰 파란 배낭 + 위에 침낭 말이
				_rect(img, 2, 1, 12, 3, Color("a8703e"))
				_rect(img, 2, 2, 12, 1, Color("8a5426"))
				_rect(img, 2, 4, 12, 11, Color("4a7fd0"))
				_rect(img, 2, 4, 12, 2, Color("7aa8f0"))
				_rect(img, 4, 9, 8, 5, Color("2f5a9e"))
				_rect(img, 7, 9, 2, 2, Color("ffd23f"))
		_outline(img, Color("1f3a12"))
	else:
		match tier:
			1:
				_mini_tank(img, 5, 2, 6, 12)
			2:
				_mini_tank(img, 1, 3, 6, 11)
				_mini_tank(img, 9, 3, 6, 11)
			3:                                               # 대형 탱크: 굵고 긴 한 통
				_mini_tank(img, 3, 1, 10, 14)
		_outline(img, Color("10203a"))
	return ImageTexture.create_from_image(img)


func _mini_tank(img: Image, x: int, y: int, w: int, h: int) -> void:
	_rect(img, x + (w >> 1) - 1, y, 2, 2, C_METAL)          # 밸브
	_rect(img, x, y + 2, w, h - 2, C_TANK)
	_rect(img, x + 1, y + 3, 1, h - 5, C_TANK_LIGHT)
	_rect(img, x + w - 1, y + 3, 1, h - 4, C_TANK_DARK)
	_rect(img, x, y + h - 1, w, 1, C_TANK_DARK)


## 요정 활의 반짝이는 별빛 비눗방울 화살 (12x12)
func create_star_bubble_texture() -> ImageTexture:
	var img := _blank(12, 12)
	_disc(img, 6, 6, 5, Color(0.75, 0.95, 1.0, 0.45))
	_ring(img, 6, 6, 5, Color(1, 1, 1, 0.9))
	_rect(img, 5, 3, 2, 6, Color("fff27a"))                # 별
	_rect(img, 3, 5, 6, 2, Color("fff27a"))
	_px(img, 6, 6, Color.WHITE)
	_px(img, 3, 3, Color.WHITE)
	return ImageTexture.create_from_image(img)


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


## 숲 배경 장식 생물 (오른쪽을 본다, 터치 판정 없음).
## "bluebird" 14x10 파랑새 / "bunny" 16x16 아기 토끼(0 앉음·1 점프) / "bee" 10x8 꿀벌 / "ladybug" 10x8 무당벌레 / "seed" 6x6 민들레 홀씨.
## variant 0/1 = 날갯짓 프레임.
func create_forest_life_texture(kind: String, variant: int = 0) -> ImageTexture:
	var img: Image
	var up := variant == 0
	match kind:
		"bluebird":
			img = _blank(14, 10)
			var blue := Color("3f8fe0")
			var dark := Color("2a63b0")
			_rect(img, 3, 4, 8, 4, blue)
			_rect(img, 4, 3, 6, 1, blue)
			_rect(img, 4, 7, 6, 1, Color("bfe3ff"))           # 하얀 배
			_disc(img, 10, 4, 2, blue)                         # 머리
			_px(img, 12, 4, Color("ffb03a"))                   # 부리
			_px(img, 10, 3, C_EYE)
			_rect(img, 0, 5, 3, 2, dark)                       # 꼬리
			if up:
				_rect(img, 5, 1, 4, 3, dark)
			else:
				_rect(img, 5, 7, 4, 2, dark)
		"bunny":
			img = _blank(16, 16)
			var fur := Color("f4efe6")
			var hy := 0 if up else -1                           # 점프: 머리·귀가 한 칸 위
			_rect(img, 3, 9, 9, 5, fur)
			_disc(img, 7, 11, 3, fur)
			_disc(img, 11, 8 + hy, 3, fur)                      # 머리
			_rect(img, 9, 1 + hy, 2, 5, fur)                    # 귀
			_rect(img, 12, 2 + hy, 2, 4, fur)
			_rect(img, 10, 2 + hy, 1, 3, Color("ffb6c1"))
			_px(img, 12, 7 + hy, C_EYE)
			_px(img, 14, 8 + hy, Color("ff8fa3"))               # 코
			_rect(img, 2, 11, 2, 2, Color("ffffff"))            # 꼬리
			if up:
				_rect(img, 5, 14, 3, 1, Color("d8cfc0"))
				_rect(img, 9, 14, 3, 1, Color("d8cfc0"))
			else:
				_rect(img, 0, 12, 4, 1, Color("d8cfc0"))        # 쭉 뻗은 뒷다리
				_rect(img, 12, 12, 3, 1, Color("d8cfc0"))       # 앞다리
		"bee":
			img = _blank(10, 8)
			var yellow := Color("ffd23f")
			_rect(img, 2, 3, 6, 3, yellow)
			_rect(img, 3, 2, 4, 1, yellow)
			_rect(img, 3, 6, 4, 1, yellow)
			_rect(img, 4, 2, 1, 5, Color("3a2a10"))             # 줄무늬
			_rect(img, 6, 3, 1, 3, Color("3a2a10"))
			_px(img, 1, 4, Color("3a2a10"))                     # 침
			_px(img, 8, 4, C_EYE)
			var wing := Color(0.85, 0.95, 1.0, 0.9)
			if up:
				_rect(img, 3, 0, 3, 2, wing)
			else:
				_rect(img, 2, 1, 5, 1, wing)
		"ladybug":
			img = _blank(10, 8)
			_disc(img, 4, 4, 3, Color("e5322d"))
			_rect(img, 7, 3, 2, 3, Color("20202a"))             # 머리
			_rect(img, 4, 1, 1, 7, Color("20202a"))             # 등 가운데 선
			for p in [Vector2i(2, 3), Vector2i(6, 3), Vector2i(2, 5), Vector2i(6, 5)]:
				_px(img, p.x, p.y, Color("20202a"))
			if not up:
				_rect(img, 1, 0, 5, 1, Color(0.9, 0.97, 1.0, 0.85))   # 펼친 속날개
		_:                                                      # 6x6 민들레 홀씨
			img = _blank(6, 6)
			_disc(img, 3, 2, 2, Color("f6f6ee"))
			_px(img, 3, 0, Color("ffffff"))
			_px(img, 3, 4, Color("8a7a5a"))
			_px(img, 3, 5, Color("8a7a5a"))
	_outline(img, Color(0.08, 0.2, 0.1, 0.55) if kind == "seed" else Color(0.1, 0.1, 0.16, 0.85))
	return ImageTexture.create_from_image(img)


## 캠프 월드 선택 카드용 24x24 도트 아이콘: "ocean" 물고기+파도 / "forest" 나무+다람쥐.
func create_world_icon_texture(kind: String) -> ImageTexture:
	var img := _blank(24, 24)
	if kind == "forest":
		_rect(img, 5, 13, 3, 9, Color("8a5426"))                # 나무 기둥
		_disc(img, 6, 9, 5, Color("3fae49"))
		_disc(img, 4, 7, 3, Color("6bd66b"))
		_disc(img, 9, 8, 3, Color("2f8f3a"))
		_rect(img, 12, 9, 3, 9, Color("e0953f"))                # 다람쥐 꼬리
		_rect(img, 13, 8, 3, 3, Color("e0953f"))
		_rect(img, 15, 15, 5, 6, Color("c46a2a"))               # 몸
		_disc(img, 19, 13, 2, Color("c46a2a"))                  # 머리
		_px(img, 18, 11, Color("c46a2a"))                       # 귀
		_px(img, 20, 12, C_EYE)
		_rect(img, 16, 18, 3, 2, Color("f5d9a8"))               # 배
		_rect(img, 0, 22, 24, 2, Color("5fae3c"))               # 풀밭
	else:
		_rect(img, 0, 15, 24, 9, Color("2f8fd8"))               # 바닷물
		for x in 24:
			_px(img, x, 14 if int(x / 3.0) % 2 == 0 else 15, Color("bfeeff"))
		_disc(img, 13, 8, 4, Color("ff8a2a"))                   # 물고기
		_rect(img, 9, 5, 8, 7, Color("ff8a2a"))
		_rect(img, 4, 5, 4, 7, Color("ff6a1a"))                 # 꼬리
		_rect(img, 11, 4, 1, 8, Color.WHITE)                    # 줄무늬
		_px(img, 16, 7, C_EYE)
		_px(img, 20, 4, Color("e8fbff"))                        # 방울
		_px(img, 21, 2, Color("e8fbff"))
	_outline(img, C_OUTLINE)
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


## 28x22 리본 달린 숲속 피크닉 보물 바구니 (opened = 뚜껑 젖혀지고 진주·과일이 보인다)
func create_basket_texture(opened: bool) -> ImageTexture:
	var img := _blank(28, 22)
	var straw := Color("d9a35a")
	var straw_d := Color("a8722f")
	var check := Color("ff6b6b")
	_rect(img, 3, 11, 22, 10, straw)                     # 몸통 (짚 엮음)
	for y in range(12, 21, 2):
		for x in range(3 + (y >> 1) % 2, 25, 2):
			_px(img, x, y, straw_d)
	_rect(img, 2, 10, 24, 2, straw_d)                    # 테두리
	if opened:
		_rect(img, 5, 7, 18, 3, Color("fff6d8"))         # 진주 + 빨간 사과
		_disc(img, 10, 8, 2, Color("ffffff"))
		_disc(img, 17, 8, 2, Color("e53935"))
		_px(img, 17, 5, Color("2f8a38"))
		_rect(img, 3, 1, 22, 3, check)                   # 뒤로 젖힌 체크무늬 뚜껑
		for x in range(3, 25, 3):
			_rect(img, x, 1, 1, 3, Color.WHITE)
	else:
		_rect(img, 3, 6, 22, 4, check)                   # 체크무늬 천 뚜껑
		for x in range(3, 25, 3):
			_rect(img, x, 6, 1, 4, Color.WHITE)
		for x in range(8, 21):                           # 손잡이 고리
			var y := 5 - int(sqrt(maxf(0.0, 36.0 - pow(x - 14.0, 2.0))) * 0.7)
			_px(img, x, y, straw_d)
	# 분홍 리본
	_rect(img, 12, 12, 4, 3, Color("ff8fc8"))
	_rect(img, 9, 11, 3, 2, Color("ff8fc8"))
	_rect(img, 16, 11, 3, 2, Color("ff8fc8"))
	_rect(img, 12, 15, 1, 3, Color("ff5fa8"))
	_rect(img, 15, 15, 1, 3, Color("ff5fa8"))
	_outline(img, Color("4a2c12"))
	return ImageTexture.create_from_image(img)


# ───────────────────────── 숲 캠핑 허브 소품 ─────────────────────────

## 72x52 아늑한 A자 캠핑 텐트: 주황 천(오른쪽 그늘) + 따뜻한 불빛이 새는 입구 + 덧댄 천 조각 + 꼭대기 노란 깃발
func create_tent_texture() -> ImageTexture:
	var img := _blank(72, 52)
	var canvas := Color("f28c38")
	var shade := Color("c8602a")
	for y in range(6, 50):
		var half := int((y - 4) * 0.72)
		_rect(img, 36 - half, y, half + 1, 1, canvas)
		_rect(img, 37, y, half, 1, shade)
		_px(img, 36 - half, y, Color("ffb562"))
	_rect(img, 4, 49, 64, 1, Color("8a4a1e"))             # 밑단
	for y in range(24, 50):                               # 열린 입구 (안쪽은 랜턴 불빛)
		var dh := int((y - 22) * 0.45)
		_rect(img, 36 - dh, y, dh * 2 + 1, 1, Color("5a2e1a"))
		if y > 36 and dh > 2:
			_rect(img, 38 - dh, y, dh * 2 - 3, 1, Color("ffcf6b"))
	_rect(img, 22, 38, 6, 5, Color("e05a2a"))             # 덧댄 천 조각 + 바늘땀
	for k in [22, 24, 26]:
		_px(img, k, 38, Color("ffe2b8"))
	_rect(img, 35, 0, 2, 8, Color("6b4423"))              # 기둥 + 깃발
	_rect(img, 37, 0, 6, 3, Color("ffd23f"))
	_px(img, 43, 1, Color("ffd23f"))
	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


## 28x24 모닥불 (frame 0~2 불꽃이 일렁인다): 돌 테두리 + 엇갈린 장작 + 빨강·주황·노랑 3겹 불꽃
func create_campfire_texture(frame: int) -> ImageTexture:
	var img := _blank(28, 24)
	var sway: int = [0, 1, -1][posmod(frame, 3)]
	var tall: int = [0, 1, 0][posmod(frame, 3)]
	_ellipse(img, 14 + sway, 11 - tall, 6, 8 + tall, Color("ff5a2a"), Color(0, 0, 0, 0))
	_px(img, 14 + sway * 2, 2 - tall, Color("ff5a2a"))
	_ellipse(img, 14 + sway, 13, 4, 6, Color("ff9a2a"), Color(0, 0, 0, 0))
	_ellipse(img, 14, 15, 2, 4, Color("ffe066"), Color(0, 0, 0, 0))
	for i in 18:                                           # 엇갈린 장작 두 개
		_rect(img, 5 + i, 20 - int(i / 3.0), 1, 2, Color("7a4a22"))
		_rect(img, 5 + i, 14 + int(i / 3.0), 1, 2, Color("8a5426"))
	for sx in [2, 7, 12, 17, 22]:                          # 돌 테두리
		_rect(img, sx, 21, 4, 3, Color("9aa3ad"))
		_px(img, sx, 21, Color("c9d0d8"))
	_outline(img, Color(0.12, 0.08, 0.06, 0.9))
	return ImageTexture.create_from_image(img)


## 64x10 통나무 의자: 껍질 결 + 양 끝 나이테
func create_log_seat_texture() -> ImageTexture:
	var img := _blank(64, 10)
	_rect(img, 2, 1, 60, 8, Color("7a4a22"))
	_rect(img, 2, 1, 60, 2, Color("a0652f"))
	for x in range(6, 58, 7):
		_rect(img, x, 4 + x % 3, 3, 1, Color("5e3b20"))
	for ex in [2, 60]:
		_ellipse(img, ex, 5, 2, 4, Color("e0b883"), Color("a0703f"))
	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


## 20x44 나무 기둥에 매단 캠핑 랜턴 (노란 불빛 유리)
func create_lantern_texture() -> ImageTexture:
	var img := _blank(20, 44)
	_rect(img, 3, 3, 3, 41, Color("7a4a22"))               # 기둥
	_rect(img, 3, 3, 1, 41, Color("a0652f"))
	_rect(img, 3, 3, 14, 2, Color("7a4a22"))               # 팔
	_rect(img, 13, 5, 1, 3, C_METAL_DARK)                  # 고리
	_rect(img, 10, 8, 8, 2, C_METAL_DARK)                  # 뚜껑
	_rect(img, 10, 10, 8, 10, Color("ffe27a"))             # 유리
	_rect(img, 12, 12, 4, 6, Color("fff6c2"))
	_rect(img, 10, 10, 1, 10, C_METAL)
	_rect(img, 17, 10, 1, 10, C_METAL)
	_rect(img, 10, 20, 8, 2, C_METAL_DARK)                 # 받침
	_outline(img, C_OUTLINE)
	return ImageTexture.create_from_image(img)


## 20x16 글자 나비 — color: 0 노랑 / 1 분홍 / 2 하늘, up: 날개를 위로 편 프레임
func create_butterfly_texture(color: int, up: bool) -> ImageTexture:
	var img := _blank(20, 16)
	var pal: Array = [[Color("ffd93b"), Color("ff9f1a")], [Color("ff8fc8"), Color("e0559a")],
			[Color("8fdcff"), Color("3f8fe0")]][clampi(color, 0, 2)]
	var wing: Color = pal[0]
	var edge: Color = pal[1]
	if up:
		_disc(img, 5, 5, 4, wing)                         # 위 날개 (크게 펼침)
		_disc(img, 14, 5, 4, wing)
		_disc(img, 6, 11, 3, wing)                        # 아래 날개
		_disc(img, 13, 11, 3, wing)
		_px(img, 4, 4, Color.WHITE)
		_px(img, 15, 4, Color.WHITE)
		_disc(img, 5, 6, 1, edge)
		_disc(img, 14, 6, 1, edge)
	else:
		_rect(img, 3, 6, 5, 3, wing)                      # 접힌 날개 (납작)
		_rect(img, 12, 6, 5, 3, wing)
		_rect(img, 5, 9, 3, 3, wing)
		_rect(img, 12, 9, 3, 3, wing)
		_px(img, 4, 7, edge)
		_px(img, 15, 7, edge)
	_rect(img, 9, 4, 2, 9, Color("3a2a1a"))               # 몸통
	_px(img, 9, 3, Color("3a2a1a"))
	_px(img, 8, 1, Color("3a2a1a"))                       # 더듬이
	_px(img, 11, 1, Color("3a2a1a"))
	_px(img, 8, 2, Color("3a2a1a"))
	_px(img, 11, 2, Color("3a2a1a"))
	_outline(img, Color("3a2a1a"))
	return ImageTexture.create_from_image(img)


## 20x18 글자 다람쥐 (오른쪽을 본다) — frame 0 = 서서 도토리 들기 / 1 = 통통 뛰기(꼬리 높이)
func create_squirrel_texture(frame: int) -> ImageTexture:
	var img := _blank(20, 18)
	var fur := Color("c8742f")
	var fur_d := Color("8a4a1c")
	var belly := Color("f6dcb0")
	var ty := 0 if frame == 0 else -1
	# 큰 꼬리 (뒤쪽 S자)
	_disc(img, 4, 7 + ty, 4, fur_d)
	_disc(img, 4, 6 + ty, 3, fur)
	_rect(img, 2, 11 + ty, 4, 4, fur_d)
	_px(img, 3, 4 + ty, Color("e8a060"))
	# 몸통
	_disc(img, 11, 12, 4, fur)
	_rect(img, 11, 10, 3, 5, belly)
	# 머리
	_disc(img, 14, 6, 3, fur)
	_rect(img, 13, 2, 2, 2, fur_d)                         # 귀
	_px(img, 15, 5, C_EYE)
	_px(img, 17, 7, Color("3a1f10"))                       # 코
	_px(img, 15, 7, Color("ff9fb0"))                       # 볼
	# 앞발 (서 있을 땐 위로 들어 도토리를 받친다)
	if frame == 0:
		_rect(img, 15, 9, 2, 2, fur_d)
	else:
		_rect(img, 14, 13, 2, 2, fur_d)
	# 뒷발
	_rect(img, 8, 16, 3, 2, fur_d)
	_rect(img, 12, 16, 3, 2, fur_d)
	_outline(img, Color("3a1f10"))
	return ImageTexture.create_from_image(img)


## 26x26 반짝이는 이슬방울 글자 방울 (나비 아래에 매달린다)
func create_dewdrop_orb_texture() -> ImageTexture:
	var img := _blank(26, 26)
	_disc(img, 13, 14, 11, Color(0.75, 0.95, 1.0, 0.55))
	for y in range(1, 5):                                  # 위쪽 뾰족한 물방울 꼭지
		_rect(img, 13 - ((y - 1) >> 1), y, 1 + ((y - 1) >> 1) * 2, 1, Color(0.75, 0.95, 1.0, 0.55))
	_disc(img, 15, 17, 7, Color(0.6, 1.0, 0.85, 0.25))
	_ring(img, 13, 14, 11, Color(1, 1, 1, 0.95))
	for p in [Vector2i(7, 9), Vector2i(8, 8), Vector2i(7, 11), Vector2i(13, 1)]:
		_px(img, p.x, p.y, Color.WHITE)
	_px(img, 19, 20, Color(0.9, 1.0, 0.8, 0.9))
	return ImageTexture.create_from_image(img)


## 26x26 황금빛 도토리 글자 방울 (다람쥐가 든다) — 위 7줄 깍정이, 아래 알맹이에 글자
func create_acorn_orb_texture() -> ImageTexture:
	var img := _blank(26, 26)
	_disc(img, 13, 15, 10, Color("ffd23f"))                # 알맹이
	_disc(img, 15, 17, 6, Color("ffe680"))
	_rect(img, 13, 24, 1, 2, Color("c9961a"))              # 끝 꼭지
	_rect(img, 2, 4, 22, 5, Color("8a5426"))               # 깍정이
	for x in range(3, 23, 2):
		_px(img, x, 5, Color("b07040"))
		_px(img, x + 1, 7, Color("5a3a22"))
	_rect(img, 12, 1, 2, 3, Color("5a3a22"))               # 꼭지
	for p in [Vector2i(6, 12), Vector2i(7, 11), Vector2i(6, 14)]:
		_px(img, p.x, p.y, Color.WHITE)
	_outline(img, Color("5a3a22"))
	return ImageTexture.create_from_image(img)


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

# ───────────────────────── 실루엣 · 픽셀 헬퍼 ─────────────────────────

## 텍스처의 불투명 부분을 한 색으로 칠한 실루엣 (grow 픽셀만큼 사방으로 부풀림).
## 도감: 미획득 = 검은 실루엣, 획득 = 흰 스티커 테두리.
func create_silhouette(tex: Texture2D, color: Color, grow: int = 0) -> ImageTexture:
	return create_silhouette_from_image(tex.get_image(), color, grow)


func create_silhouette_from_image(src: Image, color: Color, grow: int = 0) -> ImageTexture:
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


## 타원 채우기 (edge.a > 0 이면 가장자리 한 겹을 edge 색으로)
func _ellipse(img: Image, cx: int, cy: int, rx: int, ry: int, c: Color, edge: Color) -> void:
	rx = maxi(rx, 1)
	ry = maxi(ry, 1)
	for dy in range(-ry, ry + 1):
		for dx in range(-rx, rx + 1):
			var d := pow(float(dx) / rx, 2.0) + pow(float(dy) / ry, 2.0)
			if d <= 1.0:
				_px(img, cx + dx, cy + dy, edge if (edge.a > 0.0 and d > 0.68) else c)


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
