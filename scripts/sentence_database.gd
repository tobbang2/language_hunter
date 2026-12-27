class_name SentenceDatabase
extends RefCounted
## 짧은 문장 (캠프 [문장 놀이]). 새 단어는 넣지 않고 WordDatabase 에 있는 단어만 쓴다.
## 단어 id → [한국어, 영어]. 한국어의 {이}{을}{은} 은 단어 + 알맞은 조사, 영어의 {} 는 소문자 단어로 바뀐다.
## 줄을 더하면 tools/voice/build_voice_helper.py 가 녹음 목록에도 넣는다 (한 줄에 한 문장 형식을 지킬 것).

const SENTENCES := {
	"고래": ["{이} 아주 커요", "The {} is very big"],
	"상어": ["{이} 헤엄쳐요", "The {} is swimming"],
	"문어": ["{은} 다리가 많아요", "The {} has many arms"],
	"새우": ["{은} 작아요", "The {} is small"],
	"꽃게": ["{이} 옆으로 걸어요", "The {} walks sideways"],
	"펭귄": ["{이} 뒤뚱뒤뚱 걸어요", "The {} is walking"],
	"거북이": ["{은} 느려요", "The {} is slow"],
	"해파리": ["{이} 둥둥 떠요", "The {} is floating"],
	"사자": ["{이} 크게 울어요", "The {} roars"],
	"호랑이": ["{이} 달려요", "The {} is running"],
	"판다": ["{이} 잠을 자요", "The {} is sleeping"],
	"여우": ["{이} 숨었어요", "The {} is hiding"],
	"오리": ["{이} 물에 떠요", "The {} is on the water"],
	"토끼": ["{이} 깡충 뛰어요", "The {} is jumping"],
	"곰": ["{이} 꿀을 먹어요", "The {} eats honey"],
	"기린": ["{은} 목이 길어요", "The {} has a long neck"],
	"코끼리": ["{은} 코가 길어요", "The {} has a long trunk"],
	"개구리": ["{이} 폴짝 뛰어요", "The {} jumps"],
	"달팽이": ["{이} 천천히 가요", "The {} is slow"],
	"원숭이": ["{이} 나무에 올라가요", "The {} climbs a tree"],
	"고양이": ["{이} 우유를 마셔요", "The {} drinks milk"],
	"개": ["{이} 꼬리를 흔들어요", "The {} wags its tail"],
	"소": ["{이} 풀을 먹어요", "The {} eats grass"],
	"말": ["{이} 빨리 달려요", "The {} runs fast"],
	"새": ["{이} 하늘을 날아요", "The {} is flying"],
	"나비": ["{이} 꽃에 앉아요", "The {} sits on a flower"],
	"사과": ["{이} 빨개요", "The {} is red"],
	"딸기": ["{을} 먹어요", "I eat a {}"],
	"바나나": ["{이} 노래요", "The {} is yellow"],
	"레몬": ["{은} 셔요", "The {} is sour"],
	"수박": ["{이} 시원해요", "The {} is cold"],
	"사탕": ["{이} 달아요", "The {} is sweet"],
	"우유": ["{을} 마셔요", "I drink {}"],
	"빵": ["{을} 먹어요", "I eat {}"],
	"밥": ["{을} 먹어요", "I eat {}"],
	"물": ["{을} 마셔요", "I drink {}"],
	"피자": ["{이} 맛있어요", "The {} is yummy"],
	"당근": ["{을} 씻어요", "I wash the {}"],
	"배": ["{이} 바다에 있어요", "The {} is on the sea"],
	"버스": ["{을} 타요", "I ride the {}"],
	"기차": ["{이} 길어요", "The {} is long"],
	"자동차": ["{이} 빨라요", "The {} is fast"],
	"자전거": ["{을} 타요", "I ride a {}"],
	"비행기": ["{이} 높이 날아요", "The {} flies high"],
	"해": ["{이} 떠요", "The {} is up"],
	"달": ["{이} 밝아요", "The {} is bright"],
	"별": ["{이} 반짝여요", "The {} is shining"],
	"눈": ["{이} 내려요", "The {} is falling"],
	"비": ["{이} 와요", "The {} is falling"],
	"바다": ["{이} 파래요", "The {} is blue"],
	"나무": ["{이} 키가 커요", "The {} is tall"],
	"꽃": ["{이} 예뻐요", "The {} is pretty"],
	"구름": ["{이} 하얘요", "The {} is white"],
	"산": ["{이} 높아요", "The {} is high"],
	"불": ["{은} 뜨거워요", "The {} is hot"],
	"얼음": ["{은} 차가워요", "The {} is cold"],
	"모자": ["{을} 써요", "I wear a {}"],
	"신발": ["{을} 신어요", "I put on my {}"],
	"양말": ["{을} 신어요", "I put on my {}"],
	"우산": ["{을} 펴요", "I open my {}"],
	"가방": ["{을} 메요", "I carry my {}"],
	"손": ["{을} 잡아요", "I hold your {}"],
	"코": ["{을} 만져요", "I touch my {}"],
	"귀": ["{을} 만져요", "I touch my {}"],
	"엄마": ["{을} 안아요", "I hug my {}"],
	"아빠": ["{을} 안아요", "I hug my {}"],
	"아기": ["{이} 웃어요", "The {} is smiling"],
	"책": ["{을} 읽어요", "I read a {}"],
	"공": ["{을} 던져요", "I throw the {}"],
	"문": ["{을} 열어요", "I open the {}"],
	"침대": ["{에서} 자요", "I sleep in my {}"],
	"컵": ["{을} 들어요", "I hold a {}"],
	"의자": ["{에} 앉아요", "I sit on the {}"],
	"집": ["{에} 가요", "I go to my {}"],
	"풍선": ["{이} 터졌어요", "The {} popped"],
	"북": ["{을} 쳐요", "I play the {}"],
	"연": ["{을} 날려요", "I fly a {}"],
	"로봇": ["{이} 움직여요", "The {} is moving"],
	"그네": ["{을} 타요", "I play on the {}"],
	"학교": ["{에} 가요", "I go to {}"],
}
## 조사: 표시 → [받침 있음, 받침 없음]
const PARTICLES := {"{이}": ["이", "가"], "{을}": ["을", "를"], "{은}": ["은", "는"], "{에}": ["에", "에"], "{에서}": ["에서", "에서"]}


static func has(word: String) -> bool:
	return SENTENCES.has(word)


## 문장을 [단어 앞, 단어, 단어 뒤] 로 나눈다 (빈칸 문제로 그리기 좋게).
static func parts(word: String, lang: String) -> Array[String]:
	if lang == "en":
		var en := str(SENTENCES[word][1]).split("{}")
		return [en[0], WordDatabase.english_for(word).to_lower(), en[1]]
	var ko := str(SENTENCES[word][0])
	for mark: String in PARTICLES:
		if ko.begins_with(mark):
			return ["", word, str(PARTICLES[mark][0 if WordDatabase.has_final(word) else 1]) + ko.trim_prefix(mark)]
	return ["", word, ko]


static func text(word: String, lang: String) -> String:
	return "".join(parts(word, lang))
