class_name StoryDatabase
extends RefCounted
## 짧은 그림 이야기. 문장은 모두 SentenceDatabase 것(녹음 있음)을 엮어 쓴다 → 새 이야기에도 새 녹음이 필요 없다.
## id → title [한국어, 영어], scene(배경), pages [[단어, 움직임], ...]
## 움직임: still 가만히 / bob 둥실 / hop 폴짝 / slide 지나가기 / fall 내려오기 / grow 커지기

const STORIES := {
	"sea": {"title": ["바닷속 친구들", "Under the Sea"], "scene": "sea",
		"pages": [["바다", "still"], ["고래", "bob"], ["새우", "hop"], ["문어", "bob"], ["해파리", "bob"]]},
	"morning": {"title": ["숲속의 아침", "Forest Morning"], "scene": "forest",
		"pages": [["해", "grow"], ["새", "slide"], ["토끼", "hop"], ["곰", "still"]]},
	"rain": {"title": ["비 오는 날", "A Rainy Day"], "scene": "rain",
		"pages": [["비", "fall"], ["우산", "grow"], ["개구리", "hop"], ["달팽이", "slide"]]},
	"night": {"title": ["잘 자요", "Good Night"], "scene": "night",
		"pages": [["달", "bob"], ["별", "grow"], ["판다", "still"], ["침대", "still"]]},
	"school": {"title": ["학교 가는 길", "Off to School"], "scene": "road",
		"pages": [["신발", "hop"], ["가방", "still"], ["버스", "slide"], ["학교", "grow"]]},
	"breakfast": {"title": ["맛있는 아침", "Yummy Breakfast"], "scene": "room",
		"pages": [["밥", "still"], ["빵", "grow"], ["우유", "bob"], ["딸기", "hop"]]},
	"snow": {"title": ["눈 오는 날", "A Snowy Day"], "scene": "snow",
		"pages": [["눈", "fall"], ["모자", "grow"], ["얼음", "still"], ["펭귄", "slide"]]},
	"park": {"title": ["신나는 놀이터", "At the Playground"], "scene": "park",
		"pages": [["그네", "bob"], ["공", "hop"], ["자전거", "slide"], ["연", "bob"]]},
	"family": {"title": ["우리 가족", "My Family"], "scene": "room",
		"pages": [["집", "still"], ["엄마", "grow"], ["아빠", "grow"], ["아기", "bob"]]},
	"zoo": {"title": ["동물 구경", "Zoo Day"], "scene": "park",
		"pages": [["사자", "grow"], ["기린", "still"], ["코끼리", "bob"], ["원숭이", "hop"]]},
	"trip": {"title": ["멀리 여행 가요", "A Big Trip"], "scene": "road",
		"pages": [["기차", "slide"], ["산", "grow"], ["비행기", "slide"], ["배", "bob"]]},
	"party": {"title": ["신나는 잔치", "Party Time"], "scene": "room",
		"pages": [["북", "hop"], ["피자", "still"], ["사탕", "bob"], ["풍선", "bob"]]},
}
const NEED := 2                          # 이야기 단어를 이만큼 배우면 열린다


static func words(id: String) -> Array[String]:
	var out: Array[String] = []
	for p: Array in STORIES[id].pages:
		out.append(p[0])
	return out
