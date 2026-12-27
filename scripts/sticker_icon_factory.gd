class_name StickerIconFactory
extends PixelArtFactory
## 도감 단어 스티커(28x28) 도트 생성. 픽셀 헬퍼(_rect/_disc 등)는 PixelArtFactory 것을 쓴다.


# ───────────────────────── 단어 스티커 아이콘 (28x28) ─────────────────────────

const WORD_ICON_SIZE := 28
const ICON_EDGE := Color("16324a")


## 단어(word_key)에 어울리는 28x28 도트 그림. WordDatabase 에 새 단어를 추가해도 에러 없이
## 그림이 아직 없는 단어는 노란 별빛 스티커로 대신 보여 준다.
func create_word_icon(word_key: String) -> ImageTexture:
	return ImageTexture.create_from_image(create_word_image(word_key))


func create_word_image(word_key: String) -> Image:
	var img := _blank(WORD_ICON_SIZE, WORD_ICON_SIZE)
	if _draw_spec(img, word_key) or _draw_ocean_icon(img, word_key) or _draw_forest_icon(img, word_key) or _draw_daily_icon(img, word_key) \
			or _draw_sea_more_icon(img, word_key) or _draw_wild_more_icon(img, word_key) \
			or _draw_treasure_more_icon(img, word_key) or _draw_friend_more_icon(img, word_key) \
			or _draw_daily_more_icon(img, word_key) or _draw_ride_food_icon(img, word_key) \
			or _draw_voyage_icon(img, word_key) or _draw_nature_thing_icon(img, word_key) \
			or _draw_home_sea_icon(img, word_key) or _draw_wild_bug_icon(img, word_key) \
			or _draw_family_play_icon(img, word_key) or _draw_short_word_icon(img, word_key) \
			or _draw_harbor_room_icon(img, word_key) or _draw_garden_beast_icon(img, word_key) \
			or _draw_kitchen_icon(img, word_key) or _draw_sea_trip_icon(img, word_key) \
			or _draw_basic_icon(img, word_key):
		_outline(img, ICON_EDGE)
		return img
	match word_key:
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
	return img


# ───────────────────────── 확장 36종: 테마별 보조 함수 (그렸으면 true) ─────────────────────────

const NO_EDGE := Color(0, 0, 0, 0)


## 바다 확장: 꽃게·거북이·돌고래·해마·펭귄·물개·진주·산호·파도 (고래·상어·문어는 기존 그림)
func _draw_ocean_icon(img: Image, key: String) -> bool:
	match key:
		"꽃게":                               # 푸른빛 꽃게: 넓적한 등딱지 + 집게
			_ellipse(img, 14, 17, 11, 6, Color("4f7fd0"), Color("2f559e"))
			_rect(img, 6, 15, 16, 2, Color("8fb4ff"))
			_disc(img, 4, 8, 3, Color("e85a3a"))
			_disc(img, 24, 8, 3, Color("e85a3a"))
			_rect(img, 4, 7, 1, 2, Color("fff3d6"))
			_rect(img, 24, 7, 1, 2, Color("fff3d6"))
			_rect(img, 5, 10, 2, 5, Color("4f7fd0"))
			_rect(img, 21, 10, 2, 5, Color("4f7fd0"))
			_rect(img, 11, 8, 1, 4, Color("2f559e"))
			_rect(img, 16, 8, 1, 4, Color("2f559e"))
			_rect(img, 10, 7, 3, 2, C_EYE)
			_rect(img, 15, 7, 3, 2, C_EYE)
			for x in [3, 7, 19, 23]:
				_rect(img, x, 22, 2, 3, Color("e85a3a"))
		"거북이":                             # 바다거북: 위에서 본 육각 등껍질 + 지느러미발
			_rect(img, 2, 6, 6, 4, Color("8fd07a"))
			_rect(img, 20, 6, 6, 4, Color("8fd07a"))
			_rect(img, 4, 19, 5, 4, Color("8fd07a"))
			_rect(img, 19, 19, 5, 4, Color("8fd07a"))
			_disc(img, 14, 4, 3, Color("8fd07a"))
			_px(img, 13, 3, C_EYE)
			_px(img, 15, 3, C_EYE)
			_ellipse(img, 14, 14, 9, 10, Color("2f8f6a"), Color("1d5e46"))
			_rect(img, 12, 8, 4, 4, Color("6cc48a"))
			_rect(img, 8, 13, 4, 4, Color("6cc48a"))
			_rect(img, 16, 13, 4, 4, Color("6cc48a"))
			_rect(img, 12, 18, 4, 4, Color("6cc48a"))
			_rect(img, 13, 25, 2, 2, Color("8fd07a"))
		"돌고래":                             # 돌고래: 점프하는 둥근 이마 + 부리
			for i in 18:
				var y := 18 - int(sin(float(i) / 17.0 * PI) * 9.0)
				_rect(img, 4 + i, y - 3, 2, 7, Color("5aa0e0"))
				_rect(img, 4 + i, y + 2, 2, 2, Color("d8ecff"))
			_rect(img, 22, 12, 4, 3, Color("5aa0e0"))
			_rect(img, 12, 4, 3, 4, Color("3d7bd6"))
			_rect(img, 1, 20, 4, 2, Color("3d7bd6"))
			_rect(img, 2, 23, 3, 2, Color("3d7bd6"))
			_rect(img, 18, 9, 2, 2, C_EYE)
			_rect(img, 3, 26, 22, 1, Color("8fe0ff"))
		"해마":                               # 해마: 말 머리 + 둥근 배 + 말린 꼬리
			_rect(img, 10, 3, 8, 6, Color("ffb23a"))
			_rect(img, 17, 6, 6, 3, Color("ffb23a"))
			_rect(img, 9, 2, 2, 2, Color("ff8a2a"))
			_rect(img, 13, 4, 2, 2, C_EYE)
			_ellipse(img, 13, 14, 5, 6, Color("ffb23a"), NO_EDGE)
			for y in [11, 14, 17]:
				_rect(img, 12, y, 5, 1, Color("ffe08a"))
			_rect(img, 7, 9, 3, 6, Color("ff8a2a"))
			_rect(img, 12, 19, 3, 4, Color("ffb23a"))
			_ring(img, 15, 24, 2, Color("ffb23a"))
			_rect(img, 18, 12, 3, 4, Color("ffe08a"))
		"펭귄":                               # 펭귄: 흑백 몸 + 노란 부리·발
			_ellipse(img, 14, 15, 9, 11, Color("23232b"), NO_EDGE)
			_ellipse(img, 14, 17, 6, 8, Color.WHITE, NO_EDGE)
			_rect(img, 10, 8, 3, 3, Color.WHITE)
			_rect(img, 15, 8, 3, 3, Color.WHITE)
			_rect(img, 11, 9, 2, 2, C_EYE)
			_rect(img, 16, 9, 2, 2, C_EYE)
			_rect(img, 12, 12, 4, 2, Color("ffb23a"))
			_rect(img, 3, 14, 3, 7, Color("23232b"))
			_rect(img, 22, 14, 3, 7, Color("23232b"))
			_rect(img, 8, 25, 5, 2, Color("ffb23a"))
			_rect(img, 15, 25, 5, 2, Color("ffb23a"))
			_rect(img, 10, 15, 2, 2, Color("ffb3c6"))
			_rect(img, 16, 15, 2, 2, Color("ffb3c6"))
		"물개":                               # 물개: 회색 몸 + 공 묘기
			_disc(img, 14, 5, 4, Color("e0402f"))
			_rect(img, 12, 3, 2, 2, Color("ff9a8a"))
			_ellipse(img, 13, 19, 9, 6, Color("8a98ab"), NO_EDGE)
			_disc(img, 18, 12, 5, Color("8a98ab"))
			_rect(img, 21, 13, 4, 3, Color("b8c4d4"))
			_rect(img, 18, 10, 2, 2, C_EYE)
			_px(img, 24, 13, C_EYE)
			_rect(img, 2, 22, 5, 3, Color("6e7c90"))
			_rect(img, 13, 23, 5, 3, Color("6e7c90"))
			_rect(img, 8, 18, 6, 3, Color("b8c4d4"))
		"진주":                               # 진주: 열린 조개 위 반짝이는 진주
			_dome(img, 14, 12, 11, 9, Color("ffb3c6"))
			for x in [7, 11, 14, 17, 21]:
				_rect(img, x, 5, 1, 7, Color("e88aa8"))
			_rect(img, 3, 18, 22, 7, Color("e88aa8"))
			_rect(img, 4, 18, 20, 2, Color("ffd9e4"))
			_disc(img, 14, 15, 4, Color("f4f1ec"))
			_rect(img, 12, 13, 2, 2, Color.WHITE)
			_rect(img, 16, 17, 2, 1, Color("c9d3e0"))
			_rect(img, 23, 3, 1, 3, Color("fff27a"))
			_rect(img, 22, 4, 3, 1, Color("fff27a"))
		"산호":                               # 산호: 가지 뻗은 분홍 산호
			_rect(img, 12, 12, 4, 13, Color("ff5d73"))
			_rect(img, 6, 8, 3, 10, Color("ff5d73"))
			_rect(img, 6, 16, 8, 3, Color("ff5d73"))
			_rect(img, 19, 5, 3, 12, Color("ff5d73"))
			_rect(img, 14, 15, 7, 3, Color("ff5d73"))
			_rect(img, 12, 4, 3, 9, Color("ff7b8a"))
			for p: Array in [[7, 7], [20, 4], [13, 3]]:
				_disc(img, p[0], p[1], 2, Color("ffa8b8"))
			_rect(img, 3, 24, 22, 3, Color("f2d58a"))
			_disc(img, 24, 21, 2, Color("ffd23f"))
		"파도":                               # 파도: 말려 오는 큰 물결
			_disc(img, 13, 14, 10, Color("3ab4e0"))
			_disc(img, 15, 13, 6, Color("a8e8ff"))
			_disc(img, 17, 14, 4, Color("3ab4e0"))
			_rect(img, 2, 18, 25, 8, Color("2a8cc4"))
			_rect(img, 2, 22, 25, 4, Color("1f6aa5"))
			_rect(img, 5, 4, 8, 2, Color.WHITE)
			_rect(img, 3, 6, 4, 2, Color.WHITE)
			for x in [3, 11, 19]:
				_rect(img, x, 19, 5, 1, Color.WHITE)
		_:
			return false
	return true


## 숲 확장: 토끼·곰·사슴·부엉이·꿀벌·개미·도토리·나무·꽃·구름·무지개 (달팽이는 기존 그림)
func _draw_forest_icon(img: Image, key: String) -> bool:
	match key:
		"토끼":                               # 토끼: 긴 귀 + 분홍 볼
			_rect(img, 7, 1, 5, 12, Color.WHITE)
			_rect(img, 16, 1, 5, 12, Color.WHITE)
			_rect(img, 9, 3, 1, 8, Color("ffa8b8"))
			_rect(img, 18, 3, 1, 8, Color("ffa8b8"))
			_disc(img, 14, 18, 9, Color.WHITE)
			_rect(img, 9, 16, 2, 3, C_EYE)
			_rect(img, 17, 16, 2, 3, C_EYE)
			_rect(img, 13, 20, 2, 2, Color("ff7b9c"))
			_rect(img, 7, 20, 2, 2, Color("ffc2d0"))
			_rect(img, 19, 20, 2, 2, Color("ffc2d0"))
		"곰":                                 # 곰: 갈색 얼굴 + 밝은 주둥이
			_disc(img, 6, 6, 4, Color("8a5a2b"))
			_disc(img, 22, 6, 4, Color("8a5a2b"))
			_disc(img, 6, 6, 2, Color("c48a4e"))
			_disc(img, 22, 6, 2, Color("c48a4e"))
			_disc(img, 14, 15, 11, Color("8a5a2b"))
			_ellipse(img, 14, 19, 5, 4, Color("e0b07a"), NO_EDGE)
			_rect(img, 8, 11, 3, 3, C_EYE)
			_rect(img, 17, 11, 3, 3, C_EYE)
			_rect(img, 12, 16, 4, 3, C_EYE)
		"사슴":                               # 사슴: 가지뿔 + 흰 점박이
			_rect(img, 6, 1, 2, 7, Color("6b4423"))
			_rect(img, 3, 3, 3, 2, Color("6b4423"))
			_rect(img, 20, 1, 2, 7, Color("6b4423"))
			_rect(img, 22, 3, 3, 2, Color("6b4423"))
			_rect(img, 4, 8, 4, 3, Color("c97a3a"))
			_rect(img, 20, 8, 4, 3, Color("c97a3a"))
			_ellipse(img, 14, 15, 7, 9, Color("c97a3a"), NO_EDGE)
			_rect(img, 10, 20, 8, 5, Color("e0a86a"))
			_rect(img, 10, 12, 2, 3, C_EYE)
			_rect(img, 16, 12, 2, 3, C_EYE)
			_rect(img, 13, 21, 2, 2, C_EYE)
			for p: Array in [[9, 9], [18, 9], [14, 8]]:
				_px(img, p[0], p[1], Color("fff3e0"))
		"부엉이":                             # 부엉이: 귀깃 + 큰 노란 눈
			_rect(img, 4, 2, 4, 5, Color("8a5a2b"))
			_rect(img, 20, 2, 4, 5, Color("8a5a2b"))
			_ellipse(img, 14, 15, 10, 11, Color("8a5a2b"), NO_EDGE)
			_ellipse(img, 14, 19, 6, 6, Color("e0b07a"), NO_EDGE)
			_disc(img, 9, 11, 4, Color("fff27a"))
			_disc(img, 19, 11, 4, Color("fff27a"))
			_rect(img, 8, 10, 3, 3, C_EYE)
			_rect(img, 18, 10, 3, 3, C_EYE)
			_rect(img, 13, 13, 2, 3, Color("f28a1e"))
			for p: Array in [[11, 19], [16, 19], [13, 22]]:
				_rect(img, p[0], p[1], 2, 1, Color("8a5a2b"))
		"꿀벌":                               # 꿀벌: 줄무늬 몸 + 투명 날개
			_ellipse(img, 9, 7, 5, 4, Color("d8f0ff"), Color("8fb4d8"))
			_ellipse(img, 19, 7, 5, 4, Color("d8f0ff"), Color("8fb4d8"))
			_ellipse(img, 14, 17, 10, 7, Color("ffd23f"), NO_EDGE)
			_rect(img, 10, 11, 3, 13, C_EYE)
			_rect(img, 16, 11, 3, 13, C_EYE)
			_rect(img, 24, 16, 3, 2, C_EYE)
			_disc(img, 5, 16, 3, Color("23232b"))
			_px(img, 4, 15, Color.WHITE)
			_rect(img, 3, 9, 1, 4, C_EYE)
			_rect(img, 6, 9, 1, 4, C_EYE)
		"개미":                               # 개미: 마디 세 개 + 더듬이
			_disc(img, 6, 13, 4, Color("c0392b"))
			_disc(img, 14, 15, 3, Color("c0392b"))
			_ellipse(img, 22, 16, 5, 5, Color("c0392b"), NO_EDGE)
			_rect(img, 4, 12, 2, 2, Color.WHITE)
			_px(img, 5, 13, C_EYE)
			_rect(img, 3, 4, 1, 6, C_EYE)
			_rect(img, 8, 4, 1, 6, C_EYE)
			_rect(img, 2, 4, 2, 1, C_EYE)
			_rect(img, 8, 4, 2, 1, C_EYE)
			for x in [11, 14, 18]:
				_rect(img, x, 18, 1, 6, C_EYE)
				_rect(img, x - 1, 24, 2, 1, C_EYE)
			_rect(img, 20, 13, 3, 2, Color("ff7a6a"))
		"도토리":                             # 도토리: 까슬한 깍정이 + 반들 열매
			_ellipse(img, 14, 17, 8, 9, Color("c97a3a"), NO_EDGE)
			_rect(img, 10, 14, 2, 6, Color("e0a86a"))
			_dome(img, 14, 12, 11, 7, Color("7a4a1e"))
			_rect(img, 3, 10, 23, 2, Color("7a4a1e"))
			for p: Array in [[7, 8], [11, 6], [15, 8], [19, 6], [22, 9]]:
				_px(img, p[0], p[1], Color("a8743a"))
			_rect(img, 13, 2, 3, 4, Color("6b4423"))
		"나무":                               # 나무: 둥근 수관 + 줄기
			_rect(img, 12, 16, 5, 10, Color("8a5a2b"))
			_rect(img, 13, 18, 1, 6, Color("6b4423"))
			_disc(img, 9, 12, 6, Color("3fae49"))
			_disc(img, 19, 12, 6, Color("3fae49"))
			_disc(img, 14, 8, 7, Color("4fc45a"))
			_rect(img, 10, 5, 4, 2, Color("8ee08a"))
			for p: Array in [[8, 13], [18, 9], [20, 15]]:
				_disc(img, p[0], p[1], 1, Color("e0302f"))
			_rect(img, 5, 25, 19, 2, Color("6cc04a"))
		"꽃":                                 # 꽃: 다섯 꽃잎 + 잎
			_rect(img, 13, 15, 2, 11, Color("3fae49"))
			_rect(img, 15, 19, 6, 3, Color("4fc45a"))
			_rect(img, 7, 21, 6, 3, Color("4fc45a"))
			for i in 5:
				var a := -PI / 2.0 + i * TAU / 5.0
				_disc(img, 14 + roundi(cos(a) * 6.0), 10 + roundi(sin(a) * 6.0), 4, Color("ff7bd5"))
			_disc(img, 14, 10, 3, Color("ffd23f"))
			_px(img, 13, 9, Color.WHITE)
		"구름":                               # 구름: 몽실몽실 흰 구름 + 웃는 얼굴
			_disc(img, 8, 15, 5, Color.WHITE)
			_disc(img, 14, 11, 7, Color.WHITE)
			_disc(img, 20, 14, 6, Color.WHITE)
			_rect(img, 4, 15, 21, 6, Color.WHITE)
			_rect(img, 5, 19, 19, 2, Color("c9e0f2"))
			_rect(img, 11, 13, 2, 2, C_EYE)
			_rect(img, 16, 13, 2, 2, C_EYE)
			_rect(img, 13, 16, 3, 1, Color("ff7b9c"))
			_rect(img, 8, 24, 1, 2, Color("6ac0ff"))
			_rect(img, 19, 24, 1, 2, Color("6ac0ff"))
		"무지개":                             # 무지개: 일곱 빛깔 반원 + 구름
			var cols := ["ff5d5d", "ff9f2b", "ffd23f", "51cf66", "339af0", "5a6ad9", "9775fa"]
			for i in cols.size():
				_dome(img, 14, 22, 13 - i, 15 - i, Color(cols[i]))
			_dome(img, 14, 22, 6, 8, NO_EDGE)            # 가운데를 비워 아치로
			_disc(img, 4, 21, 4, Color.WHITE)
			_disc(img, 24, 21, 4, Color.WHITE)
			_rect(img, 0, 22, 28, 3, Color.WHITE)
		_:
			return false
	return true


## 일상 확장: 우유·치즈·빵·케이크·쿠키·피자·사탕·로봇·공·풍선·피아노·공룡
func _draw_daily_icon(img: Image, key: String) -> bool:
	match key:
		"우유":                               # 우유팩: 박공 지붕 + 파란 띠
			_rect(img, 7, 9, 14, 17, Color.WHITE)
			for i in 6:
				_rect(img, 8 + i, 9 - i, 12 - i * 2, 1, Color("e6edf5"))
			_rect(img, 11, 2, 6, 2, Color("e6edf5"))
			_rect(img, 7, 14, 14, 7, Color("3d7bd6"))
			_disc(img, 14, 17, 2, Color.WHITE)
			_rect(img, 18, 9, 3, 17, Color("c9d3e0"))
		"치즈":                               # 치즈: 구멍 뚫린 노란 쐐기
			for dy in 14:
				_rect(img, 3, 8 + dy, 4 + int(dy * 1.5), 1, Color("ffd23f"))
			_rect(img, 3, 21, 23, 4, Color("ffd23f"))
			_rect(img, 3, 21, 23, 1, Color("ffe98a"))
			_rect(img, 3, 25, 23, 1, Color("e0a81e"))
			for p: Array in [[7, 16, 2], [14, 22, 1], [20, 23, 1], [6, 23, 1]]:
				_disc(img, p[0], p[1], p[2], Color("e0a81e"))
		"빵":                                 # 식빵: 둥근 윗면 + 노릇한 테두리
			_disc(img, 9, 10, 6, Color("c97a3a"))
			_disc(img, 19, 10, 6, Color("c97a3a"))
			_rect(img, 4, 10, 21, 15, Color("c97a3a"))
			_disc(img, 9, 11, 4, Color("fff3d6"))
			_disc(img, 19, 11, 4, Color("fff3d6"))
			_rect(img, 6, 11, 17, 12, Color("fff3d6"))
			_rect(img, 10, 15, 2, 2, C_EYE)
			_rect(img, 17, 15, 2, 2, C_EYE)
			_rect(img, 13, 18, 3, 1, Color("ff7b9c"))
		"케이크":                             # 케이크: 2단 + 크림 + 딸기 + 초
			_rect(img, 4, 17, 20, 8, Color("ffb3c6"))
			_rect(img, 7, 10, 14, 7, Color("fff3d6"))
			_rect(img, 4, 17, 20, 2, Color.WHITE)
			_rect(img, 7, 10, 14, 2, Color.WHITE)
			for x in [6, 11, 16, 21]:
				_rect(img, x, 19, 2, 2, Color.WHITE)
			_disc(img, 11, 8, 2, Color("e0302f"))
			_disc(img, 17, 8, 2, Color("e0302f"))
			_rect(img, 13, 3, 2, 6, Color("8fd7ff"))
			_rect(img, 13, 1, 2, 2, Color("ffb23a"))
			_rect(img, 3, 25, 22, 1, Color("c9d3e0"))
		"쿠키":                               # 쿠키: 초코칩 + 한 입
			_disc(img, 14, 14, 11, Color("d9a05a"))
			_disc(img, 23, 6, 4, NO_EDGE)
			_disc(img, 14, 14, 9, Color("e8b878"))
			_disc(img, 23, 6, 4, NO_EDGE)
			for p: Array in [[9, 10], [15, 8], [12, 15], [18, 16], [8, 18], [15, 20]]:
				_rect(img, p[0], p[1], 3, 2, Color("5a3418"))
		"피자":                               # 피자 조각: 크러스트 + 페퍼로니
			for dy in 20:
				var half := int(float(20 - dy) / 20.0 * 11.0)
				_rect(img, 14 - half, 6 + dy, half * 2 + 1, 1, Color("ffd23f"))
			_rect(img, 2, 3, 25, 4, Color("c97a3a"))
			_rect(img, 2, 3, 25, 1, Color("e0a86a"))
			for p: Array in [[10, 10], [18, 11], [14, 17]]:
				_disc(img, p[0], p[1], 2, Color("d9342b"))
			_px(img, 13, 13, Color("4a9e3a"))
			_px(img, 8, 14, Color("4a9e3a"))
		"사탕":                               # 사탕: 소용돌이 막대사탕
			_rect(img, 13, 16, 2, 11, Color("f4f1ec"))
			_disc(img, 14, 10, 9, Color("ff5da8"))
			_ring(img, 14, 10, 6, Color("fff3f8"))
			_ring(img, 14, 10, 3, Color("fff3f8"))
			_px(img, 14, 10, Color("fff3f8"))
			_rect(img, 9, 4, 3, 2, Color("ffc2dd"))
		"로봇":                               # 로봇: 네모 머리 + 안테나 + 하트 패널
			_rect(img, 13, 1, 2, 4, Color("8a98ab"))
			_disc(img, 14, 1, 1, Color("e0302f"))
			_rect(img, 6, 5, 16, 10, Color("9aa7b8"))
			_rect(img, 8, 7, 4, 4, Color("8fe0ff"))
			_rect(img, 16, 7, 4, 4, Color("8fe0ff"))
			_rect(img, 9, 8, 2, 2, C_EYE)
			_rect(img, 17, 8, 2, 2, C_EYE)
			_rect(img, 11, 12, 6, 1, C_EYE)
			_rect(img, 4, 9, 2, 3, Color("6e7c90"))
			_rect(img, 22, 9, 2, 3, Color("6e7c90"))
			_rect(img, 8, 16, 12, 9, Color("6e7c90"))
			_rect(img, 3, 17, 5, 2, Color("9aa7b8"))
			_rect(img, 20, 17, 5, 2, Color("9aa7b8"))
			_rect(img, 12, 19, 2, 2, Color("ff5d73"))
			_rect(img, 14, 19, 2, 2, Color("ff5d73"))
			_rect(img, 13, 21, 2, 1, Color("ff5d73"))
			_rect(img, 9, 25, 4, 2, Color("3a3f4a"))
			_rect(img, 15, 25, 4, 2, Color("3a3f4a"))
		"공":                                 # 공: 알록달록 비치볼
			_disc(img, 14, 14, 11, Color("ff5d5d"))
			for dy in range(-11, 12):
				var half := int(sqrt(float(121 - dy * dy)))
				_rect(img, 14 - int(half / 3.0), 14 + dy, maxi(1, int(half * 2 / 3.0)), 1, Color.WHITE)
			for dy in range(-11, 12):
				var half := int(sqrt(float(121 - dy * dy)))
				_rect(img, 14 - int(half / 7.0), 14 + dy, maxi(1, int(half * 2 / 7.0)), 1, Color("339af0"))
			_rect(img, 3, 13, 22, 2, Color("ffd23f"))
			_rect(img, 8, 6, 3, 2, Color("ffd9d9"))
		"풍선":                               # 풍선 두 개 + 줄
			_ellipse(img, 10, 9, 6, 7, Color("ff5d73"), NO_EDGE)
			_ellipse(img, 19, 11, 6, 7, Color("4a90d9"), NO_EDGE)
			_rect(img, 7, 5, 2, 3, Color("ffb3c0"))
			_rect(img, 16, 7, 2, 3, Color("a8d0ff"))
			_rect(img, 9, 16, 3, 2, Color("d9405a"))
			_rect(img, 18, 18, 3, 2, Color("2f6ab0"))
			for y in range(18, 27):
				_px(img, 10 + int((y - 18) / 3.0), y, Color("6e6354"))
				_px(img, 19 - int((y - 18) / 3.0), y + 1, Color("6e6354"))
		"피아노":                             # 피아노 건반: 흰 건반 + 검은 건반
			_rect(img, 2, 6, 24, 18, C_EYE)
			_rect(img, 2, 6, 24, 4, Color("3a3f4a"))
			for i in 6:
				_rect(img, 3 + i * 4, 10, 3, 13, Color.WHITE)
			for i in [0, 1, 3, 4]:
				_rect(img, 5 + i * 4, 10, 2, 8, C_EYE)
			_rect(img, 4, 7, 5, 1, Color("ffd23f"))
		"공룡":                               # 공룡: 초록 공룡 + 등 가시
			_ellipse(img, 13, 18, 9, 6, Color("5cc04a"), NO_EDGE)
			_rect(img, 18, 7, 5, 11, Color("5cc04a"))
			_rect(img, 18, 5, 9, 6, Color("5cc04a"))
			_rect(img, 22, 7, 2, 2, C_EYE)
			_rect(img, 23, 10, 4, 1, Color("2e8b3a"))
			_rect(img, 1, 17, 5, 3, Color("5cc04a"))
			_rect(img, 0, 15, 2, 3, Color("5cc04a"))
			_rect(img, 7, 22, 4, 5, Color("4aa83a"))
			_rect(img, 15, 22, 4, 5, Color("4aa83a"))
			for x in [7, 11, 15]:
				_rect(img, x, 10, 3, 3, Color("ffb23a"))
				_px(img, x + 1, 9, Color("ffb23a"))
			_rect(img, 8, 19, 9, 3, Color("b8e8a0"))
		_:
			return false
	return true


# ───────────────────────── 신규 24종: 바다 12 + 숲 12 보조 함수 ─────────────────────────

## 바다 신규: 불가사리·오징어·복어·잠수함·닻·소라·섬·모래·갈매기·물고기·해초
func _draw_sea_more_icon(img: Image, key: String) -> bool:
	match key:
		"불가사리":                           # 주황 오각별 + 밝은 돌기 점
			for k in 5:
				var a := -PI / 2.0 + k * TAU / 5.0
				for i in 12:
					var t := float(i) / 11.0
					var r := 3 - int(t * 2.0)
					_disc(img, 14 + roundi(cos(a) * t * 11.0), 15 + roundi(sin(a) * t * 11.0), r, Color("f07a3a"))
				_px(img, 14 + roundi(cos(a) * 6.0), 15 + roundi(sin(a) * 6.0), Color("ffd08a"))
				_px(img, 14 + roundi(cos(a) * 9.0), 15 + roundi(sin(a) * 9.0), Color("ffd08a"))
			_disc(img, 14, 15, 3, Color("ff9a5a"))
			_px(img, 14, 15, Color("ffe0a8"))
		"오징어":                             # 분홍 오징어: 뾰족한 몸통 + 귀 지느러미 + 다리
			_ellipse(img, 14, 9, 5, 8, Color("f08aa0"), Color("d4607e"))
			_rect(img, 13, 0, 3, 3, Color("f08aa0"))
			_rect(img, 5, 5, 4, 5, Color("e86f8e"))
			_rect(img, 19, 5, 4, 5, Color("e86f8e"))
			_rect(img, 9, 14, 11, 4, Color("f08aa0"))
			_rect(img, 10, 14, 3, 3, Color.WHITE)
			_rect(img, 16, 14, 3, 3, Color.WHITE)
			_rect(img, 11, 15, 2, 2, C_EYE)
			_rect(img, 17, 15, 2, 2, C_EYE)
			for x in [9, 12, 15, 18]:
				_rect(img, x, 18, 2, 8, Color("f08aa0"))
				_px(img, x, 24, Color("ffc2d0"))
		"복어":                               # 노란 둥근 복어: 가시 + 꼬리 + 뽀로통 입
			for p: Array in [[14, 3], [7, 6], [21, 6], [4, 13], [24, 13], [7, 22], [21, 22]]:
				_rect(img, p[0], p[1], 2, 3, Color("d9a21b"))
			_disc(img, 13, 14, 9, Color("ffd23f"))
			_ellipse(img, 13, 19, 6, 3, Color("fff3a8"), NO_EDGE)
			_rect(img, 22, 11, 5, 7, Color("e8a02a"))
			_rect(img, 8, 10, 4, 4, Color.WHITE)
			_rect(img, 9, 11, 2, 3, C_EYE)
			_rect(img, 3, 15, 3, 3, Color("ff7b6b"))
			_rect(img, 12, 6, 3, 2, Color("e8a02a"))
		"잠수함":                             # 노란 잠수함: 둥근 몸통 + 전망탑 + 잠망경 + 창문
			_ellipse(img, 13, 17, 12, 6, Color("ffd23f"), Color("d9a21b"))
			_rect(img, 9, 8, 8, 6, Color("ffd23f"))
			_rect(img, 13, 3, 2, 5, Color("9aa7b8"))
			_rect(img, 13, 3, 5, 2, Color("9aa7b8"))
			for x in [7, 12, 17]:
				_disc(img, x, 17, 2, Color("8fe0ff"))
				_px(img, x - 1, 16, Color.WHITE)
			_rect(img, 24, 13, 3, 9, Color("9aa7b8"))
			_rect(img, 25, 11, 2, 2, Color("5d6878"))
			_rect(img, 25, 22, 2, 2, Color("5d6878"))
			_rect(img, 4, 19, 10, 1, Color("e8a02a"))
		"닻":                                 # 닻: 고리 + 기둥 + 가로대 + 휜 갈고리
			_ring(img, 14, 4, 3, Color("9aa7b8"))
			_rect(img, 13, 7, 3, 16, Color("7a8798"))
			_rect(img, 8, 10, 13, 3, Color("9aa7b8"))
			for i in 7:                                         # 양쪽 휜 팔
				var yy := 18 + int(sin(float(i) / 6.0 * PI * 0.5) * 6.0)
				_rect(img, 5 + i, yy, 2, 3, Color("9aa7b8"))
				_rect(img, 22 - i, yy, 2, 3, Color("9aa7b8"))
			_rect(img, 3, 17, 4, 3, Color("9aa7b8"))
			_rect(img, 21, 17, 4, 3, Color("9aa7b8"))
			_rect(img, 14, 8, 1, 14, Color("c9d3e0"))
		"섬":                                 # 야자수 섬: 모래 언덕 + 야자수 + 파도
			_rect(img, 0, 20, 28, 8, Color("3ab4e0"))
			_dome(img, 14, 22, 11, 7, Color("f2d58a"))
			_rect(img, 2, 22, 24, 1, Color("d9b45a"))
			for i in 8:
				_rect(img, 14 + i / 3, 8 + i * 2, 2, 3, Color("8a5a2b"))
			for p: Array in [[-5, -1], [-3, -3], [4, -2], [6, 0], [1, -4]]:
				_rect(img, 16 + p[0], 8 + p[1], 5, 2, Color("3fa94a"))
			_rect(img, 3, 24, 5, 1, Color("8fe0ff"))
			_rect(img, 18, 26, 6, 1, Color.WHITE)
		"모래":                               # 모래성: 탑 3개 + 깃발 + 바닥
			_rect(img, 2, 24, 24, 3, Color("d9b45a"))
			_rect(img, 4, 14, 20, 10, Color("f2d58a"))
			_rect(img, 3, 9, 6, 15, Color("f2d58a"))
			_rect(img, 19, 9, 6, 15, Color("f2d58a"))
			_rect(img, 11, 7, 6, 17, Color("f2d58a"))
			for x in [3, 5, 7, 19, 21, 23, 11, 13, 15]:         # 성가퀴
				_rect(img, x, 7 if x in [11, 13, 15] else 7 + 2, 2, 2, Color("f2d58a"))
			_rect(img, 12, 18, 4, 6, Color("c98a3c"))
			_rect(img, 13, 1, 1, 6, Color("8a5a2b"))
			_rect(img, 14, 1, 5, 3, Color("e85a3a"))
			_rect(img, 5, 16, 3, 1, Color("fff3d6"))
		"갈매기":                             # 하얀 갈매기: 활짝 편 날개 + 노란 부리
			for i in 11:
				_rect(img, 1 + i, 12 - int(sin(float(i) / 10.0 * PI) * 6.0), 2, 4, Color.WHITE)
				_rect(img, 16 + i, 12 - int(sin(float(i) / 10.0 * PI) * 6.0), 2, 4, Color.WHITE)
			_rect(img, 1, 10, 4, 3, Color("8a97a8"))
			_rect(img, 23, 10, 4, 3, Color("8a97a8"))
			_ellipse(img, 14, 16, 5, 6, Color.WHITE, NO_EDGE)
			_disc(img, 14, 9, 4, Color.WHITE)
			_rect(img, 16, 9, 5, 2, Color("ffb23a"))
			_rect(img, 14, 7, 2, 2, C_EYE)
			_rect(img, 12, 22, 4, 4, Color("e0e8f0"))
		"물고기":                             # 주황 물고기: 몸통 + 꼬리 + 지느러미 + 비늘
			_ellipse(img, 12, 14, 10, 7, Color("ff9a3a"), Color("e8702a"))
			for i in 8:                                         # 꼬리
				_rect(img, 21 + i / 2, 14 - i, 2, i * 2 + 1, Color("ff7a2a"))
			_rect(img, 9, 5, 7, 3, Color("ff7a2a"))
			_rect(img, 10, 19, 5, 3, Color("ff7a2a"))
			_rect(img, 5, 11, 4, 4, Color.WHITE)
			_rect(img, 6, 12, 2, 3, C_EYE)
			_rect(img, 12, 10, 1, 8, Color("ffd08a"))
			_rect(img, 16, 10, 1, 8, Color("ffd08a"))
		"해초":                               # 초록 해초 세 줄기: 물결 모양
			for p: Array in [[6, 24], [13, 26], [20, 23]]:
				for i in 22:
					var sx: int = p[0] + roundi(sin(float(i) * 0.5) * 2.5)
					_rect(img, sx, p[1] - i, 3, 2, Color("2f9f5a") if i % 5 != 0 else Color("6cd47a"))
			_rect(img, 0, 25, 28, 3, Color("d9b45a"))
		"소라":                               # 소라: 나선 껍질 + 뾰족한 꼭대기 + 분홍 입구
			_disc(img, 13, 17, 9, Color("f5d9b0"))
			for i in 6:
				_rect(img, 20 - i * 2, 10 - i, 3 + i, 2, Color("f5d9b0"))
			_rect(img, 25, 6, 2, 2, Color("e0b080"))
			_ring(img, 13, 17, 6, Color("d9a46a"))
			_ring(img, 13, 17, 3, Color("d9a46a"))
			_ellipse(img, 7, 20, 4, 5, Color("ff9aa8"), NO_EDGE)
			_rect(img, 14, 9, 7, 1, Color("d9a46a"))
		_:
			return false
	return true


## 숲 신규: 늑대·원숭이·기린·얼룩말·악어·독수리·거미·텐트·모닥불·나뭇잎·당근·버섯
func _draw_wild_more_icon(img: Image, key: String) -> bool:
	match key:
		"늑대":                               # 회색 늑대: 뾰족 귀 + 흰 주둥이 + 노란 눈
			for sgn in [0, 1]:
				var ex := 3 if sgn == 0 else 17
				for i in 8:
					_rect(img, ex + (i / 2 if sgn == 0 else 7 - i / 2), 2 + i, 8 - i, 1, Color("7a8798"))
			_disc(img, 14, 16, 10, Color("8a97a8"))
			_ellipse(img, 14, 21, 6, 5, Color("e6edf5"), NO_EDGE)
			_rect(img, 7, 12, 4, 3, Color("ffd23f"))
			_rect(img, 17, 12, 4, 3, Color("ffd23f"))
			_rect(img, 9, 12, 2, 3, C_EYE)
			_rect(img, 17, 12, 2, 3, C_EYE)
			_rect(img, 12, 18, 4, 3, C_EYE)
			_rect(img, 6, 6, 3, 4, Color("5d6878"))
			_rect(img, 19, 6, 3, 4, Color("5d6878"))
		"원숭이":                             # 갈색 원숭이: 둥근 귀 + 연한 얼굴 가면
			_disc(img, 3, 14, 4, Color("8a5a2b"))
			_disc(img, 25, 14, 4, Color("8a5a2b"))
			_disc(img, 3, 14, 2, Color("f0c090"))
			_disc(img, 25, 14, 2, Color("f0c090"))
			_disc(img, 14, 13, 10, Color("8a5a2b"))
			_ellipse(img, 14, 16, 7, 7, Color("f0c090"), NO_EDGE)
			_rect(img, 8, 5, 12, 3, Color("6b4423"))
			_rect(img, 9, 12, 3, 3, C_EYE)
			_rect(img, 16, 12, 3, 3, C_EYE)
			_rect(img, 12, 17, 4, 2, Color("c48a4e"))
			_rect(img, 10, 21, 8, 2, Color("c2506f"))
		"기린":                               # 기린: 노란 얼굴 + 갈색 점 + 뿔 두 개 + 긴 목
			_rect(img, 9, 15, 10, 13, Color("ffcf4a"))
			_rect(img, 9, 20, 3, 3, Color("a0652f"))
			_rect(img, 15, 24, 3, 3, Color("a0652f"))
			_rect(img, 12, 3, 2, 4, Color("a0652f"))
			_rect(img, 17, 3, 2, 4, Color("a0652f"))
			_rect(img, 11, 2, 4, 2, Color("6b4423"))
			_rect(img, 16, 2, 4, 2, Color("6b4423"))
			_rect(img, 6, 8, 4, 3, Color("ffcf4a"))
			_rect(img, 21, 8, 4, 3, Color("ffcf4a"))
			_rect(img, 9, 6, 13, 10, Color("ffcf4a"))
			_rect(img, 10, 12, 11, 4, Color("fff0b0"))
			_rect(img, 11, 9, 2, 2, C_EYE)
			_rect(img, 18, 9, 2, 2, C_EYE)
			_rect(img, 13, 13, 1, 2, Color("a0652f"))
			_rect(img, 17, 13, 1, 2, Color("a0652f"))
			_rect(img, 12, 6, 3, 2, Color("a0652f"))
		"얼룩말":                             # 얼룩말: 흰 얼굴 + 검은 줄무늬 + 갈기
			_rect(img, 4, 3, 5, 8, Color.WHITE)
			_rect(img, 19, 3, 5, 8, Color.WHITE)
			_rect(img, 5, 4, 2, 5, C_EYE)
			_rect(img, 20, 4, 2, 5, C_EYE)
			_rect(img, 11, 1, 6, 6, C_EYE)
			_rect(img, 7, 6, 14, 20, Color.WHITE)
			for x in [8, 12, 16, 19]:
				_rect(img, x, 8, 2, 8, C_EYE)
			_rect(img, 8, 11, 3, 3, C_EYE)
			_rect(img, 18, 11, 3, 3, C_EYE)
			_rect(img, 9, 12, 1, 1, Color.WHITE)
			_rect(img, 19, 12, 1, 1, Color.WHITE)
			_rect(img, 8, 19, 12, 7, Color("5d6878"))
			_rect(img, 10, 22, 2, 2, C_EYE)
			_rect(img, 16, 22, 2, 2, C_EYE)
		"악어":                               # 초록 악어: 긴 주둥이 + 하얀 이빨 + 눈 혹
			_rect(img, 1, 11, 24, 5, Color("3fae5a"))
			_rect(img, 1, 18, 24, 5, Color("2f8f4a"))
			_rect(img, 3, 16, 20, 2, Color("c2506f"))
			for x in range(3, 23, 4):
				_px(img, x, 16, Color.WHITE)
				_px(img, x + 1, 16, Color.WHITE)
				_px(img, x + 2, 17, Color.WHITE)
			_rect(img, 20, 6, 6, 8, Color("3fae5a"))
			_rect(img, 21, 7, 3, 3, Color("fff27a"))
			_rect(img, 22, 8, 1, 2, C_EYE)
			_rect(img, 2, 12, 2, 2, Color("1d5e46"))
			_rect(img, 6, 11, 14, 1, Color("6cc48a"))
			_rect(img, 14, 6, 3, 5, Color("2f8f4a"))
			_rect(img, 8, 7, 3, 4, Color("2f8f4a"))
		"독수리":                             # 흰머리 독수리: 갈색 몸 + 흰 머리 + 노란 갈고리 부리
			_ellipse(img, 13, 20, 9, 7, Color("6b4423"), Color("4a2e14"))
			_rect(img, 4, 14, 20, 3, Color("8a5a2b"))
			_disc(img, 13, 9, 6, Color.WHITE)
			_rect(img, 14, 9, 8, 4, Color("ffc23a"))
			_rect(img, 19, 12, 3, 4, Color("ffc23a"))
			_rect(img, 10, 7, 3, 3, Color("ffe08a"))
			_rect(img, 11, 8, 2, 2, C_EYE)
			_rect(img, 9, 26, 3, 2, Color("ffc23a"))
			_rect(img, 16, 26, 3, 2, Color("ffc23a"))
			_rect(img, 5, 21, 3, 5, Color("4a2e14"))
		"거미":                               # 보라 거미: 둥근 배 + 여덟 다리 + 눈
			_disc(img, 14, 17, 6, Color("5a3a8a"))
			_disc(img, 14, 9, 4, Color("7a56b8"))
			_rect(img, 11, 15, 2, 2, Color("ff6b8a"))
			_rect(img, 16, 15, 2, 2, Color("ff6b8a"))
			_rect(img, 12, 8, 2, 2, Color.WHITE)
			_rect(img, 15, 8, 2, 2, Color.WHITE)
			_rect(img, 13, 20, 3, 3, Color("ff6b8a"))
			for i in 4:                                          # 좌우 다리 4쌍
				var ly := 6 + i * 5
				_rect(img, 4 - (i % 2), ly, 7, 2, Color("3a2560"))
				_rect(img, 17, ly, 7 + (i % 2), 2, Color("3a2560"))
				_rect(img, 3 - (i % 2), ly + (2 if i < 2 else -2), 2, 3, Color("3a2560"))
				_rect(img, 24 + (i % 2), ly + (2 if i < 2 else -2), 2, 3, Color("3a2560"))
		"텐트":                               # 주황 캠핑 텐트: 삼각 + 열린 문 + 깃발
			for i in 16:
				_rect(img, 14 - i, 9 + i, i * 2 + 1, 1, Color("f08a24"))
			_rect(img, 0, 24, 28, 3, Color("5cc04a"))
			for i in 8:
				_rect(img, 14 - i / 2, 16 + i, 1 + i, 1, Color("3a2a1a"))
			_rect(img, 11, 24, 7, 1, Color("3a2a1a"))
			_rect(img, 14, 9, 1, 15, Color("c4560f"))
			_rect(img, 14, 2, 1, 7, Color("8a5a2b"))
			_rect(img, 15, 2, 6, 3, Color("e85a3a"))
			_rect(img, 5, 20, 4, 1, Color("ffb85c"))
		"모닥불":                             # 모닥불: 엇갈린 통나무 + 빨강·주황·노랑 불꽃
			_rect(img, 3, 24, 22, 3, Color("8a5a2b"))
			for i in 6:
				_rect(img, 4 + i, 18 + i, 4, 2, Color("6b4423"))
				_rect(img, 20 - i, 18 + i, 4, 2, Color("6b4423"))
			for p: Array in [[14, 3, 3, 15, "e8402a"], [8, 9, 3, 10, "ff7a2a"], [19, 10, 3, 9, "ff7a2a"]]:
				for i in p[3]:
					var hw: int = maxi(1, int(p[2] * (1.0 - absf(float(i) / p[3] - 0.45) * 0.9)))
					_rect(img, p[0] - hw + 1, p[1] + i, hw * 2, 1, Color(p[4]))
			_rect(img, 12, 14, 5, 7, Color("ffd23f"))
			_rect(img, 13, 11, 3, 4, Color("fff3a8"))
		"나뭇잎":                             # 초록 나뭇잎: 비스듬한 잎 + 중앙 잎맥 + 줄기
			_ellipse(img, 14, 14, 8, 11, Color("4fc25a"), Color("2f8f3a"))
			for i in 9:
				_rect(img, 13, 5 + i * 2, 2, 2, Color("2f8f3a"))
			for i in 4:
				_rect(img, 9 + i * 1, 9 + i * 3, 4, 1, Color("8fe08a"))
				_rect(img, 15 + 0, 9 + i * 3, 4, 1, Color("8fe08a"))
			_rect(img, 13, 24, 2, 4, Color("8a5a2b"))
			_rect(img, 10, 7, 3, 1, Color("b8f2a0"))
		"당근":                               # 당근: 주황 원뿔 + 가로 주름 + 초록 잎
			for i in 20:
				_rect(img, 14 - 6 + i * 6 / 20, 7 + i, 12 - i * 12 / 20 + 1, 1, Color("ff8a24"))
			for p: Array in [[8, 13, 5], [14, 18, 4], [9, 22, 3]]:
				_rect(img, p[0], p[1], p[2], 1, Color("c4560f"))
			_rect(img, 9, 9, 2, 3, Color("ffb85c"))
			for x in [9, 13, 17]:
				_rect(img, x, 1, 3, 6, Color("3fae5a"))
			_rect(img, 10, 2, 1, 3, Color("8fe08a"))
		"버섯":                               # 빨간 버섯: 흰 점 갓 + 크림색 기둥
			_rect(img, 10, 14, 9, 11, Color("f5e6c8"))
			_rect(img, 10, 22, 9, 3, Color("e0c89a"))
			_dome(img, 14, 17, 13, 13, Color("e53b3b"))
			_rect(img, 1, 16, 27, 2, Color("b82a2a"))
			for d: Array in [[6, 10, 4], [14, 6, 4], [19, 11, 3], [11, 12, 2]]:
				_rect(img, d[0], d[1], d[2], d[2], Color.WHITE)
			_rect(img, 5, 8, 3, 1, Color("ff8a8a"))
		_:
			return false
	return true


## 추가 단어 (바다·보물찾기·물건): 병·삽·컵·알·그물·장어·등대·지도·열쇠·모자·인어공주·보물상자·모래성·조약돌·수영복
func _draw_treasure_more_icon(img: Image, key: String) -> bool:
	match key:
		"병":                                 # 편지가 든 유리병
			_rect(img, 11, 1, 6, 4, Color("a0652f"))
			_rect(img, 11, 5, 6, 5, Color("8fe0d0"))
			_rect(img, 9, 9, 10, 2, Color("8fe0d0"))
			_rect(img, 7, 11, 14, 15, Color("8fe0d0"))
			_rect(img, 10, 13, 8, 11, Color("fff3d6"))
			_rect(img, 11, 16, 6, 1, Color("a0764a"))
			_rect(img, 11, 19, 6, 1, Color("a0764a"))
			_rect(img, 8, 12, 1, 11, Color.WHITE)
		"삽":                                 # 모래 놀이 삽
			_rect(img, 9, 1, 10, 3, Color("ffd23f"))
			_rect(img, 9, 4, 3, 3, Color("ffd23f"))
			_rect(img, 16, 4, 3, 3, Color("ffd23f"))
			_rect(img, 9, 6, 10, 2, Color("e0a422"))
			_rect(img, 13, 8, 2, 7, Color("e0a422"))
			_rect(img, 7, 14, 14, 7, Color("e8453a"))
			for i in 6:
				_rect(img, 7 + i, 21 + i, 14 - i * 2, 1, Color("e8453a"))
			_rect(img, 9, 15, 2, 6, Color("ff8a7a"))
			_rect(img, 13, 15, 2, 8, Color("b82a2a"))
		"컵":                                 # 손잡이 컵
			_ring(img, 21, 14, 5, Color("4dabf7"))
			_ring(img, 21, 14, 4, Color("4dabf7"))
			_rect(img, 4, 6, 16, 18, Color("4dabf7"))
			_rect(img, 5, 24, 14, 1, Color("2f7fc0"))
			_rect(img, 4, 6, 16, 3, Color("d6f2ff"))
			_rect(img, 6, 11, 2, 9, Color("9bd4ff"))
			_disc(img, 13, 16, 3, Color("ffd23f"))
		"알":                                 # 점박이 알
			_ellipse(img, 14, 17, 9, 9, Color("fff3d6"), NO_EDGE)
			_ellipse(img, 14, 13, 7, 11, Color("fff3d6"), NO_EDGE)
			_disc(img, 10, 12, 2, Color("8fd7a8"))
			_disc(img, 17, 9, 1, Color("8fd7a8"))
			_disc(img, 18, 17, 2, Color("8fd7a8"))
			_disc(img, 11, 21, 1, Color("8fd7a8"))
			_rect(img, 11, 5, 3, 2, Color.WHITE)
		"그물":                               # 고기잡이 그물: 부표 줄 + 늘어진 그물에 걸린 물고기
			for y in 19:
				var hw := 12 - y * y / 40
				for x in range(14 - hw, 14 + hw + 1):
					var knot: bool = (x + y) % 5 == 0 or (x - y + 50) % 5 == 0
					_px(img, x, 6 + y, Color("a0764a") if knot else Color("d6f2ff"))
			_ellipse(img, 13, 16, 6, 4, Color("ff9f1c"), NO_EDGE)
			for i in 4:
				_rect(img, 18 + i, 15 - i, 1, 3 + i * 2, Color("ff9f1c"))
			_rect(img, 9, 15, 2, 2, C_EYE)
			_rect(img, 1, 5, 26, 2, Color("6b4423"))
			for x in [3, 10, 17, 24]:
				_disc(img, x, 4, 2, Color("e8453a"))
		"장어":                               # 구불구불 긴 장어
			for i in 44:
				var x := 6.0 + i * 0.45
				var y := 14.0 + sin(i * 0.17) * 6.0
				_disc(img, int(x), int(y), 3 if i < 28 else (2 if i < 38 else 1), Color("4a7a6a"))
			for i in range(4, 38):
				_px(img, int(6.0 + i * 0.45), int(14.0 + sin(i * 0.17) * 6.0) + 2, Color("d6e8c0"))
			_disc(img, 6, 13, 4, Color("4a7a6a"))
			_rect(img, 4, 11, 3, 3, Color.WHITE)
			_rect(img, 4, 12, 2, 2, C_EYE)
			_rect(img, 2, 15, 5, 1, Color("ffb3c6"))
		"등대":                               # 빨강 하양 등대 + 불빛
			_rect(img, 1, 5, 8, 3, Color("fff27a"))
			_rect(img, 19, 5, 8, 3, Color("fff27a"))
			for i in 4:
				_rect(img, 13 - i, 0 + i, 2 + i * 2, 1, Color("d6453d"))
			_rect(img, 11, 4, 6, 5, Color("ffd23f"))
			_rect(img, 9, 9, 10, 2, Color("3a4a5a"))
			for i in 13:
				_rect(img, 10 - i / 5, 11 + i, 8 + (i / 5) * 2, 1, Color("e8453a") if (i / 3) % 2 == 0 else Color.WHITE)
			_rect(img, 13, 20, 3, 4, Color("3a4a5a"))
			_ellipse(img, 14, 25, 12, 2, Color("8a98ab"), NO_EDGE)
		"지도":                               # 보물 지도: 점선 + 빨간 X
			_rect(img, 2, 5, 8, 19, Color("f2dca0"))
			_rect(img, 10, 3, 8, 19, Color("e0c27a"))
			_rect(img, 18, 5, 8, 19, Color("f2dca0"))
			_ellipse(img, 6, 10, 2, 3, Color("6cc48a"), NO_EDGE)
			for p: Array in [[5, 18], [8, 16], [11, 14], [14, 14], [17, 16]]:
				_rect(img, p[0], p[1], 2, 1, Color("8a5a2b"))
			for i in 5:
				_rect(img, 19 + i, 13 + i, 2, 1, Color("d9342b"))
				_rect(img, 23 - i, 13 + i, 2, 1, Color("d9342b"))
			_rect(img, 12, 6, 4, 3, Color("4dabf7"))
		"열쇠":                               # 황금 열쇠
			_disc(img, 8, 14, 7, Color("ffc23a"))
			_disc(img, 8, 14, 3, Color(0, 0, 0, 0))
			_rect(img, 14, 12, 13, 4, Color("ffc23a"))
			_rect(img, 19, 16, 3, 4, Color("ffc23a"))
			_rect(img, 24, 16, 3, 5, Color("ffc23a"))
			_rect(img, 15, 12, 12, 1, Color("fff0a8"))
			_rect(img, 5, 8, 5, 1, Color("fff0a8"))
			_rect(img, 15, 15, 12, 1, Color("d99a1a"))
		"모자":                               # 리본 밀짚모자
			_ellipse(img, 14, 20, 13, 5, Color("e8c26a"), Color("c49a3f"))
			_dome(img, 14, 20, 8, 14, Color("f5d88a"))
			_rect(img, 6, 15, 17, 4, Color("e8453a"))
			_rect(img, 19, 18, 3, 5, Color("e8453a"))
			_rect(img, 10, 9, 3, 2, Color("fff0c0"))
		"인어공주":                           # 인어공주: 빨간 머리 + 초록 꼬리
			_disc(img, 12, 8, 7, Color("e8502a"))
			_rect(img, 5, 8, 4, 11, Color("e8502a"))
			_rect(img, 16, 8, 4, 9, Color("e8502a"))
			_disc(img, 12, 9, 4, Color("ffdcb8"))
			_rect(img, 10, 9, 1, 2, C_EYE)
			_rect(img, 14, 9, 1, 2, C_EYE)
			_rect(img, 11, 12, 3, 1, Color("d9527a"))
			_rect(img, 10, 14, 5, 5, Color("ffdcb8"))
			_rect(img, 9, 15, 7, 2, Color("b86ad9"))
			_rect(img, 9, 19, 7, 3, Color("2fae8a"))
			_rect(img, 11, 22, 8, 3, Color("2fae8a"))
			_rect(img, 17, 20, 5, 4, Color("2fae8a"))
			_rect(img, 21, 15, 3, 6, Color("5fd6b0"))
			_rect(img, 22, 21, 5, 3, Color("5fd6b0"))
			_rect(img, 10, 1, 5, 2, Color("ffd23f"))
		"보물상자":                           # 열린 보물상자 + 금화
			_rect(img, 3, 3, 22, 7, Color("8a5a2b"))
			_rect(img, 5, 5, 18, 5, Color("4a2e14"))
			for x in [5, 10, 15, 20]:
				_disc(img, x + 1, 11, 3, Color("ffd23f"))
			_disc(img, 11, 8, 2, Color("ffe88a"))
			_disc(img, 17, 8, 2, Color("ff6b8a"))
			_rect(img, 2, 13, 24, 12, Color("a0652f"))
			_rect(img, 2, 13, 24, 2, Color("ffc23a"))
			_rect(img, 5, 13, 2, 12, Color("ffc23a"))
			_rect(img, 21, 13, 2, 12, Color("ffc23a"))
			_rect(img, 12, 14, 4, 6, Color("ffc23a"))
			_rect(img, 13, 16, 2, 2, C_EYE)
		"모래성":                             # 모래성: 탑 셋 + 깃발
			_rect(img, 2, 12, 7, 14, Color("e8cf94"))
			_rect(img, 19, 12, 7, 14, Color("e8cf94"))
			_rect(img, 8, 15, 12, 11, Color("dcbc78"))
			_rect(img, 10, 9, 8, 8, Color("f2dca8"))
			for x in [2, 7, 19, 24]:
				_rect(img, x, 10, 2, 2, Color("e8cf94"))
			for x in [10, 13, 16]:
				_rect(img, x, 7, 2, 2, Color("f2dca8"))
			_rect(img, 13, 1, 1, 7, Color("8a5a2b"))
			_rect(img, 14, 1, 6, 4, Color("e8453a"))
			_dome(img, 14, 26, 3, 7, Color("8a6a3a"))
			_rect(img, 5, 16, 2, 3, Color("8a6a3a"))
			_rect(img, 22, 16, 2, 3, Color("8a6a3a"))
		"조약돌":                             # 매끈한 조약돌 세 개
			_ellipse(img, 8, 20, 7, 5, Color("8a98ab"), Color("6b788a"))
			_ellipse(img, 20, 20, 7, 5, Color("c9b8a8"), Color("a08f80"))
			_ellipse(img, 14, 11, 8, 5, Color("a8c0c9"), Color("7f98a3"))
			_rect(img, 10, 8, 5, 1, Color.WHITE)
			_rect(img, 5, 17, 4, 1, Color("c9d3e0"))
			_rect(img, 17, 17, 4, 1, Color("f0e6dc"))
		"수영복":                             # 물방울무늬 수영복
			_rect(img, 8, 2, 3, 7, Color("ff6b9a"))
			_rect(img, 17, 2, 3, 7, Color("ff6b9a"))
			_rect(img, 7, 8, 14, 5, Color("ff6b9a"))
			_rect(img, 8, 13, 12, 4, Color("ff6b9a"))
			_rect(img, 6, 17, 16, 4, Color("ff6b9a"))
			for i in 5:
				_rect(img, 8 + i, 21 + i, 12 - i * 2, 1, Color("ff6b9a"))
			_rect(img, 6, 16, 16, 2, Color("ffd23f"))
			for p: Array in [[9, 10], [14, 9], [18, 11], [12, 13], [9, 19], [15, 20], [19, 19]]:
				_rect(img, p[0], p[1], 2, 2, Color.WHITE)
		_:
			return false
	return true


## 추가 단어 (숲·동물): 말·양·쥐·비·돼지·나비·고양이·코끼리·다람쥐
func _draw_friend_more_icon(img: Image, key: String) -> bool:
	match key:
		"말":                                 # 갈색 말: 긴 얼굴 + 갈기 + 흰 줄무늬
			_rect(img, 6, 2, 4, 6, Color("a0652f"))
			_rect(img, 18, 2, 4, 6, Color("a0652f"))
			_rect(img, 7, 6, 14, 13, Color("a0652f"))
			_ellipse(img, 14, 21, 7, 5, Color("e0b890"), NO_EDGE)
			_rect(img, 11, 1, 6, 8, Color("4a2e14"))
			_rect(img, 13, 9, 3, 9, Color.WHITE)
			_rect(img, 8, 11, 3, 3, C_EYE)
			_rect(img, 18, 11, 3, 3, C_EYE)
			_rect(img, 8, 11, 1, 1, Color.WHITE)
			_rect(img, 18, 11, 1, 1, Color.WHITE)
			_rect(img, 10, 20, 2, 2, Color("6b4423"))
			_rect(img, 17, 20, 2, 2, Color("6b4423"))
		"양":                                 # 복슬복슬 양
			for p: Array in [[7, 9], [14, 6], [21, 9], [5, 16], [23, 16], [8, 21], [20, 21]]:
				_disc(img, p[0], p[1], 5, Color("fbfaf7"))
			_ellipse(img, 14, 16, 7, 8, Color("5a5060"), NO_EDGE)
			_rect(img, 3, 13, 5, 3, Color("5a5060"))
			_rect(img, 20, 13, 5, 3, Color("5a5060"))
			_disc(img, 14, 8, 4, Color("fbfaf7"))
			_rect(img, 10, 14, 3, 3, Color.WHITE)
			_rect(img, 16, 14, 3, 3, Color.WHITE)
			_rect(img, 11, 15, 2, 2, C_EYE)
			_rect(img, 16, 15, 2, 2, C_EYE)
			_rect(img, 13, 20, 3, 2, Color("ffb3c6"))
		"쥐":                                 # 회색 쥐: 큰 귀 + 수염
			_disc(img, 6, 8, 5, Color("9aa5b5"))
			_disc(img, 22, 8, 5, Color("9aa5b5"))
			_disc(img, 6, 8, 3, Color("ffb3c6"))
			_disc(img, 22, 8, 3, Color("ffb3c6"))
			_disc(img, 14, 16, 8, Color("9aa5b5"))
			_ellipse(img, 14, 20, 5, 4, Color("e6edf5"), NO_EDGE)
			_rect(img, 9, 14, 2, 3, C_EYE)
			_rect(img, 17, 14, 2, 3, C_EYE)
			_rect(img, 12, 18, 4, 2, Color("ff6b8a"))
			_rect(img, 13, 22, 2, 3, Color.WHITE)
			for y in [18, 21]:
				_rect(img, 2, y, 5, 1, Color("5d6878"))
				_rect(img, 21, y, 5, 1, Color("5d6878"))
		"비":                                 # 비구름 + 빗방울
			_disc(img, 8, 10, 5, Color("9fb2c8"))
			_disc(img, 15, 7, 6, Color("9fb2c8"))
			_disc(img, 21, 11, 4, Color("9fb2c8"))
			_rect(img, 5, 11, 19, 5, Color("9fb2c8"))
			_rect(img, 5, 14, 19, 2, Color("7a8ea8"))
			for p: Array in [[6, 18], [13, 18], [20, 18], [9, 23], [17, 23]]:
				_rect(img, p[0], p[1], 2, 4, Color("3ab4e0"))
		"돼지":                               # 분홍 돼지
			for i in 6:
				_rect(img, 4, 3 + i, 7 - i / 2, 1, Color("f08aa8"))
				_rect(img, 17 + i / 2, 3 + i, 7 - i / 2, 1, Color("f08aa8"))
			_disc(img, 14, 15, 10, Color("ffb3c6"))
			_ellipse(img, 14, 18, 5, 4, Color("f08aa8"), NO_EDGE)
			_rect(img, 11, 17, 2, 3, Color("a03a5a"))
			_rect(img, 16, 17, 2, 3, Color("a03a5a"))
			_rect(img, 8, 11, 2, 3, C_EYE)
			_rect(img, 18, 11, 2, 3, C_EYE)
		"나비":                               # 주황 나비
			_ellipse(img, 7, 10, 6, 7, Color("ff9f1c"), Color("c4560f"))
			_ellipse(img, 21, 10, 6, 7, Color("ff9f1c"), Color("c4560f"))
			_ellipse(img, 8, 20, 5, 5, Color("ffd23f"), Color("c4560f"))
			_ellipse(img, 20, 20, 5, 5, Color("ffd23f"), Color("c4560f"))
			_disc(img, 7, 9, 2, Color.WHITE)
			_disc(img, 21, 9, 2, Color.WHITE)
			_rect(img, 13, 7, 3, 17, Color("4a2e14"))
			_rect(img, 11, 3, 1, 3, Color("4a2e14"))
			_rect(img, 12, 5, 1, 2, Color("4a2e14"))
			_rect(img, 17, 3, 1, 3, Color("4a2e14"))
			_rect(img, 16, 5, 1, 2, Color("4a2e14"))
		"고양이":                             # 주황 고양이: 뾰족 귀 + 줄무늬 + 수염
			for i in 8:
				_rect(img, 4, 2 + i, 2 + i, 1, Color("f59a3a"))
				_rect(img, 22 - i, 2 + i, 2 + i, 1, Color("f59a3a"))
			_ellipse(img, 14, 16, 11, 9, Color("f59a3a"), NO_EDGE)
			_rect(img, 6, 6, 2, 3, Color("ffb3c6"))
			_rect(img, 20, 6, 2, 3, Color("ffb3c6"))
			for x in [10, 13, 16]:
				_rect(img, x, 7, 2, 4, Color("c4560f"))
			_ellipse(img, 14, 20, 5, 3, Color("fff3d6"), NO_EDGE)
			_rect(img, 8, 14, 3, 3, C_EYE)
			_rect(img, 17, 14, 3, 3, C_EYE)
			_rect(img, 8, 14, 1, 1, Color.WHITE)
			_rect(img, 17, 14, 1, 1, Color.WHITE)
			_rect(img, 13, 18, 3, 2, Color("ff6b8a"))
			for y in [18, 21]:
				_rect(img, 1, y, 6, 1, Color.WHITE)
				_rect(img, 21, y, 6, 1, Color.WHITE)
		"코끼리":                             # 코끼리: 큰 귀 + 긴 코 + 상아
			_ellipse(img, 5, 12, 5, 8, Color("7f9ab8"), NO_EDGE)
			_ellipse(img, 22, 12, 5, 8, Color("7f9ab8"), NO_EDGE)
			_ellipse(img, 5, 12, 3, 5, Color("f0b8c8"), NO_EDGE)
			_ellipse(img, 22, 12, 3, 5, Color("f0b8c8"), NO_EDGE)
			_ellipse(img, 14, 11, 8, 9, Color("9ab4d0"), NO_EDGE)
			_rect(img, 11, 15, 6, 10, Color("9ab4d0"))
			_rect(img, 13, 23, 8, 3, Color("9ab4d0"))
			for y in [17, 20]:
				_rect(img, 11, y, 6, 1, Color("7f9ab8"))
			_rect(img, 8, 17, 2, 4, Color.WHITE)
			_rect(img, 18, 17, 2, 4, Color.WHITE)
			_rect(img, 9, 10, 2, 3, C_EYE)
			_rect(img, 17, 10, 2, 3, C_EYE)
		"다람쥐":                             # 다람쥐: 말린 꼬리 + 도토리
			_ellipse(img, 21, 12, 6, 9, Color("c4703a"), NO_EDGE)
			_ellipse(img, 22, 11, 3, 5, Color("e8a86a"), NO_EDGE)
			_rect(img, 5, 1, 3, 4, Color("a0522a"))
			_rect(img, 11, 1, 3, 4, Color("a0522a"))
			_disc(img, 9, 9, 6, Color("c4703a"))
			_ellipse(img, 12, 20, 7, 7, Color("c4703a"), NO_EDGE)
			_ellipse(img, 10, 21, 4, 5, Color("fff0d6"), NO_EDGE)
			_rect(img, 6, 8, 2, 3, C_EYE)
			_rect(img, 11, 8, 2, 3, C_EYE)
			_rect(img, 8, 11, 2, 2, C_EYE)
			_rect(img, 5, 17, 6, 2, Color("6b4423"))
			_rect(img, 6, 19, 4, 3, Color("e0a45a"))
		_:
			return false
	return true


## 추가 단어 (몸·바다·생활용품): 손·발·코·입·귀·수달·가재·요트·해적·얼음·우산·신발·가방·시계·침대·오리발·바닷가·수족관
func _draw_daily_more_icon(img: Image, key: String) -> bool:
	var skin := Color("ffcfa0")
	var skin_dk := Color("e8a878")
	match key:
		"손":                                 # 쫙 편 손바닥
			_rect(img, 8, 13, 13, 11, skin)
			_rect(img, 10, 24, 9, 3, skin)
			for p: Array in [[8, 5, 9], [11, 2, 12], [15, 3, 11], [19, 6, 9]]:
				_rect(img, p[0], p[1], 2, p[2], skin)
				_rect(img, p[0] + (0 if p[0] < 19 else 0), p[1], 2, 2, Color("ffe6cc"))
			for i in 5:
				_rect(img, 3 + i, 12 + i, 3, 3, skin)
			_rect(img, 11, 18, 7, 1, skin_dk)
			_rect(img, 10, 21, 5, 1, skin_dk)
		"발":                                 # 맨발 옆모습 + 발가락
			_rect(img, 5, 2, 8, 17, skin)
			_rect(img, 5, 17, 17, 8, skin)
			_disc(img, 22, 21, 4, skin)
			_rect(img, 13, 14, 4, 4, skin)
			_rect(img, 16, 16, 4, 2, skin)
			for x in [17, 20, 23]:
				_rect(img, x, 19, 1, 4, skin_dk)
			_rect(img, 24, 19, 2, 2, Color("ffe6cc"))
			_rect(img, 5, 24, 18, 1, skin_dk)
		"코":                                 # 코: 콧대 + 콧구멍
			for i in 14:
				_rect(img, 12 - i / 4, 3 + i, 5 + (i / 4) * 2, 1, skin)
			_disc(img, 14, 19, 6, skin)
			_disc(img, 7, 20, 4, skin)
			_disc(img, 21, 20, 4, skin)
			_rect(img, 8, 21, 4, 2, Color("a05a3a"))
			_rect(img, 17, 21, 4, 2, Color("a05a3a"))
			_rect(img, 13, 5, 2, 12, Color("ffe6cc"))
		"입":                                 # 활짝 웃는 입: 이 + 혀
			_rect(img, 3, 8, 22, 5, Color("e8453a"))
			_dome(img, 9, 9, 5, 4, Color("e8453a"))
			_dome(img, 19, 9, 5, 4, Color("e8453a"))
			for i in 12:
				var hw := int(sqrt(1.0 - pow(i / 12.0, 2.0)) * 12.0)
				_rect(img, 14 - hw, 11 + i, hw * 2 + 1, 1, Color("e8453a"))
			for i in 8:
				var hw2 := int(sqrt(1.0 - pow(i / 8.0, 2.0)) * 9.0)
				_rect(img, 14 - hw2, 11 + i, hw2 * 2 + 1, 1, Color("6b1a2a"))
			_rect(img, 6, 11, 17, 3, Color.WHITE)
			_ellipse(img, 14, 18, 4, 2, Color("ff8aa0"), NO_EDGE)
		"귀":                                 # 귀: 바깥귀 + 안쪽 굴곡
			_ellipse(img, 14, 10, 8, 9, skin, NO_EDGE)
			_ellipse(img, 12, 19, 6, 7, skin, NO_EDGE)
			_ellipse(img, 14, 10, 5, 6, skin_dk, NO_EDGE)
			_ellipse(img, 13, 12, 4, 5, skin, NO_EDGE)
			_ellipse(img, 13, 16, 3, 4, Color("a05a3a"), NO_EDGE)
			_rect(img, 9, 12, 3, 5, skin)
		"수달":                               # 수달: 갈색 얼굴 + 크림색 볼 + 조개
			_disc(img, 5, 6, 3, Color("7a4e2e"))
			_disc(img, 23, 6, 3, Color("7a4e2e"))
			_ellipse(img, 14, 12, 11, 10, Color("8f5f3a"), NO_EDGE)
			_ellipse(img, 14, 16, 8, 6, Color("f2dcb8"), NO_EDGE)
			_rect(img, 8, 9, 3, 3, C_EYE)
			_rect(img, 18, 9, 3, 3, C_EYE)
			_rect(img, 8, 9, 1, 1, Color.WHITE)
			_rect(img, 18, 9, 1, 1, Color.WHITE)
			_rect(img, 12, 12, 5, 3, C_EYE)
			_rect(img, 14, 15, 1, 3, Color("7a4e2e"))
			for y in [15, 18]:
				_rect(img, 1, y, 6, 1, Color("5a3a20"))
				_rect(img, 22, y, 6, 1, Color("5a3a20"))
			_dome(img, 14, 27, 6, 6, Color("ff9ab8"))
			for x in [11, 14, 17]:
				_rect(img, x, 23, 1, 4, Color("d9527a"))
		"가재":                               # 빨간 가재: 큰 집게 + 마디 꼬리
			_disc(img, 5, 6, 4, Color("e8453a"))
			_disc(img, 23, 6, 4, Color("e8453a"))
			_rect(img, 4, 1, 3, 5, Color(0, 0, 0, 0))
			_rect(img, 22, 1, 3, 5, Color(0, 0, 0, 0))
			_rect(img, 6, 10, 3, 4, Color("e8453a"))
			_rect(img, 20, 10, 3, 4, Color("e8453a"))
			_rect(img, 8, 12, 13, 2, Color("e8453a"))
			_ellipse(img, 14, 13, 5, 6, Color("e8453a"), NO_EDGE)
			for i in 3:
				_rect(img, 10 + i / 2, 18 + i * 2, 9 - (i / 2) * 2, 2, Color("ff7a5c") if i % 2 == 0 else Color("e8453a"))
			_rect(img, 8, 24, 13, 3, Color("b82a2a"))
			_rect(img, 11, 9, 2, 2, C_EYE)
			_rect(img, 16, 9, 2, 2, C_EYE)
			for y in [15, 18]:
				_rect(img, 5, y, 5, 1, Color("b82a2a"))
				_rect(img, 19, y, 5, 1, Color("b82a2a"))
		"요트":                               # 요트: 파란 줄무늬 돛 + 날렵한 흰 배
			for i in 17:
				_rect(img, 15, 2 + i, 1 + i * 10 / 17, 1, Color("4dabf7") if (i / 4) % 2 == 0 else Color.WHITE)
				_rect(img, 12 - i * 8 / 17, 2 + i, 1 + i * 8 / 17, 1, Color("ffd23f"))
			_rect(img, 13, 1, 2, 20, Color("6b4423"))
			for i in 5:
				_rect(img, 1 + i, 20 + i, 26 - i * 2, 1, Color.WHITE if i < 3 else Color("2f7fc0"))
			_rect(img, 0, 25, 28, 2, Color("3ab4e0"))
		"해적":                               # 해적: 해골 모자 + 안대 + 수염
			_disc(img, 14, 16, 8, skin)
			_dome(img, 14, 11, 12, 9, Color("2b2b3a"))
			_rect(img, 1, 9, 26, 3, Color("2b2b3a"))
			_rect(img, 1, 11, 26, 1, Color("ffd23f"))
			_rect(img, 12, 4, 5, 3, Color.WHITE)
			_rect(img, 13, 7, 3, 1, Color.WHITE)
			_px(img, 13, 5, C_EYE)
			_px(img, 15, 5, C_EYE)
			_rect(img, 9, 13, 4, 4, C_EYE)
			_rect(img, 6, 12, 16, 1, C_EYE)
			_rect(img, 17, 14, 2, 3, C_EYE)
			_ellipse(img, 14, 23, 7, 4, Color("6b3a1a"), NO_EDGE)
			_rect(img, 8, 18, 13, 3, Color("6b3a1a"))
			_rect(img, 12, 21, 5, 1, Color("ff8aa0"))
		"얼음":                               # 얼음 조각: 비스듬한 정육면체
			for i in 6:
				_rect(img, 9 - i, 4 + i, 17, 1, Color("e6faff"))
				_rect(img, 21 + i - 1, 9 - i, 1, 15, Color("7cc8ea"))
			_rect(img, 4, 10, 17, 15, Color("a8e4fa"))
			for i in 6:
				_rect(img, 21 + i, 9 - i, 1, 16, Color("7cc8ea"))
			_rect(img, 6, 12, 3, 8, Color.WHITE)
			_rect(img, 10, 12, 2, 2, Color.WHITE)
			_rect(img, 14, 19, 4, 2, Color("d6f4ff"))
		"우산":                               # 무지개색 우산
			_dome(img, 14, 15, 13, 13, Color("e8453a"))
			_dome(img, 14, 15, 8, 13, Color("ffd23f"))
			_dome(img, 14, 15, 3, 13, Color("4dabf7"))
			for x in [1, 9, 17]:
				_rect(img, x + 3, 14, 3, 1, Color(0, 0, 0, 0))
			_rect(img, 13, 15, 2, 10, Color("8a5a2b"))
			_rect(img, 13, 25, 7, 2, Color("8a5a2b"))
			_rect(img, 18, 22, 2, 4, Color("8a5a2b"))
			_rect(img, 13, 0, 2, 3, Color("8a5a2b"))
		"신발":                               # 빨간 운동화
			_rect(img, 3, 6, 10, 14, Color("e8453a"))
			_rect(img, 12, 12, 8, 8, Color("e8453a"))
			_disc(img, 21, 17, 4, Color("e8453a"))
			_rect(img, 13, 10, 3, 3, Color("e8453a"))
			_rect(img, 2, 20, 24, 4, Color.WHITE)
			_rect(img, 2, 23, 24, 1, Color("c9d3e0"))
			for i in 3:
				_rect(img, 11 + i * 3, 9 + i * 2, 4, 1, Color.WHITE)
			_rect(img, 3, 6, 10, 2, Color("b82a2a"))
			_rect(img, 5, 13, 4, 4, Color("ffd23f"))
		"가방":                               # 파란 책가방
			_ring(img, 14, 5, 4, Color("2f7fc0"))
			_ring(img, 14, 5, 3, Color("2f7fc0"))
			_dome(img, 14, 14, 10, 10, Color("4dabf7"))
			_rect(img, 4, 13, 21, 13, Color("4dabf7"))
			_rect(img, 2, 15, 3, 9, Color("2f7fc0"))
			_rect(img, 24, 15, 3, 9, Color("2f7fc0"))
			_rect(img, 7, 16, 15, 8, Color("ffd23f"))
			_rect(img, 7, 16, 15, 2, Color("e0a422"))
			_rect(img, 13, 17, 3, 3, Color("8a5a2b"))
		"시계":                               # 자명종 시계
			_disc(img, 6, 5, 4, Color("ffc23a"))
			_disc(img, 22, 5, 4, Color("ffc23a"))
			_rect(img, 5, 23, 4, 4, Color("8a5a2b"))
			_rect(img, 19, 23, 4, 4, Color("8a5a2b"))
			_disc(img, 14, 15, 11, Color("e8453a"))
			_disc(img, 14, 15, 8, Color.WHITE)
			for p: Array in [[13, 8], [13, 21], [7, 14], [20, 14]]:
				_rect(img, p[0], p[1], 2, 2, Color("8a98ab"))
			_rect(img, 13, 10, 2, 6, C_EYE)
			_rect(img, 13, 14, 5, 2, C_EYE)
		"침대":                               # 침대: 베개 + 파란 이불
			_rect(img, 1, 5, 3, 21, Color("8a5a2b"))
			_rect(img, 24, 13, 3, 13, Color("8a5a2b"))
			_rect(img, 4, 14, 20, 8, Color.WHITE)
			_rect(img, 4, 21, 20, 2, Color("a0652f"))
			_rect(img, 5, 10, 7, 5, Color("ffe6a8"))
			_rect(img, 11, 13, 13, 8, Color("4dabf7"))
			_rect(img, 11, 13, 3, 8, Color("d6f2ff"))
			for p: Array in [[16, 15], [20, 17], [17, 19]]:
				_rect(img, p[0], p[1], 2, 1, Color("ffd23f"))
		"오리발":                             # 노란 오리발 한 쌍
			for x0 in [1, 15]:
				_rect(img, x0 + 3, 2, 6, 8, Color("e0a422"))
				_rect(img, x0 + 4, 3, 4, 4, Color("3a4a5a"))
				for i in 16:
					var ex: int = i / 5
					_rect(img, x0 + 3 - ex, 10 + i, 6 + ex * 2, 1, Color("ffd23f"))
				for x in [2, 5, 8]:
					_rect(img, x0 + x, 15, 1, 10, Color("e0a422"))
		"바닷가":                             # 바닷가: 파라솔 + 모래 + 파도
			_rect(img, 1, 13, 26, 6, Color("3ab4e0"))
			_rect(img, 1, 18, 26, 9, Color("f2dca0"))
			for x in [2, 9, 16, 23]:
				_rect(img, x, 17, 4, 2, Color.WHITE)
			_rect(img, 13, 10, 2, 14, Color("8a5a2b"))
			_dome(img, 14, 12, 10, 10, Color("e8453a"))
			_dome(img, 14, 12, 6, 10, Color.WHITE)
			_dome(img, 14, 12, 2, 10, Color("e8453a"))
			_disc(img, 21, 23, 2, Color("ff9f1c"))
			_disc(img, 24, 5, 2, Color("ffd23f"))
		"수족관":                             # 수족관: 네모 어항 + 물고기 둘 + 물풀
			_rect(img, 1, 3, 26, 22, Color("5d6878"))
			_rect(img, 3, 5, 22, 18, Color("8fe0ff"))
			_rect(img, 3, 5, 22, 2, Color("d6f4ff"))
			_rect(img, 3, 20, 22, 3, Color("e8cf94"))
			_ellipse(img, 10, 11, 4, 3, Color("ff9f1c"), NO_EDGE)
			_rect(img, 14, 9, 2, 5, Color("ff9f1c"))
			_rect(img, 8, 10, 1, 2, C_EYE)
			_ellipse(img, 18, 16, 3, 2, Color("ffe04a"), NO_EDGE)
			_rect(img, 13, 15, 2, 3, Color("ffe04a"))
			_px(img, 19, 15, C_EYE)
			for i in 9:
				_rect(img, 5 + (i % 2), 12 + i, 2, 1, Color("2f9a5a"))
				_rect(img, 21 + (i % 2), 12 + i, 2, 1, Color("2f9a5a"))
		_:
			return false
	return true


## 추가 단어 (음식·타는 것·숲): 밥·꿀·감자·호박·로켓·토마토·햄버거·옥수수·구급차·트랙터·헬리콥터·눈사람
func _draw_ride_food_icon(img: Image, key: String) -> bool:
	match key:
		"밥":                                 # 김 나는 밥공기
			_dome(img, 14, 15, 10, 8, Color.WHITE)
			for p: Array in [[9, 11], [14, 9], [18, 12]]:
				_rect(img, p[0], p[1], 2, 1, Color("d6dde6"))
			for i in 10:
				var hw := int(sqrt(1.0 - pow(i / 11.0, 2.0)) * 12.0)
				_rect(img, 14 - hw, 14 + i, hw * 2 + 1, 1, Color("4dabf7"))
			_rect(img, 2, 14, 25, 2, Color("2f7fc0"))
			_rect(img, 9, 24, 11, 2, Color("2f7fc0"))
			for x in [9, 14, 19]:
				_rect(img, x, 2, 1, 2, Color("b8c6d6"))
				_rect(img, x + 1, 4, 1, 2, Color("b8c6d6"))
		"꿀":                                 # 꿀단지: 흘러내리는 꿀
			_disc(img, 14, 17, 9, Color("c4703a"))
			_rect(img, 5, 14, 19, 8, Color("c4703a"))
			_rect(img, 7, 4, 15, 4, Color("a0522a"))
			_rect(img, 6, 7, 17, 5, Color("ffc23a"))
			for p: Array in [[7, 5], [11, 9], [16, 4], [20, 7]]:
				_rect(img, p[0], 11, 3, p[1], Color("ffc23a"))
			_rect(img, 8, 8, 5, 1, Color("fff0a8"))
			_rect(img, 21, 1, 2, 5, Color("8a5a2b"))
		"감자":                               # 감자: 울퉁불퉁 + 눈 자국
			_ellipse(img, 12, 14, 10, 8, Color("d9a860"), NO_EDGE)
			_ellipse(img, 18, 16, 8, 8, Color("d9a860"), NO_EDGE)
			_ellipse(img, 10, 11, 5, 3, Color("edc68a"), NO_EDGE)
			for p: Array in [[8, 16], [14, 13], [19, 18], [13, 20], [21, 12]]:
				_rect(img, p[0], p[1], 2, 1, Color("8a5a2b"))
		"호박":                               # 주황 호박 + 초록 꼭지
			_ellipse(img, 7, 17, 6, 8, Color("f08a24"), Color("c4560f"))
			_ellipse(img, 21, 17, 6, 8, Color("f08a24"), Color("c4560f"))
			_ellipse(img, 14, 17, 6, 9, Color("ff9f3a"), Color("c4560f"))
			_rect(img, 13, 3, 3, 6, Color("3f8f4a"))
			_rect(img, 15, 2, 4, 2, Color("3f8f4a"))
			_rect(img, 11, 11, 2, 5, Color("ffcf8a"))
			_ellipse(img, 20, 7, 3, 2, Color("5cc04a"), NO_EDGE)
		"로켓":                               # 로켓: 흰 몸통 + 빨간 날개 + 불꽃
			for i in 7:
				_rect(img, 14 - i * 5 / 7 - 1, 1 + i, 2 + (i * 5 / 7) * 2, 1, Color("e8453a"))
			_rect(img, 9, 8, 10, 12, Color("f4f7fb"))
			_disc(img, 14, 12, 3, Color("2f7fc0"))
			_disc(img, 14, 12, 2, Color("8fe0ff"))
			for i in 7:
				_rect(img, 8 - i * 5 / 7, 14 + i, 1 + i * 5 / 7, 1, Color("e8453a"))
				_rect(img, 19, 14 + i, 1 + i * 5 / 7, 1, Color("e8453a"))
			_rect(img, 10, 20, 8, 2, Color("8a98ab"))
			_rect(img, 11, 22, 6, 3, Color("ff9f1c"))
			_rect(img, 12, 22, 4, 5, Color("ffd23f"))
		"토마토":                             # 빨간 토마토 + 별 꼭지
			_ellipse(img, 14, 16, 11, 10, Color("e8402f"), NO_EDGE)
			_ellipse(img, 9, 13, 3, 3, Color("ff8a7a"), NO_EDGE)
			_rect(img, 13, 2, 2, 6, Color("2f8f3a"))
			_rect(img, 7, 7, 14, 2, Color("3fae5a"))
			for p: Array in [[8, 9], [13, 9], [18, 9]]:
				_rect(img, p[0], p[1], 2, 3, Color("3fae5a"))
		"햄버거":                             # 햄버거: 빵·상추·치즈·고기
			_dome(img, 14, 12, 12, 10, Color("e0a04a"))
			for p: Array in [[9, 6], [14, 4], [18, 7], [12, 9]]:
				_rect(img, p[0], p[1], 2, 1, Color("fff0c8"))
			_rect(img, 1, 12, 26, 3, Color("5cc04a"))
			for x in [3, 9, 15, 21]:
				_rect(img, x, 15, 3, 1, Color("5cc04a"))
			_rect(img, 3, 16, 22, 2, Color("ffd23f"))
			_rect(img, 2, 18, 24, 3, Color("7a4526"))
			_rect(img, 3, 21, 22, 5, Color("e0a04a"))
		"옥수수":                             # 옥수수: 노란 알 + 초록 껍질
			_ellipse(img, 14, 12, 6, 11, Color("ffd23f"), NO_EDGE)
			for y in range(3, 22, 3):
				for x in range(9, 20, 3):
					if img.get_pixel(x, y).a > 0.5:
						_px(img, x, y, Color("e0a422"))
						_px(img, x + 1, y + 1, Color("fff0a8"))
			_ellipse(img, 7, 20, 4, 7, Color("5cc04a"), NO_EDGE)
			_ellipse(img, 21, 20, 4, 7, Color("5cc04a"), NO_EDGE)
			_ellipse(img, 14, 24, 6, 3, Color("3fae5a"), NO_EDGE)
			_rect(img, 7, 15, 1, 10, Color("2f8f3a"))
			_rect(img, 21, 15, 1, 10, Color("2f8f3a"))
		"구급차":                             # 구급차: 흰 차 + 빨간 십자 + 경광등
			_rect(img, 1, 7, 18, 15, Color.WHITE)
			_rect(img, 19, 11, 7, 11, Color.WHITE)
			_rect(img, 20, 12, 5, 5, Color("8fd7ff"))
			_rect(img, 1, 18, 25, 2, Color("e8453a"))
			_rect(img, 9, 9, 3, 8, Color("e8453a"))
			_rect(img, 7, 11, 7, 3, Color("e8453a"))
			_rect(img, 12, 4, 5, 3, Color("3a7bff"))
			for x in [7, 20]:
				_disc(img, x, 22, 4, C_EYE)
				_disc(img, x, 22, 1, Color("c9d3e0"))
		"트랙터":                             # 초록 트랙터: 큰 뒷바퀴
			_rect(img, 5, 3, 12, 2, Color("2f8f4a"))
			_rect(img, 6, 5, 2, 8, Color("2f8f4a"))
			_rect(img, 14, 5, 2, 8, Color("2f8f4a"))
			_rect(img, 8, 5, 6, 7, Color("bfeaff"))
			_rect(img, 5, 12, 20, 8, Color("3fae5a"))
			_rect(img, 21, 5, 2, 7, Color("5d6878"))
			_rect(img, 22, 14, 3, 3, Color("ffd23f"))
			_disc(img, 8, 19, 7, C_EYE)
			_disc(img, 8, 19, 3, Color("ffd23f"))
			_disc(img, 22, 22, 4, C_EYE)
			_disc(img, 22, 22, 1, Color("ffd23f"))
		"헬리콥터":                           # 헬리콥터: 프로펠러 + 둥근 창 + 꼬리
			_rect(img, 1, 3, 23, 2, Color("5d6878"))
			_rect(img, 11, 5, 2, 4, Color("5d6878"))
			_ellipse(img, 11, 15, 10, 7, Color("ff9f1c"), NO_EDGE)
			_rect(img, 18, 12, 8, 3, Color("ff9f1c"))
			_rect(img, 24, 7, 3, 8, Color("e8453a"))
			_ellipse(img, 6, 14, 4, 4, Color("bfeaff"), NO_EDGE)
			_rect(img, 13, 12, 4, 4, Color("bfeaff"))
			_rect(img, 7, 21, 1, 4, Color("5d6878"))
			_rect(img, 15, 21, 1, 4, Color("5d6878"))
			_rect(img, 3, 25, 17, 2, Color("5d6878"))
		"눈사람":                             # 눈사람: 모자 + 당근 코 + 목도리
			_disc(img, 14, 20, 7, Color("f4faff"))
			_disc(img, 14, 11, 5, Color("f4faff"))
			_rect(img, 10, 1, 9, 5, Color("3a4a6a"))
			_rect(img, 7, 6, 15, 2, Color("3a4a6a"))
			_rect(img, 10, 4, 9, 1, Color("e8453a"))
			_rect(img, 11, 9, 2, 2, C_EYE)
			_rect(img, 16, 9, 2, 2, C_EYE)
			_rect(img, 14, 11, 5, 2, Color("ff8a24"))
			_rect(img, 9, 14, 11, 2, Color("e8453a"))
			_rect(img, 17, 15, 3, 5, Color("e8453a"))
			for y in [18, 22]:
				_rect(img, 13, y, 2, 2, C_EYE)
			for i in 4:
				_rect(img, 3 + i, 14 + i, 2, 1, Color("8a5a2b"))
				_rect(img, 24 - i, 14 + i, 2, 1, Color("8a5a2b"))
		_:
			return false
	return true


## 추가 단어 (바다·항해·물건): 참치·성게·튜브·선장·망원경·나침반·가리비·고등어·연필·가위·안경·양말·의자·문·북·종·카메라
func _draw_voyage_icon(img: Image, key: String) -> bool:
	match key:
		"참치":                               # 통통한 남색 참치 + 노란 지느러미
			_ellipse(img, 12, 14, 11, 7, Color("2f4f8a"), NO_EDGE)
			_ellipse(img, 11, 17, 9, 4, Color("dfe8f2"), NO_EDGE)
			for i in 5:
				_rect(img, 22 + i, 13 - i, 1, 3 + i * 2, Color("2f4f8a"))
			_rect(img, 25, 13, 2, 3, Color(0, 0, 0, 0))
			for i in 5:
				_rect(img, 11 + i, 7 - i, 2, 2 + i, Color("ffd23f"))
				_rect(img, 11 + i, 20, 2, 2 + i, Color("ffd23f"))
			_rect(img, 5, 11, 3, 3, Color.WHITE)
			_rect(img, 5, 12, 2, 2, C_EYE)
			_rect(img, 1, 16, 4, 1, Color("1d3060"))
		"성게":                               # 보라 성게: 사방 가시 + 귀여운 눈
			for i in 16:
				var d := Vector2.from_angle(TAU * i / 16.0)
				for r in range(7, 13):
					var q := Vector2(14, 14) + d * r
					_rect(img, int(q.x), int(q.y), 2 if r < 10 else 1, 2 if r < 10 else 1, Color("4a2a7a"))
			_disc(img, 14, 14, 8, Color("7a4ab8"))
			_rect(img, 9, 12, 4, 4, Color.WHITE)
			_rect(img, 16, 12, 4, 4, Color.WHITE)
			_rect(img, 11, 13, 2, 3, C_EYE)
			_rect(img, 16, 13, 2, 3, C_EYE)
			_rect(img, 13, 18, 3, 1, Color("ffb3c6"))
		"튜브":                               # 빨강 하양 물놀이 튜브
			for y in 28:
				for x in 28:
					var v := Vector2(x - 13.5, y - 13.5)
					if v.length() <= 12.5 and v.length() >= 5.0:
						var seg := int(floor((v.angle() + PI) / (TAU / 8.0)))
						img.set_pixel(x, y, Color("e8453a") if seg % 2 == 0 else Color.WHITE)
			for i in 5:
				_rect(img, 7 + i, 5 - i / 2, 1, 1, Color("ffd6d0"))
		"선장":                               # 선장: 흰 모자 + 닻 표시 + 흰 수염
			_disc(img, 14, 15, 8, Color("ffcfa0"))
			_dome(img, 14, 8, 11, 7, Color.WHITE)
			_rect(img, 5, 7, 19, 4, Color("2f4f8a"))
			_rect(img, 7, 11, 15, 1, C_EYE)
			_rect(img, 13, 3, 3, 5, Color("ffc23a"))
			_rect(img, 11, 5, 7, 1, Color("ffc23a"))
			_rect(img, 10, 13, 2, 3, C_EYE)
			_rect(img, 17, 13, 2, 3, C_EYE)
			_ellipse(img, 14, 22, 8, 5, Color("eef3f8"), NO_EDGE)
			_rect(img, 6, 16, 3, 6, Color("eef3f8"))
			_rect(img, 20, 16, 3, 6, Color("eef3f8"))
			_disc(img, 14, 17, 1, Color("e8a878"))
			_rect(img, 12, 20, 5, 1, Color("d9527a"))
		"망원경":                             # 황동 망원경 (비스듬히 세 마디)
			for i in 22:
				var h := 9 if i < 8 else (7 if i < 15 else 5)
				var c := Color("a0652f") if i < 8 else (Color("c4823f") if i < 15 else Color("a0652f"))
				_rect(img, 3 + i, 15 - i / 2 - h / 2 + 3, 1, h, c)
				_px(img, 3 + i, 15 - i / 2 - h / 2 + 4, Color("f0c080"))
			for p: Array in [[2, 12, 11], [10, 10, 9], [17, 7, 7], [24, 4, 7]]:
				_rect(img, p[0], p[1], 2, p[2], Color("ffc23a"))
			_rect(img, 1, 14, 1, 7, Color("bfeaff"))
		"나침반":                             # 나침반: 금테 + 빨강·파랑 바늘
			_disc(img, 14, 15, 12, Color("ffc23a"))
			_disc(img, 14, 15, 9, Color("fff6dc"))
			_rect(img, 12, 0, 5, 3, Color("d99a1a"))
			for p: Array in [[13, 7], [13, 22], [6, 14], [21, 14]]:
				_rect(img, p[0], p[1], 2, 2, Color("8a98ab"))
			for i in 7:
				_rect(img, 14 + i - (7 - i) / 3, 14 - i, 1 + (7 - i) * 2 / 3, 1, Color("e8453a"))
				_rect(img, 14 - i, 15 + i, 1 + (7 - i) * 2 / 3, 1, Color("3a7bff"))
			_rect(img, 13, 14, 3, 3, C_EYE)
		"가리비":                             # 가리비: 부채꼴 껍데기 + 골
			for y in 28:
				for x in 28:
					var v := Vector2(x - 14, y - 24)
					if v.length() <= 21.0 and v.y < 0.0 and absf(v.angle() + PI / 2.0) < 0.72:
						var k := int(floor((v.angle() + PI / 2.0 + 0.72) / 0.16))
						img.set_pixel(x, y, Color("ff9a6a") if k % 2 == 0 else Color("ffc9a0"))
			_rect(img, 9, 22, 11, 4, Color("e8784a"))
			for i in 3:
				_rect(img, 6 + i * 6, 3 + (2 if i != 1 else 0), 3, 1, Color("fff0e0"))
		"고등어":                             # 등푸른 고등어: 물결무늬 등 + 은빛 배
			for i in 22:
				var h := int(sin(PI * (i + 2) / 25.0) * 9.0) + 1
				_rect(img, 2 + i, 14 - h / 2, 1, h, Color("2f8a9a"))
				_rect(img, 2 + i, 14, 1, h - h / 2, Color("e6edf5"))
			for i in 4:
				_rect(img, 23 + i, 13 - i, 1, 2 + i * 2, Color("2f8a9a"))
			for x in [9, 13, 17]:
				_rect(img, x, 10, 1, 2, Color("14505e"))
				_rect(img, x + 1, 12, 1, 2, Color("14505e"))
			_rect(img, 12, 7, 4, 3, Color("1f6a7a"))
			_rect(img, 12, 18, 3, 2, Color("9fb2c8"))
			_rect(img, 5, 12, 2, 2, C_EYE)
		"연필":                               # 비스듬한 노란 연필
			for i in 16:
				_rect(img, 8 + i, 17 - i, 4, 4, Color("ffd23f"))
			for i in 16:
				_px(img, 10 + i, 20 - i, Color("e0a422"))
				_px(img, 11 + i, 20 - i, Color("e0a422"))
			for i in 3:
				_rect(img, 21 + i, 4 - i, 4, 4, Color("c9d3e0"))
				_rect(img, 23 + i, 2 - i, 4, 4, Color("ff8aa0"))
			for i in 4:
				_rect(img, 4 + i, 21 - i, 2 + i, 2 + i, Color("ffe2b8"))
			_rect(img, 3, 22, 3, 3, C_EYE)
		"가위":                               # 파란 손잡이 가위
			for i in 15:
				_rect(img, 7 + i * 10 / 15, 1 + i, 3, 1, Color("c9d3e0"))
				_rect(img, 19 - i * 10 / 15, 1 + i, 3, 1, Color("a8b6c6"))
			_disc(img, 8, 21, 5, Color("4dabf7"))
			_disc(img, 20, 21, 5, Color("4dabf7"))
			_disc(img, 8, 21, 2, Color(0, 0, 0, 0))
			_disc(img, 20, 21, 2, Color(0, 0, 0, 0))
			_rect(img, 11, 15, 3, 3, Color("4dabf7"))
			_rect(img, 15, 15, 3, 3, Color("4dabf7"))
			_rect(img, 13, 11, 3, 3, Color("5d6878"))
		"안경":                               # 동그란 빨간 안경
			for x in [7, 21]:
				_disc(img, x, 15, 6, Color("e8453a"))
				_disc(img, x, 15, 4, Color("d6f2ff"))
				_rect(img, x - 2, 12, 2, 2, Color.WHITE)
			_rect(img, 12, 13, 5, 2, Color("e8453a"))
			_rect(img, 1, 9, 2, 6, Color("b82a2a"))
			_rect(img, 25, 9, 2, 6, Color("b82a2a"))
		"양말":                               # 줄무늬 양말 한 짝
			_rect(img, 9, 2, 10, 17, Color("ff8aa8"))
			_rect(img, 3, 17, 16, 7, Color("ff8aa8"))
			_disc(img, 5, 20, 4, Color("fff3d6"))
			_rect(img, 9, 2, 10, 3, Color("fff3d6"))
			for y in [7, 11, 15]:
				_rect(img, 9, y, 10, 2, Color("4dabf7"))
			_rect(img, 16, 18, 3, 6, Color("fff3d6"))
		"의자":                               # 나무 의자
			_rect(img, 6, 1, 3, 25, Color("a0652f"))
			_rect(img, 18, 1, 3, 14, Color("a0652f"))
			_rect(img, 8, 3, 11, 3, Color("c4823f"))
			_rect(img, 8, 8, 11, 3, Color("c4823f"))
			_rect(img, 5, 14, 18, 4, Color("e8453a"))
			_rect(img, 5, 14, 18, 1, Color("ff8a7a"))
			_rect(img, 20, 18, 3, 8, Color("a0652f"))
			_rect(img, 9, 21, 11, 2, Color("8a5a2b"))
		"문":                                 # 파란 문 + 손잡이
			_rect(img, 5, 1, 18, 26, Color("8a5a2b"))
			_rect(img, 7, 3, 14, 24, Color("4dabf7"))
			_rect(img, 9, 5, 10, 7, Color("d6f2ff"))
			_rect(img, 13, 5, 2, 7, Color("4dabf7"))
			_rect(img, 9, 15, 10, 9, Color("2f7fc0"))
			_disc(img, 18, 14, 1, Color("ffd23f"))
		"북":                                 # 빨간 북 + 북채
			_rect(img, 3, 11, 22, 12, Color("e8453a"))
			_ellipse(img, 14, 23, 11, 3, Color("e8453a"), NO_EDGE)
			for i in 5:
				for k in 9:
					_px(img, 4 + i * 5 + (k if i % 2 == 0 else 0) * 5 / 9, 13 + k, Color("ffd23f"))
			_rect(img, 3, 20, 22, 2, Color("ffd23f"))
			_ellipse(img, 14, 11, 11, 4, Color("fff6dc"), Color("ffd23f"))
			for i in 8:
				_rect(img, 3 + i, 1 + i, 2, 2, Color("a0652f"))
				_rect(img, 23 - i, 1 + i, 2, 2, Color("a0652f"))
			_disc(img, 11, 9, 1, Color("8a5a2b"))
			_disc(img, 16, 9, 1, Color("8a5a2b"))
		"종":                                 # 황금 종 + 리본
			_dome(img, 14, 14, 8, 10, Color("ffc23a"))
			_rect(img, 6, 13, 17, 6, Color("ffc23a"))
			_rect(img, 4, 19, 21, 3, Color("e0a422"))
			_disc(img, 14, 24, 2, Color("8a5a2b"))
			_rect(img, 9, 8, 2, 9, Color("fff0a8"))
			_ellipse(img, 10, 3, 4, 2, Color("e8453a"), NO_EDGE)
			_ellipse(img, 18, 3, 4, 2, Color("e8453a"), NO_EDGE)
			_rect(img, 13, 2, 3, 3, Color("b82a2a"))
		"카메라":                             # 카메라: 큰 렌즈 + 플래시
			_rect(img, 9, 4, 10, 4, Color("5d6878"))
			_rect(img, 2, 7, 24, 17, Color("3a4a5a"))
			_rect(img, 2, 11, 24, 3, Color("e8453a"))
			_disc(img, 14, 16, 7, Color("c9d3e0"))
			_disc(img, 14, 16, 5, Color("2f4f8a"))
			_disc(img, 14, 16, 3, Color("4dabf7"))
			_rect(img, 11, 13, 2, 2, Color.WHITE)
			_rect(img, 21, 8, 3, 2, Color("fff27a"))
			_rect(img, 4, 5, 4, 2, Color("e8453a"))
		_:
			return false
	return true


## 추가 단어 (자연·음식·동물): 용·잼·산·콩·불·도넛·장미·낙타·선인장·고슴도치·캥거루·해바라기·파인애플
func _draw_nature_thing_icon(img: Image, key: String) -> bool:
	match key:
		"용":                                 # 아기 초록 용: 뿔 + 콧김
			_rect(img, 7, 1, 3, 6, Color("ffd23f"))
			_rect(img, 18, 1, 3, 6, Color("ffd23f"))
			for y in [8, 13]:
				_rect(img, 1, y, 5, 3, Color("ff8a24"))
				_rect(img, 22, y, 5, 3, Color("ff8a24"))
			_ellipse(img, 14, 12, 9, 8, Color("3fae5a"), NO_EDGE)
			_ellipse(img, 14, 20, 8, 5, Color("8fe08a"), NO_EDGE)
			_rect(img, 8, 9, 4, 5, Color.WHITE)
			_rect(img, 17, 9, 4, 5, Color.WHITE)
			_rect(img, 10, 10, 2, 4, C_EYE)
			_rect(img, 17, 10, 2, 4, C_EYE)
			_rect(img, 10, 18, 2, 2, Color("1d5e46"))
			_rect(img, 17, 18, 2, 2, Color("1d5e46"))
			_rect(img, 10, 22, 9, 1, Color("1d5e46"))
			_rect(img, 11, 23, 2, 2, Color.WHITE)
			_rect(img, 16, 23, 2, 2, Color.WHITE)
			_rect(img, 13, 3, 3, 4, Color("ff8a24"))
		"잼":                                 # 딸기잼 병
			_rect(img, 6, 2, 17, 5, Color("e8453a"))
			for x in range(6, 23, 4):
				_rect(img, x, 2, 2, 5, Color.WHITE)
			_rect(img, 7, 7, 15, 2, Color("d6f2ff"))
			_rect(img, 5, 9, 19, 17, Color("c2203a"))
			_rect(img, 8, 13, 13, 9, Color("fff6dc"))
			_disc(img, 14, 17, 3, Color("ff4a5a"))
			_rect(img, 12, 13, 5, 2, Color("3fae5a"))
			_rect(img, 6, 10, 1, 13, Color("ff8a9a"))
		"산":                                 # 눈 덮인 산 두 봉우리
			for i in 18:
				_rect(img, 19 - i / 2, 8 + i, 1 + (i / 2) * 2, 1, Color("5a8a9a"))
			for i in 23:
				var hw := i * 11 / 22
				_rect(img, 11 - hw, 3 + i, hw * 2 + 1, 1, Color.WHITE if i < 7 else Color("4a7a5a"))
			for p: Array in [[8, 10, 2], [11, 10, 3], [14, 10, 1]]:
				_rect(img, p[0], p[1], 2, p[2], Color.WHITE)
			_rect(img, 1, 24, 26, 2, Color("5cc04a"))
		"콩":                                 # 꼬투리 속 완두콩 셋
			for i in 24:
				var h := int(sin(PI * (i + 1) / 25.0) * 13.0) + 2
				_rect(img, 2 + i, 15 - h / 2, 1, h, Color("3f9a4a"))
			for x in [7, 14, 21]:
				_ellipse(img, x, 14, 3, 3, Color("b4f27a"), Color("2a6a34"))
				_rect(img, x - 1, 13, 1, 1, Color.WHITE)
			_rect(img, 24, 10, 3, 4, Color("2f7a3a"))
		"불":                                 # 타오르는 불꽃
			for p: Array in [[14, 1, 10, 25, "e8402a"], [14, 8, 7, 18, "ff8a24"], [14, 14, 4, 12, "ffd23f"]]:
				for i in p[3]:
					var f: float = float(i) / float(p[3])
					var hw := int(p[2] * (f / 0.65 if f < 0.65 else sqrt(maxf(0.0, 1.0 - pow((f - 0.65) / 0.45, 2.0)))))
					_rect(img, p[0] - hw, p[1] + i, hw * 2 + 1, 1, Color(p[4]))
			_rect(img, 5, 8, 2, 5, Color("e8402a"))
			_rect(img, 21, 6, 2, 6, Color("e8402a"))
		"도넛":                               # 분홍 도넛 + 알록달록 가루
			_disc(img, 14, 15, 12, Color("d99a4a"))
			_disc(img, 14, 13, 11, Color("ff8ab8"))
			_disc(img, 14, 14, 4, Color("d99a4a"))
			_disc(img, 14, 14, 3, Color(0, 0, 0, 0))
			for p: Array in [[7, 9, "ffd23f"], [12, 5, "4dabf7"], [18, 6, "8fe08a"], [21, 11, "ffd23f"], [20, 17, "4dabf7"], [14, 20, "ffd23f"], [7, 16, "8fe08a"]]:
				_rect(img, p[0], p[1], 2, 1, Color(p[2]))
		"장미":                               # 빨간 장미 한 송이
			_rect(img, 13, 15, 2, 12, Color("2f8f3a"))
			_ellipse(img, 9, 21, 4, 2, Color("4fc25a"), NO_EDGE)
			_ellipse(img, 19, 23, 4, 2, Color("4fc25a"), NO_EDGE)
			_disc(img, 14, 9, 8, Color("e8304a"))
			_ring(img, 14, 9, 5, Color("a81a30"))
			_ring(img, 15, 9, 2, Color("a81a30"))
			_rect(img, 8, 6, 2, 3, Color("ff7a8a"))
			_rect(img, 11, 16, 7, 2, Color("2f8f3a"))
		"낙타":                               # 낙타: 혹 두 개 + 긴 목
			_ellipse(img, 7, 10, 3, 6, Color("d9a05a"), NO_EDGE)
			_ellipse(img, 16, 10, 3, 6, Color("d9a05a"), NO_EDGE)
			_rect(img, 4, 11, 17, 8, Color("d9a05a"))
			_rect(img, 20, 6, 3, 10, Color("d9a05a"))
			_rect(img, 20, 4, 7, 5, Color("d9a05a"))
			_rect(img, 20, 2, 2, 3, Color("a0652f"))
			_rect(img, 23, 5, 2, 2, C_EYE)
			for x in [5, 9, 15, 18]:
				_rect(img, x, 18, 2, 8, Color("c4823f"))
			_rect(img, 2, 12, 2, 6, Color("a0652f"))
			_rect(img, 10, 11, 4, 5, Color("e8453a"))
			_rect(img, 10, 15, 4, 1, Color("ffd23f"))
		"선인장":                             # 화분 선인장 + 분홍 꽃
			_rect(img, 10, 4, 8, 17, Color("3fae5a"))
			_rect(img, 11, 3, 6, 1, Color("3fae5a"))
			_rect(img, 4, 9, 4, 6, Color("3fae5a"))
			_rect(img, 4, 13, 7, 3, Color("3fae5a"))
			_rect(img, 20, 7, 4, 6, Color("3fae5a"))
			_rect(img, 17, 11, 7, 3, Color("3fae5a"))
			for y in range(6, 19, 4):
				_rect(img, 12, y, 1, 2, Color("d6ffd0"))
				_rect(img, 15, y + 2, 1, 2, Color("d6ffd0"))
			_rect(img, 12, 1, 4, 3, Color("ff6b9a"))
			_rect(img, 7, 20, 14, 2, Color("e0733a"))
			_rect(img, 8, 22, 12, 5, Color("c4560f"))
		"고슴도치":                           # 고슴도치: 가시 등 + 크림색 얼굴
			for i in 13:
				var d := Vector2.from_angle(-PI * 1.05 + PI * 1.15 * i / 12.0)
				for r in range(8, 13):
					var q := Vector2(16, 17) + d * r
					_rect(img, int(q.x), int(q.y), 2 if r < 11 else 1, 2 if r < 11 else 1, Color("5a3a20"))
			_disc(img, 16, 16, 9, Color("7a4e2e"))
			for p: Array in [[13, 10], [18, 9], [21, 14], [16, 14], [20, 19]]:
				_rect(img, p[0], p[1], 1, 3, Color("c49a6a"))
			_ellipse(img, 9, 19, 6, 5, Color("f5dcb8"), NO_EDGE)
			_rect(img, 3, 19, 3, 2, C_EYE)
			_rect(img, 8, 16, 2, 3, C_EYE)
			_rect(img, 10, 25, 3, 2, Color("e8a878"))
			_rect(img, 18, 25, 3, 2, Color("e8a878"))
		"캥거루":                             # 캥거루: 주머니 속 아기
			_rect(img, 9, 0, 3, 7, Color("b8703a"))
			_rect(img, 14, 0, 3, 7, Color("b8703a"))
			_ellipse(img, 12, 8, 5, 4, Color("c4823f"), NO_EDGE)
			_rect(img, 6, 8, 4, 3, Color("e0b080"))
			_rect(img, 10, 6, 2, 2, C_EYE)
			_rect(img, 6, 8, 2, 1, C_EYE)
			_ellipse(img, 14, 18, 6, 8, Color("c4823f"), NO_EDGE)
			_rect(img, 6, 13, 4, 2, Color("b8703a"))
			_ellipse(img, 12, 20, 4, 4, Color("e8c498"), NO_EDGE)
			_disc(img, 11, 16, 2, Color("b8703a"))
			_px(img, 10, 16, C_EYE)
			_px(img, 12, 16, C_EYE)
			_rect(img, 6, 25, 10, 2, Color("b8703a"))
			for i in 8:
				_rect(img, 18 + i, 22 + i / 3, 2, 3, Color("b8703a"))
		"해바라기":                           # 해바라기: 노란 꽃잎 + 갈색 씨앗
			_rect(img, 13, 18, 3, 9, Color("3fae5a"))
			_ellipse(img, 20, 24, 4, 2, Color("5cc04a"), NO_EDGE)
			_ellipse(img, 8, 24, 4, 2, Color("5cc04a"), NO_EDGE)
			for i in 10:
				var q := Vector2(14, 11) + Vector2.from_angle(TAU * i / 10.0) * 7.0
				_disc(img, int(round(q.x)), int(round(q.y)), 3, Color("ffd23f") if i % 2 == 0 else Color("ffb52e"))
			_disc(img, 14, 11, 5, Color("7a4526"))
			for p: Array in [[12, 9], [16, 9], [14, 11], [12, 13], [16, 13]]:
				_px(img, p[0], p[1], Color("c4823f"))
		"파인애플":                           # 파인애플: 격자 무늬 + 뾰족 잎
			_ellipse(img, 14, 18, 7, 9, Color("ffb52e"), NO_EDGE)
			for y in range(9, 27):
				for x in range(7, 22):
					if ((x + y) % 5 == 0 or (x - y + 50) % 5 == 0) and img.get_pixel(x, y).a > 0.5:
						_px(img, x, y, Color("d9821a"))
			for p: Array in [[13, 0, 9], [10, 3, 6], [16, 3, 6], [7, 5, 3], [19, 5, 3]]:
				_rect(img, p[0], p[1], 3, p[2], Color("3fae5a"))
			_rect(img, 14, 1, 1, 7, Color("8fe08a"))
		_:
			return false
	return true


## 추가 단어 (바다·옷·생활용품): 빙산·멸치·홍합·조끼·범고래·잠수부·소용돌이·구명정·반지·장갑·바지·비누·칫솔·냄비·목도리·전화기·주사위·연·붓·탑·빗
func _draw_home_sea_icon(img: Image, key: String) -> bool:
	match key:
		"빙산":                               # 물 위로 솟은 빙산 + 물속 큰 얼음
			for i in 11:
				_rect(img, 14 - i * 8 / 10, 2 + i, 1 + i * 15 / 10, 1, Color.WHITE)
				_rect(img, 15 + i / 3, 2 + i, 1 + i * 4 / 10, 1, Color("bfe6f7"))
			_rect(img, 1, 13, 26, 13, Color("3a9ad0"))
			for i in 11:
				var hw := 11 - i * i / 12
				_rect(img, 14 - hw, 14 + i, hw * 2, 1, Color("8fd3f0"))
			_rect(img, 1, 13, 26, 1, Color("d6f4ff"))
			_rect(img, 7, 16, 5, 1, Color("d6f4ff"))
			_rect(img, 11, 7, 1, 4, Color("d6f4ff"))
		"멸치":                               # 은빛 멸치 세 마리
			for p: Array in [[3, 5], [6, 13], [2, 21]]:
				var x0: int = p[0]
				var y0: int = p[1]
				_ellipse(img, x0 + 8, y0, 8, 2, Color("dfe8f2"), NO_EDGE)
				_rect(img, x0 + 2, y0 - 2, 12, 2, Color("5a86b8"))
				_rect(img, x0 + 16, y0 - 2, 2, 5, Color("5a86b8"))
				_rect(img, x0 + 2, y0 - 1, 2, 2, C_EYE)
		"홍합":                               # 벌어진 홍합: 검푸른 껍데기 + 주황 속살
			for y in 28:
				for x in 28:
					var v := Vector2(x - 14, y - 15)
					var w := 10.0 * sqrt(maxf(0.0, 1.0 - pow(v.y / 12.0, 2.0))) * (0.75 + v.y / 48.0)
					if absf(v.x) <= w:
						img.set_pixel(x, y, Color("2f3f6a") if absf(v.x) > w - 3.0 else Color("dfe6f5"))
			_ellipse(img, 14, 17, 4, 6, Color("ff9f4a"), NO_EDGE)
			_ellipse(img, 13, 15, 1, 3, Color("ffd0a0"), NO_EDGE)
		"조끼":                               # 주황 구명조끼 + 버클
			_rect(img, 5, 2, 6, 24, Color("ff8a24"))
			_rect(img, 17, 2, 6, 24, Color("ff8a24"))
			_rect(img, 3, 10, 22, 16, Color("ff8a24"))
			for i in 7:
				_rect(img, 11 + i / 2, 9 + i, 6 - (i / 2) * 2, 1, Color(0, 0, 0, 0))
			_rect(img, 13, 14, 2, 12, Color("c4560f"))
			for y in [15, 21]:
				_rect(img, 3, y, 22, 2, Color("3a4a5a"))
				_rect(img, 12, y - 1, 4, 4, Color("ffd23f"))
			_rect(img, 6, 6, 4, 2, Color("fff6dc"))
			_rect(img, 18, 6, 4, 2, Color("fff6dc"))
		"범고래":                             # 범고래: 검은 몸 + 흰 배 + 눈 뒤 흰 점
			_ellipse(img, 12, 16, 11, 7, Color("2a3040"), NO_EDGE)
			_ellipse(img, 9, 20, 8, 3, Color.WHITE, NO_EDGE)
			for i in 8:
				_rect(img, 11 + i / 2, 3 + i, 1 + i / 2 + 1, 1, Color("2a3040"))
			_rect(img, 20, 13, 4, 4, Color("2a3040"))
			_rect(img, 23, 9, 3, 6, Color("2a3040"))
			_rect(img, 25, 8, 2, 3, Color("2a3040"))
			_rect(img, 24, 15, 3, 3, Color("2a3040"))
			_ellipse(img, 9, 13, 2, 1, Color.WHITE, NO_EDGE)
			_rect(img, 5, 14, 2, 2, Color("8fe0ff"))
			_rect(img, 12, 20, 5, 4, Color("2a3040"))
		"잠수부":                             # 잠수부: 노란 헬멧 + 둥근 창 + 공기방울
			_disc(img, 13, 12, 10, Color("ffc23a"))
			_disc(img, 13, 12, 7, Color("a0652f"))
			_disc(img, 13, 12, 6, Color("8fe0ff"))
			_disc(img, 13, 13, 4, Color("ffcfa0"))
			_rect(img, 10, 12, 2, 2, C_EYE)
			_rect(img, 15, 12, 2, 2, C_EYE)
			_rect(img, 12, 16, 3, 1, Color("d9527a"))
			_rect(img, 4, 21, 19, 3, Color("d99a1a"))
			_rect(img, 5, 24, 17, 3, Color("2f7fc0"))
			for p: Array in [[25, 7, 1], [25, 2, 1]]:
				_disc(img, p[0], p[1], p[2], Color("d6f2ff"))
		"소용돌이":                           # 소용돌이: 하늘·파랑 나선
			for y in 28:
				for x in 28:
					var v := Vector2(x - 13.5, (y - 13.5) * 1.15)
					var r := v.length()
					if r <= 13.0:
						var k := fposmod(v.angle() / TAU + r / 7.0, 1.0)
						img.set_pixel(x, y, Color("e6faff") if k < 0.3 else (Color("5cc4ea") if k < 0.65 else Color("2a7ac0")))
			_disc(img, 13, 13, 2, Color("1a4a80"))
		"구명정":                             # 구명정: 주황 고무보트 + 노
			_rect(img, 3, 12, 22, 9, Color("ff7a2a"))
			_disc(img, 4, 16, 4, Color("ff7a2a"))
			_disc(img, 23, 16, 4, Color("ff7a2a"))
			_rect(img, 5, 12, 18, 3, Color("7a3a14"))
			_rect(img, 2, 17, 24, 2, Color.WHITE)
			for i in 14:
				_rect(img, 8 + i, 3 + i, 2, 2, Color("c4823f"))
			_rect(img, 5, 1, 5, 5, Color("ffd23f"))
			_rect(img, 0, 22, 28, 4, Color("3ab4e0"))
			for x in [3, 12, 21]:
				_rect(img, x, 22, 4, 1, Color.WHITE)
		"반지":                               # 보석 금반지
			_disc(img, 14, 18, 9, Color("ffc23a"))
			_disc(img, 14, 18, 6, Color(0, 0, 0, 0))
			_rect(img, 8, 13, 2, 5, Color("fff0a8"))
			_rect(img, 9, 2, 11, 3, Color("bff4ff"))
			for i in 6:
				_rect(img, 9 + i, 5 + i, 11 - i * 2, 1, Color("5cc4ea"))
			_rect(img, 12, 3, 3, 3, Color.WHITE)
		"장갑":                               # 벙어리장갑 + 눈송이 무늬
			_ellipse(img, 15, 10, 8, 9, Color("e8453a"), NO_EDGE)
			_rect(img, 7, 10, 17, 10, Color("e8453a"))
			_ellipse(img, 5, 14, 4, 5, Color("e8453a"), NO_EDGE)
			_rect(img, 6, 20, 18, 6, Color("fff6dc"))
			for x in range(8, 24, 4):
				_rect(img, x, 20, 1, 6, Color("d6c8a8"))
			_rect(img, 15, 7, 1, 9, Color.WHITE)
			_rect(img, 11, 11, 9, 1, Color.WHITE)
			for p: Array in [[13, 9], [17, 9], [13, 13], [17, 13]]:
				_px(img, p[0], p[1], Color.WHITE)
		"바지":                               # 청바지
			_rect(img, 5, 3, 18, 8, Color("3a6ab8"))
			_rect(img, 4, 9, 9, 17, Color("3a6ab8"))
			_rect(img, 15, 9, 9, 17, Color("3a6ab8"))
			_rect(img, 5, 2, 18, 3, Color("8a5a2b"))
			_rect(img, 12, 2, 4, 3, Color("ffd23f"))
			_rect(img, 7, 7, 4, 1, Color("9bc0f0"))
			_rect(img, 17, 7, 4, 1, Color("9bc0f0"))
			_rect(img, 4, 23, 9, 3, Color("9bc0f0"))
			_rect(img, 15, 23, 9, 3, Color("9bc0f0"))
		"비누":                               # 분홍 비누 + 거품
			_ellipse(img, 14, 19, 12, 7, Color("ff9ac0"), NO_EDGE)
			_ellipse(img, 14, 17, 11, 6, Color("ffc0d8"), NO_EDGE)
			_ellipse(img, 14, 17, 6, 3, Color("ff9ac0"), NO_EDGE)
			for p: Array in [[7, 8, 4], [15, 5, 3], [21, 9, 3]]:
				_disc(img, p[0], p[1], p[2], Color("d6f4ff"))
				_rect(img, p[0] - 1, p[1] - 2, 2, 1, Color.WHITE)
		"칫솔":                               # 칫솔 + 치약
			_rect(img, 1, 17, 26, 4, Color("4dabf7"))
			_rect(img, 1, 17, 26, 1, Color("bfe0ff"))
			for x in range(2, 12, 2):
				_rect(img, x, 11, 1, 6, Color.WHITE)
				_rect(img, x + 1, 11, 1, 6, Color("d6e4f0"))
			_ellipse(img, 7, 8, 5, 3, Color("8fe8d0"), NO_EDGE)
			_rect(img, 4, 7, 3, 1, Color.WHITE)
			_rect(img, 16, 18, 8, 1, Color("ffd23f"))
		"냄비":                               # 빨간 냄비 + 김
			_rect(img, 4, 13, 20, 12, Color("e8453a"))
			_rect(img, 1, 15, 4, 3, Color("5d6878"))
			_rect(img, 23, 15, 4, 3, Color("5d6878"))
			_dome(img, 14, 12, 10, 5, Color("c9d3e0"))
			_rect(img, 3, 11, 22, 2, Color("8a98ab"))
			_rect(img, 12, 5, 5, 3, C_EYE)
			_rect(img, 6, 15, 2, 7, Color("ff8a7a"))
			_rect(img, 6, 25, 16, 1, Color("a01e1a"))
			_rect(img, 7, 1, 1, 4, Color("b8c6d6"))
			_rect(img, 21, 1, 1, 4, Color("b8c6d6"))
		"목도리":                             # 줄무늬 목도리: 둥근 매듭 + 술
			_ellipse(img, 14, 8, 11, 6, Color("3fae5a"), NO_EDGE)
			_ellipse(img, 14, 6, 6, 2, Color("1d5e34"), NO_EDGE)
			_rect(img, 15, 11, 7, 13, Color("3fae5a"))
			_rect(img, 8, 11, 6, 9, Color("2f8f4a"))
			for y in [15, 20]:
				_rect(img, 15, y, 7, 2, Color("ffd23f"))
			_rect(img, 8, 15, 6, 2, Color("ffd23f"))
			for x in [15, 18, 21]:
				_rect(img, x, 24, 1, 3, Color("ffd23f"))
			for x in [8, 10, 13]:
				_rect(img, x, 20, 1, 3, Color("ffd23f"))
			_rect(img, 6, 9, 2, 4, Color("ffd23f"))
			_rect(img, 20, 8, 2, 4, Color("ffd23f"))
		"전화기":                             # 빨간 다이얼 전화기
			_rect(img, 2, 4, 24, 4, Color("e8453a"))
			_rect(img, 1, 5, 7, 6, Color("e8453a"))
			_rect(img, 20, 5, 7, 6, Color("e8453a"))
			_rect(img, 11, 8, 6, 4, Color("8a98ab"))
			for i in 13:
				_rect(img, 8 - i / 2, 12 + i, 12 + (i / 2) * 2, 1, Color("c2303a"))
			_disc(img, 14, 18, 5, Color("fff6dc"))
			for i in 8:
				var q := Vector2(14, 18) + Vector2.from_angle(TAU * i / 8.0) * 3.6
				_px(img, int(round(q.x)), int(round(q.y)), C_EYE)
			_rect(img, 13, 17, 3, 3, Color("ffd23f"))
		"주사위":                             # 입체 주사위
			for i in 6:
				_rect(img, 8 - i, 3 + i, 18, 1, Color.WHITE)
			for i in 6:
				_rect(img, 20 + i, 9 - i, 1, 17, Color("c9d3e0"))
			_rect(img, 3, 9, 17, 17, Color("f4f7fb"))
			for p: Array in [[5, 11], [15, 11], [10, 16], [5, 21], [15, 21]]:
				_rect(img, p[0], p[1], 3, 3, Color("e8453a"))
			_rect(img, 12, 5, 4, 2, Color("3a4a5a"))
			_rect(img, 22, 10, 2, 3, Color("3a4a5a"))
			_rect(img, 22, 17, 2, 3, Color("3a4a5a"))
		"연":                                 # 마름모 연 + 꼬리 리본
			for i in 19:
				var hw := i if i < 8 else (18 - i) * 8 / 11
				_rect(img, 15 - hw, 1 + i, hw + 1, 1, Color("e8453a") if i < 8 else Color("ffd23f"))
				_rect(img, 16, 1 + i, hw, 1, Color("4dabf7") if i < 8 else Color("5cc04a"))
			for i in 7:
				_px(img, 15 - i, 20 + (i % 3), Color("6b4423"))
			_rect(img, 10, 21, 4, 3, Color("ff8ab8"))
			_rect(img, 4, 22, 4, 3, Color("ff8ab8"))
			_rect(img, 8, 23, 3, 1, Color("6b4423"))
		"붓":                                 # 물감 묻은 붓
			for i in 14:
				_rect(img, 12 + i, 14 - i, 3, 3, Color("c4823f"))
			for i in 4:
				_rect(img, 8 + i, 17 - i, 5, 5, Color("c9d3e0"))
			_disc(img, 7, 20, 4, Color("e8453a"))
			_rect(img, 2, 22, 5, 4, Color("e8453a"))
			_rect(img, 1, 25, 3, 2, Color("e8453a"))
			_rect(img, 6, 18, 2, 2, Color("ff8a7a"))
		"탑":                                 # 3층 돌탑
			_rect(img, 13, 1, 3, 4, Color("ffc23a"))
			for p: Array in [[9, 5, 11], [6, 11, 17], [3, 17, 23]]:
				_rect(img, p[0], p[1], p[2], 2, Color("7f8da0"))
				_rect(img, p[0] + 1, p[1] - 1, p[2] - 2, 1, Color("a8b6c6"))
				_rect(img, p[0] + 2, p[1] + 2, p[2] - 4, 4, Color("c9d3e0"))
			_rect(img, 12, 19, 5, 5, Color("5d6878"))
			_rect(img, 2, 23, 25, 3, Color("8a98ab"))
			_rect(img, 13, 13, 3, 3, Color("5d6878"))
		"빗":                                 # 보라 빗
			_rect(img, 2, 6, 24, 7, Color("b86ad9"))
			_rect(img, 3, 5, 22, 1, Color("b86ad9"))
			_rect(img, 4, 7, 18, 1, Color("e6b8f5"))
			for x in range(2, 26, 3):
				_rect(img, x, 13, 2, 9, Color("9a4ac0"))
			_rect(img, 2, 13, 3, 10, Color("b86ad9"))
			_rect(img, 23, 13, 3, 10, Color("b86ad9"))
		_:
			return false
	return true


## 추가 단어 (숲·자연·곤충): 뱀·귤·타조·참새·번개·화산·무당벌레·잠자리·너구리
func _draw_wild_bug_icon(img: Image, key: String) -> bool:
	match key:
		"뱀":                                 # 구불구불 초록 뱀 + 혀
			var path := [Vector2(9, 6), Vector2(20, 6), Vector2(23, 9), Vector2(20, 13), Vector2(8, 13), Vector2(5, 16),
				Vector2(8, 20), Vector2(19, 20), Vector2(25, 24)]
			for k in path.size() - 1:
				var from: Vector2 = path[k]
				var to: Vector2 = path[k + 1]
				for t in 13:
					var q := from.lerp(to, t / 12.0)
					_disc(img, int(round(q.x)), int(round(q.y)), 2 if k < 7 else 1, Color("4fb85a"))
			for p: Array in [[16, 6], [21, 9], [16, 13], [10, 13], [6, 16], [11, 20], [17, 20]]:
				_rect(img, p[0], p[1] - 1, 2, 2, Color("ffe04a"))
			_ellipse(img, 8, 6, 5, 4, Color("4fb85a"), NO_EDGE)
			_rect(img, 6, 4, 3, 3, Color.WHITE)
			_rect(img, 6, 5, 2, 2, C_EYE)
			_rect(img, 1, 8, 4, 1, Color("e8453a"))
			_rect(img, 0, 7, 1, 1, Color("e8453a"))
			_rect(img, 0, 9, 1, 1, Color("e8453a"))
		"귤":                                 # 귤 + 반 자른 단면
			_ellipse(img, 11, 13, 9, 9, Color("ff9a1f"), NO_EDGE)
			_rect(img, 10, 3, 3, 3, Color("3f8f4a"))
			_ellipse(img, 16, 4, 4, 2, Color("5cc04a"), NO_EDGE)
			_rect(img, 6, 9, 3, 2, Color("ffd08a"))
			_disc(img, 20, 19, 7, Color("ff9a1f"))
			_disc(img, 20, 19, 6, Color("fff0d0"))
			for i in 8:
				var q := Vector2(20, 19) + Vector2.from_angle(TAU * i / 8.0) * 3.4
				_rect(img, int(round(q.x)) - 1, int(round(q.y)) - 1, 2, 2, Color("ffb03a"))
		"타조":                               # 타조: 긴 목 + 검은 깃털 + 긴 다리
			_ellipse(img, 17, 14, 8, 5, Color("3a3a48"), NO_EDGE)
			_disc(img, 24, 11, 3, Color("fbfaf7"))
			_rect(img, 8, 4, 2, 11, Color("f0b8a0"))
			_ellipse(img, 8, 4, 3, 2, Color("f0b8a0"), NO_EDGE)
			_rect(img, 2, 4, 4, 2, Color("ffb52e"))
			_rect(img, 7, 3, 2, 2, C_EYE)
			_rect(img, 9, 13, 3, 3, Color("f0b8a0"))
			for x in [14, 19]:
				_rect(img, x, 18, 2, 8, Color("f0b8a0"))
				_rect(img, x - 2, 25, 4, 2, Color("e08a70"))
			_rect(img, 13, 14, 7, 2, Color("6a6a7a"))
		"참새":                               # 통통한 참새: 갈색 머리 + 볼 점
			_ellipse(img, 14, 16, 10, 9, Color("f2dcb8"), NO_EDGE)
			_dome(img, 14, 13, 9, 10, Color("9a5a2e"))
			_ellipse(img, 21, 18, 4, 6, Color("7a4522"), NO_EDGE)
			_rect(img, 23, 21, 4, 3, Color("5a3016"))
			_rect(img, 9, 11, 3, 3, C_EYE)
			_rect(img, 9, 11, 1, 1, Color.WHITE)
			_rect(img, 3, 13, 5, 3, Color("5d6878"))
			_disc(img, 12, 17, 1, Color("4a2e14"))
			_rect(img, 11, 25, 2, 2, Color("e0903a"))
			_rect(img, 16, 25, 2, 2, Color("e0903a"))
		"번개":                               # 먹구름 + 노란 번개
			_disc(img, 8, 8, 5, Color("6a7890"))
			_disc(img, 15, 6, 5, Color("6a7890"))
			_disc(img, 21, 9, 4, Color("6a7890"))
			_rect(img, 5, 8, 19, 5, Color("6a7890"))
			var bolt := PackedVector2Array([Vector2(14, 11), Vector2(20, 11), Vector2(16, 17), Vector2(21, 17), Vector2(10, 28), Vector2(13, 20), Vector2(8, 20)])
			for y in 28:
				for x in 28:
					if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), bolt):
						img.set_pixel(x, y, Color("ffd92e"))
		"화산":                               # 용암 뿜는 화산
			for i in 16:
				_rect(img, 10 - i * 9 / 16, 10 + i, 8 + (i * 9 / 16) * 2, 1, Color("7a4a3a"))
			_rect(img, 10, 10, 8, 2, Color("ff5a2a"))
			_rect(img, 11, 11, 2, 8, Color("ff7a2a"))
			_rect(img, 15, 11, 2, 11, Color("ff7a2a"))
			_rect(img, 13, 11, 2, 5, Color("ffd23f"))
			_rect(img, 12, 4, 4, 6, Color("ff7a2a"))
			_rect(img, 13, 2, 2, 7, Color("ffd23f"))
			for p: Array in [[8, 4], [18, 3], [6, 8], [20, 7]]:
				_rect(img, p[0], p[1], 2, 2, Color("ff5a2a"))
		"무당벌레":                           # 빨간 무당벌레
			_disc(img, 14, 8, 5, Color("2a2a36"))
			_disc(img, 14, 17, 9, Color("e8352f"))
			_rect(img, 14, 8, 1, 18, Color("2a2a36"))
			for p: Array in [[8, 13], [18, 13], [7, 19], [19, 19], [11, 22], [16, 22]]:
				_rect(img, p[0], p[1], 3, 3, Color("2a2a36"))
			_rect(img, 10, 6, 3, 3, Color.WHITE)
			_rect(img, 16, 6, 3, 3, Color.WHITE)
			_rect(img, 11, 7, 2, 2, C_EYE)
			_rect(img, 16, 7, 2, 2, C_EYE)
			_rect(img, 9, 1, 2, 2, Color("2a2a36"))
			_rect(img, 18, 1, 2, 2, Color("2a2a36"))
			for y in [13, 18, 22]:
				_rect(img, 2, y, 3, 1, Color("2a2a36"))
				_rect(img, 24, y, 3, 1, Color("2a2a36"))
		"잠자리":                             # 빨간 잠자리: 투명 날개 네 장
			for p: Array in [[7, 9], [21, 9], [7, 15], [21, 15]]:
				_ellipse(img, p[0], p[1], 6, 2, Color("bfeaff"), Color("7ab8d8"))
			_rect(img, 13, 6, 3, 20, Color("e8453a"))
			for y in range(12, 26, 4):
				_rect(img, 13, y, 3, 1, Color("a01e1a"))
			_rect(img, 12, 7, 5, 6, Color("e8453a"))
			_disc(img, 11, 4, 2, Color("2f8f6a"))
			_disc(img, 17, 4, 2, Color("2f8f6a"))
			_rect(img, 13, 3, 3, 4, Color("e8453a"))
		"너구리":                             # 너구리: 검은 눈가 + 흰 눈썹
			_disc(img, 5, 5, 4, Color("6b5a50"))
			_disc(img, 23, 5, 4, Color("6b5a50"))
			_ellipse(img, 14, 14, 12, 10, Color("a08a78"), NO_EDGE)
			_ellipse(img, 14, 19, 7, 5, Color("f5ead8"), NO_EDGE)
			_ellipse(img, 8, 14, 5, 3, Color("3a302c"), NO_EDGE)
			_ellipse(img, 20, 14, 5, 3, Color("3a302c"), NO_EDGE)
			_rect(img, 5, 9, 6, 2, Color("f5ead8"))
			_rect(img, 17, 9, 6, 2, Color("f5ead8"))
			_rect(img, 8, 13, 3, 3, Color.WHITE)
			_rect(img, 17, 13, 3, 3, Color.WHITE)
			_rect(img, 9, 13, 2, 3, C_EYE)
			_rect(img, 17, 13, 2, 3, C_EYE)
			_rect(img, 12, 17, 4, 3, C_EYE)
			_rect(img, 13, 5, 2, 8, Color("6b5a50"))
		_:
			return false
	return true


## 추가 단어 (가족·놀이·물건): 껌·펜·팔·왕·파이·부채·상자·엄마·아빠·아기·항아리·장난감·제트기
func _draw_family_play_icon(img: Image, key: String) -> bool:
	match key:
		"껌":                                 # 풍선껌 부는 얼굴
			_disc(img, 11, 11, 9, Color("ffcfa0"))
			_dome(img, 11, 8, 9, 7, Color("6b4423"))
			_rect(img, 7, 10, 2, 3, C_EYE)
			_rect(img, 14, 10, 2, 3, C_EYE)
			_disc(img, 18, 19, 7, Color("ff8ab8"))
			_rect(img, 14, 15, 3, 2, Color.WHITE)
			_rect(img, 14, 17, 1, 2, Color.WHITE)
		"펜":                                 # 파란 볼펜 (비스듬히)
			for i in 14:
				_rect(img, 9 + i, 15 - i, 4, 4, Color("3a7bff"))
				_px(img, 9 + i, 15 - i, Color("a8c8ff"))
			for i in 4:
				_rect(img, 5 + i, 19 - i, 3 + i / 2, 3 + i / 2, Color("c9d3e0"))
			_rect(img, 3, 22, 3, 3, C_EYE)
			_rect(img, 22, 1, 4, 4, Color("ffd23f"))
			_rect(img, 20, 8, 2, 6, Color("ffd23f"))
			_rect(img, 12, 24, 12, 1, Color("3a7bff"))
		"팔":                                 # 소매에서 뻗어 손 흔드는 팔
			for i in 13:
				_disc(img, 8 + i * 9 / 12, 21 - i, 3, Color("ffcfa0"))
			_disc(img, 5, 23, 4, Color("4dabf7"))
			_disc(img, 8, 20, 4, Color("4dabf7"))
			for i in 5:
				_rect(img, 7 + i, 15 + i, 2, 2, Color("2f7fc0"))
			_disc(img, 19, 8, 4, Color("ffcfa0"))
			for p: Array in [[15, 1, 6], [18, 0, 6], [21, 1, 6]]:
				_rect(img, p[0], p[1], 2, p[2], Color("ffcfa0"))
			_rect(img, 22, 7, 5, 2, Color("ffcfa0"))
			_rect(img, 17, 9, 4, 1, Color("e0a070"))
		"왕":                                 # 왕: 금관 + 갈색 수염
			for x in [5, 13, 21]:
				_rect(img, x, 1, 3, 9, Color("ffc23a"))
			_rect(img, 5, 6, 19, 5, Color("ffc23a"))
			_rect(img, 13, 7, 3, 3, Color("e8453a"))
			_rect(img, 7, 7, 2, 2, Color("4dabf7"))
			_rect(img, 20, 7, 2, 2, Color("4dabf7"))
			_rect(img, 6, 11, 17, 8, Color("ffcfa0"))
			_rect(img, 9, 13, 2, 3, C_EYE)
			_rect(img, 18, 13, 2, 3, C_EYE)
			_ellipse(img, 14, 21, 9, 5, Color("8a5a2b"), NO_EDGE)
			_rect(img, 13, 15, 3, 3, Color("f0b080"))
			_rect(img, 12, 20, 5, 1, Color("ff8a8a"))
		"파이":                               # 격자무늬 파이
			_ellipse(img, 14, 12, 12, 7, Color("d99a4a"), NO_EDGE)
			_ellipse(img, 14, 12, 9, 5, Color("d9303a"), NO_EDGE)
			for x in [9, 14, 19]:
				_rect(img, x, 7, 2, 11, Color("f0c070"))
			for y in [9, 13]:
				_rect(img, 5, y, 19, 2, Color("f0c070"))
			for i in 7:
				_rect(img, 3 + i / 2, 16 + i, 23 - (i / 2) * 2, 1, Color("8a98ab"))
			for x in range(3, 26, 4):
				_rect(img, x, 15, 2, 2, Color("f0c070"))
		"부채":                               # 접부채
			for y in 28:
				for x in 28:
					var v := Vector2(x - 13.5, y - 24)
					if v.y < 0.0 and v.length() <= 21.0 and absf(v.angle() + PI / 2.0) < 1.0:
						var k := int(floor((v.angle() + PI / 2.0 + 1.0) / 0.2))
						if v.length() > 9.0:
							img.set_pixel(x, y, Color("ff6b8a") if k % 2 == 0 else Color("ffb3c6"))
						elif k % 2 == 0 or v.length() < 4.0:
							img.set_pixel(x, y, Color("8a5a2b"))
			_disc(img, 13, 24, 2, Color("ffc23a"))
		"상자":                               # 열린 종이 상자
			_rect(img, 4, 11, 20, 14, Color("d9a05a"))
			_rect(img, 6, 8, 16, 4, Color("7a4a20"))
			for i in 5:
				_rect(img, 1 + i, 11 - i, 5, 2, Color("e8bc7c"))
				_rect(img, 22 - i, 11 - i, 5, 2, Color("e8bc7c"))
			_rect(img, 12, 12, 4, 13, Color("f0d49a"))
			_rect(img, 18, 20, 4, 3, Color("a0652f"))
		"엄마":                               # 엄마: 긴 갈색 머리 + 귀걸이
			_ellipse(img, 14, 14, 12, 12, Color("7a4526"), NO_EDGE)
			_rect(img, 2, 14, 24, 11, Color("7a4526"))
			_disc(img, 14, 14, 8, Color("ffcfa0"))
			_dome(img, 14, 9, 8, 5, Color("7a4526"))
			_rect(img, 9, 13, 2, 3, C_EYE)
			_rect(img, 18, 13, 2, 3, C_EYE)
			_rect(img, 7, 17, 3, 1, Color("ff9a9a"))
			_rect(img, 19, 17, 3, 1, Color("ff9a9a"))
			_rect(img, 12, 18, 5, 2, Color("e8453a"))
			_rect(img, 5, 18, 2, 2, Color("ffd23f"))
			_rect(img, 22, 18, 2, 2, Color("ffd23f"))
			_rect(img, 8, 23, 13, 4, Color("ff8ab8"))
		"아빠":                               # 아빠: 짧은 머리 + 안경 + 넥타이
			_disc(img, 14, 13, 9, Color("ffcfa0"))
			_dome(img, 14, 9, 10, 7, Color("2f2a30"))
			_rect(img, 4, 8, 2, 5, Color("2f2a30"))
			_rect(img, 23, 8, 2, 5, Color("2f2a30"))
			for x in [7, 16]:
				_rect(img, x, 11, 6, 5, Color("3a4a5a"))
				_rect(img, x + 1, 12, 4, 3, Color.WHITE)
				_rect(img, x + 2, 12, 2, 3, C_EYE)
			_rect(img, 13, 12, 3, 1, Color("3a4a5a"))
			_rect(img, 11, 18, 7, 1, Color("a0503a"))
			_rect(img, 4, 22, 21, 5, Color("4dabf7"))
			_rect(img, 13, 22, 3, 5, Color("e8453a"))
		"아기":                               # 아기: 머리카락 한 올 + 쪽쪽이
			_disc(img, 3, 15, 2, Color("ffcfa0"))
			_disc(img, 24, 15, 2, Color("ffcfa0"))
			_disc(img, 14, 14, 11, Color("ffdcb8"))
			_rect(img, 13, 1, 2, 4, Color("8a5a2b"))
			_rect(img, 15, 1, 3, 2, Color("8a5a2b"))
			_rect(img, 8, 12, 3, 4, C_EYE)
			_rect(img, 18, 12, 3, 4, C_EYE)
			_px(img, 8, 12, Color.WHITE)
			_px(img, 18, 12, Color.WHITE)
			_rect(img, 5, 17, 4, 2, Color("ffaaaa"))
			_rect(img, 20, 17, 4, 2, Color("ffaaaa"))
			_ellipse(img, 14, 20, 4, 2, Color("4dabf7"), NO_EDGE)
			_disc(img, 14, 20, 1, Color("ffd23f"))
		"항아리":                             # 갈색 장독 항아리
			_rect(img, 8, 2, 13, 3, Color("6b3a1e"))
			_rect(img, 9, 5, 11, 3, Color("a0582f"))
			_ellipse(img, 14, 16, 11, 9, Color("a0582f"), NO_EDGE)
			_rect(img, 8, 22, 13, 4, Color("a0582f"))
			_rect(img, 4, 13, 21, 2, Color("e0a060"))
			_rect(img, 6, 17, 17, 1, Color("e0a060"))
			_rect(img, 7, 9, 2, 3, Color("f0c090"))
		"장난감":                             # 장난감 오리 바퀴차
			_disc(img, 8, 8, 6, Color("ffd23f"))
			_ellipse(img, 15, 15, 10, 6, Color("ffd23f"), NO_EDGE)
			_ellipse(img, 17, 14, 5, 3, Color("ffb01f"), NO_EDGE)
			_rect(img, 0, 8, 4, 3, Color("ff7a2a"))
			_rect(img, 6, 6, 2, 3, C_EYE)
			_rect(img, 4, 20, 21, 2, Color("e8453a"))
			_disc(img, 8, 23, 3, Color("4dabf7"))
			_disc(img, 21, 23, 3, Color("4dabf7"))
			_rect(img, 8, 23, 1, 1, Color.WHITE)
			_rect(img, 21, 23, 1, 1, Color.WHITE)
		"제트기":                             # 위로 나는 제트기
			_rect(img, 12, 3, 5, 19, Color("c9d3e0"))
			_rect(img, 13, 1, 3, 3, Color("e8453a"))
			for i in 9:
				_rect(img, 11 - i, 11 + i * 2 / 3, 2, 5, Color("5a86b8"))
				_rect(img, 16 + i, 11 + i * 2 / 3, 2, 5, Color("5a86b8"))
			_rect(img, 8, 19, 13, 3, Color("e8453a"))
			_rect(img, 13, 6, 3, 5, Color("5cd0ff"))
			_rect(img, 12, 22, 5, 3, Color("ff8a24"))
			_rect(img, 13, 24, 3, 3, Color("ffd23f"))
		_:
			return false
	return true


## 추가 단어 (바다·숲): 노·돛·개·뗏목·부표·어부·낚싯대·물안경·선글라스·암탉·박쥐·도끼·벌레·호두·썰매·통나무·거미줄
func _draw_short_word_icon(img: Image, key: String) -> bool:
	match key:
		"노":                                 # 엇갈린 노 두 개
			for i in 17:
				_rect(img, 3 + i, 3 + i, 2, 2, Color("a0652f"))
				_rect(img, 23 - i, 3 + i, 2, 2, Color("c4823f"))
			for i in 7:
				_rect(img, 17 + i, 17 + i, 4, 3, Color("ffd23f"))
				_rect(img, 7 - i, 17 + i, 4, 3, Color("ffd23f"))
		"돛":                                 # 바람 받은 줄무늬 돛
			_rect(img, 13, 1, 2, 26, Color("8a5a2b"))
			_rect(img, 4, 3, 20, 2, Color("a0652f"))
			for i in 16:
				var hw := 8 + int(sin(PI * i / 15.0) * 3.0)
				_rect(img, 14 - hw, 5 + i, hw * 2, 1, Color("e8453a") if (i / 4) % 2 == 1 else Color("fff6dc"))
			_rect(img, 4, 21, 20, 2, Color("a0652f"))
		"개":                                 # 누렁이: 늘어진 귀 + 혀
			_ellipse(img, 14, 14, 10, 10, Color("e0a85a"), NO_EDGE)
			_ellipse(img, 4, 12, 3, 8, Color("8a5a2b"), NO_EDGE)
			_ellipse(img, 24, 12, 3, 8, Color("8a5a2b"), NO_EDGE)
			_ellipse(img, 14, 18, 6, 5, Color("fff3dc"), NO_EDGE)
			_rect(img, 8, 11, 3, 4, C_EYE)
			_rect(img, 18, 11, 3, 4, C_EYE)
			_px(img, 8, 11, Color.WHITE)
			_px(img, 18, 11, Color.WHITE)
			_rect(img, 12, 15, 5, 3, C_EYE)
			_rect(img, 14, 18, 1, 2, C_EYE)
			_rect(img, 11, 20, 7, 1, C_EYE)
			_rect(img, 13, 21, 4, 4, Color("ff6b8a"))
		"뗏목":                               # 통나무 뗏목 + 깃발
			for i in 5:
				_rect(img, 3 + i * 5 - (1 if i > 0 else 0), 14, 4, 9, Color("c4823f") if i % 2 == 0 else Color("a0652f"))
			_rect(img, 2, 16, 23, 2, Color("f0d49a"))
			_rect(img, 13, 2, 2, 13, Color("6b4423"))
			_rect(img, 15, 3, 9, 6, Color("e8453a"))
			_rect(img, 1, 22, 26, 4, Color("3ab4e0"))
			for x in [3, 12, 21]:
				_rect(img, x, 22, 4, 1, Color.WHITE)
		"부표":                               # 빨강 하양 부표 + 불빛
			_rect(img, 12, 1, 5, 4, Color("ffe04a"))
			_rect(img, 13, 5, 3, 3, Color("5d6878"))
			for i in 11:
				var hw := 2 + i / 2
				_rect(img, 14 - hw, 8 + i, hw * 2 + 1, 1, Color.WHITE if i in [4, 5, 6] else Color("e8453a"))
			_ellipse(img, 14, 20, 11, 3, Color("e8453a"), NO_EDGE)
			_rect(img, 0, 22, 28, 4, Color("3ab4e0"))
			for x in [2, 12, 22]:
				_rect(img, x, 22, 4, 1, Color.WHITE)
		"어부":                               # 어부: 노란 방수모 + 물고기
			_disc(img, 12, 13, 8, Color("ffcfa0"))
			_dome(img, 12, 9, 8, 8, Color("ffd23f"))
			_rect(img, 1, 9, 23, 3, Color("e0a422"))
			_rect(img, 8, 13, 2, 3, C_EYE)
			_rect(img, 15, 13, 2, 3, C_EYE)
			_rect(img, 7, 18, 11, 3, Color("8a5a2b"))
			_rect(img, 3, 21, 19, 6, Color("ffd23f"))
			_ellipse(img, 21, 20, 5, 3, Color("4dabf7"), NO_EDGE)
			_rect(img, 25, 17, 2, 7, Color("4dabf7"))
			_rect(img, 18, 19, 1, 1, C_EYE)
		"낚싯대":                             # 낚싯대 + 줄 + 물고기
			for i in 20:
				_rect(img, 2 + i, 23 - i, 2 if i < 12 else 1, 2, Color("a0652f") if i > 5 else Color("3a4a5a"))
			_disc(img, 9, 19, 2, Color("e8453a"))
			_rect(img, 22, 4, 1, 12, Color("8a98ab"))
			_ellipse(img, 21, 19, 3, 4, Color("ff9a3a"), NO_EDGE)
			_rect(img, 18, 23, 7, 3, Color("ff9a3a"))
			_rect(img, 20, 17, 1, 1, C_EYE)
		"물안경":                             # 물놀이 물안경 + 끈
			_rect(img, 0, 12, 28, 4, Color("2f4f8a"))
			for x in [7, 20]:
				_ellipse(img, x, 14, 6, 6, Color("ffd23f"), NO_EDGE)
				_ellipse(img, x, 14, 4, 4, Color("5cd0ff"), NO_EDGE)
				_rect(img, x - 2, 11, 2, 2, Color.WHITE)
			_rect(img, 12, 13, 4, 2, Color("ffd23f"))
		"선글라스":                           # 빨간 테 검은 선글라스 + 반짝임
			_rect(img, 1, 8, 26, 3, Color("e8453a"))
			for x in [1, 15]:
				_rect(img, x, 9, 12, 7, Color("e8453a"))
				_rect(img, x + 1, 16, 10, 2, Color("e8453a"))
				_rect(img, x + 3, 18, 6, 1, Color("e8453a"))
				_rect(img, x + 2, 11, 8, 5, Color("2a2a3a"))
				_rect(img, x + 3, 16, 6, 1, Color("2a2a3a"))
				for i in 4:
					_rect(img, x + 3 + i, 14 - i, 2, 1, Color("7a9ad0"))
			_rect(img, 0, 6, 3, 4, Color("b82a2a"))
			_rect(img, 25, 6, 3, 4, Color("b82a2a"))
		"암탉":                               # 흰 암탉 + 알
			_ellipse(img, 15, 16, 9, 7, Color("fbf6ea"), NO_EDGE)
			_rect(img, 5, 6, 7, 12, Color("fbf6ea"))
			_rect(img, 22, 7, 4, 9, Color("fbf6ea"))
			_rect(img, 5, 2, 2, 4, Color("e8453a"))
			_rect(img, 8, 1, 3, 5, Color("e8453a"))
			_rect(img, 1, 9, 4, 3, Color("ffa62e"))
			_rect(img, 3, 12, 2, 3, Color("e8453a"))
			_rect(img, 6, 8, 2, 2, C_EYE)
			_ellipse(img, 17, 15, 5, 3, Color("e0d2b4"), NO_EDGE)
			_rect(img, 11, 23, 2, 4, Color("ffa62e"))
			_rect(img, 17, 23, 2, 4, Color("ffa62e"))
			_ellipse(img, 24, 24, 2, 3, Color("ffe2c0"), NO_EDGE)
		"박쥐":                               # 날개 편 보라 박쥐
			for i in 10:
				var h := 8 + (i % 4)
				_rect(img, 9 - i, 7 + i / 3, 1, h - i / 2, Color("5a3a8a"))
				_rect(img, 18 + i, 7 + i / 3, 1, h - i / 2, Color("5a3a8a"))
			_ellipse(img, 14, 14, 6, 8, Color("7a52b0"), NO_EDGE)
			_rect(img, 9, 3, 3, 6, Color("7a52b0"))
			_rect(img, 16, 3, 3, 6, Color("7a52b0"))
			_rect(img, 10, 10, 3, 3, Color.WHITE)
			_rect(img, 16, 10, 3, 3, Color.WHITE)
			_rect(img, 11, 11, 2, 2, C_EYE)
			_rect(img, 16, 11, 2, 2, C_EYE)
			_rect(img, 11, 15, 7, 1, C_EYE)
			_rect(img, 12, 16, 1, 2, Color.WHITE)
			_rect(img, 16, 16, 1, 2, Color.WHITE)
		"도끼":                               # 나무 자루 도끼
			for i in 21:
				_rect(img, 4 + i * 2 / 3, 25 - i, 3, 2, Color("a0652f"))
			for i in 9:
				_rect(img, 17 + i, 6 + i / 3 - i / 2, 1, 7 + i, Color("a8b6c6") if i < 7 else Color("e6edf5"))
			_rect(img, 12, 6, 6, 6, Color("e8453a"))
		"벌레":                               # 초록 애벌레
			for p: Array in [[23, 20], [19, 18], [14, 19], [10, 17]]:
				_disc(img, p[0], p[1], 4, Color("6ad04a") if (p[0] % 2) == 0 else Color("a8ec6a"))
			_disc(img, 7, 12, 6, Color("6ad04a"))
			_rect(img, 4, 10, 2, 3, C_EYE)
			_rect(img, 9, 10, 2, 3, C_EYE)
			_rect(img, 6, 15, 3, 1, Color("1d5e34"))
			_rect(img, 3, 2, 1, 5, Color("2f7a3a"))
			_rect(img, 10, 2, 1, 5, Color("2f7a3a"))
			_rect(img, 2, 1, 2, 2, Color("e8453a"))
			_rect(img, 10, 1, 2, 2, Color("e8453a"))
			for x in [10, 14, 18, 22]:
				_rect(img, x, 23, 2, 2, Color("2f7a3a"))
		"호두":                               # 반 갈라진 호두
			_disc(img, 14, 14, 12, Color("a0652f"))
			_disc(img, 14, 14, 9, Color("f0d4a0"))
			_rect(img, 13, 5, 3, 19, Color("a0652f"))
			for p: Array in [[8, 9], [7, 14], [9, 18], [18, 9], [19, 14], [17, 18]]:
				_rect(img, p[0], p[1], 4, 2, Color("c48a4a"))
				_rect(img, p[0] + (3 if p[0] < 14 else 0), p[1] + 1, 1, 3, Color("c48a4a"))
		"썰매":                               # 빨간 썰매 + 눈밭
			_rect(img, 3, 11, 19, 4, Color("e8453a"))
			_rect(img, 3, 11, 19, 1, Color("ff8a7a"))
			_rect(img, 6, 15, 2, 5, Color("8a5a2b"))
			_rect(img, 17, 15, 2, 5, Color("8a5a2b"))
			_rect(img, 2, 19, 21, 2, Color("ffc23a"))
			for i in 5:
				_rect(img, 22 + i / 2, 19 - i * 2, 2, 3, Color("ffc23a"))
			_rect(img, 21, 9, 4, 2, Color("ffc23a"))
			_rect(img, 5, 5, 8, 6, Color("4dabf7"))
			_rect(img, 8, 5, 2, 6, Color("ffd23f"))
			_rect(img, 1, 22, 26, 4, Color("eef6ff"))
		"통나무":                             # 눕힌 통나무 + 나이테
			_rect(img, 7, 9, 17, 13, Color("8a5a2b"))
			_ellipse(img, 23, 15, 4, 6, Color("8a5a2b"), NO_EDGE)
			for p: Array in [[13, 11, 8], [15, 15, 9], [12, 19, 7]]:
				_rect(img, p[0], p[1], p[2], 1, Color("5a3616"))
			_ellipse(img, 7, 15, 5, 6, Color("f0cc90"), NO_EDGE)
			_ellipse(img, 7, 15, 3, 4, Color("c48a4a"), NO_EDGE)
			_ellipse(img, 7, 15, 2, 3, Color("f0cc90"), NO_EDGE)
			_rect(img, 7, 14, 1, 3, Color("c48a4a"))
			_rect(img, 17, 5, 3, 5, Color("8a5a2b"))
			_ellipse(img, 22, 5, 3, 2, Color("5cc04a"), NO_EDGE)
		"거미줄":                             # 남색 밤하늘 위 거미줄 + 거미
			_disc(img, 14, 14, 13, Color("3a4a7a"))
			for i in 8:
				var d := Vector2.from_angle(TAU * i / 8.0)
				var e := Vector2.from_angle(TAU * (i + 1) / 8.0)
				for r in 13:
					_px(img, int(round(14 + d.x * r)), int(round(14 + d.y * r)), Color.WHITE)
				for ring: float in [5.0, 10.0]:
					for t in 11:
						var q := (d * ring).lerp(e * ring, t / 10.0)
						_px(img, int(round(14 + q.x)), int(round(14 + q.y)), Color("d6e4ff"))
			_disc(img, 19, 19, 3, Color("e8453a"))
			_rect(img, 18, 18, 1, 2, C_EYE)
			_rect(img, 20, 18, 1, 2, C_EYE)
		_:
			return false
	return true


## 추가 단어 (바다·항구·집 안 물건): 굴·대구·선원·항구·노을·청새치·개복치·거울·포크·소파·선물·왕관·인형·기타·베개·숟가락·지우개·목걸이
func _draw_harbor_room_icon(img: Image, key: String) -> bool:
	match key:
		"굴":                                 # 울퉁불퉁한 굴 껍데기 + 뽀얀 속살
			_ellipse(img, 14, 14, 12, 10, Color("7f8794"), NO_EDGE)
			for p: Array in [[4, 7], [10, 3], [18, 3], [24, 9], [24, 18], [17, 23], [8, 22], [2, 15]]:
				_disc(img, p[0], p[1], 2, Color("5d6472"))
			_ellipse(img, 14, 14, 9, 7, Color("eef0f5"), NO_EDGE)
			_ellipse(img, 13, 15, 6, 4, Color("cfc4b0"), NO_EDGE)
			_ellipse(img, 12, 14, 3, 2, Color("f7ecd8"), NO_EDGE)
			_rect(img, 18, 10, 3, 1, Color.WHITE)
		"대구":                               # 큰 입 대구: 점박이 갈색 등 + 턱수염
			_ellipse(img, 12, 14, 11, 7, Color("a89a5a"), NO_EDGE)
			_ellipse(img, 11, 18, 9, 3, Color("f2ecd2"), NO_EDGE)
			for i in 5:
				_rect(img, 22 + i, 13 - i, 1, 3 + i * 2, Color("8a7c40"))
			for p: Array in [[10, 9], [14, 11], [18, 10], [17, 14], [12, 13]]:
				_rect(img, p[0], p[1], 2, 2, Color("6b5e2c"))
			for x in [8, 13, 18]:
				_rect(img, x, 5, 4, 3, Color("8a7c40"))
			_rect(img, 4, 11, 3, 3, Color.WHITE)
			_rect(img, 4, 12, 2, 2, C_EYE)
			_rect(img, 1, 16, 6, 1, Color("4a3f1c"))
			_rect(img, 4, 21, 1, 4, Color("6b5e2c"))
		"선원":                               # 선원: 흰 둥근 모자 + 파란 세일러 깃
			_disc(img, 14, 13, 8, Color("ffcfa0"))
			_rect(img, 6, 4, 17, 5, Color.WHITE)
			_ellipse(img, 14, 3, 7, 2, Color("e4ecf5"), NO_EDGE)
			_rect(img, 6, 8, 17, 1, Color("2f6ac0"))
			_rect(img, 6, 9, 3, 4, Color("c4823f"))
			_rect(img, 20, 9, 3, 4, Color("c4823f"))
			_rect(img, 10, 12, 2, 3, C_EYE)
			_rect(img, 17, 12, 2, 3, C_EYE)
			_rect(img, 12, 17, 5, 1, Color("d9527a"))
			_rect(img, 4, 21, 21, 6, Color.WHITE)
			for i in 5:
				_rect(img, 6 + i, 21 + i, 4, 1, Color("2f6ac0"))
				_rect(img, 19 - i, 21 + i, 4, 1, Color("2f6ac0"))
			_rect(img, 12, 23, 5, 3, Color("e8453a"))
		"항구":                               # 항구: 크레인 + 컨테이너 배 + 부두
			_rect(img, 0, 21, 28, 6, Color("3ab4e0"))
			_rect(img, 1, 16, 8, 11, Color("8a98ab"))
			_rect(img, 1, 16, 8, 2, Color("c9d3e0"))
			_rect(img, 3, 2, 3, 14, Color("ffb01f"))
			_rect(img, 1, 3, 20, 2, Color("ffb01f"))
			_rect(img, 18, 5, 1, 4, C_EYE)
			_rect(img, 15, 9, 7, 4, Color("e8453a"))
			_rect(img, 12, 14, 6, 4, Color("5cc04a"))
			_rect(img, 18, 14, 6, 4, Color("4dabf7"))
			for i in 5:
				_rect(img, 10 + i, 18 + i, 17 - i * 2, 1, Color("2f4f8a"))
			_rect(img, 12, 24, 4, 1, Color.WHITE)
			_rect(img, 21, 25, 4, 1, Color.WHITE)
		"노을":                               # 바다로 지는 해 + 주홍 하늘
			for p: Array in [[1, 5, "7a4a9a"], [6, 4, "c4527a"], [10, 4, "f0744a"], [14, 4, "ffa94a"]]:
				_rect(img, 1, p[0], 26, p[1], Color(p[2]))
			_dome(img, 14, 17, 7, 9, Color("ffe66a"))
			_rect(img, 1, 18, 26, 9, Color("3a4a8a"))
			for p: Array in [[8, 19, 13], [10, 21, 9], [9, 23, 11], [12, 25, 5]]:
				_rect(img, p[0], p[1], p[2], 1, Color("ffb85a"))
			_rect(img, 3, 7, 6, 1, Color("ffc0a0"))
			_rect(img, 19, 5, 6, 1, Color("ffc0a0"))
		"청새치":                             # 청새치: 창 같은 주둥이 + 돛 등지느러미
			_ellipse(img, 16, 16, 8, 4, Color("2f6ac0"), NO_EDGE)
			_ellipse(img, 15, 18, 6, 2, Color("dfe8f2"), NO_EDGE)
			_rect(img, 0, 15, 9, 1, Color("1d3f80"))
			_rect(img, 5, 14, 5, 3, Color("2f6ac0"))
			for i in 10:
				_rect(img, 11 + i, 5 + i * 2 / 3, 1, 9 - i / 2, Color("5a4ab0"))
			for i in 4:
				_rect(img, 23 + i, 14 - i * 2, 1, 4, Color("1d3f80"))
				_rect(img, 23 + i, 15 + i * 2, 1, 4, Color("1d3f80"))
			_rect(img, 10, 14, 2, 2, Color.WHITE)
			_rect(img, 10, 14, 1, 2, C_EYE)
			_rect(img, 12, 19, 2, 5, Color("1d3f80"))
		"개복치":                             # 개복치: 둥근 몸 + 위아래 긴 지느러미
			for i in 8:
				_rect(img, 15 + i / 3, i, 5 - i / 4, 1, Color("6a86a8"))
				_rect(img, 15 + i / 3, 27 - i, 5 - i / 4, 1, Color("6a86a8"))
			_ellipse(img, 13, 14, 11, 9, Color("8fa8c4"), NO_EDGE)
			_ellipse(img, 10, 17, 7, 5, Color("dce6f0"), NO_EDGE)
			_rect(img, 22, 8, 3, 13, Color("6a86a8"))
			_rect(img, 6, 10, 4, 4, Color.WHITE)
			_rect(img, 6, 11, 3, 3, C_EYE)
			_rect(img, 1, 14, 3, 3, Color("ff9aa8"))
			_ellipse(img, 16, 14, 2, 3, Color("6a86a8"), NO_EDGE)
		"거울":                               # 분홍 손거울
			_rect(img, 12, 18, 5, 9, Color("e0609a"))
			_ellipse(img, 14, 10, 10, 10, Color("ff8ab8"), NO_EDGE)
			_ellipse(img, 14, 10, 7, 7, Color("c8f0ff"), NO_EDGE)
			for i in 6:
				_rect(img, 9 + i, 11 - i, 2, 1, Color.WHITE)
				_px(img, 14 + i, 14 - i, Color.WHITE)
			_rect(img, 13, 21, 3, 1, Color("ffd23f"))
		"포크":                               # 은빛 포크
			for x in [8, 13, 18]:
				_rect(img, x, 1, 2, 9, Color("c9d3e0"))
			_rect(img, 8, 9, 12, 4, Color("c9d3e0"))
			_rect(img, 10, 13, 8, 2, Color("c9d3e0"))
			_rect(img, 12, 15, 4, 12, Color("a8b6c6"))
			_rect(img, 12, 15, 1, 11, Color.WHITE)
			_rect(img, 8, 2, 1, 9, Color.WHITE)
		"소파":                               # 초록 소파 + 쿠션
			_rect(img, 4, 6, 20, 10, Color("3fae8a"))
			_rect(img, 13, 7, 2, 9, Color("2a8a6a"))
			_rect(img, 1, 11, 5, 12, Color("2f9a78"))
			_rect(img, 22, 11, 5, 12, Color("2f9a78"))
			_rect(img, 6, 16, 16, 5, Color("6ad0ae"))
			_rect(img, 6, 21, 16, 2, Color("2a8a6a"))
			_rect(img, 3, 23, 3, 3, Color("8a5a2b"))
			_rect(img, 22, 23, 3, 3, Color("8a5a2b"))
			_rect(img, 7, 10, 6, 6, Color("ffd23f"))
		"선물":                               # 리본 묶은 선물 상자
			_rect(img, 4, 12, 20, 14, Color("7a5ad0"))
			_rect(img, 2, 8, 24, 5, Color("9a7af0"))
			_rect(img, 12, 8, 4, 18, Color("ffd23f"))
			for x in [9, 18]:
				_ellipse(img, x, 5, 4, 3, Color("ffd23f"), NO_EDGE)
				_ellipse(img, x, 5, 2, 1, Color("d99a1a"), NO_EDGE)
			_rect(img, 12, 4, 4, 4, Color("ffb01f"))
		"왕관":                               # 보석 금관
			for p: Array in [[3, 7], [13, 3], [23, 7]]:
				_disc(img, p[0], p[1], 1, Color("e8453a"))
			for i in 12:
				_rect(img, 3, 9 + i, 2 + i, 1, Color("ffc23a"))
				_rect(img, 23 - i, 9 + i, 2 + i, 1, Color("ffc23a"))
			for i in 15:
				_rect(img, 13 - i / 2, 6 + i, 1 + (i / 2) * 2 + 1, 1, Color("ffc23a"))
			_rect(img, 3, 19, 22, 5, Color("ffc23a"))
			_rect(img, 3, 19, 22, 1, Color("fff0a8"))
			for p: Array in [[6, "4dabf7"], [13, "e8453a"], [20, "5cc04a"]]:
				_rect(img, p[0], 20, 3, 3, Color(p[1]))
		"인형":                               # 헝겊 인형: 털실 양갈래 + 단추 눈
			_disc(img, 14, 9, 7, Color("ffe2c4"))
			_dome(img, 14, 6, 7, 5, Color("e8603a"))
			for x in [3, 22]:
				_rect(img, x, 7, 4, 9, Color("e8603a"))
				_rect(img, x, 8, 4, 2, Color("4dabf7"))
			_rect(img, 10, 8, 3, 3, C_EYE)
			_rect(img, 16, 8, 3, 3, C_EYE)
			_px(img, 11, 9, Color.WHITE)
			_px(img, 17, 9, Color.WHITE)
			_rect(img, 12, 13, 5, 1, Color("e8453a"))
			for i in 7:
				_rect(img, 10 - i / 2, 16 + i, 9 + (i / 2) * 2, 1, Color("ff8ab8"))
			_rect(img, 5, 17, 4, 3, Color("ffe2c4"))
			_rect(img, 20, 17, 4, 3, Color("ffe2c4"))
			_rect(img, 10, 23, 3, 4, Color("ffe2c4"))
			_rect(img, 16, 23, 3, 4, Color("ffe2c4"))
			_rect(img, 13, 18, 3, 2, Color.WHITE)
		"기타":                               # 통기타
			_disc(img, 10, 19, 7, Color("e0903a"))
			_disc(img, 15, 13, 5, Color("e0903a"))
			_disc(img, 12, 17, 3, Color("5a3016"))
			for i in 12:
				_rect(img, 13 + i, 14 - i, 3, 2, Color("7a4522"))
			_rect(img, 22, 1, 5, 5, Color("5a3016"))
			for p: Array in [[21, 1], [26, 6]]:
				_rect(img, p[0], p[1], 1, 1, Color("ffd23f"))
			for i in 16:
				_px(img, 8 + i, 20 - i, Color("fff0d0"))
			_rect(img, 6, 20, 4, 2, Color("5a3016"))
		"베개":                               # 폭신한 베개 + 달 무늬
			_ellipse(img, 14, 15, 12, 8, Color("bfe0ff"), NO_EDGE)
			for p: Array in [[3, 8], [23, 8], [3, 20], [23, 20]]:
				_disc(img, p[0] + 1, p[1] + 1, 2, Color("bfe0ff"))
			_disc(img, 14, 15, 4, Color("ffd23f"))
			_disc(img, 16, 14, 3, Color("bfe0ff"))
			_rect(img, 7, 10, 6, 1, Color.WHITE)
			for p: Array in [[8, 17], [20, 11], [20, 19]]:
				_rect(img, p[0], p[1], 2, 2, Color.WHITE)
		"숟가락":                             # 은빛 숟가락
			_ellipse(img, 14, 7, 6, 7, Color("c9d3e0"), NO_EDGE)
			_ellipse(img, 14, 7, 4, 5, Color("a0aebf"), NO_EDGE)
			_rect(img, 11, 4, 2, 4, Color.WHITE)
			_rect(img, 13, 13, 3, 14, Color("c9d3e0"))
			_rect(img, 13, 14, 1, 12, Color.WHITE)
			_rect(img, 12, 24, 5, 3, Color("c9d3e0"))
		"지우개":                             # 비스듬히 문지르는 분홍 지우개 + 지운 자국
			for i in 15:
				_rect(img, 6 + i, 15 - i * 2 / 3, 6, 9, Color("ff9ab8") if i < 6 else Color("4dabf7"))
				_px(img, 6 + i, 15 - i * 2 / 3, Color("ffd0de") if i < 6 else Color("bfe0ff"))
			_disc(img, 8, 19, 4, Color("ff9ab8"))
			_rect(img, 6, 17, 2, 2, Color("ffd0de"))
			_rect(img, 1, 24, 14, 2, Color("8a98ab"))
			for p: Array in [[17, 24], [21, 22], [22, 25]]:
				_rect(img, p[0], p[1], 2, 1, Color("d9608a"))
		"목걸이":                             # 진주 목걸이 + 하트 펜던트
			for i in 15:
				var a := PI * i / 14.0
				_disc(img, int(round(14 + cos(a) * 10.0)), int(round(4 + sin(a) * 13.0)), 1, Color("f7f0ff") if i % 2 == 0 else Color("e6c8f5"))
			_disc(img, 12, 20, 2, Color("e8304a"))
			_disc(img, 16, 20, 2, Color("e8304a"))
			for i in 5:
				_rect(img, 10 + i, 21 + i, 9 - i * 2, 1, Color("e8304a"))
			_rect(img, 11, 19, 1, 1, Color.WHITE)
		_:
			return false
	return true


## 추가 단어 (채소·동물·숲): 활·밤·무·가지·양파·체리·염소·요정·두더지·고릴라·코뿔소·오두막
func _draw_garden_beast_icon(img: Image, key: String) -> bool:
	match key:
		"활":                                 # 활 + 메긴 화살
			for i in 25:
				var bx := 9 + int(sin(PI * i / 24.0) * 11.0)
				_rect(img, bx, 1 + i, 3, 2, Color("a0652f"))
				_rect(img, 9, 1 + i, 1, 1, Color("8a98ab"))
			_rect(img, 3, 13, 22, 1, Color("6b4423"))
			_rect(img, 23, 12, 2, 3, Color("8a98ab"))
			_rect(img, 25, 13, 2, 1, Color("8a98ab"))
			_rect(img, 1, 11, 4, 2, Color("e8453a"))
			_rect(img, 1, 14, 4, 2, Color("e8453a"))
		"밤":                                 # 윤기 나는 알밤
			_ellipse(img, 14, 16, 11, 9, Color("8a4a22"), NO_EDGE)
			for i in 7:
				_rect(img, 13 - i, 3 + i, 2 + i * 2, 1, Color("8a4a22"))
			_ellipse(img, 14, 22, 9, 3, Color("e0b880"), NO_EDGE)
			_ellipse(img, 9, 13, 2, 4, Color("c47a42"), NO_EDGE)
			_rect(img, 8, 11, 1, 2, Color("f5d0a0"))
		"무":                                 # 흰 무 + 초록 무청
			for i in 17:
				var hw := int(7.0 * sqrt(1.0 - pow(i / 17.5, 2.0)))
				_rect(img, 14 - hw, 10 + i, hw * 2 + 1, 1, Color("b8e08a") if i < 4 else Color("fbfbf4"))
			for p: Array in [[7, 2], [13, 0], [19, 2]]:
				_rect(img, p[0], p[1], 3, 7, Color("3fae5a"))
			_rect(img, 9, 7, 11, 3, Color("3fae5a"))
			_rect(img, 9, 16, 3, 1, Color("d8dcc4"))
			_rect(img, 15, 20, 3, 1, Color("d8dcc4"))
		"가지":                               # 보라 가지 + 초록 꼭지
			for i in 15:
				_disc(img, 20 - i * 2 / 3, 8 + i * 3 / 4, 4 + i / 5, Color("6a3a9a"))
			_ellipse(img, 21, 5, 5, 3, Color("3fae5a"), NO_EDGE)
			_rect(img, 23, 0, 2, 4, Color("2f7a3a"))
			_rect(img, 17, 7, 2, 3, Color("3fae5a"))
			_rect(img, 22, 7, 2, 3, Color("3fae5a"))
			for i in 7:
				_rect(img, 15 - i, 10 + i, 2, 1, Color("a87ad8"))
		"양파":                               # 노란 양파
			_ellipse(img, 14, 16, 11, 9, Color("e0a04a"), NO_EDGE)
			for i in 6:
				_rect(img, 13 - i / 2, 2 + i, 3 + (i / 2) * 2, 1, Color("e0a04a"))
			_rect(img, 12, 0, 1, 3, Color("8a5a2b"))
			_rect(img, 16, 0, 1, 3, Color("8a5a2b"))
			for y in range(8, 24):
				var k := sqrt(maxf(0.0, 1.0 - pow((y - 16) / 9.0, 2.0)))
				for f: float in [-7.0, -3.0, 3.0, 7.0]:
					_px(img, int(round(14 + f * k)), y, Color("b8742a"))
			_rect(img, 12, 25, 5, 2, Color("c8b48a"))
			_rect(img, 5, 13, 1, 4, Color("ffe0a8"))
		"체리":                               # 체리 두 알
			for i in 11:
				_rect(img, 15 - i * 7 / 11, 3 + i, 2, 1, Color("5a8a3a"))
				_rect(img, 15 + i * 5 / 11, 3 + i, 2, 2, Color("5a8a3a"))
			_ellipse(img, 20, 3, 5, 2, Color("5cc04a"), NO_EDGE)
			_disc(img, 8, 19, 6, Color("d9203a"))
			_disc(img, 20, 20, 6, Color("d9203a"))
			_rect(img, 5, 16, 2, 2, Color("ffa0b0"))
			_rect(img, 17, 17, 2, 2, Color("ffa0b0"))
		"염소":                               # 염소: 굽은 뿔 + 턱수염
			for p: Array in [[8, 5], [6, 2], [4, 1], [2, 3], [18, 5], [20, 2], [22, 1], [24, 3]]:
				_rect(img, p[0], p[1], 3, 3, Color("a08a68"))
			_ellipse(img, 14, 13, 7, 9, Color("f7f4ec"), NO_EDGE)
			_rect(img, 1, 10, 7, 3, Color("e8dcc8"))
			_rect(img, 20, 10, 7, 3, Color("e8dcc8"))
			_rect(img, 9, 11, 3, 3, Color("ffd23f"))
			_rect(img, 17, 11, 3, 3, Color("ffd23f"))
			_rect(img, 9, 12, 3, 1, C_EYE)
			_rect(img, 17, 12, 3, 1, C_EYE)
			_ellipse(img, 14, 18, 4, 3, Color("ffd8cc"), NO_EDGE)
			_rect(img, 12, 17, 1, 1, C_EYE)
			_rect(img, 16, 17, 1, 1, C_EYE)
			for i in 6:
				_rect(img, 12 + i / 3, 21 + i, 5 - (i / 3) * 2, 1, Color("d6c8a8"))
		"요정":                               # 숲 요정: 뾰족 귀 + 초록 고깔
			for i in 10:
				_rect(img, 15 - i, 1 + i, 1 + i * 2, 1, Color("3fae5a"))
			_disc(img, 16, 1, 1, Color("ffd23f"))
			_disc(img, 14, 16, 7, Color("ffdcb8"))
			_rect(img, 5, 10, 19, 3, Color("2f8f4a"))
			for i in 5:
				_rect(img, 3 + i, 13 + i / 2, 1, 2 + i / 2, Color("ffdcb8"))
				_rect(img, 25 - i, 13 + i / 2, 1, 2 + i / 2, Color("ffdcb8"))
			_rect(img, 10, 15, 2, 3, C_EYE)
			_rect(img, 17, 15, 2, 3, C_EYE)
			_rect(img, 8, 18, 2, 1, Color("ff9a9a"))
			_rect(img, 19, 18, 2, 1, Color("ff9a9a"))
			_rect(img, 12, 20, 5, 1, Color("d9527a"))
			_rect(img, 7, 23, 15, 4, Color("3fae5a"))
			_rect(img, 13, 23, 3, 2, Color("ffd23f"))
		"두더지":                             # 흙더미에서 나온 두더지
			_ellipse(img, 14, 13, 8, 10, Color("5a4a48"), NO_EDGE)
			_ellipse(img, 14, 14, 5, 4, Color("d8b8a8"), NO_EDGE)
			_disc(img, 14, 12, 2, Color("ff8aa0"))
			_rect(img, 9, 8, 2, 2, C_EYE)
			_rect(img, 18, 8, 2, 2, C_EYE)
			_px(img, 9, 8, Color.WHITE)
			_px(img, 18, 8, Color.WHITE)
			_rect(img, 13, 16, 3, 2, Color.WHITE)
			_ellipse(img, 14, 24, 13, 4, Color("a0652f"), NO_EDGE)
			for x in [5, 19]:
				_rect(img, x, 18, 5, 4, Color("ffb8a8"))
				_rect(img, x, 21, 1, 2, Color.WHITE)
				_rect(img, x + 2, 21, 1, 2, Color.WHITE)
				_rect(img, x + 4, 21, 1, 2, Color.WHITE)
			_rect(img, 11, 24, 3, 1, Color("6b3a1e"))
			_rect(img, 18, 25, 3, 1, Color("6b3a1e"))
		"고릴라":                             # 고릴라 얼굴
			_disc(img, 3, 13, 2, Color("5a5a68"))
			_disc(img, 24, 13, 2, Color("5a5a68"))
			_ellipse(img, 14, 13, 11, 12, Color("3a3a48"), NO_EDGE)
			_ellipse(img, 14, 12, 8, 5, Color("8a8494"), NO_EDGE)
			_ellipse(img, 14, 19, 8, 6, Color("8a8494"), NO_EDGE)
			_rect(img, 7, 8, 15, 2, Color("2a2a36"))
			_rect(img, 9, 10, 3, 3, Color.WHITE)
			_rect(img, 17, 10, 3, 3, Color.WHITE)
			_rect(img, 10, 10, 2, 3, C_EYE)
			_rect(img, 17, 10, 2, 3, C_EYE)
			_rect(img, 11, 16, 2, 2, C_EYE)
			_rect(img, 16, 16, 2, 2, C_EYE)
			_rect(img, 9, 21, 11, 1, C_EYE)
		"코뿔소":                             # 코뿔소 옆모습: 큰 뿔
			_ellipse(img, 18, 14, 9, 7, Color("9aa4b2"), NO_EDGE)
			_rect(img, 5, 11, 9, 8, Color("9aa4b2"))
			_rect(img, 2, 14, 6, 5, Color("b4bdc9"))
			for i in 8:
				_rect(img, 1 + i / 4, 6 + i, 1 + i / 2, 1, Color("fff3d6"))
			_rect(img, 7, 8, 2, 3, Color("fff3d6"))
			_rect(img, 11, 6, 3, 5, Color("7f8a99"))
			_rect(img, 8, 13, 2, 2, C_EYE)
			_rect(img, 3, 17, 4, 1, Color("5d6878"))
			for x in [11, 15, 20, 24]:
				_rect(img, x, 19, 3, 7, Color("7f8a99"))
			_rect(img, 16, 9, 1, 9, Color("7f8a99"))
			_rect(img, 26, 12, 1, 6, Color("5d6878"))
		"오두막":                             # 짚 지붕 통나무 오두막
			for i in 12:
				_rect(img, 13 - i, 2 + i, 2 + i * 2, 1, Color("e8b84a") if i % 3 != 2 else Color("c08a2a"))
			_rect(img, 5, 14, 18, 12, Color("a0652f"))
			for y in [16, 19, 22]:
				_rect(img, 5, y, 18, 1, Color("7a4522"))
			_rect(img, 12, 17, 6, 9, Color("5a3016"))
			_rect(img, 16, 21, 1, 2, Color("ffd23f"))
			_rect(img, 7, 17, 4, 4, Color("ffe88a"))
			_rect(img, 1, 25, 26, 2, Color("5cc04a"))
		_:
			return false
	return true


## 추가 단어 (부엌·집): 햄·차·초·국·뼈·성·보석·욕조·만두·주스·대걸레·프라이팬·머그컵
func _draw_kitchen_icon(img: Image, key: String) -> bool:
	match key:
		"햄":                                 # 뼈 달린 통햄 + 단면
			_ellipse(img, 12, 14, 10, 9, Color("c4563a"), NO_EDGE)
			_ellipse(img, 9, 15, 7, 7, Color("ffd8cc"), NO_EDGE)
			_ellipse(img, 9, 15, 5, 5, Color("ff8a94"), NO_EDGE)
			_disc(img, 9, 15, 1, Color("fff6e6"))
			_rect(img, 20, 8, 5, 3, Color("fff6e6"))
			_disc(img, 25, 7, 1, Color("fff6e6"))
			_disc(img, 25, 11, 1, Color("fff6e6"))
			_rect(img, 13, 7, 4, 1, Color("f0907a"))
		"차":                                 # 김 나는 초록 찻잔 + 받침
			_rect(img, 5, 11, 15, 8, Color("5cc09a"))
			_rect(img, 7, 19, 11, 3, Color("5cc09a"))
			_rect(img, 20, 12, 4, 2, Color("5cc09a"))
			_rect(img, 22, 13, 2, 4, Color("5cc09a"))
			_rect(img, 20, 16, 4, 2, Color("5cc09a"))
			_ellipse(img, 12, 11, 7, 2, Color("c8862a"), Color("a8e8cc"))
			_ellipse(img, 13, 24, 11, 2, Color("a8e8cc"), NO_EDGE)
			for x in [8, 12, 16]:
				_rect(img, x, 4, 1, 2, Color("b8c6d6"))
				_rect(img, x + 1, 2, 1, 2, Color("b8c6d6"))
				_rect(img, x + 1, 6, 1, 2, Color("b8c6d6"))
		"초":                                 # 촛대 위 촛불
			_ellipse(img, 14, 5, 3, 4, Color("ff9a1f"), NO_EDGE)
			_rect(img, 14, 0, 1, 2, Color("ff9a1f"))
			_ellipse(img, 14, 6, 1, 2, Color("fff27a"), NO_EDGE)
			_rect(img, 14, 9, 1, 2, C_EYE)
			_rect(img, 10, 11, 9, 11, Color("fff3dc"))
			_rect(img, 10, 11, 2, 6, Color.WHITE)
			_rect(img, 16, 11, 2, 5, Color("e8d8b0"))
			_rect(img, 5, 21, 19, 4, Color("ffc23a"))
			_rect(img, 8, 25, 13, 2, Color("d99a1a"))
		"국":                                 # 국그릇: 두부·파 + 김
			_dome(img, 14, 14, 1, 1, Color("c4823f"))
			for i in 11:
				var hw := int(12.0 * sqrt(1.0 - pow(i / 12.0, 2.0)))
				_rect(img, 14 - hw, 13 + i, hw * 2 + 1, 1, Color("e8453a"))
			_rect(img, 9, 24, 11, 2, Color("a01e1a"))
			_ellipse(img, 14, 12, 12, 4, Color("e8a850"), Color("ff8a7a"))
			for p: Array in [[7, 11], [16, 13], [13, 10]]:
				_rect(img, p[0], p[1], 3, 2, Color.WHITE)
			for p: Array in [[11, 13], [18, 10], [21, 12]]:
				_rect(img, p[0], p[1], 2, 1, Color("3fae5a"))
			for x in [9, 14, 19]:
				_rect(img, x, 2, 1, 2, Color("b8c6d6"))
				_rect(img, x + 1, 4, 1, 2, Color("b8c6d6"))
		"뼈":                                 # 하얀 뼈다귀
			for i in 14:
				_rect(img, 6 + i, 18 - i, 4, 4, Color("fbf6ea"))
			for p: Array in [[5, 18], [9, 23], [18, 5], [23, 9]]:
				_disc(img, p[0], p[1], 3, Color("fbf6ea"))
			for i in 11:
				_px(img, 11 + i, 19 - i, Color("d8ccb0"))
		"성":                                 # 두 탑 돌성 + 빨간 지붕
			for x in [2, 19]:
				_rect(img, x, 10, 7, 16, Color("b8c4d4"))
				for i in 7:
					_rect(img, x + 3 - i / 2, 3 + i, 1 + (i / 2) * 2, 1, Color("e8453a"))
				_rect(img, x + 2, 13, 3, 4, Color("3a4a6a"))
			_rect(img, 8, 14, 12, 12, Color("d4dde8"))
			for x in [8, 12, 16]:
				_rect(img, x, 11, 3, 3, Color("d4dde8"))
			_dome(img, 14, 20, 3, 4, Color("8a5a2b"))
			_rect(img, 11, 20, 7, 6, Color("8a5a2b"))
			_rect(img, 13, 5, 1, 7, Color("8a5a2b"))
			_rect(img, 14, 5, 5, 3, Color("ffd23f"))
		"보석":                               # 초록 에메랄드 보석
			_rect(img, 7, 4, 14, 1, Color("bff7d8"))
			for i in 6:
				_rect(img, 7 - i, 5 + i, 14 + i * 2, 1, Color("6ae0a0"))
			for i in 13:
				_rect(img, 2 + i, 11 + i, 24 - i * 2, 1, Color("2fb878"))
			for i in 13:
				_rect(img, 9 + i * 5 / 13, 11 + i, 10 - i * 10 / 13, 1, Color("4fd090"))
			for i in 6:
				_rect(img, 11 - i / 2, 5 + i, 6 + i, 1, Color("bff7d8"))
			_rect(img, 5, 9, 3, 1, Color.WHITE)
		"욕조":                               # 거품 욕조 + 오리
			for p: Array in [[6, 10, 3], [11, 8, 3], [16, 10, 3], [21, 9, 3]]:
				_disc(img, p[0], p[1], p[2], Color("e0f6ff"))
			_disc(img, 13, 5, 3, Color("ffd23f"))
			_rect(img, 8, 5, 3, 2, Color("ff8a24"))
			_rect(img, 12, 4, 1, 1, C_EYE)
			_rect(img, 1, 11, 26, 3, Color("8fd3f0"))
			_rect(img, 3, 14, 22, 7, Color("5cb4e0"))
			_rect(img, 5, 21, 18, 2, Color("5cb4e0"))
			_rect(img, 5, 15, 2, 4, Color("d6f4ff"))
			_rect(img, 5, 23, 4, 3, Color("ffc23a"))
			_rect(img, 19, 23, 4, 3, Color("ffc23a"))
		"만두":                               # 주름 잡힌 만두 두 개
			for p: Array in [[9, 14], [17, 24]]:
				_dome(img, p[0], p[1], 8, 9, Color("fff3dc"))
				for k in 5:
					_rect(img, p[0] - 6 + k * 3, p[1] - 8 + absi(k - 2), 1, 4, Color("d8bc8a"))
				_rect(img, p[0] - 7, p[1] - 1, 15, 1, Color("e8d2a4"))
		"주스":                               # 오렌지 주스 + 빨대
			for i in 18:
				_rect(img, 6 + i / 6, 8 + i, 16 - (i / 6) * 2, 1, Color("d6f2ff") if i < 4 else Color("ff9a1f"))
			for i in 8:
				_rect(img, 14 + i / 3, 9 - i, 2, 1, Color("e8453a"))
			_rect(img, 16, 1, 6, 2, Color("e8453a"))
			_disc(img, 6, 8, 4, Color("ffb52e"))
			_disc(img, 6, 8, 2, Color("fff0a8"))
			_rect(img, 9, 14, 2, 8, Color("ffd08a"))
			_rect(img, 15, 14, 3, 3, Color("ffc070"))
		"대걸레":                             # 대걸레 + 물기
			for i in 15:
				_rect(img, 23 - i * 2 / 3, 1 + i, 2, 1, Color("a0652f"))
			_rect(img, 8, 15, 11, 3, Color("4dabf7"))
			for k in 6:
				_rect(img, 5 + k * 3 - (1 if k < 2 else 0), 18, 2, 6 + (k % 2) * 2, Color("f2f4f8"))
				_rect(img, 6 + k * 3, 18, 1, 6, Color("b8c6d6"))
			_rect(img, 2, 25, 3, 1, Color("5cd0ff"))
			_rect(img, 23, 24, 3, 1, Color("5cd0ff"))
		"프라이팬":                           # 달걀 프라이 담긴 프라이팬
			_disc(img, 11, 16, 10, Color("4a5464"))
			_disc(img, 11, 16, 8, Color("2e3644"))
			for i in 8:
				_rect(img, 18 + i, 9 - i, 3, 3, Color("8a5a2b"))
			_ellipse(img, 11, 16, 6, 5, Color.WHITE, NO_EDGE)
			_disc(img, 8, 19, 2, Color.WHITE)
			_disc(img, 11, 15, 2, Color("ffc21f"))
			_rect(img, 10, 14, 1, 1, Color("fff0a8"))
		"머그컵":                             # 하트 머그컵
			_rect(img, 4, 6, 16, 19, Color("fff3dc"))
			_rect(img, 4, 6, 16, 2, Color("8a5a2b"))
			_rect(img, 20, 10, 5, 3, Color("fff3dc"))
			_rect(img, 23, 11, 3, 9, Color("fff3dc"))
			_rect(img, 20, 18, 5, 3, Color("fff3dc"))
			_disc(img, 10, 14, 2, Color("e8453a"))
			_disc(img, 14, 14, 2, Color("e8453a"))
			for i in 5:
				_rect(img, 8 + i, 15 + i, 9 - i * 2, 1, Color("e8453a"))
			_rect(img, 4, 23, 16, 2, Color("e0ccA0"))
		_:
			return false
	return true


## 추가 단어 (바다·숲): 연어·카약·바위·태풍·작살·펠리컨·여객선·서핑보드·잠망경·톱·솜·오이·키위·야크·우물·무화과·반딧불이
func _draw_sea_trip_icon(img: Image, key: String) -> bool:
	match key:
		"연어":                               # 뛰어오르는 분홍 연어 + 물보라
			for i in 20:
				var h := int(sin(PI * (i + 3) / 24.0) * 9.0)
				var y := 19 - int(sin(PI * i / 24.0) * 9.0)
				_rect(img, 2 + i, y - h / 2, 1, h, Color("ff7a6a"))
				_rect(img, 2 + i, y - h / 2, 1, maxi(1, h / 3), Color("8a94a8"))
			for i in 5:
				_rect(img, 21 + i, 12 - i, 1, 3 + i * 2, Color("ff7a6a"))
			_rect(img, 5, 15, 2, 2, C_EYE)
			_rect(img, 11, 4, 4, 3, Color("8a94a8"))
			_rect(img, 0, 23, 28, 3, Color("3ab4e0"))
			for x in [4, 12, 20]:
				_rect(img, x, 23, 4, 1, Color.WHITE)
		"카약":                               # 노란 카약 탄 사람 + 양날 노
			_disc(img, 14, 6, 4, Color("ffcfa0"))
			_dome(img, 14, 5, 5, 4, Color("e8453a"))
			_rect(img, 10, 10, 9, 8, Color("4dabf7"))
			for i in 24:
				_rect(img, 2 + i, 17 - i / 3, 1, 2, Color("6b4423"))
			_rect(img, 1, 16, 4, 4, Color("ff8a24"))
			_rect(img, 23, 7, 4, 4, Color("ff8a24"))
			for i in 5:
				_rect(img, 1 + i * 2, 18 + i, 26 - i * 4, 1, Color("ffd23f"))
			_rect(img, 0, 22, 28, 4, Color("3ab4e0"))
			_rect(img, 5, 22, 5, 1, Color.WHITE)
			_rect(img, 18, 22, 5, 1, Color.WHITE)
		"바위":                               # 큰 회색 바위 + 이끼
			_ellipse(img, 13, 17, 11, 9, Color("8a94a4"), NO_EDGE)
			_rect(img, 6, 7, 11, 8, Color("8a94a4"))
			_rect(img, 3, 21, 22, 5, Color("6a7484"))
			_rect(img, 7, 8, 7, 3, Color("b8c2d0"))
			_rect(img, 5, 12, 4, 3, Color("b8c2d0"))
			for p: Array in [[16, 12, 1, 5], [17, 16, 3, 1], [10, 17, 1, 4], [11, 20, 3, 1]]:
				_rect(img, p[0], p[1], p[2], p[3], Color("4a5464"))
			_rect(img, 18, 10, 5, 2, Color("5cc04a"))
			_rect(img, 4, 23, 6, 2, Color("5cc04a"))
		"태풍":                               # 회오리바람 + 빗방울
			for i in 11:
				var w := 24 - i * 2
				var x := 2 + i + int(sin(i * 0.9) * 2.0)
				_rect(img, x, 2 + i * 2, w, 2, Color("8aa4c4") if i % 2 == 0 else Color("d0e0f0"))
			for p: Array in [[2, 16], [5, 22], [23, 18], [25, 12]]:
				_rect(img, p[0], p[1], 1, 3, Color("4dabf7"))
		"작살":                               # 미늘 달린 외날 작살 + 감긴 밧줄
			for i in 17:
				_rect(img, 3 + i, 23 - i, 2, 2, Color("a0652f"))
			for i in 8:
				_rect(img, 18 + i, 1 + i / 4, 1, 9 - i, Color("c9d3e0"))
			for i in 9:
				_rect(img, 17 + i, 9 - i, 2, 2, Color("e6edf5"))
			_rect(img, 15, 4, 4, 2, Color("8a98ab"))
			_rect(img, 21, 9, 2, 4, Color("8a98ab"))
			_ring(img, 18, 20, 5, Color("e8c07a"))
			_ring(img, 18, 20, 3, Color("c4924a"))
			for i in 5:
				_rect(img, 9 + i, 17 + i / 3, 1, 2, Color("e8c07a"))
		"펠리컨":                             # 펠리컨: 커다란 주머니 부리
			_ellipse(img, 19, 18, 7, 6, Color("fbfaf7"), NO_EDGE)
			_rect(img, 14, 6, 4, 11, Color("fbfaf7"))
			_disc(img, 15, 5, 4, Color("fbfaf7"))
			_rect(img, 1, 6, 12, 2, Color("ffb01f"))
			for i in 6:
				_rect(img, 2 + i, 8 + i, 11 - i, 1, Color("ff8a3a"))
			_rect(img, 14, 3, 2, 3, C_EYE)
			_ellipse(img, 21, 17, 4, 3, Color("b8c6d6"), NO_EDGE)
			_rect(img, 24, 14, 3, 3, Color("5d6878"))
			_rect(img, 16, 23, 2, 4, Color("ff8a3a"))
			_rect(img, 21, 23, 2, 4, Color("ff8a3a"))
		"여객선":                             # 층층 창문 여객선 + 굴뚝 두 개
			for x in [9, 16]:
				_rect(img, x, 2, 4, 6, Color("e8453a"))
				_rect(img, x, 2, 4, 2, C_EYE)
			_rect(img, 7, 7, 15, 4, Color.WHITE)
			_rect(img, 4, 11, 20, 5, Color("eef3f8"))
			for x in range(6, 23, 4):
				_rect(img, x, 12, 2, 2, Color("4dabf7"))
			for x in range(9, 20, 4):
				_rect(img, x, 8, 2, 2, Color("4dabf7"))
			for i in 7:
				_rect(img, 1 + i / 2, 16 + i, 26 - (i / 2) * 2, 1, Color("2f4f8a"))
			_rect(img, 2, 18, 23, 1, Color("ffd23f"))
			_rect(img, 0, 23, 28, 3, Color("3ab4e0"))
			for x in [3, 12, 21]:
				_rect(img, x, 23, 4, 1, Color.WHITE)
		"서핑보드":                           # 모래에 세운 꽃무늬 서핑보드
			_ellipse(img, 14, 13, 6, 13, Color("ff8a4a"), NO_EDGE)
			_rect(img, 14, 1, 1, 24, Color("fff3dc"))
			for y in [8, 17]:
				_rect(img, 9, y, 11, 2, Color("ffe04a"))
			for p: Array in [[13, 12], [16, 12], [14, 11], [14, 14]]:
				_rect(img, p[0], p[1], 2, 2, Color("4dabf7"))
			_ellipse(img, 14, 25, 12, 2, Color("f0d49a"), NO_EDGE)
		"잠망경":                             # 물 위로 나온 노란 잠망경
			_rect(img, 11, 6, 6, 17, Color("ffc23a"))
			_rect(img, 5, 3, 12, 7, Color("ffc23a"))
			_rect(img, 3, 2, 3, 9, Color("d99a1a"))
			_rect(img, 2, 4, 2, 5, Color("5cd0ff"))
			_rect(img, 2, 4, 1, 2, Color.WHITE)
			_rect(img, 12, 11, 1, 9, Color("fff0a8"))
			_rect(img, 10, 14, 8, 2, Color("d99a1a"))
			_rect(img, 0, 20, 28, 7, Color("3ab4e0"))
			_ellipse(img, 14, 20, 7, 1, Color.WHITE, NO_EDGE)
			_rect(img, 3, 23, 5, 1, Color("bfeaff"))
			_rect(img, 19, 24, 5, 1, Color("bfeaff"))
		"톱":                                 # 톱니 있는 손톱
			for i in 18:
				_rect(img, 1 + i, 9 + i / 6, 1, 8 - i / 9 + i / 6, Color("c9d3e0"))
				if i % 3 != 2:
					_rect(img, 1 + i, 17 + i / 6, 1, 2 - (i % 3), Color("8a98ab"))
			_rect(img, 1, 9, 17, 1, Color.WHITE)
			_rect(img, 18, 7, 8, 14, Color("e0733a"))
			_rect(img, 21, 11, 3, 6, Color(0, 0, 0, 0))
		"솜":                                 # 목화솜 송이
			_rect(img, 13, 18, 2, 9, Color("8a5a2b"))
			for p: Array in [[8, 12], [20, 12], [14, 7], [14, 14]]:
				_disc(img, p[0], p[1], 5, Color("fbfbff"))
			for p: Array in [[10, 14], [17, 9], [19, 14]]:
				_rect(img, p[0], p[1], 3, 1, Color("ccd6e6"))
			for i in 5:
				_rect(img, 6 + i, 16 + i, 4, 1, Color("8a6a3a"))
				_rect(img, 18 - i, 16 + i, 4, 1, Color("8a6a3a"))
			_ellipse(img, 20, 23, 4, 2, Color("5cc04a"), NO_EDGE)
		"오이":                               # 오이 + 썬 조각
			for i in 15:
				_disc(img, 6 + i, 18 - i * 3 / 4, 4, Color("3f9a4a"))
			for i in 5:
				_rect(img, 5 + i * 3, 16 - i * 2, 2, 1, Color("9be08a"))
			_rect(img, 23, 3, 3, 2, Color("8a6a3a"))
			_disc(img, 20, 20, 6, Color("3f9a4a"))
			_disc(img, 20, 20, 5, Color("d8f5b0"))
			for p: Array in [[18, 18], [21, 18], [18, 21], [21, 21]]:
				_rect(img, p[0], p[1], 1, 2, Color("8ac05a"))
		"키위":                               # 반 자른 키위
			_disc(img, 14, 14, 12, Color("8a5f34"))
			_disc(img, 14, 14, 10, Color("8fd03a"))
			_ellipse(img, 14, 14, 3, 4, Color("f5f7d0"), NO_EDGE)
			for i in 12:
				var q := Vector2(14, 14) + Vector2.from_angle(TAU * i / 12.0) * 6.5
				_rect(img, int(round(q.x)), int(round(q.y)), 1, 2, C_EYE)
		"야크":                               # 털북숭이 야크: 앞머리 + 흰 뿔
			for p: Array in [[5, 8, 4], [2, 7, 4], [0, 4, 3], [1, 2, 2]]:
				_rect(img, p[0], p[1], p[2], 3, Color("fff3d6"))
				_rect(img, 29 - p[0] - p[2], p[1], p[2], 3, Color("fff3d6"))
			_ellipse(img, 14, 14, 10, 9, Color("6b4423"), NO_EDGE)
			for k in 7:
				_rect(img, 4 + k * 3, 17, 2, 7 + (k % 2) * 2, Color("6b4423"))
			_ellipse(img, 14, 19, 6, 4, Color("d8b890"), NO_EDGE)
			for k in 5:
				_rect(img, 8 + k * 3, 5, 2, 6 + (k % 2) * 2, Color("4a2e14"))
			_rect(img, 7, 13, 3, 3, Color.WHITE)
			_rect(img, 19, 13, 3, 3, Color.WHITE)
			_rect(img, 8, 13, 2, 3, C_EYE)
			_rect(img, 19, 13, 2, 3, C_EYE)
			_rect(img, 11, 18, 2, 2, C_EYE)
			_rect(img, 16, 18, 2, 2, C_EYE)
		"우물":                               # 지붕 달린 돌우물 + 두레박
			for i in 7:
				_rect(img, 12 - i * 5 / 3, 1 + i, 4 + (i * 5 / 3) * 2, 1, Color("e8453a"))
			_rect(img, 5, 8, 2, 10, Color("8a5a2b"))
			_rect(img, 21, 8, 2, 10, Color("8a5a2b"))
			_rect(img, 14, 8, 1, 4, Color("6b4423"))
			_rect(img, 11, 12, 7, 5, Color("c4823f"))
			_rect(img, 11, 13, 7, 1, Color("8a98ab"))
			_rect(img, 3, 17, 22, 9, Color("a8b6c6"))
			_rect(img, 2, 16, 24, 2, Color("7f8da0"))
			for p: Array in [[4, 21, 20, 1], [9, 18, 1, 3], [17, 18, 1, 3], [13, 22, 1, 4], [21, 22, 1, 4], [6, 22, 1, 4]]:
				_rect(img, p[0], p[1], p[2], p[3], Color("7f8da0"))
		"무화과":                             # 보라 무화과 + 분홍 단면
			_ellipse(img, 10, 15, 8, 8, Color("6a3a7a"), NO_EDGE)
			for i in 6:
				_rect(img, 9 - i / 2, 3 + i, 3 + (i / 2) * 2, 1, Color("6a3a7a"))
			_rect(img, 9, 1, 3, 3, Color("5cc04a"))
			_rect(img, 5, 12, 1, 5, Color("a87ac0"))
			_disc(img, 19, 18, 7, Color("6a3a7a"))
			_disc(img, 19, 18, 6, Color("fff0d8"))
			_disc(img, 19, 18, 4, Color("e8506a"))
			for p: Array in [[17, 16], [20, 16], [18, 19], [21, 19]]:
				_px(img, p[0], p[1], Color("ffe08a"))
		"반딧불이":                           # 밤하늘 반딧불이: 빛나는 꽁무니
			_disc(img, 14, 14, 13, Color("2a3560"))
			_disc(img, 14, 20, 6, Color("6a7a3a"))
			_ellipse(img, 14, 19, 3, 5, Color("ffee4a"), NO_EDGE)
			_ellipse(img, 8, 12, 4, 2, Color("cfe8ff"), NO_EDGE)
			_ellipse(img, 20, 12, 4, 2, Color("cfe8ff"), NO_EDGE)
			_rect(img, 12, 9, 5, 6, Color("8a5a3a"))
			_disc(img, 14, 7, 2, Color("e8453a"))
			_px(img, 13, 7, Color.WHITE)
			_px(img, 15, 7, Color.WHITE)
			_rect(img, 11, 3, 1, 2, Color("cfe8ff"))
			_rect(img, 17, 3, 1, 2, Color("cfe8ff"))
			for p: Array in [[5, 7], [22, 6], [4, 18], [23, 19]]:
				_rect(img, p[0], p[1], 1, 1, Color("ffee4a"))
		_:
			return false
	return true


## StickerIconSpecs 의 도형 데이터로 그린다. 데이터가 없는 단어면 false.
func _draw_spec(img: Image, key: String) -> bool:
	if not StickerIconSpecs.SPECS.has(key):
		return false
	for op: String in (StickerIconSpecs.SPECS[key] as String).split(";"):
		var t := op.split(" ")
		if t[0] == "y":
			for x in [int(t[1]), int(t[2])]:
				_rect(img, x, int(t[3]), 2, 3, C_EYE)
			continue
		if t[0] == "p":
			var pts := PackedVector2Array()
			for i in range(2, t.size(), 2):
				pts.append(Vector2(int(t[i]), int(t[i + 1])))
			for y in WORD_ICON_SIZE:
				for x in WORD_ICON_SIZE:
					if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
						img.set_pixel(x, y, StickerIconSpecs.PAL[t[1]])
			continue
		var c: Color = StickerIconSpecs.PAL[t[t.size() - 1]]
		var a := int(t[1])
		var b := int(t[2])
		match t[0]:
			"r": _rect(img, a, b, int(t[3]), int(t[4]), c)
			"e": _ellipse(img, a, b, int(t[3]), int(t[4]), c, NO_EDGE)
			"d": _disc(img, a, b, int(t[3]), c)
			"o": _ring(img, a, b, int(t[3]), c)
			"m": _dome(img, a, b, int(t[3]), int(t[4]), c)
			"l":
				var to := Vector2(int(t[3]), int(t[4]))
				var w := int(t[5])
				var steps := maxi(maxi(absi(int(to.x) - a), absi(int(to.y) - b)), 1)
				for i in steps + 1:
					var q := Vector2(a, b).lerp(to, float(i) / steps).round()
					if w >= 4:
						_disc(img, int(q.x), int(q.y), w >> 1, c)
					else:
						_rect(img, int(q.x) - (w - 1) / 2, int(q.y) - (w - 1) / 2, w, w, c)
	return true


## 유아 낱말카드 1음절 구체 명사 (소·해·달·별·새·눈·책·집)
func _draw_basic_icon(img: Image, key: String) -> bool:
	match key:
		"소":                                 # 젖소: 흰 얼굴 + 검은 점 + 뿔 + 분홍 코
			_ellipse(img, 4, 11, 4, 2, Color("f4f1ec"), Color("c9c2b8"))
			_ellipse(img, 24, 11, 4, 2, Color("f4f1ec"), Color("c9c2b8"))
			_rect(img, 7, 2, 3, 5, Color("f2e2b0"))
			_rect(img, 18, 2, 3, 5, Color("f2e2b0"))
			_ellipse(img, 14, 13, 9, 9, Color("fbfaf7"), Color("c9c2b8"))
			_disc(img, 9, 8, 3, Color("2b2b33"))
			_rect(img, 18, 15, 4, 3, Color("2b2b33"))
			_rect(img, 10, 12, 2, 2, C_EYE)
			_rect(img, 17, 12, 2, 2, C_EYE)
			_ellipse(img, 14, 21, 7, 4, Color("ffb3c6"), Color("e08aa0"))
			_rect(img, 11, 21, 2, 2, Color("c2557a"))
			_rect(img, 16, 21, 2, 2, Color("c2557a"))
		"해":                                 # 해: 노란 둥근 해 + 광선
			for i in 8:
				var d := Vector2.from_angle(TAU * i / 8.0)
				var q := Vector2(14, 14) + d * 11.0
				_rect(img, int(q.x) - 1, int(q.y) - 1, 3, 3, Color("ffb52e"))
			_disc(img, 14, 14, 7, Color("ffd23f"))
			_rect(img, 10, 11, 3, 3, Color("fff3a8"))
			_rect(img, 10, 13, 2, 2, C_EYE)
			_rect(img, 16, 13, 2, 2, C_EYE)
			_rect(img, 12, 17, 4, 1, Color("e07b1a"))
		"달":                                 # 초승달 + 작은 별
			for y in 28:
				for x in 28:
					if Vector2(x - 13, y - 14).length() <= 10.0 and Vector2(x - 19, y - 11).length() > 8.0:
						img.set_pixel(x, y, Color("ffe27a"))
			_rect(img, 6, 11, 2, 3, Color("fff3a8"))
			_px(img, 22, 21, Color("fff3a8"))
			_px(img, 21, 20, Color("fff3a8"))
			_px(img, 22, 20, Color("fff3a8"))
		"별":                                 # 별: 다섯 꼭짓점 노란 별
			var pts := PackedVector2Array()
			for i in 10:
				var r := 13.0 if i % 2 == 0 else 5.5
				pts.append(Vector2(14, 15) + Vector2.from_angle(-PI / 2.0 + TAU * i / 10.0) * r)
			for y in 28:
				for x in 28:
					if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
						img.set_pixel(x, y, Color("ffd23f"))
			_rect(img, 12, 6, 2, 4, Color("fff3a8"))
			_rect(img, 11, 14, 2, 2, C_EYE)
			_rect(img, 16, 14, 2, 2, C_EYE)
		"새":                                 # 파랑새: 몸 + 머리 + 부리 + 날개
			_ellipse(img, 13, 17, 9, 7, Color("4dabf7"), Color("2f7fc0"))
			_disc(img, 19, 10, 5, Color("4dabf7"))
			_rect(img, 5, 16, 5, 2, Color("2f7fc0"))
			_rect(img, 3, 18, 5, 2, Color("2f7fc0"))
			_ellipse(img, 12, 19, 4, 3, Color("9bd4ff"), NO_EDGE)
			_rect(img, 24, 10, 3, 2, Color("ff9f1c"))
			_rect(img, 20, 8, 2, 2, C_EYE)
			_rect(img, 12, 24, 1, 3, Color("ff9f1c"))
			_rect(img, 16, 24, 1, 3, Color("ff9f1c"))
		"눈":                                 # 눈송이: 여섯 갈래 결정
			var c := Color("d6f2ff")
			_rect(img, 13, 2, 2, 24, c)
			_rect(img, 2, 13, 24, 2, c)
			for i in 9:
				_rect(img, 4 + i, 4 + i, 2, 2, c)
				_rect(img, 22 - i, 4 + i, 2, 2, c)
			for p: Array in [[10, 4], [16, 4], [10, 22], [16, 22], [4, 10], [4, 16], [22, 10], [22, 16]]:
				_rect(img, p[0], p[1], 2, 2, Color.WHITE)
			_disc(img, 14, 14, 2, Color.WHITE)
		"책":                                 # 책: 빨간 표지 + 흰 책장 + 책등
			_rect(img, 5, 4, 18, 21, Color("d6453d"))
			_rect(img, 7, 6, 15, 17, Color("fff3d6"))
			_rect(img, 5, 4, 3, 21, Color("a82a24"))
			_rect(img, 10, 9, 8, 2, Color("4dabf7"))
			_rect(img, 10, 13, 8, 1, Color("c9b88a"))
			_rect(img, 10, 16, 8, 1, Color("c9b88a"))
			_rect(img, 10, 19, 5, 1, Color("c9b88a"))
		"집":                                 # 집: 빨간 지붕 + 벽 + 문 + 창문
			for i in 9:
				_rect(img, 14 - 3 - i * 12 / 9 - 1, 4 + i, 8 + i * 12 / 9 * 2 + 2, 1, Color("d6453d"))
			_rect(img, 4, 13, 20, 1, Color("a82a24"))
			_rect(img, 6, 14, 16, 11, Color("ffe2b8"))
			_rect(img, 12, 18, 5, 7, Color("8a5a2b"))
			_rect(img, 8, 16, 3, 3, Color("8fd7ff"))
			_rect(img, 18, 16, 3, 3, Color("8fd7ff"))
			_rect(img, 20, 4, 3, 5, Color("a0764a"))
		_:
			return false
	return true
