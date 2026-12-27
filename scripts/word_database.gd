class_name WordDatabase
extends RefCounted
## 유아용 한/영 학습 단어 (3단계 난이도). 단어 id = "word"(한글) — 한/영 어느 모드로 완성해도 같은 도감 카드.
## 각 항목: {word, syllables(정답 음절 순서), distractors?(방해 음절, 없으면 자동), tier, theme("ocean"/"forest"/"all"),
##          en(영어 표기), en_syllables(영어 탐험용 대문자 철자, " " = 띄어쓰기 칸: 생물 없이 처음부터 채워짐)}
## 한 판(라운드)에 나오는 생물은 ROUND_SIZE 마리 = 정답 음절 + 부족한 만큼의 방해 음절.

const ROUND_SIZE := 6
const MIN_SPAWN_POOL := 6          # 출제 후보가 이보다 적으면 윗단계의 짧은 단어로 채운다

const WORDS: Array[Dictionary] = [
	# ── 1단계: 단일 음절 (방해 음절 5개). 한·영 중복은 낱말카드 표준어 하나만 남긴다 (꽃게·꿀벌·거북이·복어·배) ──
	{"word": "소", "syllables": ["소"], "distractors": ["수", "조", "고", "보", "오"], "tier": 1, "theme": "forest", "en": "Cow", "en_syllables": ["C", "O", "W"]},
	{"word": "물", "syllables": ["물"], "distractors": ["불", "풀", "말", "문", "술"], "tier": 1, "theme": "ocean", "en": "Water", "en_syllables": ["W", "A", "T", "E", "R"]},
	{"word": "배", "syllables": ["배"], "distractors": ["베", "대", "매", "개", "바"], "tier": 1, "theme": "ocean", "en": "Boat", "en_syllables": ["B", "O", "A", "T"]},
	{"word": "해", "syllables": ["해"], "tier": 1, "theme": "forest", "en": "Sun", "en_syllables": ["S", "U", "N"]},
	{"word": "달", "syllables": ["달"], "tier": 1, "theme": "forest", "en": "Moon", "en_syllables": ["M", "O", "O", "N"]},
	{"word": "별", "syllables": ["별"], "tier": 1, "theme": "forest", "en": "Star", "en_syllables": ["S", "T", "A", "R"]},
	{"word": "새", "syllables": ["새"], "tier": 1, "theme": "forest", "en": "Bird", "en_syllables": ["B", "I", "R", "D"]},
	{"word": "눈", "syllables": ["눈"], "tier": 1, "theme": "forest", "en": "Snow", "en_syllables": ["S", "N", "O", "W"]},
	{"word": "책", "syllables": ["책"], "tier": 1, "theme": "all", "en": "Book", "en_syllables": ["B", "O", "O", "K"]},
	{"word": "집", "syllables": ["집"], "tier": 1, "theme": "all", "en": "House", "en_syllables": ["H", "O", "U", "S", "E"]},
	# ── 2단계: 2음절 낱말 (방해 음절 4개) ──
	{"word": "바다", "syllables": ["바", "다"], "distractors": ["소", "물", "리", "고"], "tier": 2, "theme": "ocean", "en": "Sea", "en_syllables": ["S", "E", "A"]},
	{"word": "고래", "syllables": ["고", "래"], "distractors": ["거", "대", "구", "라"], "tier": 2, "theme": "ocean", "en": "Whale", "en_syllables": ["W", "H", "A", "L", "E"]},
	{"word": "상어", "syllables": ["상", "어"], "distractors": ["산", "장", "아", "여"], "tier": 2, "theme": "ocean", "en": "Shark", "en_syllables": ["S", "H", "A", "R", "K"]},
	{"word": "문어", "syllables": ["문", "어"], "distractors": ["물", "눈", "오", "머"], "tier": 2, "theme": "ocean", "en": "Octopus", "en_syllables": ["O", "C", "T", "O", "P", "U", "S"]},
	{"word": "조개", "syllables": ["조", "개"], "distractors": ["주", "고", "게", "재"], "tier": 2, "theme": "ocean", "en": "Clam", "en_syllables": ["C", "L", "A", "M"]},
	{"word": "새우", "syllables": ["새", "우"], "distractors": ["세", "오", "사", "유"], "tier": 2, "theme": "ocean", "en": "Shrimp", "en_syllables": ["S", "H", "R", "I", "M", "P"]},
	# ── 유아 맞춤: 동물·탈것·과일 ──
	{"word": "사자", "syllables": ["사", "자"], "distractors": ["소", "아", "가", "차"], "tier": 2, "theme": "forest", "en": "Lion", "en_syllables": ["L", "I", "O", "N"]},
	{"word": "판다", "syllables": ["판", "다"], "distractors": ["반", "단", "파", "나"], "tier": 2, "theme": "forest", "en": "Panda", "en_syllables": ["P", "A", "N", "D", "A"]},
	{"word": "하마", "syllables": ["하", "마"], "distractors": ["아", "바", "허", "다"], "tier": 2, "theme": "forest", "en": "Hippo", "en_syllables": ["H", "I", "P", "P", "O"]},
	{"word": "여우", "syllables": ["여", "우"], "distractors": ["오", "유", "어", "이"], "tier": 2, "theme": "forest", "en": "Fox", "en_syllables": ["F", "O", "X"]},
	{"word": "오리", "syllables": ["오", "리"], "distractors": ["우", "이", "라", "아"], "tier": 2, "theme": "forest", "en": "Duck", "en_syllables": ["D", "U", "C", "K"]},
	{"word": "버스", "syllables": ["버", "스"], "distractors": ["보", "서", "사", "부"], "tier": 2, "theme": "forest", "en": "Bus", "en_syllables": ["B", "U", "S"]},
	{"word": "택시", "syllables": ["택", "시"], "distractors": ["태", "씨", "식", "박"], "tier": 2, "theme": "forest", "en": "Taxi", "en_syllables": ["T", "A", "X", "I"]},
	{"word": "기차", "syllables": ["기", "차"], "distractors": ["가", "자", "지", "카"], "tier": 2, "theme": "forest", "en": "Train", "en_syllables": ["T", "R", "A", "I", "N"]},
	{"word": "트럭", "syllables": ["트", "럭"], "distractors": ["터", "드", "덕", "탁"], "tier": 2, "theme": "forest", "en": "Truck", "en_syllables": ["T", "R", "U", "C", "K"]},
	{"word": "사과", "syllables": ["사", "과"], "distractors": ["자", "고", "아", "파"], "tier": 2, "theme": "forest", "en": "Apple", "en_syllables": ["A", "P", "P", "L", "E"]},
	{"word": "포도", "syllables": ["포", "도"], "distractors": ["보", "조", "토", "바"], "tier": 2, "theme": "forest", "en": "Grape", "en_syllables": ["G", "R", "A", "P", "E"]},
	{"word": "딸기", "syllables": ["딸", "기"], "distractors": ["달", "빨", "리", "지"], "tier": 2, "theme": "forest", "en": "Strawberry", "en_syllables": ["S", "T", "R", "A", "W", "B", "E", "R", "R", "Y"]},
	{"word": "수박", "syllables": ["수", "박"], "distractors": ["소", "북", "바", "우"], "tier": 2, "theme": "forest", "en": "Watermelon", "en_syllables": ["W", "A", "T", "E", "R", "M", "E", "L", "O", "N"]},
	{"word": "레몬", "syllables": ["레", "몬"], "distractors": ["래", "문", "리", "모"], "tier": 2, "theme": "forest", "en": "Lemon", "en_syllables": ["L", "E", "M", "O", "N"]},
	{"word": "망고", "syllables": ["망", "고"], "distractors": ["방", "마", "소", "공"], "tier": 2, "theme": "forest", "en": "Mango", "en_syllables": ["M", "A", "N", "G", "O"]},
	# ── 3단계: 3음절 & 받침 (방해 음절 4개, 한 판에 3개 사용) ──
	{"word": "가오리", "syllables": ["가", "오", "리"], "distractors": ["고", "우", "라", "나"], "tier": 3, "theme": "ocean", "en": "Stingray", "en_syllables": ["S", "T", "I", "N", "G", "R", "A", "Y"]},
	{"word": "해파리", "syllables": ["해", "파", "리"], "distractors": ["하", "퍼", "라", "개"], "tier": 3, "theme": "ocean", "en": "Jellyfish", "en_syllables": ["J", "E", "L", "L", "Y", "F", "I", "S", "H"]},
	{"word": "바지락", "syllables": ["바", "지", "락"], "distractors": ["버", "자", "랑", "미"], "tier": 3, "theme": "ocean", "en": "Cockle", "en_syllables": ["C", "O", "C", "K", "L", "E"]},
	{"word": "소라게", "syllables": ["소", "라", "게"], "distractors": ["수", "러", "개", "고"], "tier": 3, "theme": "ocean", "en": "Hermit Crab", "en_syllables": ["H", "E", "R", "M", "I", "T", " ", "C", "R", "A", "B"]},
	{"word": "달팽이", "syllables": ["달", "팽", "이"], "distractors": ["돌", "펭", "니", "발"], "tier": 3, "theme": "forest", "en": "Snail", "en_syllables": ["S", "N", "A", "I", "L"]},
	{"word": "호랑이", "syllables": ["호", "랑", "이"], "distractors": ["후", "동", "낭", "리"], "tier": 3, "theme": "forest", "en": "Tiger", "en_syllables": ["T", "I", "G", "E", "R"]},
	{"word": "코알라", "syllables": ["코", "알", "라"], "distractors": ["고", "말", "나", "아"], "tier": 3, "theme": "forest", "en": "Koala", "en_syllables": ["K", "O", "A", "L", "A"]},
	{"word": "개구리", "syllables": ["개", "구", "리"], "distractors": ["게", "고", "나", "우"], "tier": 3, "theme": "forest", "en": "Frog", "en_syllables": ["F", "R", "O", "G"]},
	{"word": "자동차", "syllables": ["자", "동", "차"], "distractors": ["사", "종", "카", "타"], "tier": 3, "theme": "forest", "en": "Car", "en_syllables": ["C", "A", "R"]},
	{"word": "자전거", "syllables": ["자", "전", "거"], "distractors": ["사", "진", "고", "저"], "tier": 3, "theme": "forest", "en": "Bike", "en_syllables": ["B", "I", "K", "E"]},
	{"word": "비행기", "syllables": ["비", "행", "기"], "distractors": ["미", "향", "지", "배"], "tier": 3, "theme": "forest", "en": "Plane", "en_syllables": ["P", "L", "A", "N", "E"]},
	{"word": "복숭아", "syllables": ["복", "숭", "아"], "distractors": ["북", "송", "어", "사"], "tier": 3, "theme": "forest", "en": "Peach", "en_syllables": ["P", "E", "A", "C", "H"]},
	{"word": "바나나", "syllables": ["바", "나", "나"], "distractors": ["버", "다", "라", "가"], "tier": 3, "theme": "forest", "en": "Banana", "en_syllables": ["B", "A", "N", "A", "N", "A"]},
	# ── 신규 36종 확장 (고래·상어·문어·달팽이는 위 항목에 영어만 맞췄다). 방해 음절은 자모 변형으로 자동 생성 ──
	{"word": "꽃게", "syllables": ["꽃", "게"], "tier": 2, "theme": "ocean", "en": "Crab", "en_syllables": ["C", "R", "A", "B"]},
	{"word": "거북이", "syllables": ["거", "북", "이"], "tier": 3, "theme": "ocean", "en": "Turtle", "en_syllables": ["T", "U", "R", "T", "L", "E"]},
	{"word": "돌고래", "syllables": ["돌", "고", "래"], "tier": 3, "theme": "ocean", "en": "Dolphin", "en_syllables": ["D", "O", "L", "P", "H", "I", "N"]},
	{"word": "해마", "syllables": ["해", "마"], "tier": 2, "theme": "ocean", "en": "Seahorse", "en_syllables": ["S", "E", "A", "H", "O", "R", "S", "E"]},
	{"word": "펭귄", "syllables": ["펭", "귄"], "tier": 2, "theme": "ocean", "en": "Penguin", "en_syllables": ["P", "E", "N", "G", "U", "I", "N"]},
	{"word": "물개", "syllables": ["물", "개"], "tier": 2, "theme": "ocean", "en": "Seal", "en_syllables": ["S", "E", "A", "L"]},
	{"word": "진주", "syllables": ["진", "주"], "tier": 2, "theme": "ocean", "en": "Pearl", "en_syllables": ["P", "E", "A", "R", "L"]},
	{"word": "산호", "syllables": ["산", "호"], "tier": 2, "theme": "ocean", "en": "Coral", "en_syllables": ["C", "O", "R", "A", "L"]},
	{"word": "파도", "syllables": ["파", "도"], "tier": 2, "theme": "ocean", "en": "Wave", "en_syllables": ["W", "A", "V", "E"]},
	{"word": "토끼", "syllables": ["토", "끼"], "tier": 2, "theme": "forest", "en": "Rabbit", "en_syllables": ["R", "A", "B", "B", "I", "T"]},
	{"word": "곰", "syllables": ["곰"], "tier": 1, "theme": "forest", "en": "Bear", "en_syllables": ["B", "E", "A", "R"]},
	{"word": "사슴", "syllables": ["사", "슴"], "tier": 2, "theme": "forest", "en": "Deer", "en_syllables": ["D", "E", "E", "R"]},
	{"word": "부엉이", "syllables": ["부", "엉", "이"], "tier": 3, "theme": "forest", "en": "Owl", "en_syllables": ["O", "W", "L"]},
	{"word": "꿀벌", "syllables": ["꿀", "벌"], "tier": 2, "theme": "forest", "en": "Bee", "en_syllables": ["B", "E", "E"]},
	{"word": "개미", "syllables": ["개", "미"], "tier": 2, "theme": "forest", "en": "Ant", "en_syllables": ["A", "N", "T"]},
	{"word": "도토리", "syllables": ["도", "토", "리"], "tier": 3, "theme": "forest", "en": "Acorn", "en_syllables": ["A", "C", "O", "R", "N"]},
	{"word": "나무", "syllables": ["나", "무"], "tier": 2, "theme": "forest", "en": "Tree", "en_syllables": ["T", "R", "E", "E"]},
	{"word": "꽃", "syllables": ["꽃"], "tier": 1, "theme": "forest", "en": "Flower", "en_syllables": ["F", "L", "O", "W", "E", "R"]},
	{"word": "구름", "syllables": ["구", "름"], "tier": 2, "theme": "forest", "en": "Cloud", "en_syllables": ["C", "L", "O", "U", "D"]},
	{"word": "무지개", "syllables": ["무", "지", "개"], "tier": 3, "theme": "forest", "en": "Rainbow", "en_syllables": ["R", "A", "I", "N", "B", "O", "W"]},
	{"word": "우유", "syllables": ["우", "유"], "tier": 2, "theme": "all", "en": "Milk", "en_syllables": ["M", "I", "L", "K"]},
	{"word": "치즈", "syllables": ["치", "즈"], "tier": 2, "theme": "all", "en": "Cheese", "en_syllables": ["C", "H", "E", "E", "S", "E"]},
	{"word": "빵", "syllables": ["빵"], "tier": 1, "theme": "all", "en": "Bread", "en_syllables": ["B", "R", "E", "A", "D"]},
	{"word": "케이크", "syllables": ["케", "이", "크"], "tier": 3, "theme": "all", "en": "Cake", "en_syllables": ["C", "A", "K", "E"]},
	{"word": "쿠키", "syllables": ["쿠", "키"], "tier": 2, "theme": "all", "en": "Cookie", "en_syllables": ["C", "O", "O", "K", "I", "E"]},
	{"word": "피자", "syllables": ["피", "자"], "tier": 2, "theme": "all", "en": "Pizza", "en_syllables": ["P", "I", "Z", "Z", "A"]},
	{"word": "사탕", "syllables": ["사", "탕"], "tier": 2, "theme": "all", "en": "Candy", "en_syllables": ["C", "A", "N", "D", "Y"]},
	{"word": "로봇", "syllables": ["로", "봇"], "tier": 2, "theme": "all", "en": "Robot", "en_syllables": ["R", "O", "B", "O", "T"]},
	{"word": "공", "syllables": ["공"], "tier": 1, "theme": "all", "en": "Ball", "en_syllables": ["B", "A", "L", "L"]},
	{"word": "풍선", "syllables": ["풍", "선"], "tier": 2, "theme": "all", "en": "Balloon", "en_syllables": ["B", "A", "L", "L", "O", "O", "N"]},
	{"word": "피아노", "syllables": ["피", "아", "노"], "tier": 3, "theme": "all", "en": "Piano", "en_syllables": ["P", "I", "A", "N", "O"]},
	{"word": "공룡", "syllables": ["공", "룡"], "tier": 2, "theme": "all", "en": "Dinosaur", "en_syllables": ["D", "I", "N", "O", "S", "A", "U", "R"]},
	# ── 신규 바다 11 + 숲 12 (껍질 → 소라 교체, 고둥은 소라와 CONCH 중복이라 제거) ──
	{"word": "불가사리", "syllables": ["불", "가", "사", "리"], "tier": 3, "theme": "ocean", "en": "Starfish", "en_syllables": ["S", "T", "A", "R", "F", "I", "S", "H"]},
	{"word": "오징어", "syllables": ["오", "징", "어"], "tier": 3, "theme": "ocean", "en": "Squid", "en_syllables": ["S", "Q", "U", "I", "D"]},
	{"word": "복어", "syllables": ["복", "어"], "tier": 2, "theme": "ocean", "en": "Pufferfish", "en_syllables": ["P", "U", "F", "F", "E", "R", "F", "I", "S", "H"]},
	{"word": "잠수함", "syllables": ["잠", "수", "함"], "tier": 3, "theme": "ocean", "en": "Submarine", "en_syllables": ["S", "U", "B", "M", "A", "R", "I", "N", "E"]},
	{"word": "닻", "syllables": ["닻"], "tier": 1, "theme": "ocean", "en": "Anchor", "en_syllables": ["A", "N", "C", "H", "O", "R"]},
	{"word": "소라", "syllables": ["소", "라"], "tier": 2, "theme": "ocean", "en": "Conch", "en_syllables": ["C", "O", "N", "C", "H"]},
	{"word": "섬", "syllables": ["섬"], "tier": 1, "theme": "ocean", "en": "Island", "en_syllables": ["I", "S", "L", "A", "N", "D"]},
	{"word": "모래", "syllables": ["모", "래"], "tier": 2, "theme": "ocean", "en": "Sand", "en_syllables": ["S", "A", "N", "D"]},
	{"word": "갈매기", "syllables": ["갈", "매", "기"], "tier": 3, "theme": "ocean", "en": "Seagull", "en_syllables": ["S", "E", "A", "G", "U", "L", "L"]},
	{"word": "물고기", "syllables": ["물", "고", "기"], "tier": 3, "theme": "ocean", "en": "Fish", "en_syllables": ["F", "I", "S", "H"]},
	{"word": "해초", "syllables": ["해", "초"], "tier": 2, "theme": "ocean", "en": "Seaweed", "en_syllables": ["S", "E", "A", "W", "E", "E", "D"]},
	{"word": "늑대", "syllables": ["늑", "대"], "tier": 2, "theme": "forest", "en": "Wolf", "en_syllables": ["W", "O", "L", "F"]},
	{"word": "원숭이", "syllables": ["원", "숭", "이"], "tier": 3, "theme": "forest", "en": "Monkey", "en_syllables": ["M", "O", "N", "K", "E", "Y"]},
	{"word": "기린", "syllables": ["기", "린"], "tier": 2, "theme": "forest", "en": "Giraffe", "en_syllables": ["G", "I", "R", "A", "F", "F", "E"]},
	{"word": "얼룩말", "syllables": ["얼", "룩", "말"], "tier": 3, "theme": "forest", "en": "Zebra", "en_syllables": ["Z", "E", "B", "R", "A"]},
	{"word": "악어", "syllables": ["악", "어"], "tier": 2, "theme": "forest", "en": "Croc", "en_syllables": ["C", "R", "O", "C"]},
	{"word": "독수리", "syllables": ["독", "수", "리"], "tier": 3, "theme": "forest", "en": "Eagle", "en_syllables": ["E", "A", "G", "L", "E"]},
	{"word": "거미", "syllables": ["거", "미"], "tier": 2, "theme": "forest", "en": "Spider", "en_syllables": ["S", "P", "I", "D", "E", "R"]},
	{"word": "텐트", "syllables": ["텐", "트"], "tier": 2, "theme": "forest", "en": "Tent", "en_syllables": ["T", "E", "N", "T"]},
	{"word": "모닥불", "syllables": ["모", "닥", "불"], "tier": 3, "theme": "forest", "en": "Campfire", "en_syllables": ["C", "A", "M", "P", "F", "I", "R", "E"]},
	{"word": "나뭇잎", "syllables": ["나", "뭇", "잎"], "tier": 3, "theme": "forest", "en": "Leaf", "en_syllables": ["L", "E", "A", "F"]},
	{"word": "당근", "syllables": ["당", "근"], "tier": 2, "theme": "forest", "en": "Carrot", "en_syllables": ["C", "A", "R", "R", "O", "T"]},
	{"word": "버섯", "syllables": ["버", "섯"], "tier": 2, "theme": "forest", "en": "Mushroom", "en_syllables": ["M", "U", "S", "H", "R", "O", "O", "M"]},
	# ── 추가 24종: 바다 1·3단계와 영어 3글자 단어 보강 + 동물·보물찾기 ──
	{"word": "병", "syllables": ["병"], "tier": 1, "theme": "ocean", "en": "Bottle", "en_syllables": ["B", "O", "T", "T", "L", "E"]},
	{"word": "삽", "syllables": ["삽"], "tier": 1, "theme": "ocean", "en": "Shovel", "en_syllables": ["S", "H", "O", "V", "E", "L"]},
	{"word": "컵", "syllables": ["컵"], "tier": 1, "theme": "all", "en": "Cup", "en_syllables": ["C", "U", "P"]},
	{"word": "알", "syllables": ["알"], "tier": 1, "theme": "all", "en": "Egg", "en_syllables": ["E", "G", "G"]},
	{"word": "말", "syllables": ["말"], "tier": 1, "theme": "forest", "en": "Horse", "en_syllables": ["H", "O", "R", "S", "E"]},
	{"word": "양", "syllables": ["양"], "tier": 1, "theme": "forest", "en": "Sheep", "en_syllables": ["S", "H", "E", "E", "P"]},
	{"word": "쥐", "syllables": ["쥐"], "tier": 1, "theme": "forest", "en": "Mouse", "en_syllables": ["M", "O", "U", "S", "E"]},
	{"word": "비", "syllables": ["비"], "tier": 1, "theme": "forest", "en": "Rain", "en_syllables": ["R", "A", "I", "N"]},
	{"word": "그물", "syllables": ["그", "물"], "tier": 2, "theme": "ocean", "en": "Net", "en_syllables": ["N", "E", "T"]},
	{"word": "장어", "syllables": ["장", "어"], "tier": 2, "theme": "ocean", "en": "Eel", "en_syllables": ["E", "E", "L"]},
	{"word": "등대", "syllables": ["등", "대"], "tier": 2, "theme": "ocean", "en": "Lighthouse", "en_syllables": ["L", "I", "G", "H", "T", "H", "O", "U", "S", "E"]},
	{"word": "지도", "syllables": ["지", "도"], "tier": 2, "theme": "all", "en": "Map", "en_syllables": ["M", "A", "P"]},
	{"word": "열쇠", "syllables": ["열", "쇠"], "tier": 2, "theme": "all", "en": "Key", "en_syllables": ["K", "E", "Y"]},
	{"word": "모자", "syllables": ["모", "자"], "tier": 2, "theme": "all", "en": "Hat", "en_syllables": ["H", "A", "T"]},
	{"word": "돼지", "syllables": ["돼", "지"], "tier": 2, "theme": "forest", "en": "Pig", "en_syllables": ["P", "I", "G"]},
	{"word": "나비", "syllables": ["나", "비"], "tier": 2, "theme": "forest", "en": "Butterfly", "en_syllables": ["B", "U", "T", "T", "E", "R", "F", "L", "Y"]},
	{"word": "인어공주", "syllables": ["인", "어", "공", "주"], "tier": 3, "theme": "ocean", "en": "Mermaid", "en_syllables": ["M", "E", "R", "M", "A", "I", "D"]},
	{"word": "보물상자", "syllables": ["보", "물", "상", "자"], "tier": 3, "theme": "ocean", "en": "Treasure", "en_syllables": ["T", "R", "E", "A", "S", "U", "R", "E"]},
	{"word": "모래성", "syllables": ["모", "래", "성"], "tier": 3, "theme": "ocean", "en": "Sandcastle", "en_syllables": ["S", "A", "N", "D", "C", "A", "S", "T", "L", "E"]},
	{"word": "조약돌", "syllables": ["조", "약", "돌"], "tier": 3, "theme": "ocean", "en": "Pebble", "en_syllables": ["P", "E", "B", "B", "L", "E"]},
	{"word": "수영복", "syllables": ["수", "영", "복"], "tier": 3, "theme": "ocean", "en": "Swimsuit", "en_syllables": ["S", "W", "I", "M", "S", "U", "I", "T"]},
	{"word": "고양이", "syllables": ["고", "양", "이"], "tier": 3, "theme": "forest", "en": "Cat", "en_syllables": ["C", "A", "T"]},
	{"word": "코끼리", "syllables": ["코", "끼", "리"], "tier": 3, "theme": "forest", "en": "Elephant", "en_syllables": ["E", "L", "E", "P", "H", "A", "N", "T"]},
	{"word": "다람쥐", "syllables": ["다", "람", "쥐"], "tier": 3, "theme": "forest", "en": "Squirrel", "en_syllables": ["S", "Q", "U", "I", "R", "R", "E", "L"]},
	# ── 추가 30종: 몸·음식·타는 것·생활용품 + 바다 ──
	{"word": "손", "syllables": ["손"], "tier": 1, "theme": "all", "en": "Hand", "en_syllables": ["H", "A", "N", "D"]},
	{"word": "발", "syllables": ["발"], "tier": 1, "theme": "all", "en": "Foot", "en_syllables": ["F", "O", "O", "T"]},
	{"word": "코", "syllables": ["코"], "tier": 1, "theme": "all", "en": "Nose", "en_syllables": ["N", "O", "S", "E"]},
	{"word": "입", "syllables": ["입"], "tier": 1, "theme": "all", "en": "Mouth", "en_syllables": ["M", "O", "U", "T", "H"]},
	{"word": "귀", "syllables": ["귀"], "tier": 1, "theme": "all", "en": "Ear", "en_syllables": ["E", "A", "R"]},
	{"word": "밥", "syllables": ["밥"], "tier": 1, "theme": "all", "en": "Rice", "en_syllables": ["R", "I", "C", "E"]},
	{"word": "꿀", "syllables": ["꿀"], "tier": 1, "theme": "forest", "en": "Honey", "en_syllables": ["H", "O", "N", "E", "Y"]},
	{"word": "수달", "syllables": ["수", "달"], "tier": 2, "theme": "ocean", "en": "Otter", "en_syllables": ["O", "T", "T", "E", "R"]},
	{"word": "가재", "syllables": ["가", "재"], "tier": 2, "theme": "ocean", "en": "Lobster", "en_syllables": ["L", "O", "B", "S", "T", "E", "R"]},
	{"word": "요트", "syllables": ["요", "트"], "tier": 2, "theme": "ocean", "en": "Yacht", "en_syllables": ["Y", "A", "C", "H", "T"]},
	{"word": "해적", "syllables": ["해", "적"], "tier": 2, "theme": "ocean", "en": "Pirate", "en_syllables": ["P", "I", "R", "A", "T", "E"]},
	{"word": "얼음", "syllables": ["얼", "음"], "tier": 2, "theme": "ocean", "en": "Ice", "en_syllables": ["I", "C", "E"]},
	{"word": "우산", "syllables": ["우", "산"], "tier": 2, "theme": "all", "en": "Umbrella", "en_syllables": ["U", "M", "B", "R", "E", "L", "L", "A"]},
	{"word": "신발", "syllables": ["신", "발"], "tier": 2, "theme": "all", "en": "Shoes", "en_syllables": ["S", "H", "O", "E", "S"]},
	{"word": "가방", "syllables": ["가", "방"], "tier": 2, "theme": "all", "en": "Bag", "en_syllables": ["B", "A", "G"]},
	{"word": "시계", "syllables": ["시", "계"], "tier": 2, "theme": "all", "en": "Clock", "en_syllables": ["C", "L", "O", "C", "K"]},
	{"word": "침대", "syllables": ["침", "대"], "tier": 2, "theme": "all", "en": "Bed", "en_syllables": ["B", "E", "D"]},
	{"word": "감자", "syllables": ["감", "자"], "tier": 2, "theme": "forest", "en": "Potato", "en_syllables": ["P", "O", "T", "A", "T", "O"]},
	{"word": "호박", "syllables": ["호", "박"], "tier": 2, "theme": "forest", "en": "Pumpkin", "en_syllables": ["P", "U", "M", "P", "K", "I", "N"]},
	{"word": "로켓", "syllables": ["로", "켓"], "tier": 2, "theme": "forest", "en": "Rocket", "en_syllables": ["R", "O", "C", "K", "E", "T"]},
	{"word": "오리발", "syllables": ["오", "리", "발"], "tier": 3, "theme": "ocean", "en": "Flippers", "en_syllables": ["F", "L", "I", "P", "P", "E", "R", "S"]},
	{"word": "바닷가", "syllables": ["바", "닷", "가"], "tier": 3, "theme": "ocean", "en": "Beach", "en_syllables": ["B", "E", "A", "C", "H"]},
	{"word": "수족관", "syllables": ["수", "족", "관"], "tier": 3, "theme": "ocean", "en": "Aquarium", "en_syllables": ["A", "Q", "U", "A", "R", "I", "U", "M"]},
	{"word": "토마토", "syllables": ["토", "마", "토"], "tier": 3, "theme": "all", "en": "Tomato", "en_syllables": ["T", "O", "M", "A", "T", "O"]},
	{"word": "햄버거", "syllables": ["햄", "버", "거"], "tier": 3, "theme": "all", "en": "Burger", "en_syllables": ["B", "U", "R", "G", "E", "R"]},
	{"word": "옥수수", "syllables": ["옥", "수", "수"], "tier": 3, "theme": "forest", "en": "Corn", "en_syllables": ["C", "O", "R", "N"]},
	{"word": "구급차", "syllables": ["구", "급", "차"], "tier": 3, "theme": "forest", "en": "Ambulance", "en_syllables": ["A", "M", "B", "U", "L", "A", "N", "C", "E"]},
	{"word": "트랙터", "syllables": ["트", "랙", "터"], "tier": 3, "theme": "forest", "en": "Tractor", "en_syllables": ["T", "R", "A", "C", "T", "O", "R"]},
	{"word": "헬리콥터", "syllables": ["헬", "리", "콥", "터"], "tier": 3, "theme": "forest", "en": "Helicopter", "en_syllables": ["H", "E", "L", "I", "C", "O", "P", "T", "E", "R"]},
	{"word": "눈사람", "syllables": ["눈", "사", "람"], "tier": 3, "theme": "forest", "en": "Snowman", "en_syllables": ["S", "N", "O", "W", "M", "A", "N"]},
	# ── 추가 30종: 바다·항해 + 학용품·옷·자연·동물 ──
	{"word": "용", "syllables": ["용"], "tier": 1, "theme": "all", "en": "Dragon", "en_syllables": ["D", "R", "A", "G", "O", "N"]},
	{"word": "문", "syllables": ["문"], "tier": 1, "theme": "all", "en": "Door", "en_syllables": ["D", "O", "O", "R"]},
	{"word": "북", "syllables": ["북"], "tier": 1, "theme": "all", "en": "Drum", "en_syllables": ["D", "R", "U", "M"]},
	{"word": "종", "syllables": ["종"], "tier": 1, "theme": "all", "en": "Bell", "en_syllables": ["B", "E", "L", "L"]},
	{"word": "잼", "syllables": ["잼"], "tier": 1, "theme": "all", "en": "Jam", "en_syllables": ["J", "A", "M"]},
	{"word": "산", "syllables": ["산"], "tier": 1, "theme": "forest", "en": "Mountain", "en_syllables": ["M", "O", "U", "N", "T", "A", "I", "N"]},
	{"word": "콩", "syllables": ["콩"], "tier": 1, "theme": "forest", "en": "Bean", "en_syllables": ["B", "E", "A", "N"]},
	{"word": "불", "syllables": ["불"], "tier": 1, "theme": "forest", "en": "Fire", "en_syllables": ["F", "I", "R", "E"]},
	{"word": "참치", "syllables": ["참", "치"], "tier": 2, "theme": "ocean", "en": "Tuna", "en_syllables": ["T", "U", "N", "A"]},
	{"word": "성게", "syllables": ["성", "게"], "tier": 2, "theme": "ocean", "en": "Urchin", "en_syllables": ["U", "R", "C", "H", "I", "N"]},
	{"word": "튜브", "syllables": ["튜", "브"], "tier": 2, "theme": "ocean", "en": "Tube", "en_syllables": ["T", "U", "B", "E"]},
	{"word": "선장", "syllables": ["선", "장"], "tier": 2, "theme": "ocean", "en": "Captain", "en_syllables": ["C", "A", "P", "T", "A", "I", "N"]},
	{"word": "연필", "syllables": ["연", "필"], "tier": 2, "theme": "all", "en": "Pencil", "en_syllables": ["P", "E", "N", "C", "I", "L"]},
	{"word": "가위", "syllables": ["가", "위"], "tier": 2, "theme": "all", "en": "Scissors", "en_syllables": ["S", "C", "I", "S", "S", "O", "R", "S"]},
	{"word": "안경", "syllables": ["안", "경"], "tier": 2, "theme": "all", "en": "Glasses", "en_syllables": ["G", "L", "A", "S", "S", "E", "S"]},
	{"word": "양말", "syllables": ["양", "말"], "tier": 2, "theme": "all", "en": "Socks", "en_syllables": ["S", "O", "C", "K", "S"]},
	{"word": "의자", "syllables": ["의", "자"], "tier": 2, "theme": "all", "en": "Chair", "en_syllables": ["C", "H", "A", "I", "R"]},
	{"word": "도넛", "syllables": ["도", "넛"], "tier": 2, "theme": "all", "en": "Donut", "en_syllables": ["D", "O", "N", "U", "T"]},
	{"word": "장미", "syllables": ["장", "미"], "tier": 2, "theme": "forest", "en": "Rose", "en_syllables": ["R", "O", "S", "E"]},
	{"word": "낙타", "syllables": ["낙", "타"], "tier": 2, "theme": "forest", "en": "Camel", "en_syllables": ["C", "A", "M", "E", "L"]},
	{"word": "망원경", "syllables": ["망", "원", "경"], "tier": 3, "theme": "ocean", "en": "Telescope", "en_syllables": ["T", "E", "L", "E", "S", "C", "O", "P", "E"]},
	{"word": "나침반", "syllables": ["나", "침", "반"], "tier": 3, "theme": "ocean", "en": "Compass", "en_syllables": ["C", "O", "M", "P", "A", "S", "S"]},
	{"word": "가리비", "syllables": ["가", "리", "비"], "tier": 3, "theme": "ocean", "en": "Scallop", "en_syllables": ["S", "C", "A", "L", "L", "O", "P"]},
	{"word": "고등어", "syllables": ["고", "등", "어"], "tier": 3, "theme": "ocean", "en": "Mackerel", "en_syllables": ["M", "A", "C", "K", "E", "R", "E", "L"]},
	{"word": "선인장", "syllables": ["선", "인", "장"], "tier": 3, "theme": "forest", "en": "Cactus", "en_syllables": ["C", "A", "C", "T", "U", "S"]},
	{"word": "고슴도치", "syllables": ["고", "슴", "도", "치"], "tier": 3, "theme": "forest", "en": "Hedgehog", "en_syllables": ["H", "E", "D", "G", "E", "H", "O", "G"]},
	{"word": "캥거루", "syllables": ["캥", "거", "루"], "tier": 3, "theme": "forest", "en": "Kangaroo", "en_syllables": ["K", "A", "N", "G", "A", "R", "O", "O"]},
	{"word": "해바라기", "syllables": ["해", "바", "라", "기"], "tier": 3, "theme": "forest", "en": "Sunflower", "en_syllables": ["S", "U", "N", "F", "L", "O", "W", "E", "R"]},
	{"word": "파인애플", "syllables": ["파", "인", "애", "플"], "tier": 3, "theme": "all", "en": "Pineapple", "en_syllables": ["P", "I", "N", "E", "A", "P", "P", "L", "E"]},
	{"word": "카메라", "syllables": ["카", "메", "라"], "tier": 3, "theme": "all", "en": "Camera", "en_syllables": ["C", "A", "M", "E", "R", "A"]},
	# ── 추가 30종: 바다 + 옷·생활용품 + 자연·곤충 ──
	{"word": "뱀", "syllables": ["뱀"], "tier": 1, "theme": "forest", "en": "Snake", "en_syllables": ["S", "N", "A", "K", "E"]},
	{"word": "귤", "syllables": ["귤"], "tier": 1, "theme": "forest", "en": "Tangerine", "en_syllables": ["T", "A", "N", "G", "E", "R", "I", "N", "E"]},
	{"word": "연", "syllables": ["연"], "tier": 1, "theme": "all", "en": "Kite", "en_syllables": ["K", "I", "T", "E"]},
	{"word": "붓", "syllables": ["붓"], "tier": 1, "theme": "all", "en": "Brush", "en_syllables": ["B", "R", "U", "S", "H"]},
	{"word": "탑", "syllables": ["탑"], "tier": 1, "theme": "all", "en": "Tower", "en_syllables": ["T", "O", "W", "E", "R"]},
	{"word": "빗", "syllables": ["빗"], "tier": 1, "theme": "all", "en": "Comb", "en_syllables": ["C", "O", "M", "B"]},
	{"word": "빙산", "syllables": ["빙", "산"], "tier": 2, "theme": "ocean", "en": "Iceberg", "en_syllables": ["I", "C", "E", "B", "E", "R", "G"]},
	{"word": "멸치", "syllables": ["멸", "치"], "tier": 2, "theme": "ocean", "en": "Anchovy", "en_syllables": ["A", "N", "C", "H", "O", "V", "Y"]},
	{"word": "홍합", "syllables": ["홍", "합"], "tier": 2, "theme": "ocean", "en": "Mussel", "en_syllables": ["M", "U", "S", "S", "E", "L"]},
	{"word": "조끼", "syllables": ["조", "끼"], "tier": 2, "theme": "ocean", "en": "Vest", "en_syllables": ["V", "E", "S", "T"]},
	{"word": "반지", "syllables": ["반", "지"], "tier": 2, "theme": "all", "en": "Ring", "en_syllables": ["R", "I", "N", "G"]},
	{"word": "장갑", "syllables": ["장", "갑"], "tier": 2, "theme": "all", "en": "Gloves", "en_syllables": ["G", "L", "O", "V", "E", "S"]},
	{"word": "바지", "syllables": ["바", "지"], "tier": 2, "theme": "all", "en": "Pants", "en_syllables": ["P", "A", "N", "T", "S"]},
	{"word": "비누", "syllables": ["비", "누"], "tier": 2, "theme": "all", "en": "Soap", "en_syllables": ["S", "O", "A", "P"]},
	{"word": "칫솔", "syllables": ["칫", "솔"], "tier": 2, "theme": "all", "en": "Toothbrush", "en_syllables": ["T", "O", "O", "T", "H", "B", "R", "U", "S", "H"]},
	{"word": "냄비", "syllables": ["냄", "비"], "tier": 2, "theme": "all", "en": "Pot", "en_syllables": ["P", "O", "T"]},
	{"word": "타조", "syllables": ["타", "조"], "tier": 2, "theme": "forest", "en": "Ostrich", "en_syllables": ["O", "S", "T", "R", "I", "C", "H"]},
	{"word": "참새", "syllables": ["참", "새"], "tier": 2, "theme": "forest", "en": "Sparrow", "en_syllables": ["S", "P", "A", "R", "R", "O", "W"]},
	{"word": "번개", "syllables": ["번", "개"], "tier": 2, "theme": "forest", "en": "Lightning", "en_syllables": ["L", "I", "G", "H", "T", "N", "I", "N", "G"]},
	{"word": "화산", "syllables": ["화", "산"], "tier": 2, "theme": "forest", "en": "Volcano", "en_syllables": ["V", "O", "L", "C", "A", "N", "O"]},
	{"word": "범고래", "syllables": ["범", "고", "래"], "tier": 3, "theme": "ocean", "en": "Orca", "en_syllables": ["O", "R", "C", "A"]},
	{"word": "잠수부", "syllables": ["잠", "수", "부"], "tier": 3, "theme": "ocean", "en": "Diver", "en_syllables": ["D", "I", "V", "E", "R"]},
	{"word": "소용돌이", "syllables": ["소", "용", "돌", "이"], "tier": 3, "theme": "ocean", "en": "Whirlpool", "en_syllables": ["W", "H", "I", "R", "L", "P", "O", "O", "L"]},
	{"word": "구명정", "syllables": ["구", "명", "정"], "tier": 3, "theme": "ocean", "en": "Lifeboat", "en_syllables": ["L", "I", "F", "E", "B", "O", "A", "T"]},
	{"word": "목도리", "syllables": ["목", "도", "리"], "tier": 3, "theme": "all", "en": "Scarf", "en_syllables": ["S", "C", "A", "R", "F"]},
	{"word": "전화기", "syllables": ["전", "화", "기"], "tier": 3, "theme": "all", "en": "Phone", "en_syllables": ["P", "H", "O", "N", "E"]},
	{"word": "주사위", "syllables": ["주", "사", "위"], "tier": 3, "theme": "all", "en": "Dice", "en_syllables": ["D", "I", "C", "E"]},
	{"word": "무당벌레", "syllables": ["무", "당", "벌", "레"], "tier": 3, "theme": "forest", "en": "Ladybug", "en_syllables": ["L", "A", "D", "Y", "B", "U", "G"]},
	{"word": "잠자리", "syllables": ["잠", "자", "리"], "tier": 3, "theme": "forest", "en": "Dragonfly", "en_syllables": ["D", "R", "A", "G", "O", "N", "F", "L", "Y"]},
	{"word": "너구리", "syllables": ["너", "구", "리"], "tier": 3, "theme": "forest", "en": "Raccoon", "en_syllables": ["R", "A", "C", "C", "O", "O", "N"]},
	# ── 추가 30종: 영어 세 글자 단어 위주 (가족·놀이·바다·숲) ──
	{"word": "노", "syllables": ["노"], "tier": 1, "theme": "ocean", "en": "Oar", "en_syllables": ["O", "A", "R"]},
	{"word": "돛", "syllables": ["돛"], "tier": 1, "theme": "ocean", "en": "Sail", "en_syllables": ["S", "A", "I", "L"]},
	{"word": "개", "syllables": ["개"], "tier": 1, "theme": "forest", "en": "Dog", "en_syllables": ["D", "O", "G"]},
	{"word": "껌", "syllables": ["껌"], "tier": 1, "theme": "all", "en": "Gum", "en_syllables": ["G", "U", "M"]},
	{"word": "펜", "syllables": ["펜"], "tier": 1, "theme": "all", "en": "Pen", "en_syllables": ["P", "E", "N"]},
	{"word": "팔", "syllables": ["팔"], "tier": 1, "theme": "all", "en": "Arm", "en_syllables": ["A", "R", "M"]},
	{"word": "왕", "syllables": ["왕"], "tier": 1, "theme": "all", "en": "King", "en_syllables": ["K", "I", "N", "G"]},
	{"word": "뗏목", "syllables": ["뗏", "목"], "tier": 2, "theme": "ocean", "en": "Raft", "en_syllables": ["R", "A", "F", "T"]},
	{"word": "부표", "syllables": ["부", "표"], "tier": 2, "theme": "ocean", "en": "Buoy", "en_syllables": ["B", "U", "O", "Y"]},
	{"word": "어부", "syllables": ["어", "부"], "tier": 2, "theme": "ocean", "en": "Fisherman", "en_syllables": ["F", "I", "S", "H", "E", "R", "M", "A", "N"]},
	{"word": "파이", "syllables": ["파", "이"], "tier": 2, "theme": "all", "en": "Pie", "en_syllables": ["P", "I", "E"]},
	{"word": "부채", "syllables": ["부", "채"], "tier": 2, "theme": "all", "en": "Fan", "en_syllables": ["F", "A", "N"]},
	{"word": "상자", "syllables": ["상", "자"], "tier": 2, "theme": "all", "en": "Box", "en_syllables": ["B", "O", "X"]},
	{"word": "엄마", "syllables": ["엄", "마"], "tier": 2, "theme": "all", "en": "Mom", "en_syllables": ["M", "O", "M"]},
	{"word": "아빠", "syllables": ["아", "빠"], "tier": 2, "theme": "all", "en": "Dad", "en_syllables": ["D", "A", "D"]},
	{"word": "아기", "syllables": ["아", "기"], "tier": 2, "theme": "all", "en": "Baby", "en_syllables": ["B", "A", "B", "Y"]},
	{"word": "암탉", "syllables": ["암", "탉"], "tier": 2, "theme": "forest", "en": "Hen", "en_syllables": ["H", "E", "N"]},
	{"word": "박쥐", "syllables": ["박", "쥐"], "tier": 2, "theme": "forest", "en": "Bat", "en_syllables": ["B", "A", "T"]},
	{"word": "도끼", "syllables": ["도", "끼"], "tier": 2, "theme": "forest", "en": "Axe", "en_syllables": ["A", "X", "E"]},
	{"word": "벌레", "syllables": ["벌", "레"], "tier": 2, "theme": "forest", "en": "Bug", "en_syllables": ["B", "U", "G"]},
	{"word": "호두", "syllables": ["호", "두"], "tier": 2, "theme": "forest", "en": "Walnut", "en_syllables": ["W", "A", "L", "N", "U", "T"]},
	{"word": "썰매", "syllables": ["썰", "매"], "tier": 2, "theme": "forest", "en": "Sled", "en_syllables": ["S", "L", "E", "D"]},
	{"word": "낚싯대", "syllables": ["낚", "싯", "대"], "tier": 3, "theme": "ocean", "en": "Rod", "en_syllables": ["R", "O", "D"]},
	{"word": "물안경", "syllables": ["물", "안", "경"], "tier": 3, "theme": "ocean", "en": "Goggles", "en_syllables": ["G", "O", "G", "G", "L", "E", "S"]},
	{"word": "선글라스", "syllables": ["선", "글", "라", "스"], "tier": 3, "theme": "ocean", "en": "Sunglasses", "en_syllables": ["S", "U", "N", "G", "L", "A", "S", "S", "E", "S"]},
	{"word": "항아리", "syllables": ["항", "아", "리"], "tier": 3, "theme": "all", "en": "Jar", "en_syllables": ["J", "A", "R"]},
	{"word": "장난감", "syllables": ["장", "난", "감"], "tier": 3, "theme": "all", "en": "Toy", "en_syllables": ["T", "O", "Y"]},
	{"word": "제트기", "syllables": ["제", "트", "기"], "tier": 3, "theme": "all", "en": "Jet", "en_syllables": ["J", "E", "T"]},
	{"word": "통나무", "syllables": ["통", "나", "무"], "tier": 3, "theme": "forest", "en": "Log", "en_syllables": ["L", "O", "G"]},
	{"word": "거미줄", "syllables": ["거", "미", "줄"], "tier": 3, "theme": "forest", "en": "Web", "en_syllables": ["W", "E", "B"]},
	# ── 추가 30종: 바다 생물·항구 + 채소·동물 + 집 안 물건 ──
	{"word": "굴", "syllables": ["굴"], "tier": 1, "theme": "ocean", "en": "Oyster", "en_syllables": ["O", "Y", "S", "T", "E", "R"]},
	{"word": "활", "syllables": ["활"], "tier": 1, "theme": "forest", "en": "Bow", "en_syllables": ["B", "O", "W"]},
	{"word": "밤", "syllables": ["밤"], "tier": 1, "theme": "forest", "en": "Chestnut", "en_syllables": ["C", "H", "E", "S", "T", "N", "U", "T"]},
	{"word": "무", "syllables": ["무"], "tier": 1, "theme": "forest", "en": "Radish", "en_syllables": ["R", "A", "D", "I", "S", "H"]},
	{"word": "대구", "syllables": ["대", "구"], "tier": 2, "theme": "ocean", "en": "Cod", "en_syllables": ["C", "O", "D"]},
	{"word": "선원", "syllables": ["선", "원"], "tier": 2, "theme": "ocean", "en": "Sailor", "en_syllables": ["S", "A", "I", "L", "O", "R"]},
	{"word": "항구", "syllables": ["항", "구"], "tier": 2, "theme": "ocean", "en": "Harbor", "en_syllables": ["H", "A", "R", "B", "O", "R"]},
	{"word": "노을", "syllables": ["노", "을"], "tier": 2, "theme": "ocean", "en": "Sunset", "en_syllables": ["S", "U", "N", "S", "E", "T"]},
	{"word": "가지", "syllables": ["가", "지"], "tier": 2, "theme": "forest", "en": "Eggplant", "en_syllables": ["E", "G", "G", "P", "L", "A", "N", "T"]},
	{"word": "양파", "syllables": ["양", "파"], "tier": 2, "theme": "forest", "en": "Onion", "en_syllables": ["O", "N", "I", "O", "N"]},
	{"word": "체리", "syllables": ["체", "리"], "tier": 2, "theme": "forest", "en": "Cherry", "en_syllables": ["C", "H", "E", "R", "R", "Y"]},
	{"word": "염소", "syllables": ["염", "소"], "tier": 2, "theme": "forest", "en": "Goat", "en_syllables": ["G", "O", "A", "T"]},
	{"word": "요정", "syllables": ["요", "정"], "tier": 2, "theme": "forest", "en": "Elf", "en_syllables": ["E", "L", "F"]},
	{"word": "거울", "syllables": ["거", "울"], "tier": 2, "theme": "all", "en": "Mirror", "en_syllables": ["M", "I", "R", "R", "O", "R"]},
	{"word": "포크", "syllables": ["포", "크"], "tier": 2, "theme": "all", "en": "Fork", "en_syllables": ["F", "O", "R", "K"]},
	{"word": "소파", "syllables": ["소", "파"], "tier": 2, "theme": "all", "en": "Sofa", "en_syllables": ["S", "O", "F", "A"]},
	{"word": "선물", "syllables": ["선", "물"], "tier": 2, "theme": "all", "en": "Gift", "en_syllables": ["G", "I", "F", "T"]},
	{"word": "왕관", "syllables": ["왕", "관"], "tier": 2, "theme": "all", "en": "Crown", "en_syllables": ["C", "R", "O", "W", "N"]},
	{"word": "인형", "syllables": ["인", "형"], "tier": 2, "theme": "all", "en": "Doll", "en_syllables": ["D", "O", "L", "L"]},
	{"word": "기타", "syllables": ["기", "타"], "tier": 2, "theme": "all", "en": "Guitar", "en_syllables": ["G", "U", "I", "T", "A", "R"]},
	{"word": "베개", "syllables": ["베", "개"], "tier": 2, "theme": "all", "en": "Pillow", "en_syllables": ["P", "I", "L", "L", "O", "W"]},
	{"word": "청새치", "syllables": ["청", "새", "치"], "tier": 3, "theme": "ocean", "en": "Marlin", "en_syllables": ["M", "A", "R", "L", "I", "N"]},
	{"word": "개복치", "syllables": ["개", "복", "치"], "tier": 3, "theme": "ocean", "en": "Sunfish", "en_syllables": ["S", "U", "N", "F", "I", "S", "H"]},
	{"word": "두더지", "syllables": ["두", "더", "지"], "tier": 3, "theme": "forest", "en": "Mole", "en_syllables": ["M", "O", "L", "E"]},
	{"word": "고릴라", "syllables": ["고", "릴", "라"], "tier": 3, "theme": "forest", "en": "Gorilla", "en_syllables": ["G", "O", "R", "I", "L", "L", "A"]},
	{"word": "코뿔소", "syllables": ["코", "뿔", "소"], "tier": 3, "theme": "forest", "en": "Rhino", "en_syllables": ["R", "H", "I", "N", "O"]},
	{"word": "오두막", "syllables": ["오", "두", "막"], "tier": 3, "theme": "forest", "en": "Hut", "en_syllables": ["H", "U", "T"]},
	{"word": "숟가락", "syllables": ["숟", "가", "락"], "tier": 3, "theme": "all", "en": "Spoon", "en_syllables": ["S", "P", "O", "O", "N"]},
	{"word": "지우개", "syllables": ["지", "우", "개"], "tier": 3, "theme": "all", "en": "Eraser", "en_syllables": ["E", "R", "A", "S", "E", "R"]},
	{"word": "목걸이", "syllables": ["목", "걸", "이"], "tier": 3, "theme": "all", "en": "Necklace", "en_syllables": ["N", "E", "C", "K", "L", "A", "C", "E"]},
	# ── 추가 30종: 바다 + 부엌·집 + 숲 (영어 세 글자 단어 보강) ──
	{"word": "햄", "syllables": ["햄"], "tier": 1, "theme": "all", "en": "Ham", "en_syllables": ["H", "A", "M"]},
	{"word": "차", "syllables": ["차"], "tier": 1, "theme": "all", "en": "Tea", "en_syllables": ["T", "E", "A"]},
	{"word": "초", "syllables": ["초"], "tier": 1, "theme": "all", "en": "Candle", "en_syllables": ["C", "A", "N", "D", "L", "E"]},
	{"word": "국", "syllables": ["국"], "tier": 1, "theme": "all", "en": "Soup", "en_syllables": ["S", "O", "U", "P"]},
	{"word": "뼈", "syllables": ["뼈"], "tier": 1, "theme": "all", "en": "Bone", "en_syllables": ["B", "O", "N", "E"]},
	{"word": "성", "syllables": ["성"], "tier": 1, "theme": "all", "en": "Castle", "en_syllables": ["C", "A", "S", "T", "L", "E"]},
	{"word": "톱", "syllables": ["톱"], "tier": 1, "theme": "forest", "en": "Saw", "en_syllables": ["S", "A", "W"]},
	{"word": "솜", "syllables": ["솜"], "tier": 1, "theme": "forest", "en": "Cotton", "en_syllables": ["C", "O", "T", "T", "O", "N"]},
	{"word": "연어", "syllables": ["연", "어"], "tier": 2, "theme": "ocean", "en": "Salmon", "en_syllables": ["S", "A", "L", "M", "O", "N"]},
	{"word": "카약", "syllables": ["카", "약"], "tier": 2, "theme": "ocean", "en": "Kayak", "en_syllables": ["K", "A", "Y", "A", "K"]},
	{"word": "바위", "syllables": ["바", "위"], "tier": 2, "theme": "ocean", "en": "Rock", "en_syllables": ["R", "O", "C", "K"]},
	{"word": "태풍", "syllables": ["태", "풍"], "tier": 2, "theme": "ocean", "en": "Typhoon", "en_syllables": ["T", "Y", "P", "H", "O", "O", "N"]},
	{"word": "작살", "syllables": ["작", "살"], "tier": 2, "theme": "ocean", "en": "Harpoon", "en_syllables": ["H", "A", "R", "P", "O", "O", "N"]},
	{"word": "보석", "syllables": ["보", "석"], "tier": 2, "theme": "all", "en": "Gem", "en_syllables": ["G", "E", "M"]},
	{"word": "욕조", "syllables": ["욕", "조"], "tier": 2, "theme": "all", "en": "Tub", "en_syllables": ["T", "U", "B"]},
	{"word": "만두", "syllables": ["만", "두"], "tier": 2, "theme": "all", "en": "Dumpling", "en_syllables": ["D", "U", "M", "P", "L", "I", "N", "G"]},
	{"word": "주스", "syllables": ["주", "스"], "tier": 2, "theme": "all", "en": "Juice", "en_syllables": ["J", "U", "I", "C", "E"]},
	{"word": "오이", "syllables": ["오", "이"], "tier": 2, "theme": "forest", "en": "Cucumber", "en_syllables": ["C", "U", "C", "U", "M", "B", "E", "R"]},
	{"word": "키위", "syllables": ["키", "위"], "tier": 2, "theme": "forest", "en": "Kiwi", "en_syllables": ["K", "I", "W", "I"]},
	{"word": "야크", "syllables": ["야", "크"], "tier": 2, "theme": "forest", "en": "Yak", "en_syllables": ["Y", "A", "K"]},
	{"word": "우물", "syllables": ["우", "물"], "tier": 2, "theme": "forest", "en": "Well", "en_syllables": ["W", "E", "L", "L"]},
	{"word": "펠리컨", "syllables": ["펠", "리", "컨"], "tier": 3, "theme": "ocean", "en": "Pelican", "en_syllables": ["P", "E", "L", "I", "C", "A", "N"]},
	{"word": "여객선", "syllables": ["여", "객", "선"], "tier": 3, "theme": "ocean", "en": "Ferry", "en_syllables": ["F", "E", "R", "R", "Y"]},
	{"word": "서핑보드", "syllables": ["서", "핑", "보", "드"], "tier": 3, "theme": "ocean", "en": "Surfboard", "en_syllables": ["S", "U", "R", "F", "B", "O", "A", "R", "D"]},
	{"word": "잠망경", "syllables": ["잠", "망", "경"], "tier": 3, "theme": "ocean", "en": "Periscope", "en_syllables": ["P", "E", "R", "I", "S", "C", "O", "P", "E"]},
	{"word": "대걸레", "syllables": ["대", "걸", "레"], "tier": 3, "theme": "all", "en": "Mop", "en_syllables": ["M", "O", "P"]},
	{"word": "프라이팬", "syllables": ["프", "라", "이", "팬"], "tier": 3, "theme": "all", "en": "Pan", "en_syllables": ["P", "A", "N"]},
	{"word": "머그컵", "syllables": ["머", "그", "컵"], "tier": 3, "theme": "all", "en": "Mug", "en_syllables": ["M", "U", "G"]},
	{"word": "무화과", "syllables": ["무", "화", "과"], "tier": 3, "theme": "forest", "en": "Fig", "en_syllables": ["F", "I", "G"]},
	{"word": "반딧불이", "syllables": ["반", "딧", "불", "이"], "tier": 3, "theme": "forest", "en": "Firefly", "en_syllables": ["F", "I", "R", "E", "F", "L", "Y"]},
]


## 출현 테마: 바다 탐험은 "ocean"+"all", 숲 탐험(예정)은 "forest"+"all" 단어만 나온다.
const THEME_NAMES := {"": "전체", "ocean": "바다", "forest": "숲"}
const TIER_NAMES := {1: "1단계 · 한 글자", 2: "2단계 · 두 글자", 3: "3단계 · 세 글자·받침"}
## 도감 카드 아이콘: 그 단어를 나타내는 생물 도트가 있으면 그것, 없으면 바다 방울("bubble")
const ICONS := {"해파리": "jelly", "조개": "clam", "바지락": "clam"}


static func icon_for(word: String) -> String:
	return ICONS.get(word, "bubble")


## 영어 단어 표기 (항목의 "en"). 등록이 없으면 빈 문자열.
static func english_for(word: String) -> String:
	return str(get_word(word).get("en", ""))


## 학습 언어(lang)로 조립할 글자 배열: "ko" = 음절, "en" = 대문자 알파벳 (en_syllables)
static func letters_for(entry: Dictionary, lang: String) -> Array:
	if lang == "en" and entry.has("en_syllables"):
		return entry.en_syllables
	return entry.syllables


## 학습 단계: 한글은 항목의 tier(음절 수), 영어는 철자 수 (3자 이하 1 / 4~5자 2 / 6자 이상 3)
static func tier_of(entry: Dictionary, lang: String = "ko") -> int:
	if lang == "en" and entry.has("en_syllables"):
		var n: int = (entry.en_syllables as Array).size()
		return 1 if n <= 3 else (2 if n <= 5 else 3)
	return int(entry.tier)


## 단어 문자열로 항목을 찾는다. 없으면 빈 Dictionary.
static func get_word(word: String) -> Dictionary:
	for w in WORDS:
		if w.word == word:
			return w
	return {}


## tier(1~3) 단어들. tier 가 0 이면 전체. theme 이 있으면 그 테마 + "all" 단어만 (빈 문자열 = 전체).
## lang 이 "en" 이면 영어 철자 수로 단계를 나눈다 (tier_of).
static func get_words(tier: int = 0, theme: String = "", lang: String = "ko") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for w in WORDS:
		if (tier == 0 or tier_of(w, lang) == tier) and matches_theme(w, theme):
			out.append(w)
	return out


## 출제용 단어 목록: get_words 와 같지만 MIN_SPAWN_POOL 보다 적으면 (영어 바다 1단계 = SEA 하나뿐)
## 바로 윗단계에서 글자 수가 가장 적은 단어들을 더해 같은 단어만 반복되지 않게 한다.
static func get_spawn_words(tier: int, theme: String, lang: String = "ko") -> Array[Dictionary]:
	var out := get_words(tier, theme, lang)
	if tier <= 0 or out.size() >= MIN_SPAWN_POOL:
		return out
	var next := get_words(tier + 1, theme, lang)
	var shortest := 99
	for w in next:
		shortest = mini(shortest, letters_for(w, lang).size())
	for w in next:
		if letters_for(w, lang).size() == shortest:
			out.append(w)
	return out


## 단어 항목이 theme 에 나올 수 있는가. theme 이 빈 문자열이면 항상 true, "all" 단어는 어느 테마에나 나온다.
static func matches_theme(entry: Dictionary, theme: String) -> bool:
	return theme == "" or entry.get("theme", "all") in [theme, "all"]


## 목표 단어 1개를 뽑아 한 판 데이터를 만든다. word 를 주면 그 단어, 아니면 tier 안에서 무작위.
## 반환: {word, syllables, tier, choices: [{syllable: String, correct: bool}, ...] (섞인 순서)}
static func pick_round(tier: int = 0, word: String = "") -> Dictionary:
	var entry := get_word(word) if word != "" else {}
	if entry.is_empty():
		var pool := get_words(tier)
		if pool.is_empty():
			return {}
		entry = pool.pick_random()
	return make_round(entry)


## 단어 항목 → 정답 음절 + (ROUND_SIZE - 정답 수)개의 방해 음절을 섞은 한 판 데이터.
static func make_round(entry: Dictionary) -> Dictionary:
	var choices: Array[Dictionary] = []
	var syllables: Array = entry.syllables
	for s in syllables:
		choices.append({"syllable": s, "correct": true})
	var need := maxi(0, ROUND_SIZE - syllables.size())
	var distractors: Array = entry.get("distractors", []).duplicate()
	if distractors.size() < need:                  # 방해 음절이 없는 항목은 자모 변형으로 채운다
		for s in syllables:
			distractors.append_array(generate_similar_distractors(s, "ko", 2, syllables + distractors))
	distractors.shuffle()
	for i in mini(need, distractors.size()):
		choices.append({"syllable": distractors[i], "correct": false})
	choices.shuffle()
	return {"word": entry.word, "syllables": syllables.duplicate(), "tier": entry.tier, "choices": choices}


# ───────────────────────── 자모 분해 기반 유사 글자 ─────────────────────────

const HANGUL_BASE := 0xAC00
const HANGUL_LAST := 0xD7A3
## 기본 모음 ㅏㅓㅗㅜㅡㅣ 의 중성 번호 (ㅑㅕㅛㅠ 는 유아에게 낯선 글자가 많아 뺐다)
const BASE_VOWELS := [0, 4, 8, 13, 18, 20]
## 획이 비슷해 헷갈리기 쉬운 모음 짝 (먼저 고른다). ㅑㅕㅛㅠ 가 든 정답 글자는 가까운 기본 모음으로.
const VOWEL_NEAR := {0: [4], 2: [0], 4: [0], 6: [4], 8: [13], 12: [8],
		13: [8, 4], 17: [13], 18: [20, 13], 20: [18, 0]}
## 기본 초성 ㄱㄴㄷㅁㅂㅅㅇㅈㅊㅍㅎ 의 초성 번호
const BASE_ONSETS := [0, 2, 3, 6, 7, 9, 11, 12, 14, 17, 18]
## 모양·소리가 비슷한 영어 대문자
const EN_SIMILAR := {"A": ["E", "O"], "B": ["P", "D", "R"], "C": ["G", "O"], "D": ["B", "P", "O"],
		"E": ["F", "A"], "F": ["E", "P"], "G": ["C", "Q"], "H": ["N", "K"], "I": ["L", "T"],
		"J": ["G", "I"], "K": ["X", "H"], "L": ["I", "T"], "M": ["N", "W"], "N": ["M", "H"],
		"O": ["Q", "C", "U"], "P": ["B", "R"], "Q": ["O", "G"], "R": ["P", "B"], "S": ["Z", "C"],
		"T": ["I", "L"], "U": ["V", "O"], "V": ["U", "W"], "W": ["M", "V"], "X": ["K", "Y"],
		"Y": ["V", "X"], "Z": ["S", "N"]}


## syllable 과 모양이 닮은 오답 글자 count 개. exclude(목표 단어 글자들)와 겹치는 것은 뺀다.
## 한글 mode: "vowel"(같은 초성·종성 + 다른 기본 모음) / "onset"(다른 기본 초성 + 같은 중성·종성) / "mixed"(번갈아)
static func generate_similar_distractors(syllable: String, lang: String, count: int,
		exclude: Array = [], mode: String = "mixed") -> Array[String]:
	var out: Array[String] = []
	if syllable.is_empty() or count <= 0:
		return out
	var pools: Array = []          # 후보 목록들 (mixed 면 번갈아 꺼낸다)
	if lang == "en":
		var ch := syllable.to_upper().left(1)
		var near: Array = EN_SIMILAR.get(ch, []).duplicate()
		var rest: Array = []
		for k in EN_SIMILAR.keys():
			if k != ch and not near.has(k):
				rest.append(k)
		rest.shuffle()
		pools.append(near + rest)          # 미등록·부족분은 랜덤 알파벳
	else:
		var code := syllable.unicode_at(0)
		if code < HANGUL_BASE or code > HANGUL_LAST:
			return out
		var off := code - HANGUL_BASE
		var cho := floori(off / 588.0)
		var jung := floori((off % 588) / 28.0)
		var jong := off % 28
		if mode != "onset":
			var near_v: Array = VOWEL_NEAR.get(jung, []).duplicate()
			var other_v: Array = BASE_VOWELS.filter(func(v: int) -> bool: return v != jung and not near_v.has(v))
			other_v.shuffle()
			pools.append((near_v + other_v).map(func(v: int) -> String:
				return String.chr(HANGUL_BASE + cho * 588 + v * 28 + jong)))
		if mode != "vowel":
			var other_c: Array = BASE_ONSETS.filter(func(c: int) -> bool: return c != cho)
			other_c.shuffle()
			pools.append(other_c.map(func(c: int) -> String:
				return String.chr(HANGUL_BASE + c * 588 + jung * 28 + jong)))
	var k := 0
	while out.size() < count and pools.any(func(p: Array) -> bool: return not p.is_empty()):
		var pool: Array = pools[k % pools.size()]
		k += 1
		if pool.is_empty():
			continue
		var s: String = pool.pop_front()
		if s != syllable and not exclude.has(s) and not out.has(s):
			out.append(s)
	return out


## 받침이 있는 한글 글자인가 (조사 고르기: 이에요/예요, 을/를)
static func has_final(syllable: String) -> bool:
	if syllable.is_empty():
		return false
	var code := syllable.unicode_at(syllable.length() - 1)
	return code >= HANGUL_BASE and code <= HANGUL_LAST and (code - HANGUL_BASE) % 28 != 0
