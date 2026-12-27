extends CanvasLayer
## 탐험 HUD
## - 좌측 상단: 현재 바이옴 이름 목재 뱃지 + 장착 탱크 개수 아이콘
## - 우측 상단: 90x90 5x5 목재 미니맵 (깜빡이는 빨간 점 = 다이버 위치)
## - 미니맵 아래: [보트 복귀] 버튼
## - 우측 하단: 방금 쓴 자동 도구(버블 작살 / 무지개 뜰채) 뱃지
## - 상단 중앙: 단어 조립 패널 (진행도·이번 진주·음절 슬롯, 터치하면 찾을 음절 다시 듣기)
## - 단어 완성 배너, 완주 시 [탐험 완료! 보트로 돌아가기] 버튼
## - 보트 캠프 오버레이: [출항 준비] / [단어 도감] / [상점·친구] 탭 + 우측 상단 보유 진주
## (출항 준비 = 학습 단계·탱크 선택·잠수 시작, 도감 = 20단어 카드 그리드, 터치 시 발음)
## - (이전) 출항 전 해상 캠프 오버레이: 싱글/더블 탱크 카드 + [잠수 시작!] (시작 시·보트 복귀 시 표시)
## 빈 배경은 MOUSE_FILTER_IGNORE 라 바닷속 터치·홀드 유영을 막지 않고, 버튼만 입력을 받는다.
## 바이옴 이름·미니맵 칸 색은 모두 OceanWorld.get_biome_at() 결과만 쓴다.

const WORLD_SIZE := Vector2(OceanWorld.WORLD_W, OceanWorld.WORLD_H)
const GRID := OceanWorld.GRID
const CELL := Vector2(OceanWorld.CELL_W, OceanWorld.CELL_H)   # 그리드 1칸 = 화면 1장 크기
const MARGIN := 8.0

# 목재 패널 팔레트
const C_WOOD_EDGE := Color("3a2210")
const C_WOOD := Color("9c6533")
const C_WOOD_LIGHT := Color("c48a4e")
const C_WOOD_GRAIN := Color("7a4a22")
const C_NAIL := Color("e3d6bb")
# 조개 아이콘
const C_SHELL := Color("ffd6c9")
const C_SHELL_DARK := Color("e88f8f")
# 탱크 아이콘
const C_TANK := Color("ffd84a")
const C_TANK_LIGHT := Color("fff3a8")
const C_TANK_DARK := Color("c9961a")
const C_METAL := Color("9aa7b8")
# 캠프 카드·버튼
const C_CARD := Color("f3e2bd")
const C_CARD_ON := Color("fff6dc")
const C_CARD_SHADE := Color("d9c08e")
const C_HILITE := Color("fff27a")
const C_TEXT_DARK := Color("4a2a12")
const C_GREEN := Color("3fae49")
const C_GREEN_LIGHT := Color("7bd67a")
const C_GREEN_DARK := Color("23762c")
const C_GREEN_EDGE := Color("123d17")

const BADGE_H := 30
const MAP_SIZE := 90
const MAP_BORDER := 5
const MAP_CELL := 16                     # (90 - 5*2) / 5
# 나눔스퀘어라운드(MSDF) — 아이 눈에 잘 읽히는 둥근 고딕. 어떤 크기에서도 선명하다
const FONT_S := 13
const FONT_L := 24
const FONT_LEARN := 30                    # 상단 목표 단어 슬롯 글자
const DEX_DETAIL_SIZE := Vector2(460, 270)  # 도감 상세(쪼개 듣기) 팝업
const DEX_LETTER := 56                    # 도감 상세 글자 카드 최대 크기
const DEX_HI_TIME := 0.5                  # 글자 하이라이트 최소 유지 시간
const FONT_DEX := 26                      # 도감 카드 단어 (긴 영어 단어는 자동 축소)
const LEARN_FONT: FontVariation = preload("res://fonts/learn_font.tres")   # ExtraBold + 자간 2px
const C_OUTLINE_NAVY := Color("16213e")   # 검정 대신 쓰는 어두운 네이비 외곽선
const TEXT_SHADOW := Color(0.04, 0.06, 0.14, 0.45)
const RETURN_SIZE := Vector2(90, 30)
const TOOL_SIZE := Vector2(176, 44)       # 우측 하단 도구 버튼 (누르면 원거리/근거리 선택 메뉴)
const TOOL_OPT := Vector2(204, 60)        # 도구 선택 메뉴의 한 칸 (아이패드 손가락으로 넉넉하게)
const TOOL_INSET := Vector2(14, 18)       # 우측 하단 도구 UI 안쪽 여백 (아이패드 하단 제스처 영역 피하기)
const TOOL_Z := 100                       # 도구 버튼·메뉴는 다른 HUD 보다 항상 위에 그린다
const DEBUG_CORNER := 64.0                # 좌측 상단 구석: 빠르게 5번 → 디버그 오버레이
const DEBUG_SIZE := Vector2(340, 250)
const PANEL_SIZE := Vector2(560, 340)
const TAB_SIZE := Vector2(98, 36)
const TAB_ORDER := [0, 2, 3, 1]             # 탭 번호 → 화면 자리 ([놀이]는 출항 준비 바로 옆)
const TAB_PLAY := 3
const TAB_COUNT := 4                       # [출항 준비] [단어 도감] [상점·친구] [놀이]
const PAGE_Y := 54                         # 탭 아래 내용 영역 시작
const DEX_CAT_BTN := Vector2(45, 42)     # 도감 주제 단추 (그림 + 이름)
const DEX_CAT_ICONS := {"": "별", "animal": "사자", "sea": "물고기", "food": "사과", "ride": "자동차", "nature": "꽃",
	"people": "아기", "wear": "모자", "home": "침대", "play": "공", "place": "성"}
const DEX_CARD := Vector2(124, 100)
# 상점
const EQUIP_CARD := Vector2(160, 112)
const COSTUME_CARD := Vector2(104, 132)
const FRIEND_CARD := Vector2(76, 106)      # [친구] 탭 4열 카드 (11종이 한 화면에 3줄)
const FRIEND_COLS := 4
const FRIEND_PREVIEW_H := 58
const CARD_PREVIEW_H := 66                 # 카드 위쪽 캐릭터 미리보기 칸 (이름·버튼은 그 아래에만)
const CARD_NAME_Y := 68
const CARD_BTN_Y := 102
const MQ_AREA_H := 136                     # 옷장 왼쪽 마네킹 전용 칸 높이 (버튼·세트 뱃지는 그 아래 VBox 에)
# 인형놀이 쇼케이스 옷장 (상점·친구 탭)
const SHOP_LEFT_W := 196
const MANNEQUIN := 128
const SHOP_CAT_COUNT := 6                  # 친구·머리·얼굴·의상·장식·장비 (이름은 UI_TEXT "cat.N")
const SHOP_CAT_SLOTS := ["", "hat", "face", "outfit", "back", ""]
const CAT_TAB := Vector2(52, 30)
## 상점 [장비] 카드 순서 (바다 3종 / 숲 3종 — 숲 가방은 메인 난이도 버튼으로 옮겼다)
const EQUIP_TYPES := ["harpoon", "net", "fins", "forest_net", "forest_bow", "forest_shoes"]
## 숲 전용 장비 레벨별 이름 (Lv.1~3) — [한국어, English]
const FOREST_GEAR_NAMES := {
	"forest_net": [["작은 잠자리채", "큰 잠자리채", "무지개 잠자리채"], ["Bug Net", "Big Bug Net", "Rainbow Bug Net"]],
	"forest_bow": [["나무 활", "나뭇잎 활", "별빛 요정 활"], ["Fairy Bow", "Leaf Fairy Bow", "Starry Fairy Bow"]],
	"forest_shoes": [["편한 운동화", "날개 운동화", "번개 부츠"], ["Sneakers", "Winged Sneakers", "Lightning Boots"]],
}
## 코스튬·테마 세트 영어 이름 (한국어는 SaveManager 카탈로그의 name)
const COSTUME_EN := {
	"none": "Basic Helmet", "crown": "Gold Crown", "explorer_hat": "Explorer Hat", "gat": "Korean Gat",
	"goggles": "Star Goggles", "heart_glasses": "Heart Shades", "blush": "Sparkle Blush",
	"scarf": "Hero Scarf", "turtle_shell": "Turtle Shell", "angel_wings": "Angel Wings", "hanbok_vest": "Hanbok Vest",
	"orange_mushroom": "Orange Mushroom Cap", "pink_bean": "Pink Bean Hood", "yeti": "Yeti Hat",
	"danjin_jar": "Danjin Pot", "warrior_band": "Warrior Headband", "mage_hat": "Witch Hat",
	"mage_cape": "Witch Cape", "snail_shell": "Snail Shell", "gunner_goggles": "Gunner Goggles",
	"green_mushroom": "Green Mushroom Cap", "slime_hat": "Slime Hat", "fairy_tunic": "Forest Tunic",
	"fairy_wings": "Fairy Wings",
	"pirate_hat": "Pirate Hat", "aqua_crown": "Aqua Crown", "mermaid_suit": "Mermaid Suit",
	"sea_turtle_shell": "Sea Turtle Shell", "horned_cap": "Horned Cap", "pepe_hood": "Pepe Hood",
	"archer_tunic": "Archer Tunic", "acorn_pack": "Acorn Pack",
	"bear_hood": "Teddy Hood", "honey_pack": "Honey Pot Pack", "bunny_ears": "Bunny Ears", "bunny_tail": "Bunny Tail",
	"dino_hood": "Baby Dino Hood", "dino_tail": "Baby Dino Tail", "shark_hood": "Baby Shark Hood", "shark_fin": "Shark Fin",
	"tiny_explorer_hat": "Feather Explorer Hat", "traveler_cape": "Green Traveler Cape",
	"star_wizard_hat": "Starry Wizard Hat", "starlight_cape": "Night Sky Cape",
	"berry_beret": "Strawberry Beret", "petal_cape": "Pink Petal Cape",
	"sailor_cap": "White Sailor Cap", "marine_cape": "Blue Marine Cape",
	"mini_crown": "Mini Gold Crown", "velvet_cape": "Red Velvet Cape",
}
const SET_EN := {"joseon_scholar": "Joseon Scholar", "ocean_hero": "Ocean Hero", "royal_angel": "Royal Angel", "archmage": "Archmage",
	"forest_fairy": "Forest Fairy", "forest_archer": "Forest Archer",
	"teddy_bear": "Teddy Bear", "bunny": "Bunny", "baby_dino": "Baby Dino", "baby_shark": "Baby Shark",
	"little_explorer": "Little Explorer", "star_wizard": "Star Wizard", "berry_fairy": "Berry Fairy",
	"little_captain": "Little Captain", "little_crown": "Little Crown"}
## UI 문구 사전: key → [한국어, English]. 캠프의 [한국어]/[English] 스위치(학습 언어)를 따라 즉시 바뀐다.
## 영어는 미국 어린이 게임 말투로 짧고 신나게.
const UI_TEXT := {
	"title": ["바다·숲 낱말 탐험", "Ocean & Forest Word Quest"],
	"tab.0": ["출항 준비", "Get Ready"], "tab.1": ["단어 도감", "Stickers"], "tab.2": ["상점·친구", "Shop & Gear"], "tab.3": ["놀이", "Play"],
	"tab.dex": ["도감 %d/%d", "Stickers %d/%d"],
	"cat.0": ["친구", "Friends"], "cat.1": ["머리", "Hats"], "cat.2": ["얼굴", "Faces"],
	"cat.3": ["의상", "Outfits"], "cat.4": ["장식", "Extras"], "cat.5": ["장비", "Gear"],
	"char.cat": ["고양이", "Cat"], "char.rabbit": ["토끼", "Bunny"], "char.otter": ["수달", "Otter"],
	"char.koala": ["코알라", "Koala"], "char.bear": ["곰", "Bear"],
	"char.baby_fox": ["여우", "Fox"], "char.baby_tiger": ["호랑이", "Tiger"],
	"char.baby_lion": ["사자", "Lion"], "char.baby_quokka": ["쿼카", "Quokka"],
	"char.baby_penguin": ["펭귄", "Penguin"], "char.baby_panda": ["판다", "Panda"],
	"friend.pick": ["고르기", "Pick"], "friend.on": ["함께해요", "Buddy!"], "friend.progress": ["도감 %d / %d", "Stickers %d/%d"],
	"friend.new": ["새로운 동물 친구가\n찾아왔어요!", "A new animal friend\nhas come to play!"],
	"friend.with": ["함께하기", "Play Together"], "friend.ok": ["좋아요!", "Yay!"],
	"test.title": ["테스트", "Testing"], "test.unlock": ["친구·옷 전체 해금", "Unlock friends+outfits"],
	"test.reset": ["친구·옷 잠금 초기화", "Re-lock friends+outfits"], "test.do": ["실행", "Run"],
	"cos.progress": ["포획 %d / %d", "Catch %d/%d"],
	"cos.new": ["새 모자·망토가\n생겼어요!", "New hat & cape\nunlocked!"],
	"cos.wear": ["입어 보기", "Try It On"],
	"equip.harpoon": ["버블 작살", "Bubble Harpoon"], "equip.net": ["무지개 뜰채", "Rainbow Net"],
	"equip.fins": ["터보 오리발", "Turbo Flippers"],
	"tool.harpoon": ["버블 작살", "Harpoon"], "tool.net": ["무지개 뜰채", "Net"],
	"tool.bugnet": ["잠자리채", "Bug Net"], "tool.bow": ["요정 활", "Fairy Bow"],
	"tool.ranged": ["원거리", "Ranged"], "tool.melee": ["근거리", "Melee"], "tool.pick": ["도구 고르기", "Pick a Tool"],
	"desc.harpoon": ["해파리 사거리 %d", "Jelly Range %d"], "desc.net": ["조개 사거리 %d", "Clam Range %d"],
	"desc.fins": ["헤엄 속도 ×%.1f", "Swim ×%.1f"], "desc.forest_net": ["포획 반경 %d", "Net Reach %d"],
	"desc.forest_bow": ["활 사거리 %d", "Bow Range %d"], "desc.forest_shoes": ["걷기 속도 ×%.1f", "Walk ×%.1f"],
	"desc.max": [" (최고)", " (Max)"],
	"btn.max": ["MAX", "Max"], "btn.equipped": ["착용 중", "Equipped"], "btn.owned": ["착용하기", "Owned"],
	"btn.undress": ["모두 벗기", "Take Off"], "btn.buddy_on": ["함께하는 중", "Buddy!"], "btn.buddy": ["함께하기", "Choose"],
	"btn.price": ["%s %d개", "Buy %d"], "set.done": ["완성!", "Done!"],
	"cur.ocean": ["진주", "Pearls"], "cur.forest": ["도토리", "Acorns"], "wallet": ["보유 %s: %d개", "%s: %d"],
	"treasure.ocean": ["보물 발견! 진주 +%d", "Ocean Treasure! Pearl +%d"],
	"treasure.forest": ["숲속 보물 발견! 도토리 +%d", "Forest Treasure! Acorn +%d"],
	"word.done": ["%s 완성!", "Awesome! %s!"], "word.new": ["새 스티커 도감 등록!", "New Sticker Unlocked!"],
	"word.star": ["완전히 익혔어요! 별 보너스 +%d", "You know it by heart! Star Bonus +%d"],
	"word.no": ["단어 %d/%d", "Word %d/%d"],
	"finish": ["탐험 완료!", "Quest Clear!"], "finish.bonus": ["새 단어 발견 보너스 +%d개!", "New Word Bonus +%d!"],
	"finish.ocean": ["보트로 돌아가기 (+진주 %d개)", "Back to Boat (+%d Pearls)"],
	"finish.forest": ["캠프로 돌아가기 (+도토리 %d개)", "Back to Camp (+%d Acorns)"],
	"time_up": ["시간이 다 됐어요!\n캠프로 돌아가요", "Time's up!\nBack to camp!"],
	"return.ocean": ["보트 복귀", "Go Back"], "return.forest": ["캠프 복귀", "Go Back"],
	"earned.ocean": ["모은 진주 +%d개!", "+%d Pearls!"], "earned.forest": ["모은 도토리 +%d개!", "+%d Acorns!"],
	"set.bonus": ["테마 세트 완성! (%s)\n보너스 %s +%d개!", "Set Complete! (%s)\nBonus %s +%d!"],
	"start": ["탐험 출발!", "Start\nAdventure!"],
	"world.ocean": ["푸른 바다", "Blue Ocean"], "world.forest": ["초록 숲", "Green Forest"],
	"album.ocean": ["바다 도감 %d/%d", "Ocean %d/%d"], "album.forest": ["숲 도감 %d/%d", "Forest %d/%d"],
	"trip.1": ["짧은 탐험", "Quick Trip"], "trip.2": ["긴 탐험", "Long Trip"],
	"trip_sub.1": ["단어 1개", "1 Word"], "trip_sub.2": ["단어 3개", "3 Words"],
	"diff.ocean.1": ["싱글탱크", "Single Tank"], "diff.ocean.2": ["더블탱크", "Double Tank"],
	"diff.ocean.3": ["대형탱크", "Mega Tank"], "diff.forest.1": ["가벼운 힙색", "Hip Pack"],
	"diff.forest.2": ["탐험 백팩", "Backpack"], "diff.forest.3": ["대형 배낭", "Big Pack"],
	"diff_sub.1": ["한 글자", "Short words"], "diff_sub.2": ["두 글자", "4-5 letters"],
	"diff_sub.3": ["세 글자·받침", "6+ letters"],
	"dex.theme.": ["전체", "All"], "dex.theme.ocean": ["바다", "Ocean"],
	"dex.theme.forest": ["숲", "Forest"], "dex.uncollected": ["미획득만 보기", "Uncollected"], "dex.tier.1": ["1단계 · 한 글자", "Level 1 · Up to 3 letters"],
	"dex.tier.2": ["2단계 · 두 글자", "Level 2 · 4-5 letters"], "dex.tier.3": ["3단계 · 세 글자·받침", "Level 3 · 6+ letters"],
	"voice.ko": ["한글 발음", "KO Voice"], "voice.en": ["영어 발음", "EN Voice"],
	"dex.locked.ocean": ["바다에서 단어를 잡아보세요!", "Catch it in the ocean!"],
	"dex.locked.forest": ["숲에서 단어를 잡아보세요!", "Catch it in the forest!"],
	"dex.locked.all": ["탐험에서 단어를 잡아보세요!", "Catch words to unlock!"],
	"dex.record.ko": ["한글: 완성 %d번 · 오답 %d번", "Korean: %d solved · %d missed"],
	"dex.record.en": ["영어: 완성 %d번 · 오답 %d번", "English: %d solved · %d missed"],
	"dex.record.review": ["다시 연습해요", "Practice again"], "dex.record.known": ["잘 알아요!", "Got it!"],
	"dex.record.star": ["완전히 익혔어요!", "Know it by heart!"],
	"dex.cat.": ["전체", "All"], "dex.cat.animal": ["동물", "Animals"], "dex.cat.sea": ["물속", "Sea"],
	"dex.cat.food": ["음식", "Food"], "dex.cat.ride": ["탈것", "Rides"], "dex.cat.nature": ["자연", "Nature"],
	"dex.cat.people": ["사람", "People"], "dex.cat.wear": ["옷", "Clothes"], "dex.cat.home": ["집", "Home"],
	"dex.cat.play": ["놀이", "Play"], "dex.cat.place": ["장소", "Places"],
	"dex.empty": ["여기에는 단어가 없어요", "No words here"], "dex.complete": ["모두 모았어요!", "All collected!"],
	"dex.listen": ["전체 듣기", "Listen All"],
	"play.listen": ["소리 듣고 찾기", "Listen & Find"], "play.listen.sub": ["무슨 소리일까요?", "What did you hear?"],
	"play.listen.ask": ["소리를 듣고 그림을 골라요", "Listen, then tap the picture"],
	"play.read": ["글자 읽고 찾기", "Read & Find"], "play.read.sub": ["무슨 글자일까요?", "What does it say?"],
	"play.read.ask": ["글자를 읽고 그림을 골라요", "Read it, then tap the picture"],
	"play.build": ["글자 만들기", "Build a Letter"], "play.build.sub": ["소리를 모아요", "Put sounds together"],
	"play.build.ask": ["들리는 글자를 만들어요", "Build what you hear"],
	"play.build.en": ["첫소리 찾기", "First Sounds"], "play.build.en.sub": ["어떤 글자로 시작할까요?", "What letter does it start with?"],
	"play.build.en.ask": ["첫 글자를 골라요", "Tap the first letter"],
	"play.sentence": ["문장 놀이", "Sentence Fun"], "play.sentence.sub": ["빈칸에 들어갈 말은?", "Fill in the blank"],
	"play.sentence.ask": ["문장을 듣고 빈칸을 채워요", "Listen and fill in the blank"],
	"play.write": ["따라 쓰기", "Trace Letters"], "play.write.sub": ["손가락으로 글자를 써요", "Write with your finger"],
	"play.write.end": ["멋지게 썼어요!", "Beautiful writing!"],
	"play.say": ["따라 말하기", "Say It"], "play.say.sub": ["말하고 내 목소리를 들어요", "Speak and hear yourself"],
	"play.say.go": ["듣고, 마이크를 누르고 말해요", "Listen, tap the mic, then say it"],
	"play.say.allow": ["마이크를 켜고 있어요", "Turning on the mic"], "play.say.now": ["지금 말해요!", "Say it now!"],
	"play.say.compare": ["들어 봐요: 선생님, 그리고 나!", "Listen: teacher, then you!"],
	"play.say.good": ["잘했어요! 또 말해 봐도 좋아요", "Nice! You can try again too"],
	"play.say.silent": ["잘 안 들렸어요. 조금 더 크게 말해 봐요", "I couldn't hear you. Try a bit louder"],
	"play.say.error": ["마이크를 쓸 수 없어요. 다시 눌러 봐요", "The mic didn't work. Try again"],
	"play.say.nomic": ["듣고 큰 소리로 따라 말해요", "Listen and say it out loud"],
	"play.say.end": ["또박또박 잘 말했어요!", "Great speaking!"],
	"play.story": ["그림 이야기", "Picture Stories"], "play.story.sub": ["짧은 이야기를 읽어요", "Read a short story"],
	"play.story.pick": ["어떤 이야기를 읽을까요?", "Which story shall we read?"],
	"play.story.ask": ["듣고 맞는 그림을 골라요", "Listen, then tap the picture"],
	"play.story.end": ["이야기를 다 읽었어요!", "You finished the story!"], "play.story.more": ["다른 이야기", "More Stories"],
	"play.locked": ["단어를 더 배우면 열려요", "Learn more words to open"],
	"play.back": ["그만하기", "Back"], "play.again": ["한 번 더!", "Play Again!"],
	"play.end": ["참 잘했어요! 한 번에 %d / %d", "Great job! First try: %d / %d"], "play.reward": ["%s +%d개!", "%s +%d!"],
	"backup.open": ["학습 기록 백업", "Back up progress"], "backup.title": ["학습 기록 백업", "Back Up Progress"],
	"backup.info": ["기록은 이 기기의 브라우저에만 있어요. 가끔 파일로 저장해 두면 기록이 지워지거나 기기를 바꿔도 이어서 할 수 있어요.",
			"Progress is kept only in this browser. Save it to a file now and then so you can bring it back later or move to another device."],
	"backup.last": ["마지막 백업: %s", "Last backup: %s"], "backup.never": ["아직 없음", "none yet"],
	"backup.today": ["오늘", "today"], "backup.ago": ["%d일 전", "%d day(s) ago"],
	"backup.save": ["파일로 저장", "Save to a file"], "backup.load": ["파일에서 불러오기", "Restore from a file"],
	"backup.close": ["닫기", "Close"], "backup.cancel": ["취소", "Cancel"], "backup.saved": ["저장했어요.", "Saved."],
	"backup.bad": ["이 게임의 백업 파일이 아니에요. 지금 기록은 그대로예요.", "This is not a backup from this game. Nothing was changed."],
	"backup.fail": ["불러오지 못했어요. 지금 기록은 그대로예요.", "Could not restore. Nothing was changed."],
	"backup.ask": ["%s에 저장한 기록이에요 (단어 %d개).\n지금 이 기기의 기록(단어 %d개)은 사라지고 이 기록으로 바뀝니다.",
			"Saved on %s (%d words).\nIt will replace the progress on this device (%d words)."],
	"backup.do": ["이 기록으로 바꾸기", "Replace with this"],
	"parent.open": ["부모님 화면 (학습 기록)", "For parents (progress)"], "parent.do": ["열기", "Open"],
	"parent.title.ko": ["한글 학습 기록 · 최근 7일", "Korean Progress · Last 7 Days"],
	"parent.title.en": ["영어 학습 기록 · 최근 7일", "English Progress · Last 7 Days"],
	"parent.today": ["오늘", "Today"], "parent.weekdays": ["일 월 화 수 목 금 토", "Sun Mon Tue Wed Thu Fri Sat"],
	"parent.week": ["새 단어 %d개 · 다시 푼 단어 %d번 · 놀이 한 번에 정답 %d/%d", "New words: %d · Practiced again: %d · Right on first try: %d/%d"],
	"parent.play": ["따라 쓰기 %d글자 · 따라 말하기 %d개 · 이야기 %d편", "Letters traced: %d · Words spoken: %d · Stories: %d"],
	"parent.backup": ["기록 백업: %s (설정 → 학습 기록 백업)", "Backup: %s (Settings → Back up progress)"],
	"parent.level": ["배우는 중 %d개 · 익숙해짐 %d개 · 완전히 익힘 %d개", "Learning: %d · Familiar: %d · Mastered: %d"],
	"parent.due": ["지금 복습할 단어 %d개 (탐험에서 저절로 나와요)", "Ready to review: %d (they show up in the game)"],
	"parent.words": ["[ 이번 주 새 단어 ]", "[ New this week ]"], "parent.mixed": ["[ 자주 헷갈리는 글자 ]", "[ Often mixed up ]"],
	"parent.pair": ["%s → %s (%d번)", "%s → %s (x%d)"], "parent.none": ["아직 없어요", "Nothing yet"],
	"parent.home": ["[ 오늘 이렇게 말해 보세요 ]", "[ Try saying this today ]"],
	"parent.tip.start": ["짧은 탐험 한 번으로 첫 단어를 함께 배워 보세요.", "Play one Quick Trip together to learn a first word."],
	"parent.tip.find": ["\"%s, 어디 있을까?\" 하고 그림책이나 집 안에서 함께 찾아보세요.", "\"Can you find: %s?\" Look for it in a book or around the house."],
	"parent.tip.say": ["\"%s.\" 하고 천천히 말해 주고 따라 하게 해 주세요.", "Say \"%s.\" slowly and let your child repeat it."],
}
## 코스튬 카탈로그 등 저장 상수는 스크립트를 preload 해서 읽는다 (Autoload 전역 이름 없이도 컴파일됨)
const SAVE_SCRIPT := preload("res://scripts/save_manager.gd")
const C_BTN_BLUE := Color("4a90d9")
const C_BTN_GRAY := Color("8a8f98")
const CARD_SIZE := Vector2(170, 140)
const TIER_SIZE := Vector2(146, 34)
const LANG_BTN := Vector2(108, 32)       # 캠프 [🇰🇷 한국어] / [🇺🇸 English] 전환 스위치 한 칸 (학습 언어 + UI 언어)
const LANG_INFO := [["ko", "한국어"], ["en", "English"]]
const C_GOLD := Color("ffc83a")
# 단어 조립 패널
const SLOT := 48
const SLOT_GAP := 8
const WORD_PAD := 14
const WORD_PANEL_Y := 6
const WORD_PANEL_H := 90
const ROUND_VOICE_DELAY := 0.4           # 입수·다음 단어 시작 뒤 목표 단어를 읽기까지 쉼(초)
const SLOT_Y := 30
const WORD_PANEL_MAX_W := 330            # 왼쪽 바이옴 뱃지·오른쪽 소리 버튼과 겹치지 않는 최대 폭
const SLOT_MIN_GAP := 4
const PIC_SIZE := 48                     # 단어 그림 판 (슬롯과 같은 크기, 안에 28x28 그림을 1.5배로)
const PIC_SIDE_MIN_SLOT := 32            # 그림을 옆에 두면 슬롯이 이보다 작아지는 긴 단어는 그림을 윗줄에 둔다
const C_SLOT_DONE := Color("8ff0d8")
const C_SLOT_DONE_HI := Color("c9fff0")
const C_SLOT_NOW := Color("1d3550")
const C_SLOT_LATER := Color("1a2232")
const C_SLOT_EDGE := Color("0f1622")
const GUIDE_ALPHA := 0.38                # 아직 못 잡은 칸의 반투명 가이드 글자
const GUIDE_SOUND_ONLY := 3              # 글자 힌트 마지막 단계: 그림 없이 소리만 듣고 찾기
const FINISH_SIZE := Vector2(320, 80)
const SECRET_TAPS := 5          # 진주 아이콘 연속 터치 횟수 → 테스트용 진주
const SECRET_GAP := 0.6         # 연속으로 보는 최대 간격(초)
const SECRET_PEARLS := 10
const WORLD_CARD := Vector2(180, 78)     # 캠프 테마 선택 카드 (바다 / 숲) — 누르면 캠프 거점이 바로 바뀐다
const WORLD_IDS := ["ocean", "forest"]
const START_BTN := Vector2(164, 78)      # [탐험 출발!]
const SOUND_BAR := Vector2(230, 52)      # BGM 볼륨 바 (음표 버튼을 누르면 열린다)
const CARD_TANKS := [1, 2]               # 탐험 길이 카드: 탱크 수 1 = 1단어 / 2 = 3단어 (이름은 UI_TEXT "trip.N")

@export var diver_path: NodePath = ^"../CatDiver"
@export var world_path: NodePath = ^"../OceanWorld"

var _diver: CatDiver
var _world: OceanWorld
var _save: Node                         # Autoload "SaveManager" (노드로 찾는다 — 없으면 null)
var _biome := -1
var _tanks := 0
var _time := 0.0

var _root: Control
var _badge: Control
var _badge_label: Label
var _minimap: Control
var _map_colors: Array[Color] = []      # 5x5 미니맵 칸 색 (get_biome_at 으로 채움)
var _return_btn: Button
var _camp: Control                      # 해상 캠프 오버레이 (패널 + 카드 + 시작 버튼)
var _camp_panel: Control
var _cards: Array[Button] = []
var _world_cards: Array[Button] = []     # 월드 선택 카드 2장 (바다 / 숲)
var _world_subs := {}                   # theme_id → 도감 수집 현황 Label
var _world_icons := {}                  # theme_id → 24x24 도트 아이콘
var _tool_badge: Control                # 우측 하단 도구 뱃지
var _tool_label: Label
var _tool_icons := {}                   # "harpoon"/"net" → ImageTexture
var _tool_kind := ""                    # 마지막으로 쓴 도구 ("" = 아직 없음)
var _tool_pop: Tween
var _tool_menu: Control                 # 도구 선택 팝업 (원거리 / 근거리)
var _tool_shield: Control               # 메뉴가 열린 동안 바깥 터치를 받아 메뉴만 닫는 투명 방패
var _tool_opts := {}                    # mode → {btn, name, tag}
var _panel_forward_t := -10.0           # 단어판 아래 생물로 터치를 넘긴 시각 (그 터치의 다시 듣기 무시)
var _debug_panel: Control               # 입력 디버그 오버레이 (좌측 상단 5연타 / F3)
var _debug_label: Label
var _dbg_taps := 0
var _dbg_last := -10.0
var _last_touch_ui := "-"               # 마지막 터치를 가로챈 UI 노드 이름 ("(world)" = 게임 화면)
var _tier := 2                          # 출항 때 고른 학습 단계 (기본 2단계)
var _tier_btns: Array[Button] = []
var _diff_icons := {}                   # "ocean1".."forest3" → 16x16 난이도 아이콘 (탱크 / 가방)
var _loc_labels: Array = []             # [Label, key] — 언어가 바뀌면 tr_ui(key) 로 다시 쓴다
var _pearl_tex: ImageTexture
var _acorn_tex: ImageTexture            # 숲 재화 아이콘
var _progress_text := ""                # "단어 N / M" (숲은 뒤에 남은 시간)
var _pearl_label: Label                 # 캠프 패널 "보유 진주: N개"
var _tab_btns: Array[Button] = []
var _pages: Array[Control] = []
var _tab := 0
var _dex_cards := {}                    # 단어 → Button
var _dex_headers := {}                  # tier → Label
var _dex_flash := {}                    # 단어 → 남은 반짝임 시간
var _dex_icons := {}                    # 단어 → 28x28 그림 ImageTexture
var _dex_halo := {}                     # 단어 → 흰 스티커 테두리 실루엣
var _dex_dark := {}                     # 단어 → 검은 실루엣 (미획득)
var _icon_factory := StickerIconFactory.new()
var _dex_warm_i := 0                    # _warm_dex_icons() 가 다음에 만들 단어 번호
var _dex_detail: Control                 # 도감 상세 팝업 (쪼개 듣기)
var _dex_detail_word := ""
var _dex_detail_lang := "ko"
var _dex_detail_letters: Array = []
var _dex_detail_hi := -1                  # 하이라이트 글자 (-2 = 전체)
var _dex_detail_hi_t := 0.0
var _panel_press_pos := Vector2(-999, -999)   # 단어판 마지막 누른 곳 (슬롯 쪼개 듣기)
var _dex_lang := "ko"                   # 카드를 누르면 들려줄 발음: "ko" / "en"
var _dex_lang_btns := {}                # "ko"/"en" → Button
var _dex_count_label: Label
var _dex_theme := ""                   # 도감 필터: "" 전체 / "ocean" 바다 / "forest" 숲
var _dex_category := ""                # 도감 주제 필터: "" 전체 / WordDatabase.CATEGORY_ORDER
var _dex_cat_btns := {}
var _dex_scroll: ScrollContainer
var _dex_empty_label: Label            # 고른 조건에 맞는 카드가 없을 때 안내
var _dex_only_missing := false         # 도감 필터: 아직 못 모은 카드만 보기
var _dex_missing_btn: Button
var _dex_theme_btns := {}              # 테마 → Button
var _dex_grids := {}                   # tier → GridContainer
var _dex_shake := {}                    # 단어 → 흔들림 Tween
var _shop_equip := {}                   # type → {card, btn, btn_label, lv, desc}
var _shop_costume := {}                 # id → {card, btn, btn_label}
var _shop_tex := {}                     # "cat" / costume id / "harpoon" / "net" → ImageTexture
var _sfx_upgrade: AudioStreamPlayer
var _sfx_no: AudioStreamPlayer
var _sfx_pop: AudioStreamPlayer
var _audio_unlocked := false            # 웹: 첫 터치 오디오 잠금 해제는 한 번만
var _mute_btn: Button                   # 미니맵 옆 소리 켜기/끄기
var _bgm_btn: Button                    # 톱니바퀴 [설정] 버튼 → 통합 설정 팝업 (예전 음표·BGM 바 자리)
var _settings_shield: Control           # 설정 팝업 (화면 전체 반투명 막 + 가운데 나무 패널)
var _settings_widgets := {}             # 설정 key → {"type", 컨트롤들} (값이 바뀌면 _refresh_settings 가 다시 그린다)
var _settings_title: Label
var _settings_panel: Control
var _sound_bar: Control
var _bgm_slider: HSlider
var _bgm_pct: Label
var _bgm_save_t := -1.0                 # 슬라이더를 놓고 이만큼 지나면 저장 (매 틱 쓰지 않게)
var _sound_bar_t := 0.0                 # 손을 뗀 뒤 볼륨 바 자동 닫힘까지 남은 시간
var _start_btn: Button
var _sfx_happy: AudioStreamPlayer
var _sfx_fanfare: AudioStreamPlayer
var _shop_cat := 1                      # 옷장 카테고리 (기본 [머리])
var _cat_tabs: Array[Button] = []
var _cat_grids: Array[Control] = []
var _shop_scroll: ScrollContainer
var _undress_btn: Button
var _title_plate: Control               # 게임 타이틀 목재 명판 (글자 길이에 맞춰 폭 조절)
var _title_label: Label
var _mannequin: Button
var _stage: Control                       # 옷장 미리보기 배경 (테마 연동)
var _mq_flash := 0.0
var _shop_chars := {}                   # char_id → {card, name, status, preview}
var _friend_popup: Control              # 아기 동물 친구 해금 축하 팝업
var _friend_queue: Array[String] = []   # 탐험 중 해금된 친구는 캠프로 돌아와서 차례로 축하
var _friend_popup_id := ""
var _set_badges := {}                   # set_id → {ctrl, label}
var _word_panel: Button                 # 상단 단어 조립 패널 (터치 → 힌트 다시 듣기)
var _progress_label: Label
var _return_label: Label
var _guide_stage := 0                     # 글자 힌트 단계 0~3 (단어의 익힌 정도 level 을 따른다)
var _pic_side := false                    # 단어 그림이 슬롯 왼쪽(짧은 단어)인지, 윗줄 가운데(긴 단어)인지
var _slot_labels: Array[Label] = []
var _slot_size := SLOT                  # 이번 판 슬롯 크기·간격 (글자 수가 많으면 자동 축소)
var _slot_gap := SLOT_GAP
var _lang_btns := {}                    # "ko"/"en" → 캠프 학습 언어 스위치 Button
var _hint_flash := 0.0
var _banner: Control                    # "바다 완성!" 배너
var _banner_label: Label
var _banner_tw: Tween
var _tip: Control                       # 오답 비교 안내 말풍선
var _tip_label: Label
var _tip_tw: Tween
var _finish_btn: Button                 # [탐험 완료! 보트로 돌아가기]
var _finish_sub: Label
var _finish_bonus: Label
var _secret_taps := 0
var _secret_last := -10.0
var _play: LearningPlay                 # [놀이] 탭
var _report: ParentReport               # 부모님 화면
var _backup: BackupPanel                 # 학습 기록 백업 (웹 창)
var _diving_ui := false                 # true = 수중 HUD(미니맵·화살표·복귀 버튼) 표시 중


func _ready() -> void:
	layer = 10
	_diver = get_node_or_null(diver_path) as CatDiver
	_world = get_node_or_null(world_path) as OceanWorld
	_save = get_node_or_null(^"/root/SaveManager")
	_tier = int(GameSettings.get_value("difficulty"))      # 난이도는 설정 파일과 양방향 동기화
	GameSettings.changed.connect(_on_setting_changed)
	_pearl_tex = PixelArtFactory.new().create_pearl_texture()
	_acorn_tex = PixelArtFactory.new().create_acorn_texture()

	# 화면 전체를 덮는 루트 — 입력은 통과시킨다
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_build_badge()
	_build_minimap()
	_build_return_button()
	_build_tool_badge()
	_build_sound()
	_build_word_panel()
	_build_banner()
	_build_tip()
	_build_finish_button()
	_build_camp()
	_build_debug_overlay()
	_build_settings_popup()
	_report = ParentReport.new()
	_root.add_child(_report)
	_report.setup(self, _save)
	_backup = BackupPanel.new()
	add_child(_backup)
	_backup.setup(self, _save)
	_raise_tool_ui()                                         # 나중에 만든 단어판·팁 등이 도구 버튼 터치를 가리지 않게
	if _diver:
		_diver.tool_used.connect(_on_tool_used)
		_diver.tool_mode_changed.connect(func(_m: String) -> void: _sync_tool_kind())
	if _world:
		_world.round_started.connect(_on_round_started)
		_world.syllable_captured.connect(_on_syllable_captured)
		_world.wrong_captured.connect(_on_wrong_captured)
		_world.hint_shown.connect(_ease_guide)
		_world.word_completed.connect(_on_word_completed)
		_world.course_completed.connect(_on_course_completed)
		_world.pal_tapped.connect(func(_id: String) -> void: _sfx_pop.play())
		_world.treasure_found.connect(func(n: int) -> void:
			_show_banner(tr_ui("treasure." + _theme_id()) % n, FONT_L)
			_refresh_word_panel())
		_world.time_up.connect(_on_time_up)
	if _save:
		_save.pearls_changed.connect(func(_t: int) -> void: _refresh_pearl_label())
		_save.words_changed.connect(func(_w: Array[String]) -> void: _refresh_dex())
		_save.pearls_changed.connect(func(_t: int) -> void: _refresh_shop())
		_save.acorns_changed.connect(func(_t: int) -> void: _refresh_pearl_label())
		_save.acorns_changed.connect(func(_t: int) -> void: _refresh_shop())
		_save.upgrades_changed.connect(func(_l: Dictionary) -> void: _refresh_shop())
		_save.costume_changed.connect(func(_e: Dictionary, _u: Array[String]) -> void: _refresh_shop())
		_save.character_changed.connect(func(_c: String) -> void: _refresh_shop())
		_save.sets_completed.connect(_on_sets_completed)
		_save.friends_unlocked.connect(_on_friends_unlocked)
		_save.costume_sets_unlocked.connect(_on_costume_sets_unlocked)
		_save.words_changed.connect(func(_w: Array[String]) -> void: _refresh_shop())   # 친구 카드 도감 진행도
	_refresh_pearl_label()
	_refresh_dex()
	_refresh_shop()
	_root.move_child(_banner, -1)             # 축하 배너는 캠프 패널보다 위에
	_raise_tool_ui()                          # 도구 버튼·메뉴는 그보다 더 위 (입력 순서 = 그림 순서)
	if _save:
		_save.check_and_award_sets.call_deferred()   # 예전 세이브로 이미 모은 세트가 있으면 지금 축하
		_save.check_friend_unlocks.call_deferred()   # 예전 세이브로 이미 도감을 모았으면 아기 동물도 지금 축하
		_save.check_capture_unlocks.call_deferred()  # 포획 수를 이미 채웠으면 모자·망토 세트도 지금 축하
	_set_diving_ui(false)


func _process(delta: float) -> void:
	_time += delta
	_warm_dex_icons()
	if _friend_popup and _friend_popup.visible:
		(_friend_popup.get_node("FriendPanel/Stage") as Control).queue_redraw()
	_update_sound_bar(delta)
	if _debug_panel and _debug_panel.visible:
		_update_debug_overlay()
	if _diver == null:
		return
	var pos := _diver.global_position

	# 바이옴 뱃지
	var biome := OceanWorld.get_biome_at(pos)
	var b: int = biome.id
	var t := _diver.tank_count
	if b != _biome or t != _tanks:
		_biome = b
		_tanks = t
		var th := OceanWorld.current_theme
		var en := _ui_en()
		var short := th.theme_short_en if en else th.theme_short_ko
		_badge_label.text = ("%s · %s" % [short, biome.name_en if en else biome.name]) if th.theme_id == "ocean" else short
		_layout_badge()
		for card in _cards:
			card.queue_redraw()

	if not _diving_ui:
		if _start_btn:
			_start_btn.queue_redraw()            # 반짝이는 테두리
		_update_dex_flash(delta)
		_update_dex_detail(delta)
		_update_shop_fx(delta)
		return
	_hint_flash = maxf(0.0, _hint_flash - delta)
	if _word_panel.visible:
		_word_panel.queue_redraw()             # 다음 음절 칸 반짝임
		if _world and _world.time_left >= 0.0:  # 숲 탐험 남은 시간
			var tl := ceili(_world.time_left)
			_progress_label.text = "%s · %d:%02d" % [_progress_text, floori(tl / 60.0), tl % 60]
			_progress_label.add_theme_color_override("font_color", Color("ff8a7a") if tl <= 10 else Color("fff3d6"))
	if _finish_btn.visible:
		var k := 1.0 + 0.04 * sin(_time * 5.0)
		_finish_btn.scale = Vector2(k, k)
		_finish_btn.queue_redraw()

	_minimap.queue_redraw()


# ───────────────────────── 바이옴 뱃지 ─────────────────────────

func _build_badge() -> void:
	_badge = Control.new()
	_badge.position = Vector2(MARGIN, MARGIN)
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.draw.connect(_draw_badge)
	_root.add_child(_badge)

	_badge_label = Label.new()
	_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge_label.add_theme_font_size_override("font_size", FONT_S)
	_badge_label.add_theme_color_override("font_color", Color("fff3d6"))
	_badge_label.add_theme_color_override("font_outline_color", C_WOOD_EDGE)
	_badge_label.add_theme_constant_override("outline_size", 4)
	_badge.add_child(_badge_label)


## 글자 길이·탱크 개수에 맞춰 뱃지 크기를 다시 잡는다.
## [여백 8][조개 14][6][바이옴 이름][8][탱크 아이콘 n개][여백 8]
func _layout_badge() -> void:
	var ls := _badge_label.get_minimum_size()
	_badge_label.size = ls
	_badge_label.position = Vector2(28, roundf((BADGE_H - ls.y) * 0.5))
	var w := 28 + int(ceilf(ls.x)) + 8 + _tanks * 9 - 1 + 8
	_badge.size = Vector2(w, BADGE_H)
	_badge.queue_redraw()
	_place_word_panel()


func _draw_badge() -> void:
	var w := int(_badge.size.x)
	_draw_wood_panel(_badge, Rect2i(0, 0, w, BADGE_H))
	_draw_shell(_badge, Vector2i(8, 8))
	var tx := w - 8 - (_tanks * 9 - 1)
	for i in _tanks:
		_draw_tank_icon(_badge, Vector2i(tx + i * 9, 8))


## 나뭇결이 있는 도트 목재 판자 + 네 귀퉁이 못
func _draw_wood_panel(ci: CanvasItem, r: Rect2i) -> void:
	_px(ci, r.position.x, r.position.y, r.size.x, r.size.y, C_WOOD_EDGE)
	var x := r.position.x + 1
	var y := r.position.y + 1
	var w := r.size.x - 2
	var h := r.size.y - 2
	_px(ci, x, y, w, h, C_WOOD)
	_px(ci, x, y, w, 1, C_WOOD_LIGHT)
	_px(ci, x, y + h - 1, w, 1, C_WOOD_GRAIN)
	# 나뭇결 (위치 고정 패턴)
	var gy := y + 4
	var row := 0
	while gy < y + h - 3:
		var gx := x + 6 + (row * 13) % 17
		while gx < x + w - 8:
			_px(ci, gx, gy, 5 + (gx * 7 + row * 3) % 6, 1, C_WOOD_GRAIN)
			gx += 18 + (gx + row) % 9
		gy += 5
		row += 1
	# 못
	for p in [Vector2i(x + 2, y + 2), Vector2i(x + w - 4, y + 2),
			Vector2i(x + 2, y + h - 4), Vector2i(x + w - 4, y + h - 4)]:
		_px(ci, p.x, p.y, 2, 2, C_NAIL)
		_px(ci, p.x + 1, p.y + 1, 1, 1, C_WOOD_GRAIN)


## 14x13 가리비 조개
func _draw_shell(ci: CanvasItem, o: Vector2i) -> void:
	var rows := [[5, 4], [3, 8], [2, 10], [1, 12], [0, 14], [0, 14], [0, 14], [1, 12], [2, 10]]
	for i in rows.size():
		var rw: Array = rows[i]
		_px(ci, o.x + rw[0] - 1, o.y + i, rw[1] + 2, 1, C_WOOD_EDGE)
	_px(ci, o.x + 4, o.y - 1, 6, 1, C_WOOD_EDGE)
	for i in rows.size():
		var rw: Array = rows[i]
		_px(ci, o.x + rw[0], o.y + i, rw[1], 1, C_SHELL)
	# 부채꼴 골
	for gx in [3, 6, 9]:
		_px(ci, o.x + gx + 1, o.y + 2, 1, 7, C_SHELL_DARK)
	# 경첩
	_px(ci, o.x + 4, o.y + 9, 6, 3, C_WOOD_EDGE)
	_px(ci, o.x + 5, o.y + 9, 4, 2, C_SHELL_DARK)


## 8x14 노란 산소 탱크 (sc = 도트 확대 배율)
func _draw_tank_icon(ci: CanvasItem, o: Vector2i, sc: int = 1) -> void:
	for r in [[2, -1, 4, 3, C_WOOD_EDGE], [3, 0, 2, 2, C_METAL], [0, 2, 8, 12, C_WOOD_EDGE],
			[1, 3, 6, 10, C_TANK], [2, 4, 1, 7, C_TANK_LIGHT], [1, 12, 6, 1, C_TANK_DARK],
			[6, 4, 1, 8, C_TANK_DARK]]:
		_px(ci, o.x + r[0] * sc, o.y + r[1] * sc, r[2] * sc, r[3] * sc, r[4])


# ───────────────────────── 미니맵 ─────────────────────────

func _build_minimap() -> void:
	_minimap = Control.new()
	_minimap.size = Vector2(MAP_SIZE, MAP_SIZE)
	_minimap.position = Vector2(_screen_size().x - MARGIN - MAP_SIZE, MARGIN)
	_minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_minimap.draw.connect(_draw_minimap)
	_root.add_child(_minimap)
	# 칸 중심 좌표의 바이옴 대표 물색 = 월드 배경과 같은 색
	for gy in GRID:
		for gx in GRID:
			_map_colors.append(OceanWorld.biome_of_cell(Vector2i(gx, gy)).color)


## 현재 코스의 활성 칸(OceanWorld.active_cols x active_rows)만 80x80 안에 꽉 차게 그린다.
## 1단계 2x2 면 한 칸이 40px 로 커져 내 위치와 구역이 크게 보인다.
func _draw_minimap() -> void:
	# 갈색 목재 테두리 (바깥 외곽선 1 + 나무 3 + 안쪽 외곽선 1)
	_draw_wood_panel(_minimap, Rect2i(0, 0, MAP_SIZE, MAP_SIZE))
	var inner := MAP_BORDER
	var area := MAP_CELL * GRID                     # 80px
	_px(_minimap, inner - 1, inner - 1, area + 2, area + 2, C_WOOD_EDGE)
	var cols := OceanWorld.active_cols
	var rows := OceanWorld.active_rows
	var bounds := OceanWorld.active_bounds

	# 활성 칸 — 바이옴 대표 색 (칸 경계는 반올림해 80px 를 빈틈없이 나눈다)
	for gy in rows:
		for gx in cols:
			var x0 := roundi(gx * area / float(cols))
			var x1 := roundi((gx + 1) * area / float(cols))
			var y0 := roundi(gy * area / float(rows))
			var y1 := roundi((gy + 1) * area / float(rows))
			var c := _map_colors[gy * GRID + gx]
			if OceanWorld.current_theme.theme_id == "forest":
				c = OceanWorld.current_theme.upper_bg_color.lerp(OceanWorld.current_theme.lower_bg_color, float(gy) / maxi(rows, 1) * 0.7)
			if (gx + gy) % 2 == 1:
				c = c.darkened(0.08)      # 칸 구분용 체크 무늬
			_px(_minimap, inner + x0, inner + y0, x1 - x0, y1 - y0, c)
	# 하늘 띠 (Y 0~140)
	var sky_h := maxi(1, roundi(140.0 / bounds.size.y * area))
	_px(_minimap, inner, inner, area, sky_h, OceanWorld.current_theme.sky_horizon_color)
	# 바닥 모래 띠 (심해까지 열린 경우는 심해 야광 점)
	if rows >= GRID:
		var row_h := area / float(rows)
		for p in [Vector2(0.09, 0.5), Vector2(0.29, 0.8), Vector2(0.51, 0.4), Vector2(0.72, 0.85), Vector2(0.9, 0.55)]:
			_px(_minimap, inner + roundi(p.x * area), inner + roundi((rows - 1 + p.y) * row_h), 1, 1, Color("7df9ff"))
	else:
		_px(_minimap, inner, inner + area - 2, area, 2, OceanWorld.current_theme.floor_color)

	if _diver == null:
		return
	# 다이버 위치 — 깜빡이는 빨간 픽셀 점 (외곽선 포함 4x4)
	if fmod(_time, 0.7) < 0.45:
		var pos := _diver.global_position
		var mx := inner + int(clampf(pos.x / bounds.size.x, 0.0, 1.0) * (area - 1))
		var my := inner + int(clampf(pos.y / bounds.size.y, 0.0, 1.0) * (area - 1))
		_px(_minimap, mx - 2, my - 2, 4, 4, Color("3a0a0a"))
		_px(_minimap, mx - 1, my - 1, 2, 2, Color("ff2e2e"))


# ───────────────────────── 소리: BGM · 음소거 ─────────────────────────

func _build_sound() -> void:
	_sync_bgm()
	_mute_btn = _make_button(Vector2(34, 34))
	_mute_btn.position = Vector2(_screen_size().x - MARGIN - MAP_SIZE - 40, MARGIN)
	_mute_btn.draw.connect(_draw_mute_button)
	_mute_btn.pressed.connect(func() -> void: _set_muted(not _is_muted()))
	_root.add_child(_mute_btn)
	_build_sound_bar()
	_set_muted(_is_muted())


## BGM 은 전역 BgmManager 하나가 맡는다: 캠프(대기화면·옷장·도감) = bgm_lobby, 탐험 중 = 테마 곡.
## 같은 곡이면 BgmManager 가 그대로 두므로 몇 번을 불러도 겹치거나 처음부터 다시 틀지 않는다.
func _sync_bgm() -> void:
	BgmManager.play_bgm("bgm_" + OceanWorld.current_theme.bgm_type if _diving_ui else "bgm_lobby")


## 웹(아이패드 사파리 등): 첫 터치/클릭/키에서 오디오를 깨운다 (한 번만). _input 은 GUI 보다 먼저 불리므로
## 설정 버튼 같은 UI 가 그 터치를 소비해도 여기서 먼저 처리된다.
## Master 음소거·0 dB 를 다시 맞추고, BGM 이 멈춰 있으면 다시 틀고, 사파리 TTS 엔진도 이 터치 안에서 깨운다.
func _input(event: InputEvent) -> void:
	_debug_input_event(event)
	if _audio_unlocked:
		return
	var pressed := (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey) \
		and event.is_pressed()
	if not pressed:
		return
	_audio_unlocked = true
	AudioServer.set_bus_volume_db(0, 0.0)
	AudioServer.set_bus_mute(0, _is_muted())
	if not OS.has_feature("web"):
		return
	BgmManager.resume()
	if _diver:
		_diver.prime_tts()


func _is_muted() -> bool:
	return bool(GameSettings.get_value("muted"))


## 전체 오디오 버스(Master)를 즉시 끄고 켠다 (설정은 저장)
func _set_muted(m: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), m)
	GameSettings.set_value("muted", m)                     # 설정 파일 (팝업 토글과 동기화)
	if _save and bool(_save.is_muted) != m:
		_save.set_muted(m)
	_mute_btn.queue_redraw()
	_apply_bgm_volume()


func _bgm_volume() -> float:
	return float(GameSettings.get_value("bgm_volume"))


## 설정 값이 바뀌면 BgmManager 가 최종 볼륨(슬라이더 × 덕킹)을 다시 계산한다.
func _apply_bgm_volume() -> void:
	BgmManager.refresh_volume()


## 소리 버튼 옆 음표 버튼 + 그 아래 열리는 굵은 BGM 볼륨 슬라이더 바 (캠프·탐험 공용)
func _build_sound_bar() -> void:
	_bgm_btn = _make_button(Vector2(34, 34))
	_bgm_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_bgm_btn.position = _mute_btn.position - Vector2(40, 0)
	_bgm_btn.name = "SettingsButton"
	_bgm_btn.draw.connect(_draw_gear_button)
	_bgm_btn.pressed.connect(_open_settings)
	_root.add_child(_bgm_btn)
	_sound_bar = Control.new()
	_sound_bar.size = SOUND_BAR
	_sound_bar.position = Vector2(_screen_size().x - MARGIN - SOUND_BAR.x, MARGIN + 40)
	_sound_bar.mouse_filter = Control.MOUSE_FILTER_STOP      # 바 위 터치로 다이버가 헤엄치지 않게
	_sound_bar.visible = false
	_sound_bar.draw.connect(func() -> void:
		_draw_wood_panel(_sound_bar, Rect2i(0, 0, int(SOUND_BAR.x), int(SOUND_BAR.y)))
		_draw_note(_sound_bar, Vector2i(9, 15)))
	_root.add_child(_sound_bar)
	var sl := _make_slider()
	sl.position = Vector2(32, 10)
	sl.size = Vector2(150, 32)
	sl.value = roundf(_bgm_volume() * 100.0)
	sl.value_changed.connect(_on_bgm_slider)
	_sound_bar.add_child(sl)
	_bgm_slider = sl
	_bgm_pct = _make_label("%d%%" % int(sl.value), FONT_S + 4, Color("fff3d6"), C_WOOD_EDGE, 4)
	_bgm_pct.position = Vector2(184, 10)
	_bgm_pct.size = Vector2(42, 32)
	_sound_bar.add_child(_bgm_pct)


## 굵은 나무 트랙 + 초록 채움 + 큼직한 금색 손잡이 슬라이더 (0~100, 손가락으로 잡기 쉽게)
func _make_slider() -> HSlider:
	var sl := HSlider.new()
	sl.min_value = 0
	sl.max_value = 100
	sl.step = 1
	sl.focus_mode = Control.FOCUS_NONE
	var track := StyleBoxFlat.new()
	track.bg_color = C_WOOD_EDGE
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	var fill := StyleBoxFlat.new()
	fill.bg_color = C_GREEN_LIGHT
	fill.content_margin_top = 6
	fill.content_margin_bottom = 6
	sl.add_theme_stylebox_override("slider", track)
	sl.add_theme_stylebox_override("grabber_area", fill)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill)
	var knob := Image.create(22, 28, false, Image.FORMAT_RGBA8)   # 손가락으로 잡기 쉬운 큼직한 금색 손잡이
	knob.fill(C_WOOD_EDGE)
	knob.fill_rect(Rect2i(2, 2, 18, 24), C_GOLD)
	knob.fill_rect(Rect2i(2, 2, 18, 4), C_TANK_LIGHT)
	for y in [11, 15, 19]:
		knob.fill_rect(Rect2i(7, y, 8, 1), C_TANK_DARK)
	var knob_tex := ImageTexture.create_from_image(knob)
	sl.add_theme_icon_override("grabber", knob_tex)
	sl.add_theme_icon_override("grabber_highlight", knob_tex)
	return sl


## 슬라이더를 움직이는 즉시 BGM 볼륨 반영, 저장은 손을 멈추고 0.5초 뒤 한 번
func _on_bgm_slider(v: float) -> void:
	GameSettings.set_value("bgm_volume", v / 100.0, false)
	if _save:
		_save.set_bgm_volume(v / 100.0, false)
	_apply_bgm_volume()
	_bgm_pct.text = "%d%%" % int(v)
	_bgm_save_t = 0.5
	_sound_bar_t = 4.0


func _update_sound_bar(delta: float) -> void:
	if _bgm_save_t >= 0.0:
		_bgm_save_t -= delta
		if _bgm_save_t < 0.0 and _save:
			_save.save_data()
	if _sound_bar and _sound_bar.visible and not (_bgm_slider.get_global_rect().has_point(_bgm_slider.get_global_mouse_position())
			and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		_sound_bar_t -= delta
		if _sound_bar_t <= 0.0:
			_sound_bar.visible = false
			_bgm_btn.queue_redraw()


func _draw_bgm_button() -> void:
	_draw_wood_panel(_bgm_btn, Rect2i(0, 0, 34, 34))
	if _sound_bar and _sound_bar.visible:
		_px(_bgm_btn, 0, 0, 34, 2, C_HILITE)
	_draw_note(_bgm_btn, Vector2i(10, 8))


## 8분음표 도트 (o = 왼쪽 위). 볼륨 0 이면 회색
func _draw_note(ci: CanvasItem, o: Vector2i) -> void:
	var c := Color("8a8f98") if _bgm_volume() <= 0.01 else Color("fff3d6")
	_px(ci, o.x + 9, o.y, 2, 14, c)
	_px(ci, o.x + 11, o.y, 5, 2, c)
	_px(ci, o.x + 14, o.y + 2, 2, 3, c)
	_px(ci, o.x + 3, o.y + 12, 7, 5, c)
	_px(ci, o.x + 4, o.y + 11, 5, 1, c)


## 목재 버튼 위 도트 스피커 + 소리 물결(켜짐) / 빨간 X(꺼짐)
func _draw_mute_button() -> void:
	_draw_wood_panel(_mute_btn, Rect2i(0, 0, 34, 34))
	var c := Color("fff3d6")
	_px(_mute_btn, 7, 13, 5, 8, c)                 # 스피커 몸통
	for i in 5:
		_px(_mute_btn, 12 + i, 11 - i, 1, 12 + i * 2, c)
	if _is_muted():
		for i in 7:
			_px(_mute_btn, 20 + i, 13 + i, 2, 2, Color("ff4d4d"))
			_px(_mute_btn, 26 - i, 13 + i, 2, 2, Color("ff4d4d"))
	else:
		_px(_mute_btn, 20, 14, 2, 6, c)
		_px(_mute_btn, 24, 11, 2, 12, c)


# ───────────────────────── 통합 설정 (톱니바퀴 → 팝업) ─────────────────────────
## 섹션·항목은 GameSettings.SECTIONS / SCHEMA / ORDER 데이터로 자동 생성된다.
## 새 항목 = GameSettings 스키마 한 줄. 새 컨트롤 종류 = _build_setting_<type>() + _refresh_setting_<type>() 함수 한 쌍.

const SETTINGS_PANEL := Vector2(460, 384)
const SETTINGS_ROW_H := 40
const SETTINGS_NAME_W := 150


## 목재 버튼 위 도트 톱니바퀴 (밝은 크림색, 가운데 구멍)
func _draw_gear_button() -> void:
	_draw_wood_panel(_bgm_btn, Rect2i(0, 0, 34, 34))
	if _settings_shield and _settings_shield.visible:
		_px(_bgm_btn, 0, 0, 34, 2, C_HILITE)
	_draw_gear(_bgm_btn, Vector2i(17, 17), Color("fff3d6"))


func _draw_gear(ci: CanvasItem, c: Vector2i, col: Color) -> void:
	for d: Vector2i in [Vector2i(0, -9), Vector2i(0, 9), Vector2i(-9, 0), Vector2i(9, 0)]:
		_px(ci, c.x + d.x - 2, c.y + d.y - 2, 4, 4, col)            # 위아래좌우 톱니
	for d: Vector2i in [Vector2i(-6, -6), Vector2i(6, -6), Vector2i(-6, 6), Vector2i(6, 6)]:
		_px(ci, c.x + d.x - 2, c.y + d.y - 2, 4, 4, col)            # 대각선 톱니
	_px(ci, c.x - 6, c.y - 4, 12, 8, col)                           # 몸통 (모서리 깎은 원)
	_px(ci, c.x - 4, c.y - 6, 8, 12, col)
	_px(ci, c.x - 2, c.y - 2, 4, 4, C_WOOD)                          # 가운데 구멍


func _settings_text(pair: Array) -> String:
	return str(pair[1] if _ui_en() else pair[0])


func _build_settings_popup() -> void:
	var sh := Control.new()
	sh.name = "SettingsPopup"
	sh.set_anchors_preset(Control.PRESET_FULL_RECT)
	sh.mouse_filter = Control.MOUSE_FILTER_STOP             # 팝업이 열린 동안 다이버·월드로 터치가 새지 않게
	sh.visible = false
	sh.draw.connect(func() -> void: sh.draw_rect(Rect2(Vector2.ZERO, sh.size), Color(0.02, 0.05, 0.12, 0.55)))
	sh.gui_input.connect(func(e: InputEvent) -> void:
		# 바깥(어두운 막)을 누르면 닫힌다. 마우스 누름만 본다: 아이패드 탭은 '에뮬레이션 마우스 누름 → 원래 터치'
		# 순서로 오는데, 마우스 누름으로 톱니 버튼이 팝업을 연 직후 같은 탭의 터치가 이 막에 닿아 바로 닫혔었다.
		if e is InputEventMouseButton and e.is_pressed():
			_close_settings()
		sh.accept_event())
	_root.add_child(sh)
	_settings_shield = sh

	var panel := Control.new()
	panel.name = "SettingsPanel"
	panel.size = SETTINGS_PANEL
	panel.mouse_filter = Control.MOUSE_FILTER_STOP          # 패널 안을 눌러도 닫히지 않게
	panel.draw.connect(func() -> void:
		_draw_wood_panel(panel, Rect2i(0, 0, int(SETTINGS_PANEL.x), int(SETTINGS_PANEL.y)))
		_px(panel, 12, 50, int(SETTINGS_PANEL.x) - 24, int(SETTINGS_PANEL.y) - 62, Color(0.95, 0.88, 0.72, 0.96))
		_draw_gear(panel, Vector2i(30, 26), C_GOLD))
	sh.add_child(panel)
	_settings_panel = panel
	sh.resized.connect(_center_settings_panel)
	_settings_title = _make_label("", FONT_L, Color("fff3d6"), C_WOOD_EDGE, 4)
	_settings_title.position = Vector2(48, 8)
	_settings_title.size = Vector2(300, 36)
	_settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	panel.add_child(_settings_title)
	var close := _make_button(Vector2(38, 38))
	close.name = "SettingsClose"
	close.position = Vector2(SETTINGS_PANEL.x - 48, 6)
	close.draw.connect(func() -> void:
		_draw_wood_panel(close, Rect2i(0, 0, 38, 38))
		for i in 12:                                         # 굵은 X
			_px(close, 12 + i, 12 + i, 3, 3, Color("fff3d6"))
			_px(close, 23 - i, 12 + i, 3, 3, Color("fff3d6")))
	close.pressed.connect(_close_settings)
	panel.add_child(close)

	var scroll := ScrollContainer.new()
	scroll.name = "SettingsScroll"
	scroll.position = Vector2(18, 54)
	scroll.size = Vector2(SETTINGS_PANEL.x - 36, SETTINGS_PANEL.y - 70)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "SettingsList"
	list.custom_minimum_size = Vector2(scroll.size.x - 14, 0)
	list.add_theme_constant_override("separation", 6)
	list.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(list)
	_build_parent_row(list, "parent.open", func() -> void: _report.open())
	if BackupPanel.available():
		_build_parent_row(list, "backup.open", func() -> void: _backup.open())
	for sec: Dictionary in GameSettings.SECTIONS:
		var keys: Array[String] = GameSettings.keys_in(str(sec.id))
		if keys.is_empty():
			continue
		var head := _make_label("", FONT_S + 3, Color("fff3d6"), C_WOOD_EDGE, 3)
		head.custom_minimum_size = Vector2(list.custom_minimum_size.x, 26)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		head.set_meta("section_title", sec.title)
		var head_bg := Control.new()                         # 섹션 머리띠 (진한 나무색)
		head_bg.custom_minimum_size = head.custom_minimum_size
		head_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head_bg.draw.connect(func() -> void: _px(head_bg, 0, 0, int(head_bg.size.x), 26, C_WOOD_GRAIN))
		head.position = Vector2(10, 0)
		head_bg.add_child(head)
		list.add_child(head_bg)
		_settings_widgets["@" + str(sec.id)] = {"type": "section", "label": head}
		for key in keys:
			list.add_child(_build_setting_row(key))
	_build_settings_test_section(list)
	_refresh_settings()


## 설정 맨 위: [부모님 화면]·[학습 기록 백업] 열기
func _build_parent_row(list: VBoxContainer, key: String, action: Callable) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, SETTINGS_ROW_H)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_theme_constant_override("separation", 6)
	var name_lb := _make_label("", FONT_S + 1, C_TEXT_DARK, Color(1, 1, 1, 0), 0)
	name_lb.custom_minimum_size = Vector2(SETTINGS_NAME_W, SETTINGS_ROW_H)
	name_lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(name_lb)
	var b := _shop_button(Vector2.ZERO, Vector2(110, 32))
	b.name = "ParentOpen" if key == "parent.open" else "BackupOpen"
	b.custom_minimum_size = Vector2(110, 32)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(action)
	row.add_child(b)
	list.add_child(row)
	_settings_widgets[key] = {"type": "parent", "name": name_lb, "button": b}


## 설정 맨 아래 [테스트]: 아기 동물 친구 6종 전체 해금 / 잠금 초기화 (도감 단어·코스튬은 건드리지 않는다)
func _build_settings_test_section(list: VBoxContainer) -> void:
	var head := _make_label("", FONT_S + 3, Color("fff3d6"), C_WOOD_EDGE, 3)
	head.custom_minimum_size = Vector2(list.custom_minimum_size.x, 26)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.set_meta("section_title", UI_TEXT["test.title"])
	var head_bg := Control.new()
	head_bg.custom_minimum_size = head.custom_minimum_size
	head_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_bg.draw.connect(func() -> void: _px(head_bg, 0, 0, int(head_bg.size.x), 26, C_WOOD_GRAIN))
	head.position = Vector2(10, 0)
	head_bg.add_child(head)
	list.add_child(head_bg)
	_settings_widgets["@test"] = {"type": "section", "label": head}
	for key: String in ["test.unlock", "test.reset"]:
		var row := HBoxContainer.new()
		row.name = "Setting_" + key
		row.custom_minimum_size = Vector2(0, SETTINGS_ROW_H)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_theme_constant_override("separation", 6)
		var name_lb := _make_label("", FONT_S + 1, C_TEXT_DARK, Color(1, 1, 1, 0), 0)
		name_lb.custom_minimum_size = Vector2(SETTINGS_NAME_W, SETTINGS_ROW_H)
		name_lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_child(name_lb)
		var b := _shop_button(Vector2.ZERO, Vector2(110, 32))
		b.custom_minimum_size = Vector2(110, 32)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func() -> void:
			if _save == null:
				return
			if key == "test.unlock":
				_close_settings()
				_save.debug_unlock_all_friends()             # 새로 열린 친구는 축하 팝업이 차례로 뜬다
				_save.debug_unlock_capture_costumes()        # 포획 세트 모자·망토도 (축하 팝업 + NEW)
			else:
				_save.debug_reset_friends()
				_save.debug_reset_capture_costumes()
				_friend_queue.clear()
				_sfx_pop.play()
			_refresh_shop())
		row.add_child(b)
		list.add_child(row)
		_settings_widgets[key] = {"type": "test", "name": name_lb, "button": b}


## 설정 한 줄: [이름 | 컨트롤]. 컨트롤은 스키마 type 으로 _build_setting_<type>() 을 불러 만든다.
func _build_setting_row(key: String) -> Control:
	var spec: Dictionary = GameSettings.SCHEMA[key]
	var row := HBoxContainer.new()
	row.name = "Setting_" + key
	row.custom_minimum_size = Vector2(0, SETTINGS_ROW_H)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_theme_constant_override("separation", 6)
	var name_lb := _make_label("", FONT_S + 1, C_TEXT_DARK, Color(1, 1, 1, 0), 0)
	name_lb.custom_minimum_size = Vector2(SETTINGS_NAME_W, SETTINGS_ROW_H)
	name_lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(name_lb)
	var w := {"type": str(spec.type), "name": name_lb}
	_settings_widgets[key] = w
	var m := "_build_setting_" + str(spec.type)
	if has_method(m):
		call(m, key, row, w)
	return row


func _build_setting_choice(key: String, row: HBoxContainer, w: Dictionary) -> void:
	var opts: Array = GameSettings.SCHEMA[key].options
	var btns: Array[Button] = []
	var bw := floorf((SETTINGS_PANEL.x - 36 - 14 - SETTINGS_NAME_W - 6 - 4 * (opts.size() - 1)) / opts.size())
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(box)
	for i in opts.size():
		var b := _shop_button(Vector2.ZERO, Vector2(bw, 32))
		b.custom_minimum_size = Vector2(bw, 32)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func() -> void:
			GameSettings.set_value(key, opts[i])
			_sfx_pop.play())
		box.add_child(b)
		btns.append(b)
	w["buttons"] = btns


func _build_setting_slider(key: String, row: HBoxContainer, w: Dictionary) -> void:
	var sl := _make_slider()
	sl.custom_minimum_size = Vector2(176, 32)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sl.value_changed.connect(func(v: float) -> void:
		if key == "bgm_volume":
			_on_bgm_slider(v)                                 # 예전 BGM 바와 같은 경로 (저장·표시 동기화)
		else:
			GameSettings.set_value(key, v / 100.0, false)
		(w.pct as Label).text = "%d%%" % int(v))
	row.add_child(sl)
	var pct := _make_label("", FONT_S + 2, C_TEXT_DARK, Color(1, 1, 1, 0), 0)
	pct.custom_minimum_size = Vector2(46, 32)
	row.add_child(pct)
	w["slider"] = sl
	w["pct"] = pct


func _build_setting_toggle(key: String, row: HBoxContainer, w: Dictionary) -> void:
	var b := _shop_button(Vector2.ZERO, Vector2(110, 32))
	b.custom_minimum_size = Vector2(110, 32)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void:
		if key == "muted":
			_set_muted(not _is_muted())                       # 미니맵 옆 스피커 버튼과 같은 경로
		else:
			GameSettings.set_value(key, not bool(GameSettings.get_value(key)))
		_sfx_pop.play())
	row.add_child(b)
	w["button"] = b


## 모든 설정 줄을 지금 값·언어로 다시 쓴다
func _refresh_settings() -> void:
	if _settings_title == null:
		return
	_settings_title.text = _settings_text(["설정", "Settings"])
	for key: String in _settings_widgets:
		var w: Dictionary = _settings_widgets[key]
		if w.type == "section":
			(w.label as Label).text = _settings_text((w.label as Label).get_meta("section_title"))
			continue
		if w.type == "test":
			(w.name as Label).text = tr_ui(key)
			_set_shop_button(w.button, tr_ui("test.do"), "green" if key == "test.unlock" else "gray", false)
			continue
		if w.type == "parent":
			(w.name as Label).text = tr_ui(key)
			_set_shop_button(w.button, tr_ui("parent.do"), "blue", false)
			continue
		(w.name as Label).text = _settings_text(GameSettings.SCHEMA[key].label)
		var m := "_refresh_setting_" + str(w.type)
		if has_method(m):
			call(m, key, w)


func _refresh_setting_choice(key: String, w: Dictionary) -> void:
	var spec: Dictionary = GameSettings.SCHEMA[key]
	var cur: Variant = GameSettings.get_value(key)
	var btns: Array = w.buttons
	for i in btns.size():
		var on: bool = spec.options[i] == cur
		_set_shop_button(btns[i], _settings_text(spec.option_labels[i]), "gold" if on else "blue", false)


func _refresh_setting_slider(key: String, w: Dictionary) -> void:
	var v := roundf(float(GameSettings.get_value(key)) * 100.0)
	(w.slider as HSlider).set_value_no_signal(v)
	(w.pct as Label).text = "%d%%" % int(v)


func _refresh_setting_toggle(key: String, w: Dictionary) -> void:
	var on := bool(GameSettings.get_value(key))
	_set_shop_button(w.button, _settings_text(["켜짐", "ON"] if on else ["꺼짐", "OFF"]),
			("gray" if key == "muted" else "green") if on else ("green" if key == "muted" else "gray"), false)


func _open_settings() -> void:
	if _diver and _diver.has_method("force_reset_input"):
		_diver.force_reset_input()                           # 헤엄치던 손가락 상태가 남지 않게
	if _world:
		_world.ui_paused = true                              # 숲 제한 시간 멈춤
	_refresh_settings()
	_settings_shield.visible = true
	_center_settings_panel()
	_root.move_child(_settings_shield, -1)                   # 캠프 패널·도구 메뉴보다 위
	_bgm_btn.queue_redraw()
	_sfx_pop.play()


func _center_settings_panel() -> void:
	if _settings_panel:
		_settings_panel.position = ((_screen_size() - SETTINGS_PANEL) * 0.5).round().max(Vector2.ZERO)


func _close_settings() -> void:
	if _settings_shield == null or not _settings_shield.visible:
		return
	_settings_shield.visible = false
	if _world:
		_world.ui_paused = false
	GameSettings.save()
	_bgm_btn.queue_redraw()


## 설정이 바뀌면(팝업·캠프 난이도·스피커 버튼 어디서든) 관련 UI·소리를 맞춘다
func _on_setting_changed(key: String, v: Variant) -> void:
	match key:
		"difficulty":
			_tier = int(v)
			for b in _tier_btns:
				b.queue_redraw()
		"muted":
			AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), bool(v))
			if _mute_btn:
				_mute_btn.queue_redraw()
			_apply_bgm_volume()
		"bgm_volume":
			_apply_bgm_volume()
			if _bgm_slider:
				_bgm_slider.set_value_no_signal(roundf(float(v) * 100.0))
	_refresh_settings()


# ───────────────────────── 보트 복귀 버튼 ─────────────────────────

func _build_return_button() -> void:
	_return_btn = _make_button(RETURN_SIZE)
	_return_btn.position = Vector2(_screen_size().x - MARGIN - MAP_SIZE, MARGIN + MAP_SIZE + 6)
	_return_btn.draw.connect(_draw_return_button)
	_return_btn.pressed.connect(_on_return_pressed)
	var lb := _make_label("", FONT_S, Color("fff3d6"), C_WOOD_EDGE, 4)
	lb.size = RETURN_SIZE
	lb.set_meta("fit_w", lb.size.x)
	_return_label = lb
	_return_btn.add_child(lb)
	_refresh_return_label()
	_root.add_child(_return_btn)


## 복귀 버튼 문구: 바다 = 보트 / 숲 = 캠프
func _refresh_return_label() -> void:
	if _return_label:
		_set_fit_text(_return_label, tr_ui("return." + _theme_id()))


func _draw_return_button() -> void:
	var r := Rect2i(Vector2i.ZERO, Vector2i(RETURN_SIZE))
	_draw_wood_panel(_return_btn, r)
	if _return_btn.get_draw_mode() == BaseButton.DRAW_PRESSED:
		_px(_return_btn, 1, 1, r.size.x - 2, r.size.y - 2, Color(0, 0, 0, 0.25))


func _on_return_pressed() -> void:
	if _diver == null:
		return
	_diver.reset_lighting()      # 심해 어둠 → 낮 시간 밝기
	var theme := _theme_id()
	_diver.return_to_boat()
	_set_diving_ui(false)
	if _world and _world.last_earned > 0:
		_show_banner(tr_ui("earned." + theme) % _world.last_earned, FONT_L)


# ───────────────────────── 도구 뱃지 ─────────────────────────

func _build_tool_badge() -> void:
	var f := PixelArtFactory.new()
	_tool_icons = {"harpoon": f.create_harpoon_texture(), "net": f.create_net_texture(),
		"bugnet": f.create_butterfly_net_texture(), "bow": f.create_forest_gear_texture("bow", 3)}
	var s := _screen_size()
	# 메뉴 바깥 터치 방패: 메뉴가 열린 동안만 화면 전체를 덮어 터치를 먹고 메뉴를 닫는다 (다이버 이동과 중복 처리 방지)
	_tool_shield = Control.new()
	_tool_shield.name = "ToolMenuShield"
	_tool_shield.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tool_shield.mouse_filter = Control.MOUSE_FILTER_STOP
	_tool_shield.visible = false
	_tool_shield.gui_input.connect(_on_tool_shield_input)
	_tool_shield.z_index = TOOL_Z - 2
	_root.add_child(_tool_shield)
	# 우측 하단 메인 도구 버튼 (지금 활성 도구 아이콘 + 이름)
	_tool_badge = _make_button(TOOL_SIZE)
	_tool_badge.name = "ToolButton"
	_tool_badge.pivot_offset = TOOL_SIZE * 0.5
	# 우측 하단 앵커: canvas_items + expand 로 뷰포트 크기가 나중에 바뀌어도(사파리 툴바·회전) 항상 우측 하단에 붙는다
	_anchor_bottom_right(_tool_badge, TOOL_SIZE, TOOL_INSET)
	_tool_badge.z_index = TOOL_Z
	(_tool_badge as Button).action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_tool_badge.gui_input.connect(_consume_tool_touch.bind(_tool_badge))
	_tool_badge.draw.connect(_draw_tool_badge)
	(_tool_badge as Button).pressed.connect(_toggle_tool_menu)
	_tool_label = _make_label("", FONT_S, Color("fff3d6"), C_WOOD_EDGE, 4)
	_tool_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_tool_label.position = Vector2(46, 0)
	_tool_label.size = Vector2(TOOL_SIZE.x - 64, TOOL_SIZE.y)
	_tool_badge.add_child(_tool_label)
	# 선택 팝업: [원거리 도구] / [근거리 도구] 두 칸
	_tool_menu = Control.new()
	_tool_menu.name = "ToolMenu"
	var menu_size := Vector2(TOOL_OPT.x + 12, 26 + TOOL_OPT.y * 2 + 10)
	_anchor_bottom_right(_tool_menu, menu_size, TOOL_INSET + Vector2(0, TOOL_SIZE.y + 6))   # 메인 버튼 바로 위
	_tool_menu.z_index = TOOL_Z - 1
	_tool_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	_tool_menu.gui_input.connect(_consume_tool_touch.bind(_tool_menu))
	_tool_menu.visible = false
	_tool_menu.draw.connect(func() -> void:
		_draw_wood_panel(_tool_menu, Rect2i(Vector2i.ZERO, Vector2i(_tool_menu.size))))
	var title := _make_label("", FONT_S, Color("fff3d6"), C_WOOD_EDGE, 4)
	title.position = Vector2(0, 3)
	title.size = Vector2(menu_size.x, 20)
	_tool_menu.add_child(_loc(title, "tool.pick"))
	for i in 2:
		var mode: String = ["ranged", "melee"][i]
		var b := _make_button(TOOL_OPT)
		b.name = "ToolOption_" + mode
		b.position = Vector2(6, 26 + i * (TOOL_OPT.y + 4))
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		b.draw.connect(_draw_tool_option.bind(b, mode))
		b.pressed.connect(_on_tool_option.bind(mode))
		b.gui_input.connect(_consume_tool_touch.bind(b))
		var nm := _make_label("", FONT_S + 2, C_TEXT_DARK, Color(1, 1, 1, 0), 0)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		nm.position = Vector2(62, 8)
		nm.size = Vector2(TOOL_OPT.x - 68, 24)
		b.add_child(nm)
		var tag := _make_label("", FONT_S, Color.WHITE, Color(0, 0, 0, 0.5), 3)
		tag.position = Vector2(62, 34)
		tag.size = Vector2(64, 18)
		b.add_child(tag)
		_tool_menu.add_child(b)
		_tool_opts[mode] = {"btn": b, "name": nm, "tag": tag}
	_root.add_child(_tool_menu)
	_root.add_child(_tool_badge)
	DebugInput.tool("tool UI built: badge=%s menu=%s screen=%s" % [_tool_badge.get_rect(), _tool_menu.get_rect(), s])


## 컨트롤을 부모(전체 화면 루트)의 우측 하단에 앵커로 붙인다: anchor 1,1 + 음수 오프셋 (inset = 안쪽 여백).
func _anchor_bottom_right(c: Control, sz: Vector2, inset: Vector2) -> void:
	c.anchor_left = 1.0
	c.anchor_top = 1.0
	c.anchor_right = 1.0
	c.anchor_bottom = 1.0
	c.offset_left = -inset.x - sz.x
	c.offset_top = -inset.y - sz.y
	c.offset_right = -inset.x
	c.offset_bottom = -inset.y
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN


## 도구 버튼·메뉴 위의 터치(ScreenTouch/Drag)는 여기서 소비해 다이버 이동(_unhandled_input)으로 새지 않게 한다.
## 마우스 버튼 이벤트는 건드리지 않는다 — Button 이 pressed 를 내야 하므로 (pressed 핸들러에서 따로 소비).
func _consume_tool_touch(ev: InputEvent, c: Control) -> void:
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag:
		c.accept_event()


## 도구 UI(방패 → 메뉴 → 버튼)를 HUD 트리 맨 위로 — 입력 순서도 그림 순서(z_index)와 같게 맞춘다.
func _raise_tool_ui() -> void:
	if _tool_badge == null:
		return
	_root.move_child(_tool_shield, -1)
	_root.move_child(_tool_menu, -1)
	_root.move_child(_tool_badge, -1)
	if _debug_panel:
		_root.move_child(_debug_panel, -1)


func _refresh_tool_label() -> void:
	if _tool_kind == "":
		return
	var lv := _diver.tool_level(_tool_kind) if _diver else 1
	_tool_label.text = "%s Lv.%d" % [tr_ui("tool." + _tool_kind), lv]
	if _tool_menu and _tool_menu.visible:
		_refresh_tool_menu()


## 메인 도구 버튼을 다이버의 활성 도구(테마 + 원거리/근거리 모드)에 맞춘다.
func _sync_tool_kind() -> void:
	if _diver == null:
		return
	_tool_kind = _diver.tool_kind_for()
	_refresh_tool_label()
	_tool_badge.queue_redraw()


func _draw_tool_badge() -> void:
	var r := Rect2i(Vector2i.ZERO, Vector2i(TOOL_SIZE))
	_draw_wood_panel(_tool_badge, r)
	if (_tool_badge as Button).get_draw_mode() == BaseButton.DRAW_PRESSED or (_tool_menu and _tool_menu.visible):
		_px(_tool_badge, 1, 1, r.size.x - 2, r.size.y - 2, Color(0, 0, 0, 0.2))
	var tex: Texture2D = _tool_icons.get(_tool_kind)
	if tex:
		var ts := tex.get_size()
		var at := (Vector2(24, TOOL_SIZE.y * 0.5) - ts * 0.5).round()
		_tool_badge.draw_texture(tex, at)
	# 메뉴가 열린다는 표시: 오른쪽 작은 위쪽 삼각형
	var tx := int(TOOL_SIZE.x) - 16
	var ty := int(TOOL_SIZE.y * 0.5) - 3
	for i in 5:
		_px(_tool_badge, tx + 4 - i, ty + i, 1 + i * 2, 1, Color("fff3d6"))


## 메뉴 한 칸: 아이콘(크게) + 이름·레벨 + [원거리]/[근거리] 꼬리표. 지금 쓰는 도구는 금색 테두리.
func _draw_tool_option(b: Button, mode: String) -> void:
	var w := int(TOOL_OPT.x)
	var h := int(TOOL_OPT.y)
	var on := _diver != null and _diver.tool_mode == mode
	_px(b, 0, 0, w, h, C_GOLD if on else C_WOOD_EDGE)
	_px(b, 2, 2, w - 4, h - 4, C_CARD_ON if on else C_CARD)
	if b.get_draw_mode() == BaseButton.DRAW_PRESSED:
		_px(b, 2, 2, w - 4, h - 4, Color(0, 0, 0, 0.12))
	_px(b, 6, 6, 48, 48, Color("d6f2ff") if mode == "ranged" else Color("dff5c8"))
	var kind := _diver.tool_kind_for(mode) if _diver else ""
	var tex: Texture2D = _tool_icons.get(kind)
	if tex:
		var ts := tex.get_size()
		var k := maxf(1.0, floorf(44.0 / maxf(ts.x, ts.y) * 2.0) / 2.0)
		var sz := ts * k
		b.draw_texture_rect(tex, Rect2((Vector2(30, 30) - sz * 0.5).round(), sz), false)
	var tag_c := Color("4a90d9") if mode == "ranged" else C_GREEN
	_px(b, 62, 34, 64, 18, C_WOOD_EDGE)
	_px(b, 63, 35, 62, 16, tag_c)


func _refresh_tool_menu() -> void:
	for mode: String in _tool_opts:
		var o: Dictionary = _tool_opts[mode]
		var kind := _diver.tool_kind_for(mode) if _diver else ""
		var lv := _diver.tool_level(kind) if _diver else 1
		(o.name as Label).text = "%s Lv.%d" % [tr_ui("tool." + kind), lv]
		(o.tag as Label).text = tr_ui("tool." + mode)
		(o.btn as Button).queue_redraw()


func _toggle_tool_menu() -> void:
	get_viewport().set_input_as_handled()                  # 이 탭은 도구 버튼 몫 — 다이버 이동으로 넘기지 않는다
	DebugInput.tool("ToolButton pressed (menu_visible=%s diving_ui=%s diver=%s)" % [
		_tool_menu.visible, _diving_ui, _diver != null])
	if _tool_menu.visible:
		_close_tool_menu()
		return
	if _diver == null or not _diving_ui:
		DebugInput.tool("menu not opened: not diving")
		return
	_refresh_tool_menu()
	_tool_shield.visible = true
	_tool_menu.visible = true
	_raise_tool_ui()                                       # 방패 → 메뉴 → 버튼 순으로 맨 위에 (단어판 등보다 위)
	DebugInput.tool("ToolMenu visible=%s rect=%s screen=%s" % [_tool_menu.visible,
		_tool_menu.get_global_rect(), _screen_size()])
	_diver.release_touch()                                 # 메뉴를 여는 터치가 유영 입력으로 이어지지 않게
	if _sfx_pop:
		_sfx_pop.play()
	_tool_badge.queue_redraw()
	DebugInput.trace("tool menu opened (mode=%s)" % _diver.tool_mode)


func _close_tool_menu() -> void:
	if _tool_menu == null or not _tool_menu.visible:
		return
	_tool_menu.visible = false
	_tool_shield.visible = false
	_tool_badge.queue_redraw()
	DebugInput.trace("tool menu closed")
	DebugInput.tool("ToolMenu visible=false")


## 메뉴 바깥 터치: 메뉴만 닫고 그 터치는 여기서 소비한다 (다이버가 헤엄치거나 조준하지 않게)
func _on_tool_shield_input(ev: InputEvent) -> void:
	var pressed := (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed) \
			or (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed)
	if pressed:
		DebugInput.trace("outside tap → close tool menu (consumed)")
		_close_tool_menu()
	_tool_shield.accept_event()


func _on_tool_option(mode: String) -> void:
	get_viewport().set_input_as_handled()
	if _diver == null:
		return
	DebugInput.tool("ToolOption_%s pressed → kind=%s" % [mode, _diver.tool_kind_for(mode)])
	_diver.set_tool_mode(mode)                             # 즉시 활성 도구 모드 전환
	_close_tool_menu()
	_sync_tool_kind()                                      # 메인 버튼 아이콘·이름 갱신
	_on_tool_used(_tool_kind)                              # 통! 반응
	if _sfx_pop:
		_sfx_pop.play()


func _on_tool_used(kind: String) -> void:
	_tool_kind = kind
	_refresh_tool_label()
	_tool_badge.visible = _diving_ui
	_tool_badge.queue_redraw()
	# 바뀔 때마다 살짝 통! 커졌다 돌아온다
	if _tool_pop:
		_tool_pop.kill()
	_tool_badge.scale = Vector2(1.15, 1.15)
	_tool_pop = create_tween()
	_tool_pop.tween_property(_tool_badge, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ───────────────────────── 입력 디버그 오버레이 ─────────────────────────

## 좌측 상단 구석 빠른 5연타 / F3 로 여닫는다. 단어 진행·입력 잠금·트윈 수를 실시간으로 보여 주고
## [Reset Input Lock] 으로 다이버의 모든 입력 잠금을 강제로 푼다.
func _build_debug_overlay() -> void:
	_debug_panel = Control.new()
	_debug_panel.name = "DebugOverlay"
	_debug_panel.position = Vector2(8, 40)
	_debug_panel.size = DEBUG_SIZE
	_debug_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_debug_panel.visible = false
	_debug_panel.draw.connect(func() -> void:
		_px(_debug_panel, 0, 0, int(DEBUG_SIZE.x), int(DEBUG_SIZE.y), Color("fff27a"))
		_px(_debug_panel, 2, 2, int(DEBUG_SIZE.x) - 4, int(DEBUG_SIZE.y) - 4, Color(0.05, 0.07, 0.1, 0.9)))
	_debug_label = _make_label("", FONT_S, Color.WHITE, Color.BLACK, 0)
	_debug_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_debug_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_debug_label.position = Vector2(8, 6)
	_debug_label.size = Vector2(DEBUG_SIZE.x - 16, DEBUG_SIZE.y - 54)
	_debug_panel.add_child(_debug_label)
	var reset := _debug_button("Reset Input Lock", Vector2(8, DEBUG_SIZE.y - 44), Vector2(180, 36), C_GREEN)
	reset.pressed.connect(_on_debug_reset)
	var close := _debug_button("Close", Vector2(DEBUG_SIZE.x - 108, DEBUG_SIZE.y - 44), Vector2(100, 36), C_BTN_GRAY)
	close.pressed.connect(_toggle_debug_overlay)
	_root.add_child(_debug_panel)


func _debug_button(text: String, pos: Vector2, sz: Vector2, c: Color) -> Button:
	var b := _make_button(sz)
	b.position = pos
	b.draw.connect(func() -> void:
		_px(b, 0, 0, int(sz.x), int(sz.y), Color.BLACK)
		_px(b, 2, 2, int(sz.x) - 4, int(sz.y) - 4, c.darkened(0.25) if b.get_draw_mode() == BaseButton.DRAW_PRESSED else c))
	var lb := _make_label(text, FONT_S, Color.WHITE, Color.BLACK, 3)
	lb.size = sz
	b.add_child(lb)
	_debug_panel.add_child(b)
	return b


func _toggle_debug_overlay() -> void:
	_debug_panel.visible = not _debug_panel.visible
	DebugInput.trace("debug overlay %s" % ("opened" if _debug_panel.visible else "closed"))
	if _debug_panel.visible:
		_root.move_child(_debug_panel, -1)
		_audit_mouse_filters()
		_update_debug_overlay()


func _on_debug_reset() -> void:
	if _diver:
		_diver.force_reset_input()
	_close_tool_menu()
	if _sound_bar:
		_sound_bar.visible = false
	_tip.visible = false
	DebugInput.trace("Reset Input Lock pressed")
	_update_debug_overlay()


func _update_debug_overlay() -> void:
	var lines: PackedStringArray = []
	if _world:
		var r: Dictionary = _world.current_round
		lines.append("word: %s (%s) lang=%s" % [r.get("display", "-"), r.get("word", "-"), r.get("lang", "-")])
		lines.append("slots: %s" % _world.debug_slots())
		if _world.time_left >= 0.0:
			lines.append("time_left: %.1f" % _world.time_left)
	if _diver:
		var d: Dictionary = _diver.debug_state()
		lines.append("is_diving=%s  entering=%s" % [d.is_diving, d.entering])
		lines.append("input_locked(is_attacking)=%s  %.2fs" % [d.is_attacking, d.attack_t])
		lines.append("touch_held=%s idx=%d  chest_target=%s" % [d.touch_held, d.held_index, d.chest_target])
		lines.append("target=%s  tool=%s (%s)" % [d.target, d.tool_kind, d.tool_mode])
	lines.append("active tweens=%d  tool_menu=%s" % [get_tree().get_processed_tweens().size(),
		_tool_menu != null and _tool_menu.visible])
	lines.append("last touch UI: %s" % _last_touch_ui)
	_debug_label.text = "\n".join(lines)


## 터치 로그 + 좌측 상단 5연타 / F3 감지 (GUI 보다 먼저 보고, 이벤트는 소비하지 않는다)
func _debug_input_event(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k and k.pressed and not k.echo and k.keycode == KEY_F3:
		_toggle_debug_overlay()
		return
	var t := event as InputEventScreenTouch
	if t == null or not t.pressed:
		return
	var ui := _control_at(t.position)
	_last_touch_ui = str(ui.name) if ui else "(world)"
	DebugInput.trace("touch idx=%d pos=%s → %s" % [t.index, t.position.round(),
		str(_root.get_path_to(ui)) if ui else "(world: no UI intercept)"])
	if t.position.x <= DEBUG_CORNER and t.position.y <= DEBUG_CORNER:
		_dbg_taps = _dbg_taps + 1 if _time - _dbg_last <= SECRET_GAP else 1
		_dbg_last = _time
		if _dbg_taps >= SECRET_TAPS:
			_dbg_taps = 0
			_toggle_debug_overlay.call_deferred()


## pos 에서 터치를 가로챌(mouse_filter 가 IGNORE 가 아닌) 가장 위의 HUD 컨트롤 (없으면 null)
func _control_at(pos: Vector2) -> Control:
	return _find_control_at(_root, pos)


func _find_control_at(n: Node, pos: Vector2) -> Control:
	for i in range(n.get_child_count() - 1, -1, -1):
		var c := n.get_child(i) as Control
		if c == null or not c.is_visible_in_tree():
			continue
		var hit := _find_control_at(c, pos)
		if hit:
			return hit
		if c.mouse_filter != Control.MOUSE_FILTER_IGNORE and c.get_global_rect().has_point(pos):
			return c
	return null


## 지금 보이는 HUD 중 터치를 받는(STOP/PASS) 컨트롤 전수 목록을 로그로 남긴다 (알림·팝업이 터치를 가로채는지 점검).
func _audit_mouse_filters() -> void:
	var found: PackedStringArray = []
	var stack: Array[Node] = [_root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		var c := n as Control
		if c and c != _root and c.is_visible_in_tree() and c.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			found.append("%s%s" % [_root.get_path_to(c), c.get_global_rect()])
	DebugInput.trace("mouse_filter audit (visible, not IGNORE): %d → %s" % [found.size(), ", ".join(found)])


# ───────────────────────── 단어 조립 패널 (상단 중앙) ─────────────────────────

func _build_word_panel() -> void:
	_word_panel = _make_button(Vector2(200, WORD_PANEL_H))
	_word_panel.name = "WordPanel"
	_word_panel.draw.connect(_draw_word_panel)
	_word_panel.pressed.connect(_on_word_panel_pressed)
	_word_panel.gui_input.connect(_on_word_panel_gui_input)
	_progress_label = _make_label("", FONT_S, Color("fff3d6"), C_WOOD_EDGE, 4)
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_progress_label.position = Vector2(WORD_PAD, 4)
	_progress_label.size = Vector2(110, 22)
	_word_panel.add_child(_progress_label)
	_word_panel.visible = false
	_root.add_child(_word_panel)


func _on_round_started(round_data: Dictionary, word_no: int, goal: int) -> void:
	for lb in _slot_labels:
		lb.queue_free()
	_slot_labels.clear()
	var syllables: Array = round_data.syllables
	var n := syllables.size()
	# 긴 영어 단어(SEAHORSE 8자 등)는 최대 폭 안에 들도록 간격 → 슬롯 크기 순으로 줄인다
	_slot_size = SLOT
	_slot_gap = SLOT_GAP
	var room := mini(WORD_PANEL_MAX_W, int(_word_panel_gap().y - _word_panel_gap().x)) - WORD_PAD * 2
	var pic_w := PIC_SIZE + SLOT_GAP
	_pic_side = n * PIC_SIDE_MIN_SLOT + (n - 1) * SLOT_MIN_GAP + pic_w <= room
	if _pic_side:
		room -= pic_w
	if n * SLOT + (n - 1) * SLOT_GAP > room:
		_slot_gap = SLOT_MIN_GAP
		_slot_size = mini(SLOT, floori(float(room - (n - 1) * _slot_gap) / n))
	var font := maxi(18, roundi(FONT_LEARN * float(_slot_size) / SLOT))
	var w := maxi(200, n * _slot_size + (n - 1) * _slot_gap + (pic_w if _pic_side else 0) + WORD_PAD * 2)
	_word_panel.size = Vector2(w, WORD_PANEL_H)
	_place_word_panel()
	var x0 := _slot_x0(w, n)
	for i in n:
		var lb := _make_label(syllables[i], font, Color.WHITE, Color.BLACK, 0)
		lb.set_meta("syl", str(syllables[i]))
		lb.add_theme_font_override("font", LEARN_FONT)
		lb.position = Vector2(x0 + i * (_slot_size + _slot_gap), _slot_y())
		lb.size = Vector2(_slot_size, _slot_size)
		_word_panel.add_child(lb)
		_slot_labels.append(lb)
	_progress_text = tr_ui("word.no") % [word_no, goal]
	_progress_label.text = _progress_text
	_progress_label.add_theme_color_override("font_color", Color("fff3d6"))
	_word_panel.visible = _diving_ui
	_finish_btn.visible = false
	_guide_stage = 0
	if _save and bool(GameSettings.get_value("hide_known")):
		_guide_stage = mini(int(_save.word_stat(round_data.word, str(round_data.get("lang", "ko"))).level), GUIDE_SOUND_ONLY)
	_refresh_word_panel()
	_speak_target_word({"delay": ROUND_VOICE_DELAY, "group": "round"})   # 새 단어는 바로 한 번 읽어 준다


## 틀리거나 힌트가 나오면 이번 판 동안 글자 힌트를 한 단계 쉽게 한다
func _ease_guide() -> void:
	if _guide_stage > 0:
		_guide_stage -= 1
		_refresh_word_panel()


## 아직 못 잡은 칸에 보여 줄 글자. 0단계 = 글자 전부 / 1단계 = 한 칸 걸러 (한 글자 단어는 첫소리만) / 2단계부터 = ?
func _guide_text(i: int) -> String:
	var syl := str(_slot_labels[i].get_meta("syl"))
	if _guide_stage == 0:
		return syl
	if _guide_stage == 1:
		var jamo := WordDatabase.split_syllable(syl)
		if _slot_labels.size() == 1 and not jamo.is_empty():
			return WordDatabase.CHO[jamo[0]]
		if i % 2 == 0:
			return syl
	return "?"


## 3단계(소리만): 단어를 완성할 때까지 그림도 가린다
func _picture_hidden() -> bool:
	return _guide_stage >= GUIDE_SOUND_ONLY and _world != null and _world.slot_filled.has(false)


## 이번 판 목표 단어 전체를 학습 언어로 읽는다 (판 시작 / 단어판 터치). 다시 부르면 끊고 새로 읽는다.
func _speak_target_word(opts: Dictionary = {}) -> void:
	var word: String = _world.current_round.word
	var en := str(_world.current_round.get("lang", "ko")) == "en"
	opts["source"] = "panel"
	_diver.speak_syllable(WordDatabase.english_for(word) if en else word, "en" if en else "ko", opts)


## 단어 패널이 들어갈 가로 구간 (x=왼쪽 끝, y=오른쪽 끝): 바이옴 뱃지 오른쪽 ~ 소리 버튼 왼쪽.
## 뱃지 글자는 바이옴마다 바뀌므로 24px 여유를 더 둔다.
func _word_panel_gap() -> Vector2:
	var left := _badge.position.x + maxf(_badge.size.x + 24.0, 170.0) + 6.0
	var right := (_bgm_btn.position.x if _bgm_btn else _mute_btn.position.x) - 6.0
	return Vector2(left, right)


## 화면 가운데에 두되, 뱃지·소리 버튼과 겹치면 빈 구간 안으로 민다
func _place_word_panel() -> void:
	if _word_panel == null:
		return
	var gap := _word_panel_gap()
	var w := _word_panel.size.x
	var x := roundf((_screen_size().x - w) * 0.5)
	x = clampf(x, gap.x, maxf(gap.x, gap.y - w))
	_word_panel.position = Vector2(x, WORD_PANEL_Y)
	if _tip and _tip.visible:
		_tip.position.y = _word_panel.position.y + _word_panel.size.y + 8


func _slot_x0(w: int, n: int) -> int:
	var pic_w := PIC_SIZE + SLOT_GAP if _pic_side else 0
	return (w + pic_w - (n * _slot_size + (n - 1) * _slot_gap)) >> 1


## 슬롯이 줄어들어도 기본 슬롯 줄의 세로 가운데에 맞춘다
func _slot_y() -> int:
	return SLOT_Y + ((SLOT - _slot_size) >> 1)


## i 번째 칸이 채워졌는가 (자유 순서 포획)
func _slot_done(i: int) -> bool:
	return _world != null and i < _world.slot_filled.size() and _world.slot_filled[i]


## 슬롯 글자 색: 잡은 음절 = 진한 글자, 아직 못 잡은 칸 = 처음부터 전체 단어를 반투명 가이드 글자로
func _refresh_word_panel() -> void:
	for i in _slot_labels.size():
		var lb := _slot_labels[i]
		lb.visible = true
		lb.text = str(lb.get_meta("syl")) if _slot_done(i) else _guide_text(i)
		lb.add_theme_color_override("font_color", Color("0e3a4a") if _slot_done(i) else Color(1, 1, 1, GUIDE_ALPHA))
	_word_panel.queue_redraw()


func _draw_word_panel() -> void:
	var w := int(_word_panel.size.x)
	_draw_wood_panel(_word_panel, Rect2i(0, 0, w, WORD_PANEL_H))
	# 이번 탐험에서 얻은 진주 (오른쪽 위)
	var pearls := _world.course_pearls if _world else 0
	for i in mini(pearls, 6):
		_word_panel.draw_texture(_cur_tex(), Vector2(w - WORD_PAD - 16 - i * 14, 6))
	# 음절 슬롯
	var next := _world.next_index if _world else 0
	var n := _slot_labels.size()
	var x0 := _slot_x0(w, n)
	_draw_word_picture(w, x0)
	var sz := _slot_size                                   # 이번 판 슬롯 크기 (글자 수에 따라 축소)
	for i in n:
		var x := x0 + i * (sz + _slot_gap)
		var y := _slot_y()
		if _slot_done(i):                                  # 잡은 음절: 밝은 민트
			_px(_word_panel, x, y, sz, sz, Color("16424a"))
			_px(_word_panel, x + 2, y + 2, sz - 4, sz - 4, C_SLOT_DONE)
			_px(_word_panel, x + 2, y + 2, sz - 4, 3, C_SLOT_DONE_HI)
		elif i == next:                                    # 지금 찾을 음절: 반짝이는 노란 테두리
			var a := 0.55 + 0.45 * sin(_time * 4.0) + _hint_flash
			_px(_word_panel, x - 2, y - 2, sz + 4, sz + 4, Color(1.0, 0.88, 0.3, clampf(a, 0.0, 1.0)))
			_px(_word_panel, x + 1, y + 1, sz - 2, sz - 2, C_SLOT_NOW)
		else:                                              # 아직 순서가 아닌 음절: 차분한 어두운 칸
			_px(_word_panel, x, y, sz, sz, C_SLOT_EDGE)
			_px(_word_panel, x + 2, y + 2, sz - 4, sz - 4, C_SLOT_LATER)


## 목표 단어 그림 (도감 스티커): 글을 못 읽어도 무엇을 찾는지 알 수 있게. 누르면 단어 전체 발음.
func _draw_word_picture(w: int, x0: int) -> void:
	var tex: Texture2D = _dex_tex(_dex_icons, str(_world.current_round.get("word", ""))) if _world else null
	if tex == null:
		return
	if not _pic_side:
		_px(_word_panel, (w >> 1) - 15, 1, 30, 28, Color("fff6dc"))
		if _picture_hidden():
			_draw_speaker(_word_panel, Vector2i((w >> 1) - 10, 4), 1)
			return
		_word_panel.draw_texture_rect(tex, Rect2((w >> 1) - 13, 2, 26, 26), false)
		return
	var x := x0 - SLOT_GAP - PIC_SIZE
	_px(_word_panel, x, SLOT_Y, PIC_SIZE, PIC_SIZE, C_WOOD_EDGE)
	_px(_word_panel, x + 2, SLOT_Y + 2, PIC_SIZE - 4, PIC_SIZE - 4, Color("fff6dc"))
	if _picture_hidden():
		_draw_speaker(_word_panel, Vector2i(x + 5, SLOT_Y + 6), 2)
		return
	_word_panel.draw_texture_rect(tex, Rect2(x + 3, SLOT_Y + 3, 42, 42), false)


## 스피커 도트 (19x20 × sc): "소리를 듣고 찾아요"
func _draw_speaker(ci: CanvasItem, o: Vector2i, sc: int) -> void:
	var c := Color("16424a")
	for r: Rect2i in [Rect2i(0, 7, 4, 6), Rect2i(4, 4, 3, 12), Rect2i(7, 1, 3, 18), Rect2i(12, 6, 2, 8), Rect2i(16, 3, 2, 14)]:
		_px(ci, o.x + r.position.x * sc, o.y + r.position.y * sc, r.size.x * sc, r.size.y * sc, c)


## 패널 터치: 이미 채운 칸을 누르면 그 한 글자만, 그 밖(빈 칸·단어판 여백)은 목표 단어 전체 발음 ('쪼개 듣기').
## 같은 칸/단어를 다시 누르면 발음 큐가 기다리지 않고 즉시 새로 읽는다 (source).
func _on_word_panel_pressed() -> void:
	if _world == null or _diver == null or _world.current_round.is_empty():
		return
	if _time - _panel_forward_t < 0.4:
		return                                             # 이 터치는 단어판 아래 생물 조준으로 넘겼다
	var i := _slot_at(_panel_press_pos)
	if i >= 0 and _slot_done(i):
		var syl: String = str(_world.current_round.syllables[i])
		_diver.speak_syllable(syl, "ko", {"source": "slot:%d" % i})
		_pop_slot(i)
		return
	_speak_target_word()
	_hint_flash = 0.5


## 단어판 안 좌표 → 슬롯 번호 (칸 사이 틈의 절반까지 그 칸으로 친다). 없으면 -1.
func _slot_at(local: Vector2) -> int:
	var n := _slot_labels.size()
	if n == 0:
		return -1
	var x0 := _slot_x0(int(_word_panel.size.x), n)
	var y := _slot_y()
	if local.y < y - 6 or local.y > y + _slot_size + 6:
		return -1
	var pitch := _slot_size + _slot_gap
	var i := floori((local.x - x0 + _slot_gap * 0.5) / pitch)
	return i if i >= 0 and i < n else -1


func _pop_slot(i: int) -> void:
	var lb := _slot_labels[i]
	lb.pivot_offset = lb.size * 0.5
	lb.scale = Vector2(1.3, 1.3)
	create_tween().tween_property(lb, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## 단어판(상단) 바로 아래로 날아든 글자 생물(숲 나비 등)은 단어판에 가려 터치가 안 먹던 문제:
## 누른 곳 아래에 생물이 있으면 다시 듣기 대신 그 생물을 조준한다.
func _on_word_panel_gui_input(ev: InputEvent) -> void:
	var pressed := (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed) \
			or (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed
				and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
	if not pressed or _diver == null or not _diver.is_diving:
		return
	_panel_press_pos = ev.get("position") as Vector2
	var screen: Vector2 = _word_panel.get_global_transform() * _panel_press_pos
	var c := _diver.creature_at(_diver.get_canvas_transform().affine_inverse() * screen)
	if c == null:
		return
	_word_panel.accept_event()
	if _time - _panel_forward_t < 0.1:
		return                                             # 터치·마우스 에뮬레이션 이중 이벤트
	_panel_forward_t = _time
	DebugInput.trace("word panel tap forwarded to creature '%s' under panel" % c.syllable)
	_diver.set_target_creature(c)


## 글자가 index 칸에 안착: 그 칸 글자가 뿅 커졌다 돌아온다.
func _on_syllable_captured(_word: String, index: int) -> void:
	_refresh_word_panel()
	if index < 0 or index >= _slot_labels.size():
		return
	var lb := _slot_labels[index]
	lb.pivot_offset = lb.size * 0.5
	lb.scale = Vector2(1.6, 1.6)
	create_tween().tween_property(lb, "scale", Vector2.ONE, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## 오답 포획: 다정한 비교 안내 말풍선 (패널티 없음)
func _on_wrong_captured(caught: String, expected: String) -> void:
	if expected == "":
		return
	_ease_guide()
	if caught.unicode_at(0) < 0x80:
		_show_tip("Oops, that's '%s'! Let's find '%s'!" % [caught, expected])
	else:
		_show_tip("앗, '%s'%s! '%s'%s 찾아볼까요?" % [caught,
				"이에요" if WordDatabase.has_final(caught) else "예요",
				expected, "을" if WordDatabase.has_final(expected) else "를"])
	_hint_flash = 0.5


# ───────────────────────── 안내 말풍선 (단어 패널 아래) ─────────────────────────

func _build_tip() -> void:
	_tip = Control.new()
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.draw.connect(func() -> void:
		var r := Rect2(Vector2.ZERO, _tip.size)
		_tip.draw_rect(r, C_WOOD_EDGE)
		_tip.draw_rect(r.grow(-2), Color("fff6dc"))
		var cx := roundf(_tip.size.x * 0.5)             # 위쪽 꼬리 (단어 패널을 가리킴)
		for k in 4:
			_tip.draw_rect(Rect2(cx - 4 + k, -4 + k, 8 - k * 2, 1), C_WOOD_EDGE if k == 0 else Color("fff6dc")))
	_tip_label = _make_label("", FONT_L, C_TEXT_DARK, Color.WHITE, 0)
	_tip.add_child(_tip_label)
	_tip.visible = false
	_root.add_child(_tip)


func _show_tip(text: String) -> void:
	_tip_label.text = text
	var ls := _tip_label.get_minimum_size()
	var sz := Vector2(ceilf(ls.x) + 28, ceilf(ls.y) + 14)
	_tip.size = sz
	_tip_label.size = sz
	_tip.pivot_offset = Vector2(sz.x * 0.5, 0)
	_tip.position = Vector2(roundf((_screen_size().x - sz.x) * 0.5),
			_word_panel.position.y + _word_panel.size.y + 8)
	_tip.visible = true
	_tip.modulate.a = 1.0
	_tip.scale = Vector2(0.7, 0.7)
	if _tip_tw:
		_tip_tw.kill()
	_tip_tw = create_tween()
	_tip_tw.tween_property(_tip, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tip_tw.tween_interval(2.2)
	_tip_tw.tween_property(_tip, "modulate:a", 0.0, 0.3)
	_tip_tw.tween_callback(func() -> void: _tip.visible = false)


# ───────────────────────── 단어 완성 배너 ─────────────────────────

func _build_banner() -> void:
	_banner = Control.new()
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.draw.connect(func() -> void:
		_draw_wood_panel(_banner, Rect2i(Vector2i.ZERO, Vector2i(_banner.size))))
	_banner_label = _make_label("", 48, Color("fff27a"), C_WOOD_EDGE, 8)
	_banner.add_child(_banner_label)
	_banner.visible = false
	_root.add_child(_banner)


func _on_word_completed(word: String, _word_no: int, _goal: int) -> void:
	_refresh_word_panel()
	if _world:
		word = str(_world.current_round.get("display", word))     # 영어 탐험이면 영어 철자
	if _world and _world.last_mastered_bonus > 0:
		_show_banner((tr_ui("word.done") % word) + "\n" + tr_ui("word.star") % _world.last_mastered_bonus, FONT_L)
	elif _world and _world.last_word_was_new:
		_show_banner((tr_ui("word.done") % word) + "\n" + tr_ui("word.new"), FONT_L)
	else:
		_show_banner(tr_ui("word.done") % word, 48)


## 화면 가운데 위쪽 목재 축하 배너 (뿅 커졌다가 1.2초 뒤 사라짐)
func _show_banner(text: String, font_size: int) -> void:
	_banner_label.text = text
	_banner_label.add_theme_font_size_override("font_size", font_size)
	var ls := _banner_label.get_minimum_size()
	var sz := Vector2(ceilf(ls.x) + 48, maxf(76.0, ceilf(ls.y) + 28.0))
	_banner.size = sz
	_banner.pivot_offset = sz * 0.5
	_banner.position = ((_screen_size() - sz) * 0.5 + Vector2(0, -80)).round()   # 고양이·반짝임이 가려지지 않게 위로
	_banner_label.size = sz
	_banner.visible = true
	_banner.modulate.a = 1.0
	_banner.scale = Vector2(0.6, 0.6)
	if _banner_tw:
		_banner_tw.kill()
	_banner_tw = create_tween()
	_banner_tw.tween_property(_banner, "scale", Vector2.ONE, 0.3) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tw.tween_interval(0.9)
	_banner_tw.tween_property(_banner, "modulate:a", 0.0, 0.3)
	_banner_tw.tween_callback(func() -> void: _banner.visible = false)


# ───────────────────────── 완주 버튼 ─────────────────────────

func _build_finish_button() -> void:
	_finish_btn = _make_button(FINISH_SIZE)
	_finish_btn.position = Vector2(roundf((_screen_size().x - FINISH_SIZE.x) * 0.5), 8)
	_finish_btn.pivot_offset = FINISH_SIZE * 0.5
	_finish_btn.draw.connect(_draw_finish_button)
	_finish_btn.pressed.connect(_on_finish_pressed)
	var top := _make_label("", FONT_L, Color.WHITE, Color("5a3a0a"), 6)
	top.position = Vector2(0, 6)
	top.size = Vector2(FINISH_SIZE.x, 30)
	_finish_btn.add_child(_loc(top, "finish"))
	_finish_sub = _make_label("", FONT_S, Color("4a2a06"), Color(1, 1, 1, 0.5), 2)
	_finish_sub.position = Vector2(0, 38)
	_finish_sub.size = Vector2(FINISH_SIZE.x, 20)
	_finish_btn.add_child(_finish_sub)
	_finish_bonus = _make_label("", FONT_S, Color("b8140f"), Color(1, 1, 1, 0.7), 3)
	_finish_bonus.position = Vector2(0, 56)
	_finish_bonus.size = Vector2(FINISH_SIZE.x, 18)
	_finish_btn.add_child(_finish_bonus)
	_finish_btn.visible = false
	_root.add_child(_finish_btn)


func _on_course_completed(reward: int, bonus: int = 0) -> void:
	_finish_bonus.text = tr_ui("finish.bonus") % bonus if bonus > 0 else ""
	_word_panel.visible = false
	_finish_sub.text = tr_ui("finish." + _theme_id()) % reward
	_finish_btn.visible = _diving_ui


func _draw_finish_button() -> void:
	var w := int(FINISH_SIZE.x)
	var h := int(FINISH_SIZE.y)
	var pressed := _finish_btn.get_draw_mode() == BaseButton.DRAW_PRESSED
	_px(_finish_btn, 0, 0, w, h, Color("5a3a0a"))
	_px(_finish_btn, 2, 2, w - 4, h - 4, Color("e0a422") if pressed else C_GOLD)
	_px(_finish_btn, 2, 2, w - 4, 4, Color("fff0a8"))
	_px(_finish_btn, 2, h - 7, w - 4, 5, Color("c98a12"))
	# 반짝이는 별 도트 (번갈아 깜빡임)
	var stars := [Vector2i(14, 12), Vector2i(w - 18, 14), Vector2i(26, h - 18), Vector2i(w - 30, h - 16)]
	for i in stars.size():
		if fmod(_time * 2.0 + i * 0.5, 2.0) < 1.2:
			var st: Vector2i = stars[i]
			_px(_finish_btn, st.x - 1, st.y - 4, 2, 10, Color.WHITE)
			_px(_finish_btn, st.x - 4, st.y - 1, 10, 2, Color.WHITE)
	_finish_btn.draw_texture(_cur_tex(), Vector2(w - 44, 40))


## 숲 탐험 제한 시간 끝: 안내 배너 뒤 캠프로 돌아간다 (모은 보물 도토리는 정산된다)
func _on_time_up() -> void:
	_show_banner(tr_ui("time_up"), FONT_L)
	await get_tree().create_timer(1.6).timeout
	if _diving_ui and _diver and _diver.is_diving:
		_on_return_pressed()


func _is_forest_theme() -> bool:
	return OceanWorld.current_theme.theme_id == "forest"


## 지금 테마의 재화 아이콘 (바다 진주 / 숲 도토리)
func _cur_tex(theme: String = "") -> ImageTexture:
	var forest := _is_forest_theme() if theme == "" else theme == "forest"
	return _acorn_tex if forest else _pearl_tex


func _cur_name(theme: String = "") -> String:
	return tr_ui("cur." + (theme if theme != "" else _theme_id()))


## 가격 버튼 문구: "진주 3개" / "Buy 3"
func _price_text(n: int, theme: String = "") -> String:
	return tr_ui("btn.price") % n if _ui_en() else tr_ui("btn.price") % [_cur_name(theme), n]


func _theme_id() -> String:
	return OceanWorld.current_theme.theme_id


func _on_finish_pressed() -> void:
	if _diver == null:
		return
	_diver.return_to_boat()       # 보트 위로 복귀 → OceanWorld 가 진주 정산
	_set_diving_ui(false)


# ───────────────────────── 해상 캠프 오버레이 ─────────────────────────

func _build_camp() -> void:
	var s := _screen_size()
	_camp = Control.new()
	_camp.set_anchors_preset(Control.PRESET_FULL_RECT)
	_camp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_camp)

	# 화면 아래쪽 중앙 목재 패널 (위쪽의 보트·다이버가 가려지지 않게)
	_camp_panel = Control.new()
	_camp_panel.size = PANEL_SIZE
	_camp_panel.position = Vector2(roundf((s.x - PANEL_SIZE.x) * 0.5), s.y - PANEL_SIZE.y - 10)
	_camp_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_camp_panel.draw.connect(_draw_camp_panel)
	_camp.add_child(_camp_panel)

	# 탭 버튼 3개
	for i in TAB_COUNT:
		var tb := _make_button(TAB_SIZE)
		tb.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		tb.position = Vector2(12 + TAB_ORDER[i] * (TAB_SIZE.x + 6), 8)
		tb.draw.connect(_draw_tab.bind(tb, i))
		tb.pressed.connect(_set_tab.bind(i))
		var lb := _make_label("", 18, Color("fff3d6"), C_WOOD_EDGE, 5)
		lb.size = TAB_SIZE
		tb.add_child(_loc(lb, "tab.%d" % i))
		_camp_panel.add_child(tb)
		_tab_btns.append(tb)

	# 누적 진주 (우측 상단, 아이콘은 패널 draw 에서) — 어느 탭에서나 보인다
	_pearl_label = _make_label("", FONT_S, Color("fff3d6"), C_WOOD_EDGE, 4)
	_pearl_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_pearl_label.position = Vector2(PANEL_SIZE.x - 108, 14)
	_pearl_label.size = Vector2(100, 24)
	_camp_panel.add_child(_pearl_label)
	# 부모님 테스트용: 진주 아이콘을 빠르게 5번 → 진주 +10 (투명 버튼, 아이콘 둘레 넉넉히)
	var secret := _make_button(Vector2(30, 30))
	secret.position = Vector2(PANEL_SIZE.x - 135, 11)
	secret.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	secret.pressed.connect(_on_secret_pearl_tap)
	_camp_panel.add_child(secret)

	for i in TAB_COUNT:
		var page := Control.new()
		page.position = Vector2(0, PAGE_Y)
		page.size = Vector2(PANEL_SIZE.x, PANEL_SIZE.y - PAGE_Y)
		page.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_camp_panel.add_child(page)
		_pages.append(page)
	_build_launch_page(_pages[0])
	_build_dex_page(_pages[1])
	_build_shop_page(_pages[2])
	_play = LearningPlay.new()
	_play.name = "LearningPlay"
	_play.size = _pages[TAB_PLAY].size
	_pages[TAB_PLAY].add_child(_play)
	_play.setup(self, _save, _world)
	# 게임 타이틀 (패널 위 왼쪽 — 오른쪽에는 언어 스위치)
	_title_plate = Control.new()
	_title_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_plate.position = Vector2(_camp_panel.position.x, _camp_panel.position.y - LANG_BTN.y - 6)
	_title_plate.draw.connect(func() -> void:
		_draw_wood_panel(_title_plate, Rect2i(Vector2i.ZERO, Vector2i(_title_plate.size))))
	_camp.add_child(_title_plate)
	_title_label = _make_label("", FONT_L, Color("fff27a"), C_WOOD_EDGE, 6)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_title_label.position = Vector2(8, 0)
	_title_label.size = Vector2(PANEL_SIZE.x - LANG_BTN.x * 2 - 28, LANG_BTN.y)
	_title_plate.add_child(_loc(_title_label, "title"))
	_build_lang_switch()
	_set_tab(0)


## 캠프 패널 바로 위 오른쪽: [🇰🇷 한글 탐험] / [🇺🇸 영어 탐험] 스위치 (국기는 도트로 그린다)
func _build_lang_switch() -> void:
	var x0 := _camp_panel.position.x + PANEL_SIZE.x - LANG_BTN.x * 2 - 4
	for i in LANG_INFO.size():
		var lang: String = LANG_INFO[i][0]
		var b := _make_button(LANG_BTN)
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		b.position = Vector2(x0 + i * (LANG_BTN.x + 4), _camp_panel.position.y - LANG_BTN.y - 6)
		b.draw.connect(_draw_lang_switch.bind(b, lang))
		b.pressed.connect(_on_lang_pressed.bind(lang))
		var lb := _make_label(LANG_INFO[i][1], FONT_S + 2, Color("fff3d6"), C_WOOD_EDGE, 4)
		lb.position = Vector2(32, 0)
		lb.size = Vector2(LANG_BTN.x - 34, LANG_BTN.y)
		b.add_child(lb)
		_camp.add_child(b)
		_lang_btns[lang] = b
	_refresh_lang_ui()


func _learning_lang() -> String:
	return str(_save.learning_lang) if _save else "ko"


func _on_lang_pressed(lang: String) -> void:
	if _save:
		_save.set_learning_lang(lang)
	if _sfx_pop:
		_sfx_pop.play()
	_refresh_lang_ui()


## 스위치·도감 발음 기본값·화면 전체 UI 문구를 지금 학습 언어에 맞춘다
func _refresh_lang_ui() -> void:
	var lang := _learning_lang()
	for k in _lang_btns:
		var b: Button = _lang_btns[k]
		(b.get_child(0) as Label).add_theme_color_override("font_color", Color("fff27a") if k == lang else Color("fff3d6"))
		b.queue_redraw()
	_set_dex_lang(lang)
	_apply_ui_lang()


func _ui_en() -> bool:
	return _learning_lang() == "en"


## UI 문구 사전 조회: 영어 모드면 English, 아니면 한국어 (없는 key 는 그대로)
func tr_ui(key: String) -> String:
	var e: Array = UI_TEXT.get(key, [key, key])
	return str(e[1] if _ui_en() else e[0])


## 고정 문구 Label 을 등록해 언어 전환 때 자동으로 다시 쓴다 (size 를 먼저 정해 둘 것)
func _loc(lb: Label, key: String) -> Label:
	lb.set_meta("fit_w", lb.size.x)
	_loc_labels.append([lb, key])
	_set_fit_text(lb, tr_ui(key))
	return lb


## 글자가 칸보다 넓으면 기본 작은 글자(FONT_S)로 줄인다
func _set_fit_text(lb: Label, text: String) -> void:
	if not lb.has_meta("base_font"):
		lb.set_meta("base_font", lb.get_theme_font_size("font_size"))
		lb.set_meta("fit_w", lb.get_meta("fit_w", lb.size.x))
	var base := int(lb.get_meta("base_font"))
	var fit_w := float(lb.get_meta("fit_w"))
	lb.text = text
	lb.add_theme_font_size_override("font_size", base)
	if base > FONT_S and _text_w(lb) > fit_w:
		lb.add_theme_font_size_override("font_size", FONT_S)
	lb.size = Vector2(fit_w, lb.size.y)


## 언어 전환: 등록된 고정 문구 + 상점·도감·난이도 버튼 등 동적 문구를 모두 다시 쓴다
func _apply_ui_lang() -> void:
	for e: Array in _loc_labels:
		_set_fit_text(e[0], tr_ui(e[1]))
	_refresh_return_label()
	_refresh_settings()
	_biome = -1                                              # 바이옴 뱃지 이름 다시 쓰기
	if _title_plate:
		_title_plate.size = Vector2(ceilf(_text_w(_title_label)) + 20, LANG_BTN.y)
		_title_plate.queue_redraw()
	_layout_cat_tabs()
	_refresh_diff_buttons()
	for id: String in _shop_costume:
		_set_costume_name(id)
	if _progress_label and _world and not _world.current_round.is_empty():
		_progress_text = tr_ui("word.no") % [_world.words_done + 1, _world.course_goal]
	_refresh_pearl_label()
	_refresh_shop()
	_refresh_dex()
	if _play:
		_play.show_home()


## 메인 난이도 버튼 3개: 바다 = 싱글/더블/대형 탱크, 숲 = 힙색/백팩/대형 배낭 (맵 크기·단어 길이 단계는 그대로)
func _refresh_diff_buttons() -> void:
	var th := _theme_id()
	for i in _tier_btns.size():
		var t := i + 1
		var lb: Label = _tier_btns[i].get_child(0)
		lb.text = "%s\n%s" % [tr_ui("diff.%s.%d" % [th, t]), tr_ui("diff_sub.%d" % t)]
		_tier_btns[i].queue_redraw()


func _draw_lang_switch(b: Button, lang: String) -> void:
	var on := _learning_lang() == lang
	var w := int(b.size.x)
	var h := int(b.size.y)
	var dy := 1 if b.get_draw_mode() == BaseButton.DRAW_PRESSED else 0
	if on:
		_px(b, -2, -2, w + 4, h + 4, C_GOLD)
	_px(b, 0, dy, w, h, C_WOOD_EDGE)
	_px(b, 2, 2 + dy, w - 4, h - 4, C_GREEN if on else C_WOOD)
	_px(b, 2, 2 + dy, w - 4, 2, C_GREEN_LIGHT if on else C_WOOD_LIGHT)
	var fx := 8
	var fy := ((h - 14) >> 1) + dy
	_px(b, fx - 1, fy - 1, 22, 16, C_WOOD_EDGE)
	if lang == "ko":                                       # 태극기: 흰 바탕 + 태극 + 네 귀 괘
		_px(b, fx, fy, 20, 14, Color.WHITE)
		_px(b, fx + 7, fy + 4, 6, 3, Color("d9342b"))
		_px(b, fx + 8, fy + 3, 4, 1, Color("d9342b"))
		_px(b, fx + 7, fy + 7, 6, 3, Color("1f4fa8"))
		_px(b, fx + 8, fy + 10, 4, 1, Color("1f4fa8"))
		for c: Vector2i in [Vector2i(2, 2), Vector2i(15, 2), Vector2i(2, 9), Vector2i(15, 9)]:
			for k in 3:
				_px(b, fx + c.x, fy + c.y + k, 3, 1, Color("23232b"))
	else:                                                  # 성조기: 빨강·흰 줄 + 파란 칸 별점
		for k in 7:
			_px(b, fx, fy + k * 2, 20, 2, Color("d9342b") if k % 2 == 0 else Color.WHITE)
		_px(b, fx, fy, 9, 8, Color("1f3f8a"))
		for p: Vector2i in [Vector2i(1, 1), Vector2i(4, 1), Vector2i(7, 1), Vector2i(2, 4), Vector2i(5, 4), Vector2i(1, 6), Vector2i(4, 6), Vector2i(7, 6)]:
			_px(b, fx + p.x, fy + p.y, 1, 1, Color.WHITE)


## [출항 준비]: 난이도 3버튼(탱크/가방) + 탐험 길이 카드 2장 + 잠수 시작
func _build_launch_page(page: Control) -> void:
	var tier_x0 := roundf((PANEL_SIZE.x - (TIER_SIZE.x * 3 + 12)) * 0.5)
	var df := PixelArtFactory.new()
	for th: String in WORLD_IDS:
		for t in range(1, 4):
			_diff_icons["%s%d" % [th, t]] = df.create_difficulty_icon(th, t)
	for i in 3:
		var t := i + 1
		var b := _make_button(TIER_SIZE)
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		b.position = Vector2(tier_x0 + i * (TIER_SIZE.x + 6), 2)
		b.draw.connect(_draw_tier_button.bind(b, t))
		b.pressed.connect(_on_tier_pressed.bind(t))
		var lb := _make_label("", FONT_S - 1, C_TEXT_DARK, Color(1, 1, 1, 0), 0)
		lb.position = Vector2(24, 0)                         # 왼쪽 16x16 아이콘 자리
		lb.size = Vector2(TIER_SIZE.x - 26, TIER_SIZE.y)
		b.add_child(lb)
		page.add_child(b)
		_tier_btns.append(b)

	var card_x0 := roundf((PANEL_SIZE.x - (CARD_SIZE.x * 2 + 20)) * 0.5)
	for i in CARD_TANKS.size():
		var n: int = CARD_TANKS[i]
		var card := _make_button(CARD_SIZE)
		card.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS   # 닿는 즉시 반응
		card.position = Vector2(card_x0 + i * (CARD_SIZE.x + 20), 46)
		card.draw.connect(_draw_card.bind(card, n))
		card.pressed.connect(_on_card_pressed.bind(n))
		var name_lb := _make_label("", FONT_L, C_TEXT_DARK, Color(1, 1, 1, 0.6), 3)
		name_lb.position = Vector2(0, 76)
		name_lb.size = Vector2(CARD_SIZE.x, 30)
		card.add_child(_loc(name_lb, "trip.%d" % n))
		var sub_lb := _make_label("", FONT_S, Color("7a4a22"), Color(1, 1, 1, 0), 0)
		sub_lb.position = Vector2(0, 110)
		sub_lb.size = Vector2(CARD_SIZE.x, 20)
		card.add_child(_loc(sub_lb, "trip_sub.%d" % n))
		page.add_child(card)
		_cards.append(card)

	var wf := PixelArtFactory.new()
	var wx0 := roundf((PANEL_SIZE.x - (WORLD_CARD.x * 2 + START_BTN.x + 16)) * 0.5)
	for i in WORLD_IDS.size():
		var id: String = WORLD_IDS[i]
		_world_icons[id] = wf.create_world_icon_texture(id)
		var wc := _make_button(WORLD_CARD)
		wc.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		wc.position = Vector2(wx0 + i * (WORLD_CARD.x + 8), page.size.y - WORLD_CARD.y - 8)
		wc.draw.connect(_draw_world_card.bind(wc, id))
		wc.pressed.connect(_on_world_pressed.bind(id))
		var tl := _make_label("", 20, Color.WHITE, C_GREEN_EDGE if id == "forest" else Color("0f3a66"), 5)
		tl.position = Vector2(70, 12)
		tl.size = Vector2(WORLD_CARD.x - 76, 28)
		wc.add_child(_loc(tl, "world." + id))
		var sl := _make_label("", FONT_S, Color("fff3d6"), C_WOOD_EDGE, 4)
		sl.position = Vector2(70, 44)
		sl.size = Vector2(WORLD_CARD.x - 76, 22)
		wc.add_child(sl)
		_world_subs[id] = sl
		page.add_child(wc)
		_world_cards.append(wc)
	# [탐험 출발!] — 고른 테마로 탐험 시작
	_start_btn = _make_button(START_BTN)
	_start_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_start_btn.position = Vector2(wx0 + (WORLD_CARD.x + 8) * 2, page.size.y - START_BTN.y - 8)
	_start_btn.draw.connect(_draw_start_button)
	_start_btn.pressed.connect(_on_start_pressed)
	var st := _make_label("", 20, Color.WHITE, C_GREEN_EDGE, 5)
	st.position = Vector2(46, 0)
	st.size = Vector2(START_BTN.x - 50, START_BTN.y)
	_start_btn.add_child(_loc(st, "start"))
	page.add_child(_start_btn)
	_refresh_world_cards()


## [단어 도감]: 단계별 머리말 + 4열 카드 그리드 (세로 스크롤)
## 단어 그림 3종(그림·흰 테두리·검은 실루엣)을 처음 쓸 때 만들어 담아 둔다. 단어가 많아 시작할 때 한꺼번에 만들지 않는다.
func _dex_tex(store: Dictionary, word: String) -> Texture2D:
	if not _dex_icons.has(word):
		if WordDatabase.get_word(word).is_empty():
			return null
		var img := _icon_factory.create_word_image(word)
		_dex_icons[word] = ImageTexture.create_from_image(img)
		_dex_halo[word] = _icon_factory.create_silhouette_from_image(img, Color.WHITE, 1)
		_dex_dark[word] = _icon_factory.create_silhouette_from_image(img, Color("0b1624"), 0)
	return store.get(word)


## 남은 단어 그림을 매 프레임 하나씩 미리 만든다 → 도감을 처음 열 때 멈칫하지 않는다.
func _warm_dex_icons() -> void:
	while _dex_warm_i < WordDatabase.WORDS.size():
		var word: String = WordDatabase.WORDS[_dex_warm_i].word
		_dex_warm_i += 1
		if not _dex_icons.has(word):
			_dex_tex(_dex_icons, word)
			return


func _build_dex_page(page: Control) -> void:
	# 머리줄: 수집 개수 + [전체][바다][숲] + [미획득만 보기] + [한글 발음] / [영어 발음]
	_dex_count_label = _make_label("", FONT_L, Color("fff27a"), C_WOOD_EDGE, 5)
	_dex_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_dex_count_label.position = Vector2(14, 0)
	_dex_count_label.size = Vector2(114, 30)
	page.add_child(_dex_count_label)
	for i in 2:
		var lang: String = ["ko", "en"][i]
		var tb := _make_button(Vector2(76, 28))
		tb.position = Vector2(392 + i * 80, 1)
		tb.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		tb.draw.connect(_draw_lang_toggle.bind(tb, lang))
		tb.pressed.connect(_set_dex_lang.bind(lang))
		var lb := _make_label("", FONT_S, Color("4a2c12"), Color.BLACK, 0)
		lb.size = Vector2(76, 28)
		tb.add_child(_loc(lb, "voice." + lang))
		page.add_child(tb)
		_dex_lang_btns[lang] = tb
	for i in 3:                                          # [전체] [바다] [숲] 카테고리 필터
		var theme: String = ["", "ocean", "forest"][i]
		var fb := _make_button(Vector2(48, 28))
		fb.position = Vector2(132 + i * 52, 1)
		fb.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		fb.draw.connect(_draw_theme_toggle.bind(fb, theme))
		fb.pressed.connect(_set_dex_theme.bind(theme))
		var fl := _make_label("", FONT_S, Color("4a2c12"), Color.BLACK, 0)
		fl.size = Vector2(48, 28)
		fb.add_child(_loc(fl, "dex.theme." + theme))
		page.add_child(fb)
		_dex_theme_btns[theme] = fb
	_dex_missing_btn = _make_button(Vector2(94, 28))         # [미획득만 보기] 토글
	_dex_missing_btn.position = Vector2(290, 1)
	_dex_missing_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_dex_missing_btn.draw.connect(func() -> void: _draw_toggle_btn(_dex_missing_btn, _dex_only_missing))
	_dex_missing_btn.pressed.connect(_toggle_dex_missing)
	var ml := _make_label("", FONT_S, Color("4a2c12"), Color.BLACK, 0)
	ml.size = Vector2(94, 28)
	_dex_missing_btn.add_child(_loc(ml, "dex.uncollected"))
	page.add_child(_dex_missing_btn)
	for i in WordDatabase.CATEGORY_ORDER.size() + 1:          # 둘째 줄: 주제 단추 (글을 못 읽어도 그림으로 고른다)
		var cat: String = "" if i == 0 else WordDatabase.CATEGORY_ORDER[i - 1]
		var cb := _make_button(DEX_CAT_BTN)
		cb.position = Vector2(12 + i * 49, 35)
		cb.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		cb.draw.connect(_draw_cat_toggle.bind(cb, cat))
		cb.pressed.connect(_set_dex_category.bind(cat))
		var cl := _make_label("", 11, Color("4a2c12"), Color.BLACK, 0)
		cl.position = Vector2(0, 26)
		cl.size = Vector2(DEX_CAT_BTN.x, 14)
		cb.add_child(_loc(cl, "dex.cat." + cat))
		page.add_child(cb)
		_dex_cat_btns[cat] = cb
	_dex_empty_label = _make_label("", FONT_L, Color("fff27a"), C_WOOD_EDGE, 5)
	_dex_empty_label.position = Vector2(12, 130)
	_dex_empty_label.size = Vector2(PANEL_SIZE.x - 24, 40)
	page.add_child(_dex_empty_label)
	var scroll := ScrollContainer.new()
	_dex_scroll = scroll
	scroll.position = Vector2(12, 82)
	scroll.size = Vector2(PANEL_SIZE.x - 24, page.size.y - 90)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(scroll)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)
	for tier in [1, 2, 3]:
		var head := _make_label("", FONT_S, Color("fff27a"), C_WOOD_EDGE, 4)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		head.custom_minimum_size = Vector2(0, 22)
		box.add_child(head)
		_dex_headers[tier] = head
		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		box.add_child(grid)
		_dex_grids[tier] = grid
		for w in WordDatabase.get_words(tier):
			var word: String = w.word
			var card := _make_button(DEX_CARD)
			card.custom_minimum_size = DEX_CARD
			card.mouse_filter = Control.MOUSE_FILTER_PASS        # 카드 위에서 끌어도 스크롤되게
			card.draw.connect(_draw_dex_card.bind(card, word))
			card.pressed.connect(_on_dex_card_pressed.bind(card, word))
			var lb := _make_label("", FONT_DEX, Color.WHITE, Color.BLACK, 0)
			lb.add_theme_font_override("font", LEARN_FONT)
			lb.size = DEX_CARD
			card.add_child(lb)
			var en := _make_label("", FONT_S + 1, Color("2a5a6a"), Color.BLACK, 0)   # 영어 단어 (획득 시)
			en.add_theme_font_override("font", LEARN_FONT)
			en.position = Vector2(0, 83)
			en.size = Vector2(DEX_CARD.x, 16)
			card.add_child(en)
			grid.add_child(card)
			_dex_cards[word] = card


## [상점·친구] = 인형놀이 쇼케이스 옷장.
## 왼쪽: 128x128 마네킹(친구+탱크+모자·얼굴·의상 3레이어) + [모두 벗기] + 테마 세트 뱃지 3개.
## 오른쪽: [친구]/[머리]/[얼굴]/[의상]/[장비] 카테고리 탭 + 아이템 그리드(세로 스크롤).
## 모든 변경은 SaveManager 를 거쳐 즉시 저장되고, 시그널로 마네킹·보트 위 다이버가 함께 바뀐다.
func _build_shop_page(page: Control) -> void:
	var f := PixelArtFactory.new()
	_shop_tex["harpoon"] = f.create_harpoon_texture()
	_shop_tex["net"] = f.create_net_texture()
	_shop_tex["bugnet"] = f.create_butterfly_net_texture()
	for k: String in ["bow", "shoes"]:
		for lv in range(1, 4):
			_shop_tex["%s%d" % [k, lv]] = f.create_forest_gear_texture(k, lv)
	for id: String in SAVE_SCRIPT.COSTUME_ORDER:
		if id != "none":
			_shop_tex[id] = f.create_slot_costume_texture(SAVE_SCRIPT.slot_of(id), id)
	var audio := AudioFactory.new()
	_sfx_upgrade = _hud_player(audio.create_upgrade_sound(), -3.0)
	_sfx_no = _hud_player(audio.create_bounce_sound(), -4.0)
	_sfx_pop = _hud_player(audio.create_bubble_sound(), -4.0)
	_sfx_happy = _hud_player(audio.create_capture_sound(), -4.0)
	_sfx_fanfare = _hud_player(audio.create_fanfare_sound(), -2.0)

	# ── 왼쪽: 마네킹 스테이지 ──
	# 세로 VBox 로 [마네킹 전용 칸(clip)] → [모두 벗기] → [세트 뱃지] 를 겹치지 않게 쌓는다.
	# 마네킹(통통 반응 포함)은 전용 칸 밖으로 그려지지 않으므로 아래 글자·버튼을 절대 가리지 않는다.
	var stage := Control.new()
	stage.position = Vector2(8, 0)
	stage.size = Vector2(SHOP_LEFT_W, page.size.y - 8)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.draw.connect(_draw_stage.bind(stage))
	page.add_child(stage)
	_stage = stage
	var col := VBoxContainer.new()
	col.name = "StageColumn"
	col.position = Vector2(0, 2)
	col.size = Vector2(SHOP_LEFT_W, stage.size.y - 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 4)
	stage.add_child(col)
	var mq_area := Control.new()
	mq_area.name = "MannequinArea"
	mq_area.custom_minimum_size = Vector2(SHOP_LEFT_W, MQ_AREA_H)
	mq_area.clip_contents = true
	mq_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(mq_area)
	_mannequin = _make_button(Vector2(MANNEQUIN, MANNEQUIN))
	_mannequin.position = Vector2(roundf((SHOP_LEFT_W - MANNEQUIN) * 0.5), 4)
	_mannequin.pivot_offset = Vector2(MANNEQUIN, MANNEQUIN) * 0.5
	_mannequin.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_mannequin.draw.connect(_draw_mannequin)
	_mannequin.pressed.connect(_on_mannequin_pressed)
	mq_area.add_child(_mannequin)
	var undress := _shop_button(Vector2.ZERO, Vector2(120, 26))
	undress.custom_minimum_size = Vector2(120, 26)
	undress.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	undress.pressed.connect(_on_undress_pressed)
	col.add_child(undress)
	undress.set_meta("undress", true)                       # 문구는 _refresh_shop 이 언어에 맞춰 쓴다
	# 세트 뱃지는 남은 높이 안에서 세로 스크롤 (세트가 늘어나도 아래로 넘치지 않는다)
	var badge_scroll := ScrollContainer.new()
	badge_scroll.name = "SetBadgeScroll"
	badge_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	badge_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	badge_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	badge_scroll.custom_minimum_size = Vector2(SHOP_LEFT_W, 0)
	col.add_child(badge_scroll)
	var badge_box := VBoxContainer.new()
	badge_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_box.add_theme_constant_override("separation", 2)
	badge_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badge_scroll.add_child(badge_box)
	for i in SAVE_SCRIPT.SET_ORDER.size():
		var set_id: String = SAVE_SCRIPT.SET_ORDER[i]
		var badge := Control.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.custom_minimum_size = Vector2(180, 24)
		badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		badge.draw.connect(_draw_set_badge.bind(badge, set_id))
		var lb := _shop_label("", FONT_S, C_TEXT_DARK, Vector2(26, 0), Vector2(150, 24), HORIZONTAL_ALIGNMENT_LEFT)
		lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_child(lb)
		badge_box.add_child(badge)
		_set_badges[set_id] = {"ctrl": badge, "label": lb}

	# ── 오른쪽: 카테고리 탭 + 아이템 그리드 ──
	var rx := SHOP_LEFT_W + 14.0
	var rw := PANEL_SIZE.x - rx - 12.0
	for i in SHOP_CAT_COUNT:
		var tb := _make_button(CAT_TAB)
		tb.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		tb.position = Vector2(rx + i * (CAT_TAB.x + 4), 0)
		tb.draw.connect(_draw_cat_tab.bind(tb, i))
		tb.pressed.connect(_set_shop_category.bind(i))
		var lb := _make_label("", FONT_L, Color("fff3d6"), C_WOOD_EDGE, 5)
		lb.size = CAT_TAB
		tb.add_child(_loc(lb, "cat.%d" % i))
		page.add_child(tb)
		_cat_tabs.append(tb)
	_shop_scroll = ScrollContainer.new()
	_shop_scroll.position = Vector2(rx, 36)
	_shop_scroll.size = Vector2(rw, page.size.y - 44)
	_shop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(_shop_scroll)
	var box := VBoxContainer.new()
	_shop_scroll.add_child(box)
	for i in SHOP_CAT_COUNT:
		var grid := GridContainer.new()
		grid.columns = 2 if i == SHOP_CAT_COUNT - 1 else (FRIEND_COLS if i == 0 else 3)
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		box.add_child(grid)
		_cat_grids.append(grid)
	# [친구] 4열 그리드: 카드 전체가 하나의 큰 버튼 (스크롤 드래그는 통과)
	for ch: String in SAVE_SCRIPT.CHARACTERS:
		var card := _make_button(FRIEND_CARD)
		card.name = "Friend_" + ch
		card.custom_minimum_size = FRIEND_CARD
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.draw.connect(_draw_char_card.bind(card, ch))
		card.pressed.connect(_on_char_pressed.bind(ch))
		var pv := Control.new()
		pv.name = "Preview"
		pv.size = Vector2(FRIEND_CARD.x, FRIEND_PREVIEW_H)
		pv.clip_contents = true
		pv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pv.draw.connect(_draw_char_preview.bind(pv, ch))
		card.add_child(pv)
		var name_lb := _shop_label("", FONT_S, C_TEXT_DARK, Vector2(2, FRIEND_PREVIEW_H),
				Vector2(FRIEND_CARD.x - 4, 20), HORIZONTAL_ALIGNMENT_CENTER)
		card.add_child(name_lb)
		var status := _shop_label("", FONT_S - 1, Color.WHITE, Vector2(5, FRIEND_PREVIEW_H + 22),
				Vector2(FRIEND_CARD.x - 10, 20), HORIZONTAL_ALIGNMENT_CENTER)
		status.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
		status.add_theme_constant_override("outline_size", 3)
		card.add_child(status)
		_cat_grids[0].add_child(card)
		_shop_chars[ch] = {"card": card, "name": name_lb, "status": status, "preview": pv}
	# [머리] [얼굴] [의상]
	for id: String in SAVE_SCRIPT.COSTUME_ORDER:
		var slot: String = SAVE_SCRIPT.slot_of(id)
		var cat := SHOP_CAT_SLOTS.find(slot)
		if id == "none" or cat < 0:
			continue
		var card := _shop_card(COSTUME_CARD)
		card.draw.connect(_draw_costume_card.bind(card, id))
		var pv := _card_preview(card)
		pv.draw.connect(_draw_costume_preview.bind(pv, id))
		var name_lb := _shop_label("", FONT_S, C_TEXT_DARK, Vector2(0, CARD_NAME_Y),
				Vector2(COSTUME_CARD.x, 18), HORIZONTAL_ALIGNMENT_CENTER)
		card.add_child(name_lb)
		var btn := _shop_button(Vector2(8, CARD_BTN_Y), Vector2(88, 24))
		btn.pressed.connect(_on_costume_pressed.bind(id))
		card.add_child(btn)
		_cat_grids[cat].add_child(card)
		_shop_costume[id] = {"card": card, "btn": btn, "btn_label": btn.get_child(0), "name": name_lb, "preview": pv}
		if SAVE_SCRIPT.is_capture_item(id):                   # 새로 해금된 포획 세트 아이템: 오른쪽 위 NEW 뱃지
			var nb := Control.new()
			nb.name = "NewBadge"
			nb.position = Vector2(COSTUME_CARD.x - 40, 3)
			nb.size = Vector2(36, 16)
			nb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			nb.visible = false
			nb.draw.connect(func() -> void:
				_px(nb, 0, 0, 36, 16, C_WOOD_EDGE)
				_px(nb, 1, 1, 34, 14, Color("ff4d6d"))
				_px(nb, 1, 1, 34, 2, Color("ff8fa3")))
			var nl := _make_label("NEW", FONT_S - 3, Color.WHITE, Color(0.4, 0, 0.1, 0.8), 2)
			nl.size = nb.size
			nb.add_child(nl)
			card.add_child(nb)
			_shop_costume[id]["new"] = nb
		_set_costume_name(id)
	# [장비]
	for type: String in EQUIP_TYPES:
		var card := _shop_card(EQUIP_CARD)
		card.draw.connect(_draw_equip_card.bind(card, type))
		var name_lb := _shop_label("", FONT_S, C_TEXT_DARK, Vector2(8, 40), Vector2(144, 16), HORIZONTAL_ALIGNMENT_LEFT)
		card.add_child(name_lb)
		var lv := _shop_label("", FONT_L, Color("4a2a12"), Vector2(80, 6), Vector2(72, 30), HORIZONTAL_ALIGNMENT_RIGHT)
		card.add_child(lv)
		var desc := _shop_label("", FONT_S, Color("7a4a22"), Vector2(8, 57), Vector2(148, 16), HORIZONTAL_ALIGNMENT_LEFT)
		card.add_child(desc)
		var btn := _shop_button(Vector2(8, 78), Vector2(144, 28))
		btn.pressed.connect(_on_upgrade_pressed.bind(type))
		card.add_child(btn)
		_cat_grids[SHOP_CAT_COUNT - 1].add_child(card)
		_shop_equip[type] = {"card": card, "btn": btn, "btn_label": btn.get_child(0), "lv": lv, "desc": desc, "name": name_lb}
	_set_shop_category(_shop_cat)
	_set_shop_button(undress, tr_ui("btn.undress"), "blue", false)
	_undress_btn = undress


## 코스튬 카드 이름 (언어별). 긴 이름은 두 줄로 접어 카드 안에 담는다.
func _set_costume_name(id: String) -> void:
	var lb: Label = _shop_costume[id].name
	var nm := _wrap_name(_costume_name(id))
	var two := nm.contains("\n")
	lb.text = nm
	lb.position = Vector2(0, CARD_NAME_Y)                 # 두 줄이어도 미리보기 칸(위)을 침범하지 않고 아래로만 늘어난다
	lb.size = Vector2(COSTUME_CARD.x, 32 if two else 18)


func _costume_name(id: String) -> String:
	return str(COSTUME_EN.get(id, id)) if _ui_en() else str(SAVE_SCRIPT.COSTUMES[id].name)


func _set_name(set_id: String) -> String:
	return str(SET_EN.get(set_id, set_id)) if _ui_en() else str(SAVE_SCRIPT.THEME_SETS[set_id].name)


func _set_shop_category(i: int) -> void:
	_shop_cat = i
	for k in _cat_grids.size():
		_cat_grids[k].visible = k == i
	if _shop_scroll:
		_shop_scroll.scroll_vertical = 0
	for tb in _cat_tabs:
		tb.queue_redraw()


## 옷장 카테고리 탭: 글자 폭에 맞춰 너비를 다시 잡는다 (영어 "Friends"·"Outfits" 가 52px 칸을 넘지 않게)
func _layout_cat_tabs() -> void:
	if _cat_tabs.is_empty():
		return
	var x := SHOP_LEFT_W + 14.0
	for tb in _cat_tabs:
		var lb: Label = tb.get_child(0)
		var w := CAT_TAB.x
		if _ui_en():                                         # 영어: 작은 글자로 통일하고 글자 폭 + 여백
			lb.add_theme_font_size_override("font_size", FONT_S)
			w = ceilf(_text_w(lb)) + 12.0
		else:                                                # 한국어: 둥근 고딕 두 글자가 칸에 들도록 18px 로 통일
			lb.add_theme_font_size_override("font_size", 18)
		tb.size = Vector2(w, CAT_TAB.y)
		tb.position.x = x
		lb.size = tb.size
		lb.set_meta("fit_w", w)
		tb.queue_redraw()
		x += w + 4.0


## 글자가 max_w 안에 들 때까지 2px 씩 줄인다 (min_size 까지)
func _fit_font(lb: Label, base: int, min_size: int, max_w: float) -> void:
	var fs := base
	lb.add_theme_font_size_override("font_size", fs)
	while fs > min_size and _text_w(lb) > max_w:
		fs -= 2
		lb.add_theme_font_size_override("font_size", fs)


## Label 글자의 실제 가로 폭 (지금 글꼴 크기 기준, 여러 줄이면 가장 긴 줄)
func _text_w(lb: Label) -> float:
	var font := lb.get_theme_font("font")
	var fs := lb.get_theme_font_size("font_size")
	var w := 0.0
	for line in lb.text.split("\n"):
		w = maxf(w, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	return w


func _draw_cat_tab(tb: Button, i: int) -> void:
	var on := _shop_cat == i
	var w := int(tb.size.x)
	var h := int(tb.size.y)
	if on:
		_px(tb, -2, -2, w + 4, h + 4, C_GOLD)
	_px(tb, 0, 0, w, h, C_WOOD_EDGE)
	_px(tb, 1, 1, w - 2, h - 2, Color("c48a4e") if on else Color("6e4420"))
	_px(tb, 1, 1, w - 2, 2, Color("e0b07a") if on else Color("8a5a30"))


func _current_char() -> String:
	return str(_save.selected_character) if _save else "cat"


## 숲 직립 탐험가는 64x64 텍스처에서 몸통 중심이 x=45 (캔버스 중심 32 보다 오른쪽) → 미리보기에서 왼쪽으로 당긴다
## 친구·탱크별 64x64 다이버 텍스처 (캐시)
func _body_tex(ch: String, tanks: int) -> Texture2D:
	var gear := not _is_forest_theme()                     # 숲 = 헬멧·산소통 없는 탐험가
	var key := "body/%s/%d/%s" % [ch, tanks, gear]
	if not _shop_tex.has(key):
		_shop_tex[key] = PixelArtFactory.new().create_diver_texture(ch, tanks, gear)
	return _shop_tex[key]


## 옷장 의상 텍스처: 바다 = 수영 자세, 숲 = 직립 자세 (CatDiver 와 같은 규칙)
## 포획 세트(모자·망토 걸쇠)는 친구 체형 맞춤 (ch "" = 지금 친구)
func _costume_tex(id: String, ch: String = "") -> Texture2D:
	if SAVE_SCRIPT.is_capture_item(id):
		ch = ch if ch != "" else _current_char()
		var fk := "fit/%s/%s/%s" % [id, ch, _is_forest_theme()]
		if not _shop_tex.has(fk):
			_shop_tex[fk] = PixelArtFactory.new().create_fit_costume_texture(SAVE_SCRIPT.slot_of(id), id, _is_forest_theme(), ch)
		return _shop_tex[fk]
	if not _is_forest_theme():
		return _shop_tex.get(id)
	var key := "up/" + id
	if not _shop_tex.has(key):
		_shop_tex[key] = PixelArtFactory.new().create_slot_costume_texture(SAVE_SCRIPT.slot_of(id), id, true)
	return _shop_tex[key]


## 망토 본체 (몸 뒤 레이어). frame < 0 = 시간에 따라 펄럭이는 프레임.
func _cape_tex(id: String, ch: String = "", frame: int = -1) -> Texture2D:
	ch = ch if ch != "" else _current_char()
	if frame < 0:
		frame = int(_time * 3.0) % PixelArtFactory.CAPE_FRAMES
	var key := "cape/%s/%s/%s/%d" % [id, ch, _is_forest_theme(), frame]
	if not _shop_tex.has(key):
		_shop_tex[key] = PixelArtFactory.new().create_cape_texture(id, _is_forest_theme(), ch, frame)
	return _shop_tex[key]


## 포획 세트 아이템이 아직 잠겨 있나
func _costume_locked(id: String) -> bool:
	return SAVE_SCRIPT.is_capture_item(id) and _save != null and not bool(_save.has_costume(id))


## 마네킹 무대: 바다 = 밝은 바다빛, 숲 = 따뜻한 초록 캠핑 배경 + 조명 원 + 작은 반짝임
func _draw_stage(stage: Control) -> void:
	var w := int(stage.size.x)
	var h := int(stage.size.y)
	var forest := _is_forest_theme()
	_px(stage, 0, 0, w, h, C_WOOD_EDGE)
	_px(stage, 2, 2, w - 4, h - 4, Color("b9dd8f") if forest else Color("bfe9f7"))
	_px(stage, 2, 2, w - 4, 3, Color("e4f5c4") if forest else Color("e6f8ff"))
	if forest:
		_px(stage, 2, h - 22, w - 4, 20, Color("8a6a3c"))     # 흙바닥
		_px(stage, 2, h - 22, w - 4, 3, Color("6fa84f"))      # 풀 라인
	var cx := w >> 1
	for dy in range(-6, 7):                                # 마네킹 발밑 조명 원
		var half := int(sqrt(maxf(0.0, 36.0 - dy * dy)) * 9.0)
		_px(stage, cx - half, 118 + dy, half * 2, 1, Color(1, 1, 1, 0.35))
	for p in [Vector2i(14, 20), Vector2i(176, 40), Vector2i(22, 96), Vector2i(170, 110)]:
		_px(stage, p.x, p.y, 3, 3, Color(1, 1, 1, 0.6))


## 128x128 마네킹: 친구 + 탱크 + outfit → face → hat 를 64x64 그대로 2배(Nearest) 겹친다.
func _draw_mannequin() -> void:
	var tanks := _diver.tank_count if _diver else 1
	var layers: Array[Texture2D] = []
	var theme := _theme_id()
	if _save:                                              # 장식(요정 날개)은 몸 뒤에
		var back_id := str(_save.equipped_in("back", theme))
		if back_id != "none" and _shop_tex.has(back_id):
			layers.append(_costume_tex(back_id))
		var cape_id := str(_save.equipped_in("outfit", theme))   # 망토 본체: 몸 뒤에서 펄럭
		if SAVE_SCRIPT.is_cape(cape_id):
			layers.append(_cape_tex(cape_id))
	layers.append(_body_tex(_current_char(), tanks))
	if _save:
		for slot: String in ["outfit", "face", "hat"]:
			var id := str(_save.equipped_in(slot, theme))
			if id == "none" or not _shop_tex.has(id):
				continue
			if slot == "outfit" and _is_forest_theme() and not CatDiver._FOREST_OUTFITS.has(id) \
					and not SAVE_SCRIPT.is_capture_item(id):
				continue                                   # 수영복 계열 의상은 숲 직립 자세에선 숨김
			layers.append(_costume_tex(id))
	_draw_fitted(_mannequin, Rect2(0, 0, MANNEQUIN, MANNEQUIN), layers, 2.0)
	if _mq_flash > 0.0:                                    # 기쁨의 반짝임
		for i in 6:
			if fmod(_time * 10.0 + i, 2.0) < 1.2:
				var ang := TAU * i / 6.0 + _time
				var p := (Vector2(64, 60) + Vector2.from_angle(ang) * 58.0).round()
				_px(_mannequin, int(p.x) - 1, int(p.y) - 4, 2, 9, Color("fff27a"))
				_px(_mannequin, int(p.x) - 4, int(p.y) - 1, 9, 2, Color("fff27a"))


func _on_mannequin_pressed() -> void:
	_mq_flash = 0.7
	_sfx_happy.play()
	_mannequin.scale = Vector2.ONE
	var tw := create_tween()
	tw.tween_property(_mannequin, "scale", Vector2(1.15, 0.86), 0.08)
	tw.tween_property(_mannequin, "scale", Vector2(0.9, 1.12), 0.1)
	tw.tween_property(_mannequin, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _on_undress_pressed() -> void:
	if _save:
		_save.unequip_all()
		_sfx_pop.play()


func _update_shop_fx(delta: float) -> void:
	if _mannequin == null or not _camp.visible or _tab != 2:
		return
	_mq_flash = maxf(0.0, _mq_flash - delta)
	_mannequin.queue_redraw()                              # 탱크 수·반짝임 반영


## 테마 세트 뱃지: 완성 = 금색 + 별, 미완성 = 모은 개수
func _draw_set_badge(badge: Control, set_id: String) -> void:
	var done := _save != null and (_save.completed_sets as Array).has(set_id)
	var w := int(badge.size.x)
	var h := int(badge.size.y)
	_px(badge, 0, 0, w, h, C_WOOD_EDGE)
	_px(badge, 1, 1, w - 2, h - 2, C_GOLD if done else C_CARD)
	var star := Color("fff27a") if done else Color(0.4, 0.3, 0.2, 0.35)
	_px(badge, 11, 4, 2, 16, star)
	_px(badge, 4, 11, 16, 2, star)
	_px(badge, 8, 8, 8, 8, star)


func _char_unlocked(ch: String) -> bool:
	return _save == null or bool(_save.is_character_unlocked(ch))


## 친구 카드: 고른 친구 = 금테 + 하늘색, 잠긴 친구 = 어두운 바탕. 아래쪽에 상태 알약(고르기/함께해요/도감 진행도).
func _draw_char_card(card: Control, ch: String) -> void:
	var w := int(FRIEND_CARD.x)
	var h := int(FRIEND_CARD.y)
	var on := _current_char() == ch
	var open := _char_unlocked(ch)
	if on:
		_px(card, -3, -3, w + 6, h + 6, C_GOLD)
	_px(card, 0, 0, w, h, C_WOOD_EDGE)
	_px(card, 1, 1, w - 2, h - 2, Color("d6f2ff") if on else (C_CARD if open else Color("b9a58a")))
	_px(card, 1, h - 4, w - 2, 3, C_CARD_SHADE)
	var pill: Color = C_GOLD if on else (C_BTN_BLUE if open else Color("8a6a4a"))
	var py := FRIEND_PREVIEW_H + 22
	if (card as Button).get_draw_mode() == BaseButton.DRAW_PRESSED:
		pill = pill.darkened(0.2)
	_px(card, 4, py, w - 8, 20, C_WOOD_EDGE)
	_px(card, 5, py + 1, w - 10, 18, pill)
	_px(card, 5, py + 1, w - 10, 2, pill.lightened(0.3))


## 미리보기: 해금 = 지금 테마 자세(바다 수영 / 숲 직립), 잠김 = 까만 실루엣 + 자물쇠
func _draw_char_preview(pv: Control, ch: String) -> void:
	var layers: Array[Texture2D] = [_body_tex(ch, 1)]
	var open := _char_unlocked(ch)
	var area := Rect2(Vector2(0, 2), pv.size - Vector2(0, 2))
	_draw_fitted(pv, area, layers, 1.0, Color.WHITE if open else Color(0.16, 0.13, 0.2, 0.85))
	if not open:
		_draw_lock(pv, Vector2i(int(pv.size.x * 0.5), int(pv.size.y * 0.5) + 4))


## 픽셀 자물쇠 (중심 c, 약 16x18)
func _draw_lock(ci: CanvasItem, c: Vector2i) -> void:
	var gold := Color("ffd23f")
	_px(ci, c.x - 5, c.y - 10, 10, 3, C_WOOD_EDGE)           # 고리
	_px(ci, c.x - 6, c.y - 8, 3, 6, C_WOOD_EDGE)
	_px(ci, c.x + 3, c.y - 8, 3, 6, C_WOOD_EDGE)
	_px(ci, c.x - 4, c.y - 9, 8, 1, Color("c9ced8"))
	_px(ci, c.x - 5, c.y - 8, 1, 6, Color("c9ced8"))
	_px(ci, c.x + 4, c.y - 8, 1, 6, Color("c9ced8"))
	_px(ci, c.x - 8, c.y - 3, 16, 12, C_WOOD_EDGE)           # 몸통
	_px(ci, c.x - 7, c.y - 2, 14, 10, gold)
	_px(ci, c.x - 7, c.y - 2, 14, 2, Color("fff3a8"))
	_px(ci, c.x - 1, c.y + 1, 2, 4, C_WOOD_EDGE)             # 열쇠 구멍


func _on_char_pressed(ch: String) -> void:
	if _save == null:
		return
	if not _char_unlocked(ch):
		_sfx_no.play()                                     # 아직 잠김: 도리도리 + 진행도 강조
		var card: Control = _shop_chars[ch].card
		var x0 := card.position.x
		var tw := create_tween()
		for dx in [-4.0, 4.0, -2.0, 2.0, 0.0]:
			tw.tween_property(card, "position:x", x0 + dx, 0.04)
		return
	if _current_char() == ch:
		return
	_save.select_character(ch)                              # 보트 위 다이버도 바로 바뀐다
	_sfx_pop.play()
	_pop(_shop_chars[ch].card)


## 친구 카드 이름·상태 문구 (언어 전환·해금·선택이 바뀔 때)
func _refresh_friend_cards() -> void:
	var words := (_save.unlocked_words as Array).size() if _save else 0
	for ch: String in _shop_chars:
		var e: Dictionary = _shop_chars[ch]
		var name_lb: Label = e.name
		name_lb.text = tr_ui("char." + ch)
		_fit_font(name_lb, FONT_S, 9, FRIEND_CARD.x - 6)
		var st: Label = e.status
		if not _char_unlocked(ch):
			st.text = tr_ui("friend.progress") % [mini(words, SAVE_SCRIPT.friend_required_words(ch)),
					SAVE_SCRIPT.friend_required_words(ch)]
		else:
			st.text = tr_ui("friend.on") if _current_char() == ch else tr_ui("friend.pick")
		_fit_font(st, FONT_S - 1, 9, FRIEND_CARD.x - 12)
		(e.card as Control).queue_redraw()
		(e.preview as Control).queue_redraw()


# ───────────────────────── 아기 동물 친구 해금 축하 팝업 ─────────────────────────

## SaveManager.friends_unlocked: 캠프에 있으면 바로, 탐험 중이면 돌아와서 한 명씩 축하한다.
func _on_friends_unlocked(ids: Array[String]) -> void:
	for id in ids:
		if not _friend_queue.has(id):
			_friend_queue.append(id)
	_refresh_shop()
	_show_next_friend_popup()


## SaveManager.costume_sets_unlocked: 친구 해금과 같은 축하 팝업 줄에 "set:<id>" 로 넣는다 (탐험 중이면 캠프에서).
func _on_costume_sets_unlocked(set_ids: Array[String]) -> void:
	for sid in set_ids:
		if not _friend_queue.has("set:" + sid):
			_friend_queue.append("set:" + sid)
	_refresh_shop()
	_show_next_friend_popup()


## 축하 팝업 무대에 그릴 레이어: 친구 = 그 친구, 세트 = 지금 친구가 모자·망토를 입은 모습
func _popup_layers() -> Array[Texture2D]:
	if not _friend_popup_id.begins_with("set:"):
		return [_body_tex(_friend_popup_id, 1)] as Array[Texture2D]
	var items: Array = SAVE_SCRIPT.THEME_SETS[_friend_popup_id.trim_prefix("set:")].items
	var layers: Array[Texture2D] = []
	for id: String in items:
		if SAVE_SCRIPT.is_cape(id):
			layers.append(_cape_tex(id))
	layers.append(_body_tex(_current_char(), 1))
	for id: String in items:
		layers.append(_costume_tex(id))
	return layers


## [함께하기 / 입어 보기]
func _on_popup_with() -> void:
	if _save == null:
		return
	if _friend_popup_id.begins_with("set:"):
		for id: String in SAVE_SCRIPT.THEME_SETS[_friend_popup_id.trim_prefix("set:")].items:
			_save.mark_costume_seen(id)
			_save.equip_slot_item(SAVE_SCRIPT.slot_of(id), id)
	else:
		_save.select_character(_friend_popup_id)


func _show_next_friend_popup() -> void:
	if _diving_ui or _friend_queue.is_empty() or (_friend_popup and _friend_popup.visible):
		return
	if _friend_popup == null:
		_build_friend_popup()
	_friend_popup_id = _friend_queue.pop_front()
	var panel: Control = _friend_popup.get_node("FriendPanel")
	var is_set := _friend_popup_id.begins_with("set:")
	(panel.get_node("Title") as Label).text = tr_ui("cos.new") if is_set else tr_ui("friend.new")
	(panel.get_node("Name") as Label).text = _set_name(_friend_popup_id.trim_prefix("set:")) if is_set \
			else tr_ui("char." + _friend_popup_id)
	_set_shop_button(panel.get_node("With"), tr_ui("cos.wear") if is_set else tr_ui("friend.with"), "green", false)
	_set_shop_button(panel.get_node("Ok"), tr_ui("friend.ok"), "blue", false)
	(panel.get_node("Stage") as Control).queue_redraw()
	_friend_popup.visible = true
	_root.move_child(_friend_popup, -1)
	panel.position = ((_friend_popup.size - panel.size) * 0.5).round()
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.5, 0.5)
	create_tween().tween_property(panel, "scale", Vector2.ONE, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_sfx_fanfare.play()


func _build_friend_popup() -> void:
	var sh := Control.new()
	sh.name = "FriendPopup"
	sh.set_anchors_preset(Control.PRESET_FULL_RECT)
	sh.mouse_filter = Control.MOUSE_FILTER_STOP
	sh.visible = false
	sh.draw.connect(func() -> void: sh.draw_rect(Rect2(Vector2.ZERO, sh.size), Color(0.02, 0.05, 0.12, 0.6)))
	_root.add_child(sh)
	_friend_popup = sh
	var psz := Vector2(380, 292)
	var panel := Control.new()
	panel.name = "FriendPanel"
	panel.size = psz
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.draw.connect(func() -> void:
		_draw_wood_panel(panel, Rect2i(0, 0, int(psz.x), int(psz.y)))
		_px(panel, 12, 64, int(psz.x) - 24, 164, Color(0.95, 0.88, 0.72, 0.96)))
	sh.add_child(panel)
	sh.resized.connect(func() -> void: panel.position = ((sh.size - panel.size) * 0.5).round())
	var title := _make_label("", FONT_L - 4, Color("fff3d6"), C_WOOD_EDGE, 5)
	title.name = "Title"
	title.position = Vector2(8, 6)
	title.size = Vector2(psz.x - 16, 56)
	panel.add_child(title)
	var stage := Control.new()                               # 반짝이는 무대 + 2배 크기 친구
	stage.name = "Stage"
	stage.position = Vector2(12, 64)
	stage.size = Vector2(psz.x - 24, 136)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.draw.connect(func() -> void:
		var cx := stage.size.x * 0.5
		for k in 8:                                          # 햇살
			var a := TAU * k / 8.0 + _time * 0.6
			stage.draw_line(Vector2(cx, 68), Vector2(cx, 68) + Vector2(cos(a), sin(a)) * 70.0, Color(1, 0.9, 0.4, 0.35), 6.0)
		if _friend_popup_id != "":
			_draw_fitted(stage, Rect2(Vector2(cx - 64, 4), Vector2(128, 128)), _popup_layers(), 2.0))
	panel.add_child(stage)
	var nm := _make_label("", FONT_L, C_TEXT_DARK, Color(1, 1, 1, 0.7), 3)
	nm.name = "Name"
	nm.position = Vector2(12, 196)
	nm.size = Vector2(psz.x - 24, 30)
	panel.add_child(nm)
	var with := _shop_button(Vector2(24, 238), Vector2(160, 40))
	with.name = "With"
	with.mouse_filter = Control.MOUSE_FILTER_STOP
	with.pressed.connect(func() -> void:
		_on_popup_with()
		_close_friend_popup())
	panel.add_child(with)
	var ok := _shop_button(Vector2(psz.x - 184, 238), Vector2(160, 40))
	ok.name = "Ok"
	ok.mouse_filter = Control.MOUSE_FILTER_STOP
	ok.pressed.connect(_close_friend_popup)
	panel.add_child(ok)


func _close_friend_popup() -> void:
	_sfx_pop.play()
	_friend_popup.visible = false
	_friend_popup_id = ""
	_refresh_shop()
	_show_next_friend_popup.call_deferred()


## 테마 세트 완성: 팡파르 + 축하 배너 (보너스 진주는 SaveManager 가 이미 지급)
func _on_sets_completed(set_ids: Array[String]) -> void:
	var names: Array[String] = []
	for sid in set_ids:
		names.append(_set_name(sid))
	_sfx_fanfare.play()
	_show_banner(tr_ui("set.bonus") % [", ".join(names), _cur_name(), SAVE_SCRIPT.SET_BONUS * set_ids.size()], FONT_L)
	_refresh_shop()


func _shop_header(text: String) -> Label:
	var head := _make_label(text, FONT_S, Color("fff27a"), C_WOOD_EDGE, 4)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.custom_minimum_size = Vector2(0, 22)
	return head


## 카드 바탕 (입력은 통과 — 카드 위에서 끌어도 스크롤된다)
func _shop_card(sz: Vector2) -> Control:
	var card := Control.new()
	card.custom_minimum_size = sz
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	return card


## 8글자 넘는 이름은 가운데에 가장 가까운 띄어쓰기에서 두 줄로 나눈다.
func _wrap_name(n: String) -> String:
	if n.length() <= (12 if _ui_en() else 7):
		return n
	var best := -1
	for i in n.length():
		if n[i] == " " and (best < 0 or absi(i - n.length() / 2) < absi(best - n.length() / 2)):
			best = i
	return n if best < 0 else n.substr(0, best) + "\n" + n.substr(best + 1)


func _shop_label(text: String, font_size: int, color: Color, pos: Vector2, sz: Vector2,
		align: HorizontalAlignment) -> Label:
	var lb := _make_label(text, font_size, color, Color(1, 1, 1, 0), 0)
	lb.horizontal_alignment = align
	lb.position = pos
	lb.size = sz
	return lb


func _shop_button(pos: Vector2, sz: Vector2) -> Button:
	var b := _make_button(sz)
	b.position = pos
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.draw.connect(_draw_shop_button.bind(b))
	var lb := _make_label("", FONT_S, Color.WHITE, Color(0, 0, 0, 0.6), 3)
	lb.size = sz
	b.add_child(lb)
	return b


func _hud_player(stream: AudioStream, db: float) -> AudioStreamPlayer:
	var pl := AudioStreamPlayer.new()
	pl.stream = stream
	pl.volume_db = db
	add_child(pl)
	return pl


## 버튼 색은 meta "tone" 으로 정한다: green(살 수 있음) / gray(진주 부족) / blue(착용하기) / gold(착용 중·MAX)
func _draw_shop_button(b: Button) -> void:
	var w := int(b.size.x)
	var h := int(b.size.y)
	var tone: String = b.get_meta("tone", "green")
	var base: Color = {"green": C_GREEN, "gray": C_BTN_GRAY, "blue": C_BTN_BLUE, "gold": C_GOLD}[tone]
	var pressed := b.get_draw_mode() == BaseButton.DRAW_PRESSED
	_px(b, 0, 0, w, h, C_WOOD_EDGE)
	_px(b, 1, 1, w - 2, h - 2, base.darkened(0.2) if pressed else base)
	_px(b, 1, 1, w - 2, 2, base.lightened(0.35))
	_px(b, 1, h - 3, w - 2, 2, base.darkened(0.3))
	if b.get_meta("pearl", false):
		b.draw_texture(_cur_tex(str(b.get_meta("cur", ""))), Vector2(6, roundf((h - 16) * 0.5)))


func _draw_equip_card(card: Control, type: String) -> void:
	var w := int(EQUIP_CARD.x)
	var h := int(EQUIP_CARD.y)
	_px(card, 0, 0, w, h, C_WOOD_EDGE)
	_px(card, 1, 1, w - 2, h - 2, C_CARD_ON)
	_px(card, 1, h - 4, w - 2, 3, C_CARD_SHADE)
	match type:
		"harpoon":
			card.draw_texture_rect(_shop_tex["harpoon"], Rect2(10, 14, 48, 16), false)   # 2배
		"net":
			card.draw_texture(_shop_tex["net"], Vector2(14, 8))
		"forest_net":
			card.draw_texture_rect(_shop_tex["bugnet"], Rect2(10, 2, 36, 36), false)
		"forest_bow", "forest_shoes":
			var lv := int(_save.get_level(type)) if _save else 1
			card.draw_texture_rect(_shop_tex["%s%d" % [type.trim_prefix("forest_"), lv]], Rect2(10, 2, 36, 36), false)
		"fins":                                            # 노란 오리발 한 쌍
			for k in 2:
				var x := 12 + k * 18
				_px(card, x, 12, 6, 4, Color("3a2210"))
				_px(card, x - 2, 16, 12, 14, Color("3a2210"))
				_px(card, x + 1, 13, 4, 4, C_TANK_LIGHT)
				_px(card, x - 1, 17, 10, 12, C_TANK)
				_px(card, x - 1, 26, 10, 3, C_TANK_DARK)
				_px(card, x + 2, 19, 1, 8, C_TANK_DARK)
				_px(card, x + 5, 19, 1, 8, C_TANK_DARK)


func _draw_costume_card(card: Control, id: String) -> void:
	var w := int(COSTUME_CARD.x)
	var h := int(COSTUME_CARD.y)
	var equipped := _costume_worn(id)
	if equipped:
		_px(card, -3, -3, w + 6, h + 6, C_GOLD)
	_px(card, 0, 0, w, h, C_WOOD_EDGE)
	_px(card, 1, 1, w - 2, h - 2, Color("d6f2ff") if equipped else C_CARD)
	_px(card, 1, h - 4, w - 2, 3, C_CARD_SHADE)


## 카드 미리보기 칸: 친구 + 이 아이템 (64x64 를 겹쳐 입힌다)
## 잠긴 포획 세트 아이템 = 친구는 그대로, 아이템만 까만 실루엣 + 자물쇠
func _draw_costume_preview(pv: Control, id: String) -> void:
	var layers: Array[Texture2D] = []
	var tints: Array[Color] = []
	var item_tint := Color(0.1, 0.08, 0.16, 0.9) if _costume_locked(id) else Color.WHITE
	var behind: bool = SAVE_SCRIPT.slot_of(id) == "back"
	if behind and _shop_tex.has(id):
		layers.append(_costume_tex(id))
		tints.append(item_tint)
	if SAVE_SCRIPT.is_cape(id):
		layers.append(_cape_tex(id, "", 0))
		tints.append(item_tint)
	layers.append(_body_tex(_current_char(), 1))
	tints.append(Color.WHITE)
	if not behind and _shop_tex.has(id):
		layers.append(_costume_tex(id))
		tints.append(item_tint)
	_draw_fitted(pv, Rect2(Vector2(0, 2), pv.size - Vector2(0, 2)), layers, 1.0, Color.WHITE, tints)
	if _costume_locked(id):
		_draw_lock(pv, Vector2i(int(pv.size.x * 0.5), int(pv.size.y * 0.5) + 6))


## 카드 위쪽 미리보기 전용 칸 (clip) — 캐릭터는 이 안에만 그려지고, 이름·버튼은 그 아래에 둔다.
func _card_preview(card: Control) -> Control:
	var pv := Control.new()
	pv.name = "Preview"
	pv.position = Vector2.ZERO
	pv.size = Vector2(COSTUME_CARD.x, CARD_PREVIEW_H)
	pv.clip_contents = true
	pv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(pv)
	return pv


## 64x64 레이어들의 실제 픽셀 영역(합집합) — 숲 직립 자세(세로로 길고 머리 장식이 높다)를 칸에 맞추는 데 쓴다.
var _used_rect_cache := {}
func _layers_used_rect(layers: Array[Texture2D]) -> Rect2:
	var u := Rect2()
	for t in layers:
		var key := t.get_instance_id()
		if not _used_rect_cache.has(key):
			var img := t.get_image()
			_used_rect_cache[key] = Rect2(img.get_used_rect()) if img else Rect2(Vector2.ZERO, t.get_size())
		var r: Rect2 = _used_rect_cache[key]
		if r.size == Vector2.ZERO:
			continue
		u = r if u.size == Vector2.ZERO else u.merge(r)
	return u if u.size != Vector2.ZERO else Rect2(0, 0, 64, 64)


## 레이어들을 area 안에 그린다.
## 바다(수평 자세): 기존처럼 max_scale 배로 칸 위쪽 가운데에.
## 숲(수직 자세): 실제 픽셀 영역 기준으로 머리 장식~발끝이 칸 안에 다 들어가도록 스케일을 낮추고(최대 max_scale),
## 가로 가운데 + 발끝을 칸 바닥에 맞추는 전용 오프셋을 쓴다.
func _draw_fitted(ci: CanvasItem, area: Rect2, layers: Array[Texture2D], max_scale: float, tint: Color = Color.WHITE,
		tints: Array[Color] = []) -> void:
	if layers.is_empty():
		return
	var s := max_scale
	var pos := area.position + Vector2(roundf((area.size.x - 64.0 * s) * 0.5), 0)
	if _is_forest_theme():
		var u := _layers_used_rect(layers)
		s = minf(max_scale, minf((area.size.y - 2.0) / u.size.y, area.size.x / u.size.x))
		if s >= 1.0:
			s = floorf(s * 2.0) / 2.0                        # 1, 1.5, 2 배 — 도트가 덜 뭉개지게
		pos = Vector2(roundf(area.position.x + area.size.x * 0.5 - u.get_center().x * s),
				roundf(area.end.y - 1.0 - u.end.y * s))
	for i in layers.size():                                  # tints[i] 가 있으면 레이어별 색 (잠긴 아이템 실루엣)
		ci.draw_texture_rect(layers[i], Rect2(pos, Vector2(64, 64) * s), false, tints[i] if i < tints.size() else tint)


func _refresh_shop() -> void:
	if _shop_equip.is_empty() or _save == null:
		return
	var pearls := int(_save.get_currency(_theme_id()))     # 지금 테마의 재화 (바다 진주 / 숲 도토리)
	var forest := _is_forest_theme()
	for type: String in _shop_equip:
		var e: Dictionary = _shop_equip[type]
		var is_forest_gear: bool = SAVE_SCRIPT.FOREST_GEAR.has(type)
		(e.card as Control).visible = is_forest_gear == forest     # 숲 캠프는 숲 장비만, 바다는 바다 장비만
		var lv := int(_save.get_level(type))
		var cost := int(_save.upgrade_cost(type))
		(e.lv as Label).text = "Lv.%d" % lv
		(e.desc as Label).text = _equip_desc(type, lv)
		(e.name as Label).text = FOREST_GEAR_NAMES[type][1 if _ui_en() else 0][lv - 1] if is_forest_gear \
				else tr_ui("equip." + type)
		var btn: Button = e.btn
		if cost < 0:
			_set_shop_button(btn, tr_ui("btn.max"), "gold", false)
		else:
			_set_shop_button(btn, "%s → Lv.%d" % [_price_text(cost), lv + 1], "green" if pearls >= cost else "gray", true)
		(e.card as Control).queue_redraw()
	for id: String in _shop_costume:
		var c: Dictionary = _shop_costume[id]
		var in_theme: bool = SAVE_SCRIPT.item_in_theme(id, _theme_id())
		(c.card as Control).visible = in_theme                  # 지금 테마(바다/숲) 전용 아이템만 보여 준다
		if c.has("preview"):
			(c.preview as Control).queue_redraw()
		if c.has("new"):
			(c["new"] as Control).visible = (_save.new_costumes as Array).has(id)
		var btn: Button = c.btn
		if id == "none":
			_set_shop_button(btn, tr_ui("btn.equipped") if _costume_worn(id) else tr_ui("btn.undress"), "gold" if _costume_worn(id) else "blue", false)
		elif _costume_locked(id):                                         # 포획 세트: 누적 포획 진행도
			var need: int = SAVE_SCRIPT.capture_required(id)
			_set_shop_button(btn, tr_ui("cos.progress") % [mini(int(_save.total_captures), need), need], "gray", false)
		elif _costume_worn(id):
			_set_shop_button(btn, tr_ui("btn.equipped"), "gold", false)        # 한 번 더 누르면 그 부위만 벗는다
		elif bool(_save.has_costume(id)):
			_set_shop_button(btn, tr_ui("btn.owned"), "blue", false)
		else:
			var price := int(SAVE_SCRIPT.COSTUMES[id].price)
			var cur: String = _save.currency_theme_of(id)          # 바다 코스튬 = 진주, 숲 코스튬 = 도토리
			_set_shop_button(btn, _price_text(price, cur), "green" if int(_save.get_currency(cur)) >= price else "gray", true, cur)
		(c.card as Control).queue_redraw()
	_refresh_friend_cards()
	for set_id: String in _set_badges:
		var items: Array = SAVE_SCRIPT.THEME_SETS[set_id].items
		var done := (_save.completed_sets as Array).has(set_id)
		var lb: Label = _set_badges[set_id].label
		var set_theme := str(SAVE_SCRIPT.THEME_SETS[set_id].get("theme", "sea"))
		(_set_badges[set_id].ctrl as Control).visible = set_theme == "all" or set_theme == SAVE_SCRIPT.theme_key_of(_theme_id())
		lb.text = "%s  %s" % [_set_name(set_id),
				tr_ui("set.done") if done else "%d/%d" % [int(_save.set_progress(set_id)), items.size()]]
		(_set_badges[set_id].ctrl as Control).queue_redraw()
	if _undress_btn:
		_set_shop_button(_undress_btn, tr_ui("btn.undress"), "blue", false)
	if _stage:
		_stage.queue_redraw()                              # 테마별 배경
	if _mannequin:
		_mannequin.queue_redraw()
	_refresh_tool_label()


## 이 아이템을 입고 있는지 ("none" = 세 부위가 모두 비었는지)
func _costume_worn(id: String) -> bool:
	if _save == null:
		return id == "none"
	if id == "none":
		for slot: String in SAVE_SCRIPT.SLOTS:
			if str(_save.equipped_in(slot, _theme_id())) != "none":
				return false
		return true
	return bool(_save.is_equipped(id, _theme_id()))


func _set_shop_button(btn: Button, text: String, tone: String, pearl: bool, cur: String = "") -> void:
	var lb: Label = btn.get_child(0)
	lb.text = text
	# 진주 아이콘이 있으면 글자를 오른쪽으로 비켜 준다
	lb.position = Vector2(14, 0) if pearl else Vector2.ZERO
	lb.size = btn.size - Vector2(14 if pearl else 0, 0)
	btn.set_meta("tone", tone)
	btn.set_meta("pearl", pearl)
	btn.set_meta("cur", cur)
	btn.queue_redraw()


func _equip_desc(type: String, lv: int) -> String:
	var vals: Array = {"harpoon": CatDiver.HARPOON_RANGES, "net": CatDiver.NET_RANGES, "fins": CatDiver.FIN_SPEED_MULTS,
		"forest_net": CatDiver.FOREST_NET_RANGES, "forest_bow": CatDiver.BOW_RANGES,
		"forest_shoes": CatDiver.SHOE_SPEED_MULTS}.get(type, [])
	return _stat_desc(tr_ui("desc." + type), vals, lv - 1) if not vals.is_empty() else ""


## "이름 값 → 다음 값" / 최고 단계면 "이름 값 (최고)". fmt 의 %d·%.1f 에 값을 넣는다.
func _stat_desc(fmt: String, vals: Array, i: int) -> String:
	if i + 1 < vals.size():
		return (fmt % vals[i]) + " → " + (fmt.get_slice(" ", fmt.get_slice_count(" ") - 1) % vals[i + 1])
	return (fmt % vals[i]) + tr_ui("desc.max")


func _on_upgrade_pressed(type: String) -> void:
	if _save == null:
		return
	var e: Dictionary = _shop_equip[type]
	if int(_save.upgrade_cost(type)) < 0:
		return                                             # 이미 최고 단계
	if _save.upgrade_equipment(type):
		_sfx_upgrade.play()
		_pop(e.card)
	else:
		_deny(e.btn)


func _on_costume_pressed(id: String) -> void:
	if _save == null:
		return
	var c: Dictionary = _shop_costume[id]
	var slot: String = SAVE_SCRIPT.slot_of(id)
	if id == "none":
		_save.unequip_all()                            # 기본 헬멧 = 세 부위 모두 벗기
		_sfx_pop.play()
		_pop(c.card)
	elif _costume_locked(id):
		_deny(c.btn)                                   # 아직 포획 수가 모자람 (진행도는 버튼에)
	elif bool(_save.has_costume(id)):
		_save.mark_costume_seen(id)                    # NEW 뱃지 떼기
		# 착용 토글: 입고 있으면 그 부위만 벗고, 아니면 그 부위에 입는다 (다른 부위는 그대로)
		if bool(_save.is_equipped(id)):
			_save.unequip_slot(slot)
		else:
			_save.equip_slot_item(slot, id)        # 보트 위 캐릭터 외형이 바로 바뀐다
		_sfx_pop.play()
		_pop(c.card)
	elif _save.unlock_costume(id):
		_sfx_upgrade.play()
		_pop(c.card)
	else:
		_deny(c.btn)


## 성공: 카드가 통! 커졌다 돌아온다
func _pop(card: Control) -> void:
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(1.08, 1.08)
	create_tween().tween_property(card, "scale", Vector2.ONE, 0.35) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## 진주가 모자람: "통~" 소리와 함께 버튼이 도리도리 흔들린다
func _deny(btn: Button) -> void:
	_sfx_no.play()
	var x0 := btn.position.x
	var tw := create_tween()
	for dx in [-5.0, 5.0, -3.0, 3.0, 0.0]:
		tw.tween_property(btn, "position:x", x0 + dx, 0.04)


func _redraw_tabs() -> void:
	for tb in _tab_btns:
		tb.queue_redraw()


func _set_tab(i: int) -> void:
	if _play and (_tab == TAB_PLAY) != (i == TAB_PLAY):
		_play.show_home()                                    # 놀이 도중 다른 탭으로 가면 발음도 멈춘다
	_tab = i
	for k in _pages.size():
		_pages[k].visible = k == i
	for tb in _tab_btns:
		tb.queue_redraw()


func _draw_tab(tb: Button, i: int) -> void:
	var on := _tab == i
	var w := int(TAB_SIZE.x)
	var h := int(TAB_SIZE.y)
	if on:
		_px(tb, -2, -2, w + 4, h + 4, C_GOLD)
	_px(tb, 0, 0, w, h, C_WOOD_EDGE)
	_px(tb, 1, 1, w - 2, h - 2, Color("c48a4e") if on else Color("6e4420"))
	_px(tb, 1, 1, w - 2, 2, Color("e0b07a") if on else Color("8a5a30"))
	if i == TAB_PLAY and _play and _play.has_new():          # 방금 배운 단어 퀴즈가 기다린다
		_draw_star(tb, Vector2(w - 8, 6), 8.0)


func _draw_camp_panel() -> void:
	_draw_wood_panel(_camp_panel, Rect2i(Vector2i.ZERO, Vector2i(PANEL_SIZE)))
	# 탭 아래 가로 판자 이음새
	_px(_camp_panel, 8, PAGE_Y - 4, int(PANEL_SIZE.x) - 16, 1, C_WOOD_GRAIN)
	_px(_camp_panel, 8, PAGE_Y - 3, int(PANEL_SIZE.x) - 16, 1, C_WOOD_LIGHT)
	_camp_panel.draw_texture(_cur_tex(), Vector2(PANEL_SIZE.x - 128, 18))


func _on_secret_pearl_tap() -> void:
	_secret_taps = _secret_taps + 1 if _time - _secret_last <= SECRET_GAP else 1
	_secret_last = _time
	if _secret_taps >= SECRET_TAPS and _save:
		_secret_taps = 0
		_save.add_currency(_theme_id(), SECRET_PEARLS)
		_sfx_upgrade.play()
		_pop(_pearl_label)


func _refresh_pearl_label() -> void:
	if _pearl_label:
		_pearl_label.text = tr_ui("wallet") % [_cur_name(), int(_save.get_currency(_theme_id())) if _save else 0]
		_camp_panel.queue_redraw()


# ───────────────────────── 단어 도감 ─────────────────────────

func _is_unlocked(word: String) -> bool:
	return _save != null and bool(_save.is_unlocked(word))


func _refresh_dex() -> void:
	_refresh_world_cards()
	var total_got := 0
	var total := 0
	var total_shown := 0
	for tier in _dex_headers:
		var words := WordDatabase.get_words(tier, _dex_theme).filter(_in_dex_category)
		var got := 0
		for w in words:
			if _is_unlocked(w.word):
				got += 1
		total_got += got
		total += words.size()
		(_dex_headers[tier] as Label).text = "%s   (%d / %d)" % [tr_ui("dex.tier.%d" % tier), got, words.size()]
		var shown := 0                             # 이 단계에서 지금 보이는 카드 수
		for w in words:
			if not _dex_only_missing or not _is_unlocked(w.word):
				shown += 1
		total_shown += shown
		(_dex_headers[tier] as Label).visible = shown > 0
		(_dex_grids[tier] as GridContainer).visible = shown > 0
	for word: String in _dex_cards:                # 선택한 테마(+ 미획득만)의 카드만 보인다
		(_dex_cards[word] as Button).visible = WordDatabase.matches_theme(WordDatabase.get_word(word), _dex_theme) \
				and _in_dex_category(WordDatabase.get_word(word)) \
				and not (_dex_only_missing and _is_unlocked(word))
	_dex_empty_label.visible = total_shown == 0
	_set_fit_text(_dex_empty_label, tr_ui("dex.empty" if total == 0 else "dex.complete"))
	if _dex_count_label:
		_set_fit_text(_dex_count_label, "%d / %d" % [total_got, total])
	if _tab_btns.size() > 1:                       # 상단 탭에는 전체 수집 개수를 보여 준다
		var all_got := 0
		for w in WordDatabase.WORDS:
			if _is_unlocked(w.word):
				all_got += 1
		_set_fit_text(_tab_btns[1].get_child(0) as Label, tr_ui("tab.dex") % [all_got, WordDatabase.WORDS.size()])
	for word: String in _dex_cards:
		var card: Button = _dex_cards[word]
		var lb: Label = card.get_child(0)
		var en: Label = card.get_child(1)
		if _is_unlocked(word):
			var eng := WordDatabase.english_for(word)
			var en_ui := _ui_en() and eng != ""                # 영어 UI: 큰 글자 = 영어 철자, 아래 줄 없음
			lb.text = eng if en_ui else word
			lb.position = Vector2(0, 56)
			lb.size = Vector2(DEX_CARD.x, 28)
			lb.add_theme_color_override("font_color", Color("0e3a4a"))
			en.text = "" if en_ui else eng
			_fit_font(lb, FONT_DEX, 14, DEX_CARD.x - 8)
			_fit_font(en, FONT_S + 1, 10, DEX_CARD.x - 6)
		else:
			lb.text = "???"
			_fit_font(lb, FONT_DEX, 14, DEX_CARD.x - 8)
			lb.position = Vector2(0, 62)
			lb.size = Vector2(DEX_CARD.x, 28)
			lb.add_theme_color_override("font_color", Color("5a6a80"))
			en.text = ""
		card.queue_redraw()


func _draw_dex_card(card: Button, word: String) -> void:
	var w := int(DEX_CARD.x)
	var h := int(DEX_CARD.y)
	var ix := roundi((w - 56) * 0.5)
	if _is_unlocked(word):
		var tier: int = WordDatabase.get_word(word).tier
		_px(card, 0, 0, w, h, Color("16424a"))
		_px(card, 2, 2, w - 4, h - 4, C_SLOT_DONE if tier % 2 == 1 else Color("a8e6ff"))
		_px(card, 2, 2, w - 4, 3, C_SLOT_DONE_HI)
		# 흰 스티커 테두리 + 컬러 도트 그림 (28x28 을 2배로)
		var halo: Texture2D = _dex_tex(_dex_halo, word)
		var tex: Texture2D = _dex_tex(_dex_icons, word)
		if halo and tex:
			card.draw_texture_rect(halo, Rect2(ix - 2, 4, 60, 60), false)
			card.draw_texture_rect(tex, Rect2(ix, 6, 56, 56), false)
		# 스피커 아이콘 (오른쪽 위)
		_px(card, w - 18, 10, 3, 6, Color("16424a"))
		_px(card, w - 15, 8, 3, 10, Color("16424a"))
		_px(card, w - 12, 6, 2, 14, Color("16424a"))
		_px(card, w - 8, 9, 2, 8, Color("16424a"))
		_px(card, w - 6, 7, 2, 12, Color("16424a"))
		if _save and bool(_save.needs_review(word, _dex_lang)):    # 복습할 단어: 왼쪽 위 주황 느낌표
			_px(card, 6, 6, 16, 18, Color("7a2a08"))
			_px(card, 7, 7, 14, 16, Color("ff8a3c"))
			_px(card, 13, 9, 2, 7, Color.WHITE)
			_px(card, 13, 18, 2, 2, Color.WHITE)
		elif _save and bool(_save.is_mastered(word, _dex_lang)):   # 완전히 익힌 단어: 금색 별
			_draw_star(card, Vector2(15, 16), 10.0)
	else:
		# 미획득: 어두운 카드 + 검은 실루엣
		_px(card, 0, 0, w, h, C_SLOT_EDGE)
		_px(card, 2, 2, w - 4, h - 4, C_SLOT_LATER)
		var dark: Texture2D = _dex_tex(_dex_dark, word)
		if dark:
			card.draw_texture_rect(dark, Rect2(ix, 6, 56, 56), false)
	var fl: float = _dex_flash.get(word, 0.0)
	if fl > 0.0:
		_px(card, 2, 2, w - 4, h - 4, Color(1, 1, 1, fl * 0.5))
		for i in 4:                                        # 네 귀퉁이 별 반짝임
			if fmod(_time * 8.0 + i, 2.0) < 1.2:
				var c := Vector2i(10 if i % 2 == 0 else w - 10, 10 if i < 2 else h - 10)
				_px(card, c.x - 1, c.y - 4, 2, 8, Color("fff27a"))
				_px(card, c.x - 4, c.y - 1, 8, 2, Color("fff27a"))


func _draw_star(ci: CanvasItem, c: Vector2, r: float) -> void:
	for pass_i in 2:
		var pts := PackedVector2Array()
		var rr := r + 2.5 if pass_i == 0 else r
		for k in 10:
			pts.append(c + Vector2.UP.rotated(k * PI / 5.0) * (rr if k % 2 == 0 else rr * 0.5))
		ci.draw_colored_polygon(pts, C_WOOD_EDGE if pass_i == 0 else C_GOLD)


## 해금된 카드를 터치하면 반짝이며 통통 튀고, 그 단어를 크게 읽어 준다.
func _on_dex_card_pressed(card: Button, word: String) -> void:
	card.pivot_offset = card.size * 0.5
	if not _is_unlocked(word):
		# 미획득: 살짝 흔들리며 안내
		if _dex_shake.has(word) and (_dex_shake[word] as Tween).is_valid():
			(_dex_shake[word] as Tween).kill()
		card.rotation = 0.0
		var sh := create_tween()
		_dex_shake[word] = sh
		for ang in [0.08, -0.08, 0.05, -0.05, 0.0]:
			sh.tween_property(card, "rotation", ang, 0.06)
		_show_banner(tr_ui("dex.locked." + str(WordDatabase.get_word(word).get("theme", "all"))), FONT_L)
		return
	_dex_flash[word] = 0.7
	_open_dex_detail(word)
	card.scale = Vector2(1.18, 1.18)
	var tw := create_tween()
	tw.tween_property(card, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# ───────────────────────── 도감 상세: 쪼개 듣기 ─────────────────────────

## 해금 단어 상세: 큰 스티커 + 글자 카드(누르면 한 글자씩) + [전체 듣기](한 글자씩 하이라이트하며 이어 읽고 → 단어 전체).
## 열 때 단어 전체를 한 번 읽어 준다. 발음 언어는 도감 머리줄의 [한글 발음]/[영어 발음] 전환을 따른다.
func _open_dex_detail(word: String) -> void:
	if _dex_detail == null:
		_build_dex_detail()
	VoiceManager.cancel_group("dex")
	_dex_detail_word = word
	_dex_detail_hi = -1
	var entry := WordDatabase.get_word(word)
	var en := WordDatabase.english_for(word)
	_dex_detail_lang = "en" if _dex_lang == "en" and en != "" else "ko"
	_dex_detail_letters = WordDatabase.letters_for(entry, _dex_detail_lang).duplicate()
	var panel: Control = _dex_detail.get_node("DexDetailPanel")
	var main := en if _dex_detail_lang == "en" else word
	(panel.get_node("Word") as Label).text = main
	(panel.get_node("Sub") as Label).text = word if _dex_detail_lang == "en" else en
	_set_shop_button(panel.get_node("Listen"), tr_ui("dex.listen"), "green", false)
	# 글자 카드: 긴 영어 단어(8자)도 한 줄에 들도록 크기를 줄인다
	var row: Control = panel.get_node("Letters")
	for c in row.get_children():
		c.queue_free()
	var n := _dex_detail_letters.size()
	var gap := 8 if n <= 5 else 5
	var sz := mini(DEX_LETTER, floori((row.size.x - gap * (n - 1)) / n))
	var x0 := roundf((row.size.x - (n * sz + (n - 1) * gap)) * 0.5)
	for i in n:
		var b := _make_button(Vector2(sz, sz))
		b.name = "L%d" % i
		b.position = Vector2(x0 + i * (sz + gap), roundf((row.size.y - sz) * 0.5))
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		b.draw.connect(_draw_dex_letter.bind(b, i))
		b.pressed.connect(_on_dex_letter_pressed.bind(i))
		var lb := _make_label(str(_dex_detail_letters[i]), maxi(18, roundi(FONT_LEARN * sz / float(DEX_LETTER))),
				Color.WHITE, Color.BLACK, 0)
		lb.add_theme_font_override("font", LEARN_FONT)
		lb.size = Vector2(sz, sz)
		b.add_child(lb)
		row.add_child(b)
	(panel.get_node("Icon") as Control).queue_redraw()
	_refresh_dex_record(panel.get_node("Record"))
	_dex_detail.visible = true
	_root.move_child(_dex_detail, -1)
	panel.position = ((_dex_detail.size - panel.size) * 0.5).round()
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.7, 0.7)
	create_tween().tween_property(panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	VoiceManager.speak(main, _dex_detail_lang, {"source": "dex:word", "group": "dex",
			"on_start": _dex_highlight.bind(-2)})


func _build_dex_detail() -> void:
	var sh := Control.new()
	sh.name = "DexDetail"
	sh.set_anchors_preset(Control.PRESET_FULL_RECT)
	sh.mouse_filter = Control.MOUSE_FILTER_STOP
	sh.visible = false
	sh.draw.connect(func() -> void: sh.draw_rect(Rect2(Vector2.ZERO, sh.size), Color(0.02, 0.05, 0.12, 0.6)))
	sh.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.is_pressed():     # 바깥(어두운 막) 탭 → 닫기 (설정 팝업과 같은 이유로 마우스만)
			_close_dex_detail()
		sh.accept_event())
	_root.add_child(sh)
	_dex_detail = sh
	var psz := DEX_DETAIL_SIZE
	var panel := Control.new()
	panel.name = "DexDetailPanel"
	panel.size = psz
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.draw.connect(func() -> void:
		_draw_wood_panel(panel, Rect2i(0, 0, int(psz.x), int(psz.y)))
		_px(panel, 12, 12, int(psz.x) - 24, int(psz.y) - 74, Color(0.95, 0.88, 0.72, 0.96)))
	sh.add_child(panel)
	sh.resized.connect(func() -> void: panel.position = ((sh.size - panel.size) * 0.5).round())
	var icon := Control.new()                                 # 큰 스티커 (28x28 → 3배)
	icon.name = "Icon"
	icon.position = Vector2(24, 20)
	icon.size = Vector2(92, 92)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.draw.connect(func() -> void:
		var halo: Texture2D = _dex_tex(_dex_halo, _dex_detail_word)
		var tex: Texture2D = _dex_tex(_dex_icons, _dex_detail_word)
		if halo and tex:
			icon.draw_texture_rect(halo, Rect2(0, 0, 92, 92), false)
			icon.draw_texture_rect(tex, Rect2(4, 4, 84, 84), false))
	panel.add_child(icon)
	var word_btn := _make_button(Vector2(psz.x - 190, 60))     # 큰 단어: 누르면 단어 전체 다시 듣기
	word_btn.name = "WordBtn"
	word_btn.position = Vector2(128, 24)
	word_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	word_btn.pressed.connect(func() -> void:
		VoiceManager.cancel_group("dex")
		VoiceManager.speak(_dex_detail_main(), _dex_detail_lang, {"source": "dex:word", "group": "dex",
				"on_start": _dex_highlight.bind(-2)}))
	panel.add_child(word_btn)
	var wl := _make_label("", FONT_L + 8, Color.WHITE, Color.BLACK, 0)
	wl.name = "Word"
	wl.add_theme_font_override("font", LEARN_FONT)
	wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	wl.position = Vector2(128, 24)
	wl.size = Vector2(psz.x - 190, 44)
	panel.add_child(wl)
	var sub := _make_label("", FONT_S + 3, C_TEXT_DARK, Color(1, 1, 1, 0), 0)
	sub.name = "Sub"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sub.position = Vector2(130, 70)
	sub.size = Vector2(psz.x - 190, 24)
	panel.add_child(sub)
	var row := Control.new()
	row.name = "Letters"
	row.position = Vector2(20, 120)
	row.size = Vector2(psz.x - 40, DEX_LETTER + 8)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.add_child(row)
	var rec := _make_label("", FONT_S + 1, C_TEXT_DARK, Color(1, 1, 1, 0), 0)
	rec.name = "Record"
	rec.position = Vector2(20, 184)
	rec.size = Vector2(psz.x - 40, 22)
	panel.add_child(rec)
	var listen := _shop_button(Vector2((psz.x - 180) * 0.5, psz.y - 52), Vector2(180, 40))
	listen.name = "Listen"
	listen.mouse_filter = Control.MOUSE_FILTER_STOP
	listen.pressed.connect(_dex_listen_all)
	panel.add_child(listen)
	var close := _make_button(Vector2(38, 38))
	close.name = "DexDetailClose"
	close.position = Vector2(psz.x - 48, 8)
	close.draw.connect(func() -> void:
		_draw_wood_panel(close, Rect2i(0, 0, 38, 38))
		for i in 12:
			_px(close, 12 + i, 12 + i, 3, 3, Color("fff3d6"))
			_px(close, 23 - i, 12 + i, 3, 3, Color("fff3d6")))
	close.pressed.connect(_close_dex_detail)
	panel.add_child(close)


## 학습 기록 한 줄: 지금 발음 언어의 완성·오답 횟수 + 복습 / 익숙함 표시
func _refresh_dex_record(lb: Label) -> void:
	var st: Dictionary = _save.word_stat(_dex_detail_word, _dex_detail_lang) if _save else {"done": 0, "wrong": 0, "review": false}
	var text := tr_ui("dex.record." + _dex_detail_lang) % [int(st.done), int(st.wrong)]
	var col := C_TEXT_DARK
	if bool(st.review):
		text += "  ·  " + tr_ui("dex.record.review")
		col = Color("b8420f")
	elif _save and bool(_save.is_mastered(_dex_detail_word, _dex_detail_lang)):
		text += "  ·  " + tr_ui("dex.record.star")
		col = Color("8a5a00")
	elif _save and bool(_save.is_known(_dex_detail_word, _dex_detail_lang)):
		text += "  ·  " + tr_ui("dex.record.known")
		col = Color("1f6b2e")
	lb.add_theme_color_override("font_color", col)
	lb.text = text


func _dex_detail_main() -> String:
	return WordDatabase.english_for(_dex_detail_word) if _dex_detail_lang == "en" else _dex_detail_word


func _close_dex_detail() -> void:
	if _dex_detail == null or not _dex_detail.visible:
		return
	VoiceManager.cancel_group("dex")
	_dex_detail.visible = false
	_dex_detail_hi = -1
	_sfx_pop.play()


## 글자 카드 한 장: 한 글자 발음 (같은 카드를 다시 누르면 즉시 새로)
func _on_dex_letter_pressed(i: int) -> void:
	VoiceManager.cancel_group("dex")
	VoiceManager.speak(str(_dex_detail_letters[i]), _dex_detail_lang, {"source": "dexl:%d" % i, "group": "dex",
			"on_start": _dex_highlight.bind(i)})
	_bounce_dex_letter(i)


## [전체 듣기]: 글자를 하나씩 하이라이트하며 이어 읽고 → 단어 전체 (모든 카드 하이라이트)
func _dex_listen_all() -> void:
	VoiceManager.cancel_group("dex")
	for i in _dex_detail_letters.size():
		VoiceManager.speak(str(_dex_detail_letters[i]), _dex_detail_lang, {"group": "dex",
				"on_start": _dex_highlight.bind(i)})
	VoiceManager.speak(_dex_detail_main(), _dex_detail_lang, {"group": "dex", "delay": 0.25,
			"on_start": _dex_highlight.bind(-2)})


## i 번째 카드 하이라이트 (-2 = 전부, -1 = 없음). 이어 읽기 중 지금 소리 나는 글자가 통통 튄다.
func _dex_highlight(i: int) -> void:
	if _dex_detail == null or not _dex_detail.visible:
		return
	_dex_detail_hi = i
	_dex_detail_hi_t = DEX_HI_TIME
	var row: Control = _dex_detail.get_node("DexDetailPanel/Letters")
	for c in row.get_children():
		(c as Control).queue_redraw()
	if i >= 0:
		_bounce_dex_letter(i)
	elif i == -2:
		var wl: Label = _dex_detail.get_node("DexDetailPanel/Word")
		wl.pivot_offset = Vector2(40, wl.size.y * 0.5)
		wl.scale = Vector2(1.15, 1.15)
		create_tween().tween_property(wl, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _bounce_dex_letter(i: int) -> void:
	var b := _dex_detail.get_node_or_null("DexDetailPanel/Letters/L%d" % i) as Control
	if b == null:
		return
	b.pivot_offset = b.size * 0.5
	b.scale = Vector2(1.2, 1.2)
	create_tween().tween_property(b, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw_dex_letter(b: Button, i: int) -> void:
	var w := int(b.size.x)
	var on := _dex_detail_hi == i or _dex_detail_hi == -2
	var dy := 1 if b.get_draw_mode() == BaseButton.DRAW_PRESSED else 0
	_px(b, 0, dy, w, w, Color("16424a"))
	_px(b, 2, 2 + dy, w - 4, w - 4, Color("ffe066") if on else C_SLOT_DONE)
	_px(b, 2, 2 + dy, w - 4, 3, Color("fff6c0") if on else C_SLOT_DONE_HI)


func _update_dex_detail(delta: float) -> void:
	if _dex_detail_hi_t <= 0.0:
		return
	_dex_detail_hi_t -= delta
	if _dex_detail_hi_t <= 0.0 and not VoiceManager.is_speaking_now():
		_dex_detail_hi = -1
		if _dex_detail and _dex_detail.visible:
			for c in _dex_detail.get_node("DexDetailPanel/Letters").get_children():
				(c as Control).queue_redraw()
	elif _dex_detail_hi_t <= 0.0:
		_dex_detail_hi_t = 0.1                              # 아직 읽는 중 → 조금 더 유지


func _set_dex_lang(lang: String) -> void:
	_dex_lang = lang
	for k in _dex_lang_btns:
		(_dex_lang_btns[k] as Button).queue_redraw()
	_refresh_dex()                                           # 복습 표시는 언어별 기록을 따른다


func _toggle_dex_missing() -> void:
	_dex_only_missing = not _dex_only_missing
	_dex_missing_btn.queue_redraw()
	_refresh_dex()


func _in_dex_category(entry: Dictionary) -> bool:
	return _dex_category == "" or WordDatabase.category_of(entry.get("word", "")) == _dex_category


func _set_dex_category(cat: String) -> void:
	_dex_category = cat
	for k in _dex_cat_btns:
		(_dex_cat_btns[k] as Button).queue_redraw()
	_dex_scroll.scroll_vertical = 0
	_refresh_dex()


func _draw_cat_toggle(b: Button, cat: String) -> void:
	_draw_toggle_btn(b, _dex_category == cat)
	var tex := _dex_tex(_dex_icons, DEX_CAT_ICONS[cat])
	if tex:
		b.draw_texture_rect(tex, Rect2((DEX_CAT_BTN.x - 28) * 0.5, 0, 28, 28), false)


func _set_dex_theme(theme: String) -> void:
	_dex_theme = theme
	_dex_scroll.scroll_vertical = 0
	for k in _dex_theme_btns:
		(_dex_theme_btns[k] as Button).queue_redraw()
	_refresh_dex()


func _draw_lang_toggle(b: Button, lang: String) -> void:
	_draw_toggle_btn(b, _dex_lang == lang)


func _draw_theme_toggle(b: Button, theme: String) -> void:
	_draw_toggle_btn(b, _dex_theme == theme)


func _draw_toggle_btn(b: Button, on: bool) -> void:
	var w := int(b.size.x)
	var h := int(b.size.y)
	var dy := 1 if b.get_draw_mode() == BaseButton.DRAW_PRESSED else 0
	if on:
		_px(b, -2, -2 + dy, w + 4, h + 4, C_GOLD)
	_px(b, 0, dy, w, h, C_WOOD_EDGE)
	_px(b, 1, 1 + dy, w - 2, h - 2, C_CARD_ON if on else C_CARD)
	_px(b, 1, h - 3 + dy, w - 2, 2, C_CARD_SHADE)


func _update_dex_flash(delta: float) -> void:
	if _dex_flash.is_empty():
		return
	for word: String in _dex_flash.keys():
		var left: float = _dex_flash[word] - delta
		if left <= 0.0:
			_dex_flash.erase(word)
		else:
			_dex_flash[word] = left
		(_dex_cards[word] as Button).queue_redraw()


func _draw_tier_button(b: Button, t: int) -> void:
	var selected := _tier == t
	var w := int(TIER_SIZE.x)
	var h := int(TIER_SIZE.y)
	var dy := 1 if b.get_draw_mode() == BaseButton.DRAW_PRESSED else 0
	if selected:
		_px(b, -3, -3 + dy, w + 6, h + 6, C_GOLD)            # 밝은 금색 테두리
	_px(b, 0, dy, w, h, C_WOOD_EDGE)
	_px(b, 1, 1 + dy, w - 2, h - 2, C_CARD_ON if selected else C_CARD)
	_px(b, 1, h - 3 + dy, w - 2, 2, C_CARD_SHADE)
	var icon: Texture2D = _diff_icons.get("%s%d" % [_theme_id(), t])
	if icon:
		b.draw_texture(icon, Vector2(6, ((h - 16) >> 1) + dy))
	if not selected:
		_px(b, 1, 1 + dy, w - 2, h - 2, Color(0.2, 0.1, 0.0, 0.12))


func _on_tier_pressed(t: int) -> void:
	_tier = t
	GameSettings.set_value("difficulty", t)               # 설정 팝업의 [난이도] 와 양방향 동기화
	for b in _tier_btns:
		b.queue_redraw()


func _draw_card(card: Button, n: int) -> void:
	var selected := _diver != null and _diver.tank_count == n
	var pressed := card.get_draw_mode() == BaseButton.DRAW_PRESSED
	var w := int(CARD_SIZE.x)
	var h := int(CARD_SIZE.y)
	var dy := 2 if pressed else 0
	# 선택 강조: 밝은 노란 테두리 3px
	if selected:
		_px(card, -3, -3 + dy, w + 6, h + 6, C_HILITE)
	_px(card, 0, dy, w, h, C_WOOD_EDGE)
	_px(card, 1, 1 + dy, w - 2, h - 2, C_CARD_ON if selected else C_CARD)
	_px(card, 1, h - 4 + dy, w - 2, 3, C_CARD_SHADE)
	if not selected:
		_px(card, 1, 1 + dy, w - 2, h - 2, Color(0.2, 0.1, 0.0, 0.12))   # 선택 안 된 카드는 살짝 어둡게
	if _is_forest_theme():                                # 숲: 모을 단어 수만큼 도토리 (2배)
		var k := OceanWorld.goal_for_tanks(n)
		var ax := (w - (k * 32 + (k - 1) * 8)) >> 1
		for i in k:
			card.draw_texture_rect(_acorn_tex, Rect2(ax + i * 40, 24 + dy, 32, 32), false)
		return
	# 노란 산소통 그림 (3배 확대)
	var sc := 3
	var tank_w := 8 * sc
	var gap := 10
	var total := n * tank_w + (n - 1) * gap
	var x0 := (w - total) >> 1
	for i in n:
		_draw_tank_icon(card, Vector2i(x0 + i * (tank_w + gap), 20 + dy), sc)


## 월드 선택 카드: 테마색 그라데이션 + 목재 테두리 + 24x24 도트 아이콘(2배)
func _draw_world_card(card: Button, id: String) -> void:
	var pressed := card.get_draw_mode() == BaseButton.DRAW_PRESSED
	var w := int(WORLD_CARD.x)
	var h := int(WORLD_CARD.y)
	var forest := id == "forest"
	var top_c := Color("8fd3ff") if forest else Color("63d6ea")
	var bot_c := Color("3f8f3a") if forest else Color("1f5fae")
	var dy := 2 if pressed else 0
	_px(card, 0, 0, w, h, C_WOOD_EDGE)
	_px(card, 2, 2, w - 4, h - 4, C_WOOD)
	for y in range(4, h - 4, 4):                         # 4px 밴드 세로 그라데이션
		_px(card, 4, y + dy, w - 8, mini(4, h - 4 - y), top_c.lerp(bot_c, float(y - 4) / (h - 8)))
	_px(card, 4, 4 + dy, w - 8, 2, Color(1, 1, 1, 0.35))
	_px(card, 8, 8 + dy, 56, 56, Color(1, 1, 1, 0.28))   # 아이콘 받침
	card.draw_texture_rect(_world_icons[id], Rect2(8, 8 + dy, 56, 56), false)
	if OceanWorld.current_theme.theme_id == id:          # 지금 고른 캠프 테마: 금색 테두리
		for r: Rect2i in [Rect2i(0, 0, w, 3), Rect2i(0, h - 3, w, 3), Rect2i(0, 0, 3, h), Rect2i(w - 3, 0, 3, h)]:
			_px(card, r.position.x, r.position.y, r.size.x, r.size.y, C_GOLD)


## 도감 수집 현황 "바다 도감 X/Y" · "숲 도감 X/Y" (그 테마 + 공통 단어 기준)
func _refresh_world_cards() -> void:
	for id: String in WORLD_IDS:
		var words := WordDatabase.get_words(0, id)
		var got := 0
		for w in words:
			if _is_unlocked(w.word):
				got += 1
		if _world_subs.has(id):
			(_world_subs[id] as Label).text = tr_ui("album." + id) % [got, words.size()]


func _on_card_pressed(n: int) -> void:
	if _diver == null:
		return
	_diver.set_tank_count(n)    # 등 뒤 산소통 즉시 교체 → 뱃지 탱크 표시는 _process 에서 갱신
	for card in _cards:
		card.queue_redraw()


## 테마 카드: 캠프 거점(바다 보트 / 숲 캠핑 텐트)을 바로 바꾸고 (캠프 BGM 은 bgm_lobby 그대로) 고른 테마를 저장한다 (탐험 후에도 유지).
func _on_world_pressed(id: String) -> void:
	if _save:
		_save.set_camp_theme(id)
	if OceanWorld.current_theme.theme_id != id:
		_apply_theme(_theme_for(id))
		if _sfx_pop:
			_sfx_pop.play()


static func _theme_for(id: String) -> ThemeConfig:
	return ThemeConfig.create_forest() if id == "forest" else ThemeConfig.create_ocean()


## [탐험 출발!] 고른 단계(tier)와 탱크 수에 따른 목표 단어 수(싱글 1 / 더블 3)를 월드에 넘기고 지금 테마로 출발.
func _on_start_pressed() -> void:
	if _diver == null:
		return
	if _world:
		_world.configure_course(_tier, OceanWorld.goal_for_tanks(_diver.tank_count), _learning_lang())
	_set_diving_ui(true)
	_diver.prime_tts()          # 사파리 음성 엔진은 이 터치 안에서 깨워 둔다
	_diver.start_dive()


## 테마 교체: 월드 배경·다이버 모드(헬멧/산소통)·BGM·상단 뱃지를 함께 맞춘다.
func _apply_theme(theme: ThemeConfig) -> void:
	if _world:
		_world.apply_theme(theme)
	else:
		OceanWorld.current_theme = theme
	_sync_bgm()                                              # 캠프면 로비 곡 유지, 탐험 중이면 테마 곡
	_biome = -1                                              # 뱃지 이름 다시 쓰기
	_refresh_pearl_label()                                   # 재화 표시·상점 장비를 테마에 맞게
	_refresh_shop()
	_refresh_diff_buttons()                                  # 난이도 버튼: 탱크 ↔ 가방
	_refresh_return_label()                                  # 보트 복귀 ↔ 캠프 복귀
	_sync_tool_kind()                                        # 테마별 도구 (작살·뜰채 ↔ 요정 활·잠자리채)
	for card in _world_cards:
		card.queue_redraw()
	for card in _cards:
		card.queue_redraw()


## 수중 HUD(미니맵·화살표·복귀 버튼·단어 패널)와 캠프 오버레이를 서로 바꿔 보여 준다.
func _set_diving_ui(on: bool) -> void:
	_diving_ui = on
	_refresh_return_label()
	if not on:
		_refresh_dex()                                       # 이번 탐험의 기록(복습 표시)을 도감 카드에 반영
		VoiceManager.cancel_group("round")                   # 캠프로 돌아오면 시작 단어 발음은 멈춘다
		if _world and not _world.finished_words.is_empty():
			_play.recent.assign(_world.finished_words)
			_world.finished_words.clear()
		_play.show_home()
		_redraw_tabs()
	else:
		_play.show_home()                                    # 놀이 음성이 탐험에 섞이지 않게
	_minimap.visible = on
	_return_btn.visible = on
	_close_tool_menu()
	_sync_tool_kind()
	_tool_badge.visible = on                                 # 탐험 중엔 항상 보이는 도구 선택 버튼
	_camp.visible = not on
	if _world:
		_world.set_camp_mode(not on)
	_sync_bgm()                                              # 대기화면 ↔ 테마 맵 BGM 전환 (한 곡만)
	var camp_id := str(_save.camp_theme) if _save else "ocean"
	if not on and OceanWorld.current_theme.theme_id != camp_id:
		_apply_theme(_theme_for(camp_id))                     # 캠프 거점: 마지막으로 고른 테마 (보트 / 캠핑 텐트)
	if not on:
		_show_next_friend_popup.call_deferred()             # 탐험 중 해금된 아기 동물 친구 축하
		_word_panel.visible = false
		_finish_btn.visible = false
		_banner.visible = false
		_tip.visible = false
		_refresh_pearl_label()
	if _diver and not on:
		_diver.release_touch()   # 캠프로 돌아가면 손가락 유영 상태도 끝낸다
	for card in _cards:
		card.queue_redraw()
	for card in _world_cards:
		card.queue_redraw()


# ───────────────────────── 헬퍼 ─────────────────────────

## 그림은 draw 시그널로 직접 그리는 납작한 버튼 (터치만 받고 포커스는 받지 않는다)
func _make_button(sz: Vector2) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.size = sz
	return b


func _make_label(text: String, font_size: int, color: Color, outline: Color, outline_size: int) -> Label:
	var lb := Label.new()
	lb.text = text
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lb.add_theme_font_size_override("font_size", font_size)
	lb.add_theme_color_override("font_color", color)
	if outline_size > 0:
		_style_sticker_text(lb, outline, outline_size)
	return lb


## 스티커처럼 또렷한 글자: 어두운 네이비/다크브라운 외곽선(3~4px) + 은은한 아래쪽 그림자.
## 검정 외곽선은 네이비로 바꾸고, 반투명(밝은) 외곽선은 그대로 두어 카드 위 어두운 글자는 해치지 않는다.
func _style_sticker_text(lb: Label, outline: Color, outline_size: int) -> void:
	var dark := outline.a >= 0.9 and outline.get_luminance() < 0.3
	if outline.a >= 0.9 and outline.r == 0.0 and outline.g == 0.0 and outline.b == 0.0:
		outline = C_OUTLINE_NAVY
	lb.add_theme_color_override("font_outline_color", outline)
	var small := lb.get_theme_font_size("font_size") <= FONT_S + 2   # 작은 글자는 획이 묻히지 않게 얇게
	var o := (3 if small else clampi(outline_size, 3, 4)) if dark else outline_size
	lb.add_theme_constant_override("outline_size", o)
	if dark:
		lb.add_theme_color_override("font_shadow_color", TEXT_SHADOW)
		lb.add_theme_constant_override("shadow_offset_x", 0 if small else 1)
		lb.add_theme_constant_override("shadow_offset_y", 1 if small else 2)
		lb.add_theme_constant_override("shadow_outline_size", o)


func _px(ci: CanvasItem, x: int, y: int, w: int, h: int, c: Color) -> void:
	ci.draw_rect(Rect2(x, y, w, h), c)


func _screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size


## 초록 버튼 + 도트 로켓 (눌리면 2px 내려간다)
func _draw_start_button() -> void:
	var w := int(START_BTN.x)
	var h := int(START_BTN.y)
	var dy := 2 if _start_btn.get_draw_mode() == BaseButton.DRAW_PRESSED else 0
	var k := 0.5 + 0.5 * sin(_time * 4.0)
	_px(_start_btn, -2, -2, w + 4, h + 4, C_GOLD.lerp(C_HILITE, k))
	_px(_start_btn, 0, dy, w, h, C_GREEN_EDGE)
	_px(_start_btn, 2, 2 + dy, w - 4, h - 4, C_GREEN)
	_px(_start_btn, 2, 2 + dy, w - 4, 4, C_GREEN_LIGHT)
	_px(_start_btn, 2, h - 8 + dy, w - 4, 6, C_GREEN_DARK)
	var o := Vector2i(14, 22 + dy)                          # 로켓 (위로)
	_px(_start_btn, o.x + 6, o.y, 6, 4, Color("ff5d73"))
	_px(_start_btn, o.x + 4, o.y + 4, 10, 18, Color("f4f1ec"))
	_px(_start_btn, o.x + 7, o.y + 8, 4, 4, Color("4a90d9"))
	_px(_start_btn, o.x, o.y + 16, 4, 8, Color("ff5d73"))
	_px(_start_btn, o.x + 14, o.y + 16, 4, 8, Color("ff5d73"))
	_px(_start_btn, o.x + 6, o.y + 22, 6, 3 + int(k * 3.0), Color("ffc83a"))
