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
	# ── 추가 197종 (전체 500): 그림은 sticker_icon_specs.gd ──
	{"word": "칼", "syllables": ["칼"], "tier": 1, "theme": "all", "en": "Knife", "en_syllables": ["K", "N", "I", "F", "E"]},
	{"word": "밀", "syllables": ["밀"], "tier": 1, "theme": "forest", "en": "Wheat", "en_syllables": ["W", "H", "E", "A", "T"]},
	{"word": "벽", "syllables": ["벽"], "tier": 1, "theme": "all", "en": "Wall", "en_syllables": ["W", "A", "L", "L"]},
	{"word": "길", "syllables": ["길"], "tier": 1, "theme": "forest", "en": "Road", "en_syllables": ["R", "O", "A", "D"]},
	{"word": "못", "syllables": ["못"], "tier": 1, "theme": "all", "en": "Nail", "en_syllables": ["N", "A", "I", "L"]},
	{"word": "실", "syllables": ["실"], "tier": 1, "theme": "all", "en": "Thread", "en_syllables": ["T", "H", "R", "E", "A", "D"]},
	{"word": "줄", "syllables": ["줄"], "tier": 1, "theme": "ocean", "en": "Rope", "en_syllables": ["R", "O", "P", "E"]},
	{"word": "캔", "syllables": ["캔"], "tier": 1, "theme": "all", "en": "Can", "en_syllables": ["C", "A", "N"]},
	{"word": "핀", "syllables": ["핀"], "tier": 1, "theme": "all", "en": "Pin", "en_syllables": ["P", "I", "N"]},
	{"word": "옷", "syllables": ["옷"], "tier": 1, "theme": "all", "en": "Clothes", "en_syllables": ["C", "L", "O", "T", "H", "E", "S"]},
	{"word": "약", "syllables": ["약"], "tier": 1, "theme": "all", "en": "Medicine", "en_syllables": ["M", "E", "D", "I", "C", "I", "N", "E"]},
	{"word": "돈", "syllables": ["돈"], "tier": 1, "theme": "all", "en": "Money", "en_syllables": ["M", "O", "N", "E", "Y"]},
	{"word": "감", "syllables": ["감"], "tier": 1, "theme": "forest", "en": "Persimmon", "en_syllables": ["P", "E", "R", "S", "I", "M", "M", "O", "N"]},
	{"word": "숲", "syllables": ["숲"], "tier": 1, "theme": "forest", "en": "Forest", "en_syllables": ["F", "O", "R", "E", "S", "T"]},
	{"word": "강", "syllables": ["강"], "tier": 1, "theme": "forest", "en": "River", "en_syllables": ["R", "I", "V", "E", "R"]},
	{"word": "풀", "syllables": ["풀"], "tier": 1, "theme": "forest", "en": "Grass", "en_syllables": ["G", "R", "A", "S", "S"]},
	{"word": "씨", "syllables": ["씨"], "tier": 1, "theme": "forest", "en": "Seed", "en_syllables": ["S", "E", "E", "D"]},
	{"word": "이", "syllables": ["이"], "tier": 1, "theme": "all", "en": "Tooth", "en_syllables": ["T", "O", "O", "T", "H"]},
	{"word": "혀", "syllables": ["혀"], "tier": 1, "theme": "all", "en": "Tongue", "en_syllables": ["T", "O", "N", "G", "U", "E"]},
	{"word": "파", "syllables": ["파"], "tier": 1, "theme": "forest", "en": "Leek", "en_syllables": ["L", "E", "E", "K"]},
	{"word": "학", "syllables": ["학"], "tier": 1, "theme": "forest", "en": "Crane", "en_syllables": ["C", "R", "A", "N", "E"]},
	{"word": "자", "syllables": ["자"], "tier": 1, "theme": "all", "en": "Ruler", "en_syllables": ["R", "U", "L", "E", "R"]},
	{"word": "뿔", "syllables": ["뿔"], "tier": 1, "theme": "forest", "en": "Horn", "en_syllables": ["H", "O", "R", "N"]},
	{"word": "솥", "syllables": ["솥"], "tier": 1, "theme": "all", "en": "Cauldron", "en_syllables": ["C", "A", "U", "L", "D", "R", "O", "N"]},
	{"word": "댐", "syllables": ["댐"], "tier": 1, "theme": "ocean", "en": "Dam", "en_syllables": ["D", "A", "M"]},
	{"word": "금화", "syllables": ["금", "화"], "tier": 2, "theme": "ocean", "en": "Coin", "en_syllables": ["C", "O", "I", "N"]},
	{"word": "깃발", "syllables": ["깃", "발"], "tier": 2, "theme": "ocean", "en": "Flag", "en_syllables": ["F", "L", "A", "G"]},
	{"word": "미역", "syllables": ["미", "역"], "tier": 2, "theme": "ocean", "en": "Kelp", "en_syllables": ["K", "E", "L", "P"]},
	{"word": "어항", "syllables": ["어", "항"], "tier": 2, "theme": "ocean", "en": "Fishbowl", "en_syllables": ["F", "I", "S", "H", "B", "O", "W", "L"]},
	{"word": "양동이", "syllables": ["양", "동", "이"], "tier": 3, "theme": "ocean", "en": "Bucket", "en_syllables": ["B", "U", "C", "K", "E", "T"]},
	{"word": "흰동가리", "syllables": ["흰", "동", "가", "리"], "tier": 3, "theme": "ocean", "en": "Clownfish", "en_syllables": ["C", "L", "O", "W", "N", "F", "I", "S", "H"]},
	{"word": "아귀", "syllables": ["아", "귀"], "tier": 2, "theme": "ocean", "en": "Anglerfish", "en_syllables": ["A", "N", "G", "L", "E", "R", "F", "I", "S", "H"]},
	{"word": "곰치", "syllables": ["곰", "치"], "tier": 2, "theme": "ocean", "en": "Moray", "en_syllables": ["M", "O", "R", "A", "Y"]},
	{"word": "가자미", "syllables": ["가", "자", "미"], "tier": 3, "theme": "ocean", "en": "Flounder", "en_syllables": ["F", "L", "O", "U", "N", "D", "E", "R"]},
	{"word": "이글루", "syllables": ["이", "글", "루"], "tier": 3, "theme": "ocean", "en": "Igloo", "en_syllables": ["I", "G", "L", "O", "O"]},
	{"word": "전복", "syllables": ["전", "복"], "tier": 2, "theme": "ocean", "en": "Abalone", "en_syllables": ["A", "B", "A", "L", "O", "N", "E"]},
	{"word": "장화", "syllables": ["장", "화"], "tier": 2, "theme": "ocean", "en": "Boots", "en_syllables": ["B", "O", "O", "T", "S"]},
	{"word": "우비", "syllables": ["우", "비"], "tier": 2, "theme": "ocean", "en": "Raincoat", "en_syllables": ["R", "A", "I", "N", "C", "O", "A", "T"]},
	{"word": "호스", "syllables": ["호", "스"], "tier": 2, "theme": "ocean", "en": "Hose", "en_syllables": ["H", "O", "S", "E"]},
	{"word": "부두", "syllables": ["부", "두"], "tier": 2, "theme": "ocean", "en": "Pier", "en_syllables": ["P", "I", "E", "R"]},
	{"word": "말미잘", "syllables": ["말", "미", "잘"], "tier": 3, "theme": "ocean", "en": "Anemone", "en_syllables": ["A", "N", "E", "M", "O", "N", "E"]},
	{"word": "크릴", "syllables": ["크", "릴"], "tier": 2, "theme": "ocean", "en": "Krill", "en_syllables": ["K", "R", "I", "L", "L"]},
	{"word": "사다리", "syllables": ["사", "다", "리"], "tier": 3, "theme": "ocean", "en": "Ladder", "en_syllables": ["L", "A", "D", "D", "E", "R"]},
	{"word": "빨대", "syllables": ["빨", "대"], "tier": 2, "theme": "ocean", "en": "Straw", "en_syllables": ["S", "T", "R", "A", "W"]},
	{"word": "스노클", "syllables": ["스", "노", "클"], "tier": 3, "theme": "ocean", "en": "Snorkel", "en_syllables": ["S", "N", "O", "R", "K", "E", "L"]},
	{"word": "파라솔", "syllables": ["파", "라", "솔"], "tier": 3, "theme": "ocean", "en": "Parasol", "en_syllables": ["P", "A", "R", "A", "S", "O", "L"]},
	{"word": "슬리퍼", "syllables": ["슬", "리", "퍼"], "tier": 3, "theme": "ocean", "en": "Slippers", "en_syllables": ["S", "L", "I", "P", "P", "E", "R", "S"]},
	{"word": "야자수", "syllables": ["야", "자", "수"], "tier": 3, "theme": "ocean", "en": "Palm", "en_syllables": ["P", "A", "L", "M"]},
	{"word": "코코넛", "syllables": ["코", "코", "넛"], "tier": 3, "theme": "ocean", "en": "Coconut", "en_syllables": ["C", "O", "C", "O", "N", "U", "T"]},
	{"word": "앵무새", "syllables": ["앵", "무", "새"], "tier": 3, "theme": "ocean", "en": "Parrot", "en_syllables": ["P", "A", "R", "R", "O", "T"]},
	{"word": "홍학", "syllables": ["홍", "학"], "tier": 2, "theme": "ocean", "en": "Flamingo", "en_syllables": ["F", "L", "A", "M", "I", "N", "G", "O"]},
	{"word": "백조", "syllables": ["백", "조"], "tier": 2, "theme": "ocean", "en": "Swan", "en_syllables": ["S", "W", "A", "N"]},
	{"word": "연꽃", "syllables": ["연", "꽃"], "tier": 2, "theme": "ocean", "en": "Lotus", "en_syllables": ["L", "O", "T", "U", "S"]},
	{"word": "폭포", "syllables": ["폭", "포"], "tier": 2, "theme": "forest", "en": "Waterfall", "en_syllables": ["W", "A", "T", "E", "R", "F", "A", "L", "L"]},
	{"word": "고추", "syllables": ["고", "추"], "tier": 2, "theme": "forest", "en": "Pepper", "en_syllables": ["P", "E", "P", "P", "E", "R"]},
	{"word": "마늘", "syllables": ["마", "늘"], "tier": 2, "theme": "forest", "en": "Garlic", "en_syllables": ["G", "A", "R", "L", "I", "C"]},
	{"word": "배추", "syllables": ["배", "추"], "tier": 2, "theme": "forest", "en": "Cabbage", "en_syllables": ["C", "A", "B", "B", "A", "G", "E"]},
	{"word": "완두콩", "syllables": ["완", "두", "콩"], "tier": 3, "theme": "forest", "en": "Pea", "en_syllables": ["P", "E", "A"]},
	{"word": "고구마", "syllables": ["고", "구", "마"], "tier": 3, "theme": "forest", "en": "Yam", "en_syllables": ["Y", "A", "M"]},
	{"word": "자두", "syllables": ["자", "두"], "tier": 2, "theme": "forest", "en": "Plum", "en_syllables": ["P", "L", "U", "M"]},
	{"word": "살구", "syllables": ["살", "구"], "tier": 2, "theme": "forest", "en": "Apricot", "en_syllables": ["A", "P", "R", "I", "C", "O", "T"]},
	{"word": "블루베리", "syllables": ["블", "루", "베", "리"], "tier": 3, "theme": "forest", "en": "Blueberry", "en_syllables": ["B", "L", "U", "E", "B", "E", "R", "R", "Y"]},
	{"word": "아보카도", "syllables": ["아", "보", "카", "도"], "tier": 3, "theme": "forest", "en": "Avocado", "en_syllables": ["A", "V", "O", "C", "A", "D", "O"]},
	{"word": "브로콜리", "syllables": ["브", "로", "콜", "리"], "tier": 3, "theme": "forest", "en": "Broccoli", "en_syllables": ["B", "R", "O", "C", "C", "O", "L", "I"]},
	{"word": "튤립", "syllables": ["튤", "립"], "tier": 2, "theme": "forest", "en": "Tulip", "en_syllables": ["T", "U", "L", "I", "P"]},
	{"word": "민들레", "syllables": ["민", "들", "레"], "tier": 3, "theme": "forest", "en": "Dandelion", "en_syllables": ["D", "A", "N", "D", "E", "L", "I", "O", "N"]},
	{"word": "대나무", "syllables": ["대", "나", "무"], "tier": 3, "theme": "forest", "en": "Bamboo", "en_syllables": ["B", "A", "M", "B", "O", "O"]},
	{"word": "단풍잎", "syllables": ["단", "풍", "잎"], "tier": 3, "theme": "forest", "en": "Maple", "en_syllables": ["M", "A", "P", "L", "E"]},
	{"word": "솔방울", "syllables": ["솔", "방", "울"], "tier": 3, "theme": "forest", "en": "Pinecone", "en_syllables": ["P", "I", "N", "E", "C", "O", "N", "E"]},
	{"word": "그루터기", "syllables": ["그", "루", "터", "기"], "tier": 3, "theme": "forest", "en": "Stump", "en_syllables": ["S", "T", "U", "M", "P"]},
	{"word": "새싹", "syllables": ["새", "싹"], "tier": 2, "theme": "forest", "en": "Sprout", "en_syllables": ["S", "P", "R", "O", "U", "T"]},
	{"word": "둥지", "syllables": ["둥", "지"], "tier": 2, "theme": "forest", "en": "Nest", "en_syllables": ["N", "E", "S", "T"]},
	{"word": "벌집", "syllables": ["벌", "집"], "tier": 2, "theme": "forest", "en": "Beehive", "en_syllables": ["B", "E", "E", "H", "I", "V", "E"]},
	{"word": "동굴", "syllables": ["동", "굴"], "tier": 2, "theme": "forest", "en": "Cave", "en_syllables": ["C", "A", "V", "E"]},
	{"word": "사막", "syllables": ["사", "막"], "tier": 2, "theme": "forest", "en": "Desert", "en_syllables": ["D", "E", "S", "E", "R", "T"]},
	{"word": "까치", "syllables": ["까", "치"], "tier": 2, "theme": "forest", "en": "Magpie", "en_syllables": ["M", "A", "G", "P", "I", "E"]},
	{"word": "공작", "syllables": ["공", "작"], "tier": 2, "theme": "forest", "en": "Peacock", "en_syllables": ["P", "E", "A", "C", "O", "C", "K"]},
	{"word": "까마귀", "syllables": ["까", "마", "귀"], "tier": 3, "theme": "forest", "en": "Crow", "en_syllables": ["C", "R", "O", "W"]},
	{"word": "비둘기", "syllables": ["비", "둘", "기"], "tier": 3, "theme": "forest", "en": "Dove", "en_syllables": ["D", "O", "V", "E"]},
	{"word": "병아리", "syllables": ["병", "아", "리"], "tier": 3, "theme": "forest", "en": "Chick", "en_syllables": ["C", "H", "I", "C", "K"]},
	{"word": "칠면조", "syllables": ["칠", "면", "조"], "tier": 3, "theme": "forest", "en": "Turkey", "en_syllables": ["T", "U", "R", "K", "E", "Y"]},
	{"word": "당나귀", "syllables": ["당", "나", "귀"], "tier": 3, "theme": "forest", "en": "Donkey", "en_syllables": ["D", "O", "N", "K", "E", "Y"]},
	{"word": "햄스터", "syllables": ["햄", "스", "터"], "tier": 3, "theme": "forest", "en": "Hamster", "en_syllables": ["H", "A", "M", "S", "T", "E", "R"]},
	{"word": "알파카", "syllables": ["알", "파", "카"], "tier": 3, "theme": "forest", "en": "Alpaca", "en_syllables": ["A", "L", "P", "A", "C", "A"]},
	{"word": "표범", "syllables": ["표", "범"], "tier": 2, "theme": "forest", "en": "Leopard", "en_syllables": ["L", "E", "O", "P", "A", "R", "D"]},
	{"word": "나무늘보", "syllables": ["나", "무", "늘", "보"], "tier": 3, "theme": "forest", "en": "Sloth", "en_syllables": ["S", "L", "O", "T", "H"]},
	{"word": "스컹크", "syllables": ["스", "컹", "크"], "tier": 3, "theme": "forest", "en": "Skunk", "en_syllables": ["S", "K", "U", "N", "K"]},
	{"word": "비버", "syllables": ["비", "버"], "tier": 2, "theme": "forest", "en": "Beaver", "en_syllables": ["B", "E", "A", "V", "E", "R"]},
	{"word": "지렁이", "syllables": ["지", "렁", "이"], "tier": 3, "theme": "forest", "en": "Worm", "en_syllables": ["W", "O", "R", "M"]},
	{"word": "사마귀", "syllables": ["사", "마", "귀"], "tier": 3, "theme": "forest", "en": "Mantis", "en_syllables": ["M", "A", "N", "T", "I", "S"]},
	{"word": "전갈", "syllables": ["전", "갈"], "tier": 2, "theme": "forest", "en": "Scorpion", "en_syllables": ["S", "C", "O", "R", "P", "I", "O", "N"]},
	{"word": "도마뱀", "syllables": ["도", "마", "뱀"], "tier": 3, "theme": "forest", "en": "Lizard", "en_syllables": ["L", "I", "Z", "A", "R", "D"]},
	{"word": "카멜레온", "syllables": ["카", "멜", "레", "온"], "tier": 3, "theme": "forest", "en": "Chameleon", "en_syllables": ["C", "H", "A", "M", "E", "L", "E", "O", "N"]},
	{"word": "소방차", "syllables": ["소", "방", "차"], "tier": 3, "theme": "forest", "en": "Firetruck", "en_syllables": ["F", "I", "R", "E", "T", "R", "U", "C", "K"]},
	{"word": "스쿠터", "syllables": ["스", "쿠", "터"], "tier": 3, "theme": "forest", "en": "Scooter", "en_syllables": ["S", "C", "O", "O", "T", "E", "R"]},
	{"word": "스키", "syllables": ["스", "키"], "tier": 2, "theme": "forest", "en": "Ski", "en_syllables": ["S", "K", "I"]},
	{"word": "그네", "syllables": ["그", "네"], "tier": 2, "theme": "forest", "en": "Swing", "en_syllables": ["S", "W", "I", "N", "G"]},
	{"word": "미끄럼틀", "syllables": ["미", "끄", "럼", "틀"], "tier": 3, "theme": "forest", "en": "Slide", "en_syllables": ["S", "L", "I", "D", "E"]},
	{"word": "시소", "syllables": ["시", "소"], "tier": 2, "theme": "forest", "en": "Seesaw", "en_syllables": ["S", "E", "E", "S", "A", "W"]},
	{"word": "풍차", "syllables": ["풍", "차"], "tier": 2, "theme": "forest", "en": "Windmill", "en_syllables": ["W", "I", "N", "D", "M", "I", "L", "L"]},
	{"word": "피라미드", "syllables": ["피", "라", "미", "드"], "tier": 3, "theme": "forest", "en": "Pyramid", "en_syllables": ["P", "Y", "R", "A", "M", "I", "D"]},
	{"word": "수레", "syllables": ["수", "레"], "tier": 2, "theme": "forest", "en": "Cart", "en_syllables": ["C", "A", "R", "T"]},
	{"word": "땅콩", "syllables": ["땅", "콩"], "tier": 2, "theme": "forest", "en": "Peanut", "en_syllables": ["P", "E", "A", "N", "U", "T"]},
	{"word": "화분", "syllables": ["화", "분"], "tier": 2, "theme": "forest", "en": "Flowerpot", "en_syllables": ["F", "L", "O", "W", "E", "R", "P", "O", "T"]},
	{"word": "빗자루", "syllables": ["빗", "자", "루"], "tier": 3, "theme": "all", "en": "Broom", "en_syllables": ["B", "R", "O", "O", "M"]},
	{"word": "망치", "syllables": ["망", "치"], "tier": 2, "theme": "all", "en": "Hammer", "en_syllables": ["H", "A", "M", "M", "E", "R"]},
	{"word": "나사", "syllables": ["나", "사"], "tier": 2, "theme": "all", "en": "Screw", "en_syllables": ["S", "C", "R", "E", "W"]},
	{"word": "공책", "syllables": ["공", "책"], "tier": 2, "theme": "all", "en": "Notebook", "en_syllables": ["N", "O", "T", "E", "B", "O", "O", "K"]},
	{"word": "크레용", "syllables": ["크", "레", "용"], "tier": 3, "theme": "all", "en": "Crayon", "en_syllables": ["C", "R", "A", "Y", "O", "N"]},
	{"word": "책상", "syllables": ["책", "상"], "tier": 2, "theme": "all", "en": "Desk", "en_syllables": ["D", "E", "S", "K"]},
	{"word": "책장", "syllables": ["책", "장"], "tier": 2, "theme": "all", "en": "Bookcase", "en_syllables": ["B", "O", "O", "K", "C", "A", "S", "E"]},
	{"word": "라디오", "syllables": ["라", "디", "오"], "tier": 3, "theme": "all", "en": "Radio", "en_syllables": ["R", "A", "D", "I", "O"]},
	{"word": "컴퓨터", "syllables": ["컴", "퓨", "터"], "tier": 3, "theme": "all", "en": "Computer", "en_syllables": ["C", "O", "M", "P", "U", "T", "E", "R"]},
	{"word": "냉장고", "syllables": ["냉", "장", "고"], "tier": 3, "theme": "all", "en": "Fridge", "en_syllables": ["F", "R", "I", "D", "G", "E"]},
	{"word": "세탁기", "syllables": ["세", "탁", "기"], "tier": 3, "theme": "all", "en": "Washer", "en_syllables": ["W", "A", "S", "H", "E", "R"]},
	{"word": "다리미", "syllables": ["다", "리", "미"], "tier": 3, "theme": "all", "en": "Iron", "en_syllables": ["I", "R", "O", "N"]},
	{"word": "전구", "syllables": ["전", "구"], "tier": 2, "theme": "all", "en": "Bulb", "en_syllables": ["B", "U", "L", "B"]},
	{"word": "손전등", "syllables": ["손", "전", "등"], "tier": 3, "theme": "all", "en": "Flashlight", "en_syllables": ["F", "L", "A", "S", "H", "L", "I", "G", "H", "T"]},
	{"word": "배터리", "syllables": ["배", "터", "리"], "tier": 3, "theme": "all", "en": "Battery", "en_syllables": ["B", "A", "T", "T", "E", "R", "Y"]},
	{"word": "자석", "syllables": ["자", "석"], "tier": 2, "theme": "all", "en": "Magnet", "en_syllables": ["M", "A", "G", "N", "E", "T"]},
	{"word": "돋보기", "syllables": ["돋", "보", "기"], "tier": 3, "theme": "all", "en": "Magnifier", "en_syllables": ["M", "A", "G", "N", "I", "F", "I", "E", "R"]},
	{"word": "주전자", "syllables": ["주", "전", "자"], "tier": 3, "theme": "all", "en": "Kettle", "en_syllables": ["K", "E", "T", "T", "L", "E"]},
	{"word": "접시", "syllables": ["접", "시"], "tier": 2, "theme": "all", "en": "Plate", "en_syllables": ["P", "L", "A", "T", "E"]},
	{"word": "젓가락", "syllables": ["젓", "가", "락"], "tier": 3, "theme": "all", "en": "Chopsticks", "en_syllables": ["C", "H", "O", "P", "S", "T", "I", "C", "K", "S"]},
	{"word": "국자", "syllables": ["국", "자"], "tier": 2, "theme": "all", "en": "Ladle", "en_syllables": ["L", "A", "D", "L", "E"]},
	{"word": "수건", "syllables": ["수", "건"], "tier": 2, "theme": "all", "en": "Towel", "en_syllables": ["T", "O", "W", "E", "L"]},
	{"word": "휴지", "syllables": ["휴", "지"], "tier": 2, "theme": "all", "en": "Tissue", "en_syllables": ["T", "I", "S", "S", "U", "E"]},
	{"word": "치약", "syllables": ["치", "약"], "tier": 2, "theme": "all", "en": "Toothpaste", "en_syllables": ["T", "O", "O", "T", "H", "P", "A", "S", "T", "E"]},
	{"word": "변기", "syllables": ["변", "기"], "tier": 2, "theme": "all", "en": "Toilet", "en_syllables": ["T", "O", "I", "L", "E", "T"]},
	{"word": "마스크", "syllables": ["마", "스", "크"], "tier": 3, "theme": "all", "en": "Mask", "en_syllables": ["M", "A", "S", "K"]},
	{"word": "반창고", "syllables": ["반", "창", "고"], "tier": 3, "theme": "all", "en": "Bandage", "en_syllables": ["B", "A", "N", "D", "A", "G", "E"]},
	{"word": "주사기", "syllables": ["주", "사", "기"], "tier": 3, "theme": "all", "en": "Syringe", "en_syllables": ["S", "Y", "R", "I", "N", "G", "E"]},
	{"word": "치마", "syllables": ["치", "마"], "tier": 2, "theme": "all", "en": "Skirt", "en_syllables": ["S", "K", "I", "R", "T"]},
	{"word": "원피스", "syllables": ["원", "피", "스"], "tier": 3, "theme": "all", "en": "Dress", "en_syllables": ["D", "R", "E", "S", "S"]},
	{"word": "셔츠", "syllables": ["셔", "츠"], "tier": 2, "theme": "all", "en": "Shirt", "en_syllables": ["S", "H", "I", "R", "T"]},
	{"word": "넥타이", "syllables": ["넥", "타", "이"], "tier": 3, "theme": "all", "en": "Tie", "en_syllables": ["T", "I", "E"]},
	{"word": "벨트", "syllables": ["벨", "트"], "tier": 2, "theme": "all", "en": "Belt", "en_syllables": ["B", "E", "L", "T"]},
	{"word": "단추", "syllables": ["단", "추"], "tier": 2, "theme": "all", "en": "Button", "en_syllables": ["B", "U", "T", "T", "O", "N"]},
	{"word": "리본", "syllables": ["리", "본"], "tier": 2, "theme": "all", "en": "Ribbon", "en_syllables": ["R", "I", "B", "B", "O", "N"]},
	{"word": "지갑", "syllables": ["지", "갑"], "tier": 2, "theme": "all", "en": "Wallet", "en_syllables": ["W", "A", "L", "L", "E", "T"]},
	{"word": "달력", "syllables": ["달", "력"], "tier": 2, "theme": "all", "en": "Calendar", "en_syllables": ["C", "A", "L", "E", "N", "D", "A", "R"]},
	{"word": "편지", "syllables": ["편", "지"], "tier": 2, "theme": "all", "en": "Letter", "en_syllables": ["L", "E", "T", "T", "E", "R"]},
	{"word": "우표", "syllables": ["우", "표"], "tier": 2, "theme": "all", "en": "Stamp", "en_syllables": ["S", "T", "A", "M", "P"]},
	{"word": "팽이", "syllables": ["팽", "이"], "tier": 2, "theme": "all", "en": "Top", "en_syllables": ["T", "O", "P"]},
	{"word": "블록", "syllables": ["블", "록"], "tier": 2, "theme": "all", "en": "Block", "en_syllables": ["B", "L", "O", "C", "K"]},
	{"word": "퍼즐", "syllables": ["퍼", "즐"], "tier": 2, "theme": "all", "en": "Puzzle", "en_syllables": ["P", "U", "Z", "Z", "L", "E"]},
	{"word": "요요", "syllables": ["요", "요"], "tier": 2, "theme": "all", "en": "Yoyo", "en_syllables": ["Y", "O", "Y", "O"]},
	{"word": "나팔", "syllables": ["나", "팔"], "tier": 2, "theme": "all", "en": "Trumpet", "en_syllables": ["T", "R", "U", "M", "P", "E", "T"]},
	{"word": "피리", "syllables": ["피", "리"], "tier": 2, "theme": "all", "en": "Flute", "en_syllables": ["F", "L", "U", "T", "E"]},
	{"word": "바이올린", "syllables": ["바", "이", "올", "린"], "tier": 3, "theme": "all", "en": "Violin", "en_syllables": ["V", "I", "O", "L", "I", "N"]},
	{"word": "탬버린", "syllables": ["탬", "버", "린"], "tier": 3, "theme": "all", "en": "Tambourine", "en_syllables": ["T", "A", "M", "B", "O", "U", "R", "I", "N", "E"]},
	{"word": "마이크", "syllables": ["마", "이", "크"], "tier": 3, "theme": "all", "en": "Mic", "en_syllables": ["M", "I", "C"]},
	{"word": "실로폰", "syllables": ["실", "로", "폰"], "tier": 3, "theme": "all", "en": "Xylophone", "en_syllables": ["X", "Y", "L", "O", "P", "H", "O", "N", "E"]},
	{"word": "농구공", "syllables": ["농", "구", "공"], "tier": 3, "theme": "all", "en": "Basketball", "en_syllables": ["B", "A", "S", "K", "E", "T", "B", "A", "L", "L"]},
	{"word": "야구공", "syllables": ["야", "구", "공"], "tier": 3, "theme": "all", "en": "Baseball", "en_syllables": ["B", "A", "S", "E", "B", "A", "L", "L"]},
	{"word": "메달", "syllables": ["메", "달"], "tier": 2, "theme": "all", "en": "Medal", "en_syllables": ["M", "E", "D", "A", "L"]},
	{"word": "트로피", "syllables": ["트", "로", "피"], "tier": 3, "theme": "all", "en": "Trophy", "en_syllables": ["T", "R", "O", "P", "H", "Y"]},
	{"word": "유령", "syllables": ["유", "령"], "tier": 2, "theme": "all", "en": "Ghost", "en_syllables": ["G", "H", "O", "S", "T"]},
	{"word": "마녀", "syllables": ["마", "녀"], "tier": 2, "theme": "all", "en": "Witch", "en_syllables": ["W", "I", "T", "C", "H"]},
	{"word": "의사", "syllables": ["의", "사"], "tier": 2, "theme": "all", "en": "Doctor", "en_syllables": ["D", "O", "C", "T", "O", "R"]},
	{"word": "요리사", "syllables": ["요", "리", "사"], "tier": 3, "theme": "all", "en": "Chef", "en_syllables": ["C", "H", "E", "F"]},
	{"word": "경찰", "syllables": ["경", "찰"], "tier": 2, "theme": "all", "en": "Police", "en_syllables": ["P", "O", "L", "I", "C", "E"]},
	{"word": "우주인", "syllables": ["우", "주", "인"], "tier": 3, "theme": "all", "en": "Astronaut", "en_syllables": ["A", "S", "T", "R", "O", "N", "A", "U", "T"]},
	{"word": "광대", "syllables": ["광", "대"], "tier": 2, "theme": "all", "en": "Clown", "en_syllables": ["C", "L", "O", "W", "N"]},
	{"word": "할머니", "syllables": ["할", "머", "니"], "tier": 3, "theme": "all", "en": "Grandma", "en_syllables": ["G", "R", "A", "N", "D", "M", "A"]},
	{"word": "할아버지", "syllables": ["할", "아", "버", "지"], "tier": 3, "theme": "all", "en": "Grandpa", "en_syllables": ["G", "R", "A", "N", "D", "P", "A"]},
	{"word": "와플", "syllables": ["와", "플"], "tier": 2, "theme": "all", "en": "Waffle", "en_syllables": ["W", "A", "F", "F", "L", "E"]},
	{"word": "초콜릿", "syllables": ["초", "콜", "릿"], "tier": 3, "theme": "all", "en": "Chocolate", "en_syllables": ["C", "H", "O", "C", "O", "L", "A", "T", "E"]},
	{"word": "푸딩", "syllables": ["푸", "딩"], "tier": 2, "theme": "all", "en": "Pudding", "en_syllables": ["P", "U", "D", "D", "I", "N", "G"]},
	{"word": "핫도그", "syllables": ["핫", "도", "그"], "tier": 3, "theme": "all", "en": "Hotdog", "en_syllables": ["H", "O", "T", "D", "O", "G"]},
	{"word": "샌드위치", "syllables": ["샌", "드", "위", "치"], "tier": 3, "theme": "all", "en": "Sandwich", "en_syllables": ["S", "A", "N", "D", "W", "I", "C", "H"]},
	{"word": "라면", "syllables": ["라", "면"], "tier": 2, "theme": "all", "en": "Ramen", "en_syllables": ["R", "A", "M", "E", "N"]},
	{"word": "팝콘", "syllables": ["팝", "콘"], "tier": 2, "theme": "all", "en": "Popcorn", "en_syllables": ["P", "O", "P", "C", "O", "R", "N"]},
	{"word": "소시지", "syllables": ["소", "시", "지"], "tier": 3, "theme": "all", "en": "Sausage", "en_syllables": ["S", "A", "U", "S", "A", "G", "E"]},
	{"word": "소금", "syllables": ["소", "금"], "tier": 2, "theme": "all", "en": "Salt", "en_syllables": ["S", "A", "L", "T"]},
	{"word": "지구", "syllables": ["지", "구"], "tier": 2, "theme": "all", "en": "Earth", "en_syllables": ["E", "A", "R", "T", "H"]},
	{"word": "하트", "syllables": ["하", "트"], "tier": 2, "theme": "all", "en": "Heart", "en_syllables": ["H", "E", "A", "R", "T"]},
	{"word": "외계인", "syllables": ["외", "계", "인"], "tier": 3, "theme": "all", "en": "Alien", "en_syllables": ["A", "L", "I", "E", "N"]},
	{"word": "토성", "syllables": ["토", "성"], "tier": 2, "theme": "all", "en": "Saturn", "en_syllables": ["S", "A", "T", "U", "R", "N"]},
	{"word": "자물쇠", "syllables": ["자", "물", "쇠"], "tier": 3, "theme": "all", "en": "Lock", "en_syllables": ["L", "O", "C", "K"]},
	{"word": "계단", "syllables": ["계", "단"], "tier": 2, "theme": "all", "en": "Stairs", "en_syllables": ["S", "T", "A", "I", "R", "S"]},
	{"word": "창문", "syllables": ["창", "문"], "tier": 2, "theme": "all", "en": "Window", "en_syllables": ["W", "I", "N", "D", "O", "W"]},
	{"word": "다리", "syllables": ["다", "리"], "tier": 2, "theme": "all", "en": "Bridge", "en_syllables": ["B", "R", "I", "D", "G", "E"]},
	{"word": "학교", "syllables": ["학", "교"], "tier": 2, "theme": "all", "en": "School", "en_syllables": ["S", "C", "H", "O", "O", "L"]},
	{"word": "병원", "syllables": ["병", "원"], "tier": 2, "theme": "all", "en": "Hospital", "en_syllables": ["H", "O", "S", "P", "I", "T", "A", "L"]},
	{"word": "모래시계", "syllables": ["모", "래", "시", "계"], "tier": 3, "theme": "all", "en": "Hourglass", "en_syllables": ["H", "O", "U", "R", "G", "L", "A", "S", "S"]},
	{"word": "우체통", "syllables": ["우", "체", "통"], "tier": 3, "theme": "all", "en": "Mailbox", "en_syllables": ["M", "A", "I", "L", "B", "O", "X"]},
	{"word": "신호등", "syllables": ["신", "호", "등"], "tier": 3, "theme": "all", "en": "Stoplight", "en_syllables": ["S", "T", "O", "P", "L", "I", "G", "H", "T"]},
	{"word": "천사", "syllables": ["천", "사"], "tier": 2, "theme": "all", "en": "Angel", "en_syllables": ["A", "N", "G", "E", "L"]},
	{"word": "유니콘", "syllables": ["유", "니", "콘"], "tier": 3, "theme": "all", "en": "Unicorn", "en_syllables": ["U", "N", "I", "C", "O", "R", "N"]},
	{"word": "바구니", "syllables": ["바", "구", "니"], "tier": 3, "theme": "all", "en": "Basket", "en_syllables": ["B", "A", "S", "K", "E", "T"]},
	{"word": "쓰레기통", "syllables": ["쓰", "레", "기", "통"], "tier": 3, "theme": "all", "en": "Bin", "en_syllables": ["B", "I", "N"]},
	{"word": "스웨터", "syllables": ["스", "웨", "터"], "tier": 3, "theme": "all", "en": "Sweater", "en_syllables": ["S", "W", "E", "A", "T", "E", "R"]},
	{"word": "망토", "syllables": ["망", "토"], "tier": 2, "theme": "all", "en": "Cape", "en_syllables": ["C", "A", "P", "E"]},
	{"word": "지팡이", "syllables": ["지", "팡", "이"], "tier": 3, "theme": "all", "en": "Cane", "en_syllables": ["C", "A", "N", "E"]},
	{"word": "잠옷", "syllables": ["잠", "옷"], "tier": 2, "theme": "all", "en": "Pajamas", "en_syllables": ["P", "A", "J", "A", "M", "A", "S"]},
	{"word": "젤리", "syllables": ["젤", "리"], "tier": 2, "theme": "all", "en": "Jelly", "en_syllables": ["J", "E", "L", "L", "Y"]},
]


## 출현 테마: 바다 탐험은 "ocean"+"all", 숲 탐험(예정)은 "forest"+"all" 단어만 나온다.
## 도감 주제별 보기: 주제 → 단어들 (띄어쓰기로 구분). 단어 하나는 한 주제에만 넣는다.
## 새 단어를 여기 넣지 않으면 도감 [전체]에서만 보인다.
const CATEGORY_ORDER := ["animal", "sea", "food", "ride", "nature", "people", "wear", "home", "play", "place"]
const CATEGORIES := {
	"animal": "소 새 사자 판다 하마 여우 오리 달팽이 호랑이 코알라 개구리 토끼 곰 사슴 부엉이 꿀벌 개미 공룡 늑대 원숭이 기린 얼룩말 악어 독수리 거미 말 양 쥐 돼지 나비 고양이 코끼리 다람쥐 펭귄 갈매기 수달 낙타 고슴도치 캥거루 뱀 타조 참새 무당벌레 잠자리 너구리 개 암탉 박쥐 벌레 염소 두더지 고릴라 코뿔소 야크 펠리컨 반딧불이 학 앵무새 홍학 백조 까치 공작 까마귀 비둘기 병아리 칠면조 당나귀 햄스터 알파카 표범 나무늘보 스컹크 비버 지렁이 사마귀 전갈 도마뱀 카멜레온 용 유니콘 뿔",
	"sea": "고래 상어 문어 조개 새우 가오리 해파리 바지락 소라게 꽃게 거북이 돌고래 해마 물개 진주 산호 불가사리 오징어 복어 소라 물고기 해초 장어 가재 참치 성게 가리비 고등어 멸치 홍합 범고래 굴 대구 청새치 개복치 연어 미역 흰동가리 아귀 곰치 가자미 전복 말미잘 크릴",
	"food": "사과 포도 딸기 수박 레몬 망고 복숭아 바나나 우유 치즈 빵 케이크 쿠키 피자 사탕 당근 버섯 알 밥 꿀 감자 호박 토마토 햄버거 옥수수 잼 콩 도넛 파인애플 귤 껌 파이 호두 밤 무 가지 양파 체리 햄 차 국 만두 주스 오이 키위 무화과 밀 감 파 캔 코코넛 고추 마늘 배추 완두콩 고구마 자두 살구 블루베리 아보카도 브로콜리 땅콩 와플 초콜릿 푸딩 핫도그 샌드위치 라면 팝콘 소시지 소금 젤리",
	"ride": "배 버스 택시 기차 트럭 자동차 자전거 비행기 잠수함 닻 요트 로켓 구급차 트랙터 헬리콥터 구명정 노 돛 뗏목 제트기 썰매 카약 여객선 잠망경 소방차 스쿠터 수레",
	"nature": "물 해 달 별 눈 바다 파도 도토리 나무 꽃 구름 무지개 섬 모래 모닥불 나뭇잎 비 조약돌 얼음 산 불 장미 선인장 해바라기 빙산 번개 화산 소용돌이 통나무 거미줄 노을 솜 바위 태풍 보석 숲 강 풀 씨 야자수 연꽃 폭포 튤립 민들레 대나무 단풍잎 솔방울 그루터기 새싹 둥지 벌집 동굴 사막 화분 지구 토성",
	"people": "손 발 코 입 귀 인어공주 해적 눈사람 선장 잠수부 팔 왕 어부 엄마 아빠 아기 선원 요정 뼈 이 혀 유령 마녀 의사 요리사 경찰 우주인 광대 할머니 할아버지 하트 외계인 천사",
	"wear": "모자 수영복 우산 신발 가방 오리발 안경 양말 조끼 반지 장갑 바지 목도리 물안경 선글라스 왕관 목걸이 옷 장화 우비 스노클 슬리퍼 마스크 치마 원피스 셔츠 넥타이 벨트 단추 리본 지갑 스웨터 망토 지팡이 잠옷",
	"home": "책 병 컵 삽 열쇠 시계 침대 문 연필 가위 의자 카메라 붓 빗 비누 칫솔 냄비 전화기 펜 부채 상자 도끼 항아리 거울 포크 소파 베개 숟가락 지우개 초 톱 욕조 대걸레 프라이팬 머그컵 칼 벽 못 실 줄 핀 약 돈 자 솥 어항 양동이 호스 사다리 빨대 빗자루 망치 나사 공책 크레용 책상 책장 라디오 컴퓨터 냉장고 세탁기 다리미 전구 손전등 배터리 자석 돋보기 주전자 접시 젓가락 국자 수건 휴지 치약 변기 반창고 주사기 달력 편지 우표 자물쇠 계단 창문 모래시계 바구니 쓰레기통",
	"play": "로봇 공 풍선 피아노 텐트 그물 지도 보물상자 모래성 북 종 튜브 망원경 나침반 연 주사위 낚싯대 장난감 선물 인형 기타 서핑보드 작살 활 금화 깃발 파라솔 스키 그네 미끄럼틀 시소 팽이 블록 퍼즐 요요 나팔 피리 바이올린 탬버린 마이크 실로폰 농구공 야구공 메달 트로피",
	"place": "집 등대 바닷가 수족관 탑 부표 항구 오두막 성 우물 길 댐 이글루 부두 풍차 피라미드 다리 학교 병원 우체통 신호등",
}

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


static var _by_word := {}          # 단어 → 항목 (처음 찾을 때 한 번 만든다)


## 단어 문자열로 항목을 찾는다. 없으면 빈 Dictionary.
static func get_word(word: String) -> Dictionary:
	if _by_word.is_empty():
		for w in WORDS:
			_by_word[w.word] = w
	return _by_word.get(word, {})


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


static var _category_by_word := {}


## 도감 주제 ("animal" 등, 분류 전이면 "")
static func category_of(word: String) -> String:
	if _category_by_word.is_empty():
		for c: String in CATEGORIES:
			for w in (CATEGORIES[c] as String).split(" "):
				_category_by_word[w] = c
	return _category_by_word.get(word, "")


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


## 두 글자가 얼마나 닮았나: 한글 = 같은 초성·중성·종성 수(0~3), 영어 = EN_SIMILAR 짝이면 1
static func likeness(a: String, b: String) -> int:
	var ja := split_syllable(a)
	var jb := split_syllable(b)
	if ja.is_empty() or jb.is_empty():
		return 1 if (EN_SIMILAR.get(a, []) as Array).has(b) or (EN_SIMILAR.get(b, []) as Array).has(a) else 0
	var n := 0
	for i in 3:
		n += 1 if ja[i] == jb[i] else 0
	return n


const CHO := "ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
const JUNG := "ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ"
const JONG := "ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ"      # 종성 번호 1부터 (0 = 받침 없음)


## 한글 한 글자 → [초성, 중성, 종성] 번호. 한글이 아니면 빈 배열.
static func split_syllable(s: String) -> Array[int]:
	if s.length() != 1:
		return []
	var off := s.unicode_at(0) - HANGUL_BASE
	if off < 0 or off > HANGUL_LAST - HANGUL_BASE:
		return []
	return [floori(off / 588.0), floori((off % 588) / 28.0), off % 28]


static func join_syllable(cho: int, jung: int, jong: int = 0) -> String:
	return String.chr(HANGUL_BASE + cho * 588 + jung * 28 + jong)


## 받침이 있는 한글 글자인가 (조사 고르기: 이에요/예요, 을/를)
static func has_final(syllable: String) -> bool:
	if syllable.is_empty():
		return false
	var code := syllable.unicode_at(syllable.length() - 1)
	return code >= HANGUL_BASE and code <= HANGUL_LAST and (code - HANGUL_BASE) % 28 != 0
