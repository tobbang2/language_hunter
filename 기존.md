# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 프로젝트 개요

〈바닷속 한글 탐험〉 — 유아용 2D 픽셀 아트 한글 학습 게임.

- **타겟 기기**: iPad Pro 12.9인치 **가로 모드** (2732×2048 = 기준 화면 683×512의 정확히 4배). 사파리 Web(HTML5) 빌드로 터치 테스트한다 (`/ipad` 명령).
- **엔진**: Godot 4.7, **언어**: GDScript — 4.x 최신 문법 엄수, **Godot 3 문법 절대 금지** (`onready var`/`export var` 대신 `@onready`/`@export`, `yield` 대신 `await`, `KinematicBody2D` 대신 `CharacterBody2D`, 문자열 시그널 연결 대신 `signal.connect(callable)` 등).
- **파일 위치**: 씬(`.tscn`)은 `scenes/`, 스크립트(`.gd`)는 `scripts/`에 둔다.

마일스톤/스텝 단위로 구현을 진행하며, 사용자가 스텝마다 **만들 파일을 지정**한다. 지정되지 않은 파일은 만들지 않는다. 코드 주석과 사용자 응답은 한국어.

## 기술 고정 규격 (`project.godot` — 임의로 바꾸지 말 것)

| 항목 | 값 |
|---|---|
| 뷰포트 | `window/size/viewport_width=683`, `viewport_height=512` |
| 스트레치 | `window/stretch/mode="viewport"`, `aspect="keep"` (픽셀 퍼펙트) |
| 텍스처 필터 | `rendering/textures/canvas_textures/default_texture_filter=0` (Nearest) |
| 렌더러 | `renderer/rendering_method="gl_compatibility"` (모바일·웹 포함) |
| 입력 | `input_devices/pointing/emulate_touch_from_mouse=true` |

## 기획 고정 원칙

- **원터치(One-Touch) 조작 전용**: 화면을 터치해 이동·선택한다. 빈 바다를 꾹 누르거나 끌면(홀드·드래그) 손가락 쪽으로 계속 헤엄친다. 가상 조이스틱·듀얼 조이스틱·방향 버튼 UI는 **금지**.
- **음절 단위 학습 + 글자/생물 분리 조립 방식 (Method B)**: 한글은 음절 단위로 가르치며, 글자와 생물을 분리해 두었다가 조립(짝 맞추기)하는 방식으로 진행한다.
- **오답 처리**: 오답을 터치하면 그 음절의 **발음을 재생한 뒤 탄성 있게 튕겨 내는** 피드백을 준다 (벌점·실패 화면 없음).

## 작업 운영 규칙

- **디버깅 안전장치**: Godot MCP(`run_project` → `get_debug_output`)나 CLI로 디버그 실행할 때 **같은 에러가 3회 이상 반복되면 즉시 실행을 중단**(`stop_project`)하고, 사용자에게 원인과 다음 조치를 설명한 뒤 지시를 기다린다. 같은 수정을 되풀이해 재시도하지 않는다.
- **자동 체크포인트 커밋**: 기능 하나를 구현하고 디버그 테스트(아래 헤드리스 검사 + 필요 시 화면 확인)가 정상 통과할 때마다 **로컬 git에 자동 커밋**한다. 메시지는 한국어로 무엇을 했는지 한 줄. 테스트가 실패한 상태는 커밋하지 않고, `push`는 사용자가 요청할 때만 한다.
- `.godot/`, `*.import`, `build/`, `export_presets.cfg`는 `.gitignore` 대상이다. Web 내보내기 프리셋은 `/ipad` 명령이 없으면 만든다.

## 명령어

Godot 실행 파일은 PATH에 없다: `~/Downloads/Godot.app/Contents/MacOS/Godot` (4.7.2). 테스트·린트 도구는 없으므로 아래 방법으로 검증한다. macOS에는 `timeout` 명령이 없으니 `--quit-after`를 쓴다.

스크립트 파싱/런타임 오류 확인 (출력에 엔진 배너 외 메시지가 없으면 정상):

```bash
~/Downloads/Godot.app/Contents/MacOS/Godot --headless --path . --quit-after 120
```

`*.import`는 커밋하지 않으므로, 새로 클론한 직후 첫 `--import`에서는 `Error loading custom project font` / `No loader found … Galmuri11.ttf` 두 줄이 나온다(폰트가 아직 임포트 전). 두 번째 실행부터 사라지면 정상이다.

새 `class_name`을 추가하면 먼저 전역 클래스 캐시를 갱신해야 다른 스크립트에서 그 이름을 쓸 수 있다:

```bash
~/Downloads/Godot.app/Contents/MacOS/Godot --headless --path . --import
```

화면 확인: `extends SceneTree` 스크립트를 스크래치패드에 만들어 `-s <절대경로>`로 실행한다. `_initialize()`에서 `res://scenes/main.tscn`을 인스턴스화해 `root`에 붙이고, `_process()`에서 `CatDiver.move_to()`를 부르거나 위치를 옮겨 가며 `root.get_texture().get_image().save_png(...)`로 캡처한 뒤 PNG를 Read로 본다. 카메라는 다이버를 따라가므로 카메라를 직접 옮기는 대신 다이버를 옮긴다. 프레임 속도가 제한되지 않아 프레임 수 기준으로는 시간이 거의 흐르지 않으니, 캡처 시점은 누적 `delta`(경과 시간) 기준으로 잡는다. 노드의 `_ready()`는 `_initialize()`가 끝난 뒤 실행되므로, 생성 결과 검사는 첫 `_process()` 이후에 한다. 이 방식은 `--headless` 없이 창 모드로 실행해야 한다.

```bash
~/Downloads/Godot.app/Contents/MacOS/Godot --path . -s /abs/path/to/shot.gd
```

## 아키텍처

- **폰트**: `fonts/Galmuri11.ttf`(갈무리 도트 한글 폰트, SIL OFL — `fonts/OFL.txt`를 함께 유지)를 `project.godot`의 `gui/theme/custom_font`로 전역 적용한다. Web 빌드에는 시스템 폰트가 없으므로 한글 표시는 이 폰트에 의존한다. 12px 격자 폰트라 글자 크기는 **12 또는 24px**만 쓴다(`hud_controller.gd`의 `FONT_S`/`FONT_L`). 같은 폰트의 `.woff2`는 이 Godot 빌드에서 FreeType 로드에 실패하므로 쓰지 않는다.
- **월드 좌표계**: 월드는 3415×2560 (화면 5×5 그리드, 1칸 683×512). Y=0~140 하늘, Y=140 수면. 바이옴은 그리드 기준: 0~1행 왼쪽(x 0~2) 햇살 얕은 여울 / 오른쪽(x 3~4) 무지개 산호 정원, 2~3행 왼쪽 거대 다시마 숲 / 오른쪽 고대 난파선 동굴, 4행 전체 심해 야광 해구. **난이도별 활성 맵**: 잠수 시작 때 `OceanWorld.apply_active_area(tier)`가 static `active_cols`·`active_rows`·`active_bounds`를 정한다 — 1단계 2x2(1366×1024), 2단계 3x3(2049×1536), 3단계 5x4(3415×2048). 5번째 행(심해 야광 해구, Y ≥ 2048)은 **확장팩 전용**으로 static `deep_sea_expansion_unlocked`(기본 false)가 true일 때만 3단계가 5x5로 열리고 심해 조명이 켜진다(심해 그리기·조명 코드는 지우지 않고 이 플래그로만 잠금). 카메라·다이버·생물·미니맵은 모두 `active_bounds`를 기준으로 제한된다. **바이옴 판정은 반드시 `OceanWorld.get_biome_at(pos)`(static, `{id, name, color, grid}` 반환) 하나만 쓴다** — 배경 수색, 오브젝트 배치, HUD 뱃지·미니맵, 다이버 심해 조명이 모두 이 함수를 참조한다.
- **`scripts/ocean_world.gd`** (`class_name OceanWorld`): 텍스처 에셋 없이 모든 배경·오브젝트를 `_draw()`의 `draw_rect` 도트(1칸 = `P` = 4px)로 그린다.
  - `_ready()`에서 고정 시드 RNG로 `objects: Array[Dictionary]`를 생성한다. 각 항목은 `t`(종류), 4px 스냅된 `x`/`y`(대개 바닥 중앙 기준), 변형용 랜덤 `v`, 컬링용 월드 `rect`, 종류별 추가 필드를 가진다. 새 오브젝트 종류는 `_generate()`에서 `_place(type, biome, rel, …)`(영역 네 귀퉁이가 모두 그 바이옴일 때만 놓음; 하늘 구름만 `_add()` 직접)로 등록하고 `_draw_object()`의 `match`에 그리기 함수를 추가한다. 애니메이션(흔들림·출렁임)이 `rect` 밖으로 나가지 않게 여유를 둘 것.
  - 매 프레임 `queue_redraw()`하고, `_view_rect()`(캔버스 변환의 역행렬 × 뷰포트 + 48px 마진) 안의 배경·오브젝트·바닥 기둥만 그리는 **뷰포트 컬링**에 의존한다. 그리기 루프를 추가할 때도 이 컬링을 지킬 것.
  - 물 색: `_ready()`에서 5×5 칸 중심의 `get_biome_at().color`(`BIOME_WATER`)를 칸 경계 근처(`BLEND_FRAC`)에서만 섞어 월드 16×8px당 1픽셀 텍스처로 한 번 굽고, `_draw_background()`는 화면에 보이는 영역만 `draw_texture_rect_region`으로 그린다.
  - 활성 영역 바닥(`active_bounds.end.y`, 월드 끝이 아닐 때)에는 `_draw_sand_floor()`가 물결 모양 모래 띠(`SAND_H`)를 그린다.
  - 장식 중층 생물(`_spawn_decor()`, 잠수 시작 때): 열대어·아기 바다거북·해마·얼룩 가오리(2프레임)·흰동가리 — 활성 칸 수에 비례해 8~14마리(`clampi(6 + 칸수/2, 8, 14)`), 수면 아래(Y ≥ 185) ~ 바닥−45 사이에 고르게. 노드·그룹 없이 `_decor` 배열을 `_draw_decor()`로만 그리므로 터치를 가로채지 않는다(좌우 끝에서 방향 전환, 종류별 파동).
  - 보물상자(`_spawn_chest()`, 판당 1개): 활성 바닥 `end.y − 32`의 Sprite2D(그룹 `treasure_chest`, meta `opened`). CatDiver가 터치(생물 다음 우선순위)로 다가가 75px 안에서 `chest_reached` → `open_chest()`: 뚜껑 열림·반짝임·"띠링"·`treasure_found(1)`(HUD 배너 "보물 발견! 진주 +1"). 보물 진주(`_chest_pearls`)는 완주 여부와 상관없이 보트 복귀 때 정산.
  - 다이빙 보트(`BOAT_POS` 340,135)는 오브젝트 목록이 아닌 `_draw_boat()`에서 셀 오프셋(`_bc`)으로 직접 그리며, 그리기 순서상 수면 위에 마지막으로 그려진다.
- **`scripts/pixel_art_factory.gd`** (`class_name PixelArtFactory`, RefCounted): 이미지·오디오 파일 없이 런타임에 에셋을 만든다. 스프라이트는 `Image.fill_rect`와 픽셀 헬퍼(`_rect`/`_px`/`_disc`/`_ring`/`_blend`)로 그리고 마지막에 `_outline()`으로 1px 외곽선을 두른다. 다이버는 `create_diver_texture(char_id, tank_count)` — **64x64**, 5종 친구(`CHAR_PAL`: cat/rabbit/otter/koala/bear, 귀·주둥이·코·장식만 다르고 몸·탱크는 공용). 기준점 `HELMET_C`(45,30)·`HELMET_R` 14·`EYE_L`/`EYE_R`. 코스튬은 `create_slot_costume_texture(slot, id)` — 같은 64x64 캔버스·기준점에 그린 투명 레이어라 어떤 친구에게도 그대로 겹친다(hat: crown/explorer_hat/gat, face: goggles/heart_glasses/blush, outfit: scarf/turtle_shell/angel_wings/hanbok_vest). 효과음은 사인파 합성 `AudioStreamWAV`(16bit 모노 22050Hz). `create_underwater_bgm()` = 8초 펜타토닉 오르골·마림바 루프(`LOOP_FORWARD`, 음마다 자기 구간만 계산하고 넘친 꼬리는 처음으로 감아 이음새 없음). `create_sea_life_texture(kind, variant)`·`create_chest_texture(opened)`. `create_radial_light_texture()`는 헬멧 라이트용 원형 그라데이션.
- **`scripts/cat_diver.gd`** (`class_name CatDiver`, Node2D): 노드 위치 = 64x64 스프라이트 중심(헬멧 중심 오프셋 `HELMET_CENTER` (13,-2), 앞발 `HAND` (6,13), `BODY_MARGIN` 32). 자식 `Sprite2D`·`AudioStreamPlayer`는 `_ready()`에서 코드로 만든다(`HelmetLight`만 씬에 있음). 스프라이트는 오른쪽을 보는 그림이 기준이며, 좌우 반전은 `flip_h`, 기울기는 `Sprite2D.rotation`에만 적용한다(노드 자체는 회전하지 않음).
  - 이동: 입력은 `InputEventScreenTouch`/`InputEventScreenDrag`만 받는다(마우스는 터치 에뮬레이션으로 들어오므로 마우스 이벤트까지 받으면 이중 처리됨). 처음 닿은 곳에 글자 생물이 있으면 조준(홀드 유영은 켜지 않음), 빈 바닷물이면 조준을 풀고 `is_touch_held = true`·`held_screen_pos`로 홀드 유영 시작(그 손가락 `_held_index`만 추적). `_physics_process()`가 홀드 중 매 프레임 `get_viewport().get_canvas_transform().affine_inverse() * held_screen_pos`를 목표로 삼아, 카메라가 따라 움직여도 화면 가장자리를 누르고 있으면 계속 나아간다. 손을 떼면(`release_touch()`) 마지막 목표까지 가서 감속 정지 — 짧은 탭과 홀드가 같은 경로다. 목표 반경 `DEADZONE`(20px) 안이면 좌우 반전·기울기 갱신을 멈추고 호버링(손가락 밑 떨림 방지, 단 글자 생물 접근 중엔 끝까지 다가가야 사거리에 들므로 데드존을 쓰지 않음). 홀드 중엔 `_draw()`가 손가락 위치에 맥동하는 픽셀 링 + 다이버~손가락 사이 물방울 3개를 그린다. `_clamp_to_water()`로 X `BODY_MARGIN`~활성 영역 오른쪽 끝−24, Y `MIN_Y`(175)~활성 영역 바닥−50 안을 지킨다.
  - 상태: `is_diving == false`면 보트 위(`BOAT_SPOT` 340,122)에서 보트와 같은 박자로 출렁이며 바다 터치·홀드 유영을 무시한다. `start_dive()`는 트윈으로 폴짝 → 수면에서 `create_splash_sound()` 재생 → `DIVE_SPOT`(340,240) 도착 후 `is_diving = true`. `return_to_boat()`는 즉시 보트 위로 돌아오고 `reset_lighting()`으로 낮 밝기 복귀.
  - 글자 생물 타겟팅: 터치 지점에 `creature_at()`(그룹 `LetterCreature.GROUP`의 `touch_distance()` ≤ 0)이 있으면 `target_creature`로 조준(링 표시) → `_update_targeting()`이 사거리 안쪽(×0.75) 지점으로 자동 접근 → 사거리(해파리 `harpoon_range` / 조개 `net_range`, 장비 레벨별)에 들면 `_fire_tool()`. 빈 바다 터치는 조준 취소. 도구가 날아가는 중(`is_attacking`)엔 터치·새 조준·`_fire_tool()` 재호출을 모두 무시(중복 발사 잠금)하고 제자리. 작살·뜰채는 `top_level` Sprite2D, 밧줄은 다이버 `_draw()`. 명중 순간 `tool_hit(creature, tool)` 시그널 → 판정은 OceanWorld. `tool_used(tool)` → HUD 도구 뱃지.
  - 길잡이: `idle_time`(잠수 중 터치 홀드·이동·조준·도구 없이 멈춘 시간)이 5초를 넘으면 OceanWorld가 `show_hint_bubbles(목표 생물 위치)`를 불러 7×7 황금 기포 4개가 그쪽으로 흘러간다(4초마다 반복).
  - 피드백: `play_feedback(correct, syllable)` = 포획 "띠링"/튕김 "통~" + `speak_syllable()`(한국어 TTS로 음절만 읽음). TTS는 `project.godot`의 `audio/general/text_to_speech=true` + `DisplayServer.FEATURE_TEXT_TO_SPEECH` + `tts_get_voices_for_language("ko")` 음성이 있을 때만, 없으면 효과음만(헤드리스 포함 에러 없음). 앞소리 잘림 방지로 `tts_stop()` → 0.06초 쉼 → 앞에 공백 붙여 읽기(연속 요청은 마지막 것만). `prime_tts()`는 [잠수 시작!] 터치 순간 빈 문장을 말해 iPad 사파리 음성 엔진을 깨운다.
  - 장비·코스튬: `apply_upgrades_and_costume()`가 SaveManager 레벨로 `harpoon_range`(110/145/180)·`harpoon_speed`·`net_range`(65/95/125)·`speed_mult`(오리발 1.0/1.2/1.4, 최고 속도·가속에 곱함)를 정하고, 친구(`selected_character`)·3부위 코스튬을 본체 Sprite2D의 자식 `OutfitSprite` → `FaceSprite` → `HatSprite`(아래→위)에 입힌다(회전·둥실거림은 자식이라 자동, `flip_h`는 `_sync_layers()`로 매 프레임 동기화). SaveManager의 `upgrades_changed`/`costume_changed`/`character_changed`로 자동 재적용되며, 처음 불러올 때를 빼고 옷·친구가 바뀌면 `play_dressup_reaction()`(찌그러졌다 통통 + 반짝임 + 소리). 다이버는 Control/Area가 아니라 터치를 가로채지 않으므로 입력 우선순위는 UI(버튼 STOP) > 글자 생물(`creature_at`) > 빈 바다 이동 그대로다.
  - 심해 조명: `OceanWorld.is_deep_sea(pos)`(확장팩 열림 + Y ≥ 2048)일 때만 1.2초에 걸쳐 `../CanvasModulate` 색을 `#182442`로, `HelmetLight`(PointLight2D) 밝기를 씬 설정값까지 올리고, 벗어나면 `Color.WHITE`·소등으로 되돌린다.
  - 물결 링·기포는 월드 좌표 배열(`_ripples`/`_bubbles`)로 관리하고, 다이버의 `_draw()`에서 `pos - global_position`으로 바꿔 그린다. 기포는 수면(Y=140)에서 사라진다.
- **`scripts/hud_controller.gd`** (CanvasLayer, layer 10 — `CanvasModulate` 영향 없음): UI 노드를 전부 `_ready()`에서 코드로 만든다. 좌상단 바이옴 뱃지(+탱크 아이콘), 우상단 90×90 미니맵(활성 칸 `active_cols × active_rows`만 80×80 안에 꽉 차게, 바닥 모래 띠), 미니맵 아래 [보트 복귀], 우측 하단 도구 뱃지, 상단 중앙 단어 조립 패널(진행도·이번 진주·음절 슬롯 — 잡은 칸 민트 / 다음 칸 반짝이는 노란 테두리+흐린 글자 / 뒤 칸 어둡게, 터치하면 다음 음절 발음), 단어 완성 배너(48px), 완주 버튼, 보트 캠프 오버레이(560×340): 탭 [출항 준비](학습 단계 3버튼 + 싱글/더블 탱크 카드 + [잠수 시작!]) / [단어 도감](ScrollContainer 안 단계별 4열 카드, 미해금 '?', 해금 카드 터치 → 반짝임·튕김·단어 발음, 카드는 `MOUSE_FILTER_PASS`라 카드 위 드래그로 스크롤) / [상점·친구] = 인형놀이 쇼케이스 옷장(왼쪽: 128×128 마네킹 — 지금 친구+탱크+outfit→face→hat 레이어를 64x64 그대로 2배 Nearest로 겹침, 터치하면 통통+반짝임+"띠링" / [모두 벗기] / 테마 세트 뱃지 3개(완성=금색, 아니면 n/m). 오른쪽: [친구]/[머리]/[얼굴]/[의상]/[장비] 카테고리 탭 + `_shop_scroll` 안 그리드 — 친구 카드 [함께하기]/[함께하는 중], 코스튬 카드 구매→[착용하기]→[착용 중](다시 누르면 그 부위만 벗기), 장비 카드 레벨·효과·비용(초록=살 수 있음, 회색=진주 부족→흔들림+"통~", 금색 MAX). 테마 세트가 새로 완성되면 팡파르 + `_show_banner()` 축하), 미니맵 왼쪽 소리 버튼(도트 스피커, `_set_muted()`가 Master 버스 음소거 + `SaveManager.is_muted` 저장; BGM `_bgm`은 -14dB로 계속 반복, 헤드리스에선 재생 안 함·종료 시 정지), 우측 상단 보유 진주(아이콘을 0.6초 간격 안으로 5번 연속 터치 → 부모님 테스트용 진주 +10). 도구 뱃지는 `버블 작살 Lv.N`. OceanWorld는 `world_path`로 참조하고 그 시그널로 갱신한다. `_set_diving_ui(on)`이 수중 HUD와 캠프 오버레이를 서로 바꿔 보여 준다. 버튼은 `_make_button()`(flat `Button` + `draw` 시그널로 도트 그림)으로 만든다. 빈 영역은 `MOUSE_FILTER_IGNORE`, 버튼만 `MOUSE_FILTER_STOP`이라 버튼 위 터치는 다이버 이동으로 새지 않는다.
- **`scripts/save_manager.gd`** (Autoload `SaveManager`, class_name 없음 — 싱글턴 이름과 충돌): `user://save_data.json`(웹은 브라우저 IndexedDB)에 `total_pearls`·`unlocked_words`·`equipped_costumes`(`{hat, face, outfit}` → id 또는 "none")·`selected_character`(`CHARACTERS` 5종)·`upgrade_levels`·`unlocked_costumes`(모든 부위 통합)·`completed_sets`(구버전엔 없으면 [])·`is_muted`(`set_muted()`)를 저장. 테마 세트 `THEME_SETS`(조선 선비: gat+hanbok_vest / 바다 히어로: goggles+scarf / 왕실 천사: crown+heart_glasses+angel_wings) — `unlock_costume()` 뒤 `check_and_award_sets()`가 구성품을 모두 가진 세트를 1회만 완성 처리하고 세트당 진주 `SET_BONUS`(3)를 지급한 뒤 `sets_completed(ids)` (HUD도 시작 때 한 번 불러 예전 세이브 몫을 축하). `set_progress(id)`. 구버전 단일 키 `equipped_costume`은 불러올 때 그 아이템의 부위로 옮기고 다시 쓰지 않는다. 착용 API: `equip_slot_item(slot, id)`·`unequip_slot(slot)`·`unequip_all()`·`equipped_in(slot)`·`is_equipped(id)`·`slot_of(id)`(static), 호환용 `equip_costume(id)`, 친구 `select_character(id)`. `add_pearls()`/`unlock_word()`/`spend_pearls()`/`upgrade_equipment(type)`(비용 `UPGRADE_COSTS` Lv.2 3·Lv.3 6, 최대 3)/`unlock_costume(id)`(구매)/`equip_costume(id)`가 즉시 저장(임시 파일→바꿔치기) 후 `pearls_changed`/`words_changed`/`upgrades_changed`/`costume_changed`. 코스튬 카탈로그 `COSTUMES`(id → slot·name·price)/`COSTUME_ORDER`/`SLOTS`, 보유 목록 `unlocked_costumes`(기본 `["none"]`, 구버전 세이브에 없으면 기본값). 다른 스크립트가 이 상수를 쓸 땐 `preload("res://scripts/save_manager.gd")`로 읽는다. 불러올 때 값마다 형식 검사, 깨진 파일은 기본값으로 시작. **다른 스크립트는 전역 이름 `SaveManager` 대신 `get_node_or_null(^"/root/SaveManager")`로 찾는다** — `-s` 스크립트 모드에서는 Autoload 전역 이름이 컴파일 시점에 없어 이름으로 쓰면 컴파일 오류가 난다(노드는 있다). 테스트는 `-- --save-path=<스크래치 경로>`로 실제 저장을 건드리지 않게 한다.
- **`scripts/word_database.gd`** (`class_name WordDatabase`, static): 단어 20개(`WORDS`, 1~3단계) — `{word, syllables, distractors, tier}`. `TIER_NAMES`, `icon_for(word)`(도감 아이콘: 해파리→jelly, 조개·바지락→clam, 나머지 bubble). `pick_round(tier, word)` / `make_round(entry)`가 정답 음절 + 방해 음절을 합쳐 `ROUND_SIZE`(6)개로 섞은 `choices: [{syllable, correct}]`를 돌려준다.
- **`scripts/letter_creature.gd`** (`class_name LetterCreature`, Area2D): `creature_type` `"floating"`(해파리, 노드 위치 = 몸 중심, 사인파 유영) / `"bottom"`(조개, 노드 위치 = 몸 바닥, 가끔 들썩). 생물 위에 2배 확대한 글자 방울 + 24px 음절 `Label`(흰 글자·검은 외곽선). 텍스처는 static 캐시로 종류별 1회 생성. `play_bounce_back()` = 오답 튕김 트윈, `push_away(from)` = 반대쪽으로 밀려남(조개는 옆으로 조금), `play_capture(to)` = 방울이 다이버에게 빨려 들어가며 반짝임(CPUParticles2D) 후 `queue_free`. 터치 판정은 방울 원(`ORB_TOUCH_R` 34) + 몸 원(`BODY_TOUCH_R` 28) — 입력은 CatDiver가 직접 판정한다.
- **탐험 코스·판정** (`ocean_world.gd`): HUD가 잠수 전에 `configure_course(tier, goal)`(goal = `goal_for_tanks()`: 싱글 1 / 더블 3) → `CatDiver.dive_started` → `_start_next_word()`가 같은 tier에서 이번 탐험에 안 나온 단어를 뽑아 `spawn_word_creatures()`(→ `current_round`·`next_index`) + `round_started(round, word_no, goal)`. `tool_hit` → `_on_tool_hit()`: 명중 음절 == `syllables[next_index]`면 포획(`syllable_captured`), 아니면(순서 틀린 정답 음절 포함) 튕김. 단어 완성 → 남은 생물 `fade_out()`, 다이버 `play_fanfare()`·`celebrate()`, `word_completed`, 0.7초 뒤 낱말 발음, 1.5초 뒤 다음 단어 또는 완주(`course_completed(reward, bonus)`: 기본 `COURSE_REWARD` 싱글 2 / 더블 5 + 이번 탐험에서 새로 도감에 오른 단어마다 +1, 완주 버튼에 "새 단어 발견 보너스 +N개!"). 단어 완성 즉시 `SaveManager.unlock_word()`, 보상은 `returned_to_boat` 때 `SaveManager.add_pearls()`로 정산. 지연 콜백은 `_round_gen`으로 지난 판이면 무시. 생물은 입수 지점/다이버 둘레 220~650px, Y ≥ 230, 110px 간격, 짝수 번째 해파리·홀수 번째 조개(근처 바위 윗면). 더블 코스는 `_guide_dir()`로 n번째 단어를 `GUIDE_DEPTH_FRACS`(활성 영역 높이의 0.2/0.55/0.85) 쪽 ±65° 원뿔, 반경 ≤ 720px 안에만 스폰해 점점 깊이 유도한다. 모든 생물은 `safe_rect()`(활성 영역 좌우 70px 안쪽, Y 185 ~ 바닥−50) 안에 고정(`clamp_safe`)되고, 매 프레임 `_separate_creatures()`가 `layout_point()` 기준 75px 안으로 겹친 쌍을 부드럽게 밀어낸다(조개는 옆으로만, `nudge()`).
- **`scripts/world_camera.gd`** (Camera2D): `target_path`(기본 `../CatDiver`)를 `lerp(…, 4.5 * delta)`로 따라간다. `process_priority = 10`이라 다이버 이동 뒤에 처리된다. 카메라 중심은 매 프레임 `OceanWorld.active_bounds`에서 뷰포트 절반 크기(341.5, 256)만큼 안쪽으로 제한해 활성 맵 밖이 보이지 않게 한다.
- **`scenes/main.tscn`**: `Main(Node2D)` → `OceanWorld`, `CatDiver`(340,122 보트 위) → `HelmetLight`, `Camera2D`(`world_camera.gd`), `CanvasModulate`, `HUDLayer`(`hud_controller.gd`).

## GDScript 주의사항

- Dictionary 값에서 `:=` 타입 추론을 하면 오류가 난다. `var x: float = o.x`처럼 명시 타입을 쓴다.
- 다른 스크립트의 상수를 `const`에 쓰려면 `OceanWorld.WORLD_W`처럼 `class_name`으로 접근한다 (그 스크립트에 파싱 오류가 있으면 연쇄로 "not a constant expression" 오류가 난다 — 첫 오류부터 본다).
- `len` 등 내장 함수 이름을 지역 변수로 쓰지 않는다.
- 들여쓰기는 탭. `.godot/`은 생성물이므로 수정하지 않는다.
