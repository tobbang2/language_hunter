class_name StickerIconFactory
extends PixelArtFactory
## 도감 단어 스티커(28x28) 도트 생성. 픽셀 헬퍼(_rect/_disc 등)는 PixelArtFactory 것을 쓴다.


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
