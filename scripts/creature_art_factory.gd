class_name CreatureArtFactory
extends PixelArtFactory
## 글자 생물 도트 스프라이트 (CreatureCatalog.KINDS 의 "tex" 가 가리키는 함수들).
## 모든 함수는 (variant: int, frame: int) -> ImageTexture 형태로 통일한다 — 새 동물은 함수 하나 + 카탈로그 한 줄.
## 그림은 모두 오른쪽을 본다 (왼쪽으로 갈 땐 flip_h).


# ───────────────────────── 기존 생물 (호환 래퍼) ─────────────────────────

func jelly_frame(_v: int, _f: int) -> ImageTexture:
	return create_jellyfish_texture()


func clam_frame(_v: int, _f: int) -> ImageTexture:
	return create_clam_texture()


func butterfly_frame(v: int, f: int) -> ImageTexture:
	return create_butterfly_texture(v, f == 0)


func squirrel_frame(_v: int, f: int) -> ImageTexture:
	return create_squirrel_texture(f)


# ───────────────────────── 바다: 아기 거북이 · 복어 · 해마 ─────────────────────────

## 26x18 아기 바다거북 — frame 0/1 = 앞지느러미 아래/위 (헤엄치는 날갯짓)
func turtle_frame(_v: int, f: int) -> ImageTexture:
	var img := _blank(26, 18)
	var shell := Color("4caf50")
	var shell_d := Color("2e7d32")
	var skin := Color("a8e07a")
	var skin_d := Color("6aa84f")
	# 뒷지느러미 + 꼬리
	_rect(img, 4, 12, 4, 2, skin_d)
	_px(img, 2, 9, skin)
	_px(img, 3, 9, skin)
	# 앞지느러미 (frame 에 따라 위아래로 젓는다)
	if f == 0:
		_rect(img, 15, 13, 5, 2, skin_d)
		_rect(img, 18, 15, 2, 1, skin_d)
	else:
		_rect(img, 15, 10, 5, 2, skin_d)
		_rect(img, 18, 9, 2, 1, skin_d)
	# 등껍질: 둥근 돔 + 밝은 육각 무늬 + 노란 테두리
	_ellipse(img, 11, 9, 8, 6, shell, shell_d)
	_rect(img, 4, 13, 15, 1, Color("d9c15a"))
	for p: Vector2i in [Vector2i(8, 6), Vector2i(13, 6), Vector2i(10, 10)]:
		_rect(img, p.x, p.y, 3, 2, Color("8bd46e"))
	_px(img, 7, 5, Color("c8f5a8"))
	# 머리
	_disc(img, 21, 9, 3, skin)
	_px(img, 22, 8, C_EYE)
	_px(img, 23, 8, C_EYE)
	_px(img, 21, 11, Color("ff9fb0"))                      # 볼
	_px(img, 24, 10, skin_d)                               # 웃는 입
	_outline(img, Color("1f4a2a"))
	return ImageTexture.create_from_image(img)


## 22x20 동글동글 복어 — frame 0 = 보통, 1 = 살짝 부풀어 가시가 선다
func puffer_frame(_v: int, f: int) -> ImageTexture:
	var img := _blank(22, 20)
	var body := Color("ffd84a")
	var spike := Color("c98a12")
	var r := 7 if f == 0 else 8
	_rect(img, 0, 8, 3, 5, Color("ff9f43"))                # 꼬리지느러미
	_px(img, 1, 7, Color("ff9f43"))
	_px(img, 1, 13, Color("ff9f43"))
	_disc(img, 11, 10, r, body)
	_ellipse(img, 11, 13, r - 2, 3, Color("fff3a8"), Color(0, 0, 0, 0))   # 하얀 배
	for k in 10:                                           # 가시 (둥글게 빙 둘러)
		var a := TAU * k / 10.0 + 0.3
		var d := r + (1 if f == 0 else 2)
		_px(img, 11 + roundi(cos(a) * d), 10 + roundi(sin(a) * d), spike)
	for p: Vector2i in [Vector2i(7, 7), Vector2i(10, 5), Vector2i(8, 11)]:
		_px(img, p.x, p.y, Color("ff9f43"))                # 주황 점무늬
	_disc(img, 15, 8, 2, Color.WHITE)                      # 큰 눈
	_px(img, 16, 8, C_EYE)
	_px(img, 16, 9, C_EYE)
	_rect(img, 18, 11, 2, 1, Color("ff6b6b"))              # 뽀뽀 입
	_rect(img, 10, 12 if f == 0 else 13, 3, 2, Color("ffb347"))   # 옆지느러미
	_px(img, 14, 11, Color("ffa8b8"))                      # 볼
	_outline(img, Color("6b4a10"))
	return ImageTexture.create_from_image(img)


## 16x26 꼬리를 만 해마 — frame 0/1 = 등지느러미 파닥임
func seahorse_frame(_v: int, f: int) -> ImageTexture:
	var img := _blank(16, 26)
	var c := Color("ff9f43")
	var c_d := Color("d9701a")
	var belly := Color("ffd8a8")
	_disc(img, 8, 5, 3, c)                                 # 머리
	_rect(img, 10, 5, 4, 2, c)                             # 주둥이
	_rect(img, 6, 1, 3, 1, c_d)                            # 왕관 가시
	_px(img, 7, 0, c_d)
	_ellipse(img, 7, 13, 4, 6, c, Color(0, 0, 0, 0))       # 몸통
	for y in range(10, 18, 2):                             # 배 마디
		_rect(img, 8, y, 3, 1, belly)
	_disc(img, 6, 20, 2, c)                                # 말린 꼬리
	_disc(img, 8, 23, 2, c)
	_px(img, 11, 22, c_d)
	_px(img, 11, 21, c_d)
	var fw := 2 if f == 0 else 3                           # 등지느러미
	_rect(img, 3 - (fw - 2), 11, fw, 5, Color("ffe08a"))
	_px(img, 9, 4, C_EYE)
	_px(img, 8, 7, Color("ff6b8a"))                        # 볼
	_outline(img, Color("6b3410"))
	return ImageTexture.create_from_image(img)


# ───────────────────────── 숲: 부엉이 · 아기 여우 · 고슴도치 ─────────────────────────

## 20x20 아기 부엉이 — frame 0 = 날개 접음, 1 = 날개 펼침 (이슬방울을 발에 매달고 난다)
func owl_frame(_v: int, f: int) -> ImageTexture:
	var img := _blank(20, 20)
	var fur := Color("8a5a3c")
	var fur_d := Color("5e3a22")
	if f == 1:                                             # 펼친 날개
		_rect(img, 0, 8, 4, 5, fur_d)
		_rect(img, 16, 8, 4, 5, fur_d)
	_ellipse(img, 10, 11, 7, 8, fur, Color(0, 0, 0, 0))
	_ellipse(img, 10, 14, 4, 4, Color("f6dcb0"), Color(0, 0, 0, 0))   # 배
	for p: Vector2i in [Vector2i(9, 13), Vector2i(11, 15), Vector2i(8, 16)]:
		_px(img, p.x, p.y, Color("c8a070"))
	_rect(img, 4, 2, 2, 3, fur_d)                          # 귀깃
	_rect(img, 14, 2, 2, 3, fur_d)
	for ex in [7, 13]:                                     # 동그란 눈
		_disc(img, ex, 8, 2, Color.WHITE)
		_px(img, ex, 8, C_EYE)
		_px(img, ex, 9, C_EYE)
	_rect(img, 10, 10, 1, 2, Color("ffa21f"))              # 부리
	_px(img, 5, 11, Color("ffa8b8"))
	_px(img, 15, 11, Color("ffa8b8"))
	if f == 0:                                             # 접은 날개
		_rect(img, 3, 11, 2, 5, fur_d)
		_rect(img, 15, 11, 2, 5, fur_d)
	_rect(img, 8, 19, 1, 1, Color("ffd23f"))               # 발
	_rect(img, 11, 19, 1, 1, Color("ffd23f"))
	_outline(img, Color("3a1f10"))
	return ImageTexture.create_from_image(img)


## 24x18 아기 여우 — frame 0 = 서서 도토리 들기, 1 = 통통 뛰기 (꼬리가 위로)
func fox_frame(_v: int, f: int) -> ImageTexture:
	var img := _blank(24, 18)
	var fur := Color("e8742a")
	var fur_d := Color("b04e14")
	var cream := Color("fff0dc")
	var ty := 0 if f == 0 else -2
	_ellipse(img, 5, 10 + ty, 4, 3, fur, Color(0, 0, 0, 0))   # 복슬 꼬리
	_disc(img, 2, 9 + ty, 1, cream)                        # 하얀 꼬리끝
	_ellipse(img, 12, 12, 5, 4, fur, Color(0, 0, 0, 0))    # 몸통
	_rect(img, 12, 12, 4, 3, cream)
	_disc(img, 18, 8, 4, fur)                              # 머리
	_rect(img, 15, 2, 2, 3, fur)                           # 귀
	_rect(img, 20, 2, 2, 3, fur)
	_px(img, 15, 2, fur_d)
	_px(img, 21, 2, fur_d)
	_rect(img, 19, 9, 4, 2, cream)                         # 주둥이
	_px(img, 23, 9, C_EYE)                                 # 코
	_px(img, 19, 7, C_EYE)                                 # 눈
	_px(img, 18, 10, Color("ffa8b8"))                      # 볼
	if f == 0:
		_rect(img, 9, 16, 2, 2, fur_d)
		_rect(img, 14, 16, 2, 2, fur_d)
		_rect(img, 16, 12, 2, 2, fur_d)                    # 들어 올린 앞발
	else:
		_rect(img, 7, 15, 2, 2, fur_d)
		_rect(img, 16, 15, 2, 2, fur_d)
	_outline(img, Color("4a1f08"))
	return ImageTexture.create_from_image(img)


## 22x16 아기 고슴도치 — frame 0 = 서 있기, 1 = 종종걸음 (몸이 살짝 뜬다)
func hedgehog_frame(_v: int, f: int) -> ImageTexture:
	var img := _blank(22, 16)
	var spine := Color("7a5236")
	var spine_d := Color("4a3020")
	var ty := 0 if f == 0 else -1
	_ellipse(img, 9, 9 + ty, 8, 6, spine, Color(0, 0, 0, 0))   # 가시 등
	for k in 8:                                            # 삐죽삐죽 가시 끝
		var x := 2 + k * 2
		_px(img, x, 3 + ty + (k % 2), spine_d)
		_px(img, x, 2 + ty + (k % 2), spine)
	for p: Vector2i in [Vector2i(5, 7), Vector2i(9, 6), Vector2i(7, 10), Vector2i(12, 9)]:
		_px(img, p.x, p.y + ty, Color("a87a52"))
	_ellipse(img, 16, 10 + ty, 4, 3, Color("f0d4a8"), Color(0, 0, 0, 0))   # 얼굴·배
	_px(img, 20, 10 + ty, C_EYE)                           # 코
	_px(img, 17, 8 + ty, C_EYE)                            # 눈
	_px(img, 16, 11 + ty, Color("ffa8b8"))                 # 볼
	if f == 0:
		_rect(img, 7, 14, 2, 2, spine_d)
		_rect(img, 13, 14, 2, 2, spine_d)
	else:
		_rect(img, 6, 13, 2, 2, spine_d)
		_rect(img, 14, 13, 2, 2, spine_d)
	_outline(img, Color("2e1a0e"))
	return ImageTexture.create_from_image(img)
