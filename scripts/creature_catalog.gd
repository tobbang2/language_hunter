class_name CreatureCatalog
extends RefCounted
## 글자 생물 카탈로그 (데이터 중심). 새 동물 = 아래 KINDS 에 한 줄 + CreatureArtFactory 에 "tex" 함수 하나.
## OceanWorld 는 테마("ocean"/"forest")와 자리 타입("floating" 물속·공중 / "bottom" 바위·땅)으로
## pick() 해서 스폰하고, LetterCreature 는 kind 하나로 텍스처·기준점·움직임을 모두 정한다.
##
## 키 설명
##   theme    "ocean" | "forest"            스폰 풀 테마
##   type     "floating" | "bottom"         자리 타입 (바다 bottom = 바위 위, 숲 bottom = 땅 위)
##   motion   "drift"  물속 배회 (playable_rect 안 선회·반사)
##            "sit"    제자리에서 가끔 들썩 (조개)
##            "flutter" 가로로 날며 오르내림 (나비·부엉이)
##            "hop"    통통 뛰었다 멈춰 서기 (다람쥐·여우·고슴도치)
##   tex      CreatureArtFactory 함수 이름 — (variant, frame) -> ImageTexture
##   frames   애니메이션 프레임 수 / variants 색 변형 수 (기본 1)
##   fps      프레임 전환 속도 (drift·flutter) / speed 이동 속도 (flutter·hop, px/초)
##   scale    스프라이트 배율 / body 몸 중심 / orb 글자 방울 중심 (노드 기준, px)
##   orb_tex  "orb" 진주 방울 | "dew" 이슬방울 | "acorn" 황금 도토리
##   flip     진행 방향으로 좌우 반전 / thread 몸과 방울을 실로 잇기 / weight 스폰 가중치
const KINDS := {
	# ── 바다 ──
	"jelly": {"theme": "ocean", "type": "floating", "motion": "drift", "tex": "jelly_frame",
		"scale": 1.0, "body": Vector2(0, 0), "orb": Vector2(0, -42), "orb_tex": "orb", "weight": 3},
	"turtle": {"theme": "ocean", "type": "floating", "motion": "drift", "tex": "turtle_frame",
		"frames": 2, "fps": 2.5, "scale": 1.5, "body": Vector2(0, 0), "orb": Vector2(0, -44),
		"orb_tex": "orb", "flip": true, "weight": 2},
	"puffer": {"theme": "ocean", "type": "floating", "motion": "drift", "tex": "puffer_frame",
		"frames": 2, "fps": 1.2, "scale": 1.5, "body": Vector2(0, 0), "orb": Vector2(0, -46),
		"orb_tex": "orb", "flip": true, "weight": 2},
	"seahorse": {"theme": "ocean", "type": "floating", "motion": "drift", "tex": "seahorse_frame",
		"frames": 2, "fps": 4.0, "scale": 1.5, "body": Vector2(0, 0), "orb": Vector2(0, -50),
		"orb_tex": "orb", "flip": true, "weight": 2},
	"clam": {"theme": "ocean", "type": "bottom", "motion": "sit", "tex": "clam_frame",
		"scale": 1.0, "body": Vector2(0, -12), "orb": Vector2(0, -52), "orb_tex": "orb", "weight": 1},
	# ── 숲 ──
	"butterfly": {"theme": "forest", "type": "floating", "motion": "flutter", "tex": "butterfly_frame",
		"frames": 2, "variants": 3, "fps": 7.0, "speed": 26.0, "scale": 1.5, "body": Vector2(0, 0),
		"orb": Vector2(0, 42), "orb_tex": "dew", "thread": true, "weight": 3},
	"owl": {"theme": "forest", "type": "floating", "motion": "flutter", "tex": "owl_frame",
		"frames": 2, "fps": 3.0, "speed": 18.0, "scale": 1.5, "body": Vector2(0, 0),
		"orb": Vector2(0, 46), "orb_tex": "dew", "flip": true, "thread": true, "weight": 2},
	"squirrel": {"theme": "forest", "type": "bottom", "motion": "hop", "tex": "squirrel_frame",
		"frames": 2, "speed": 70.0, "scale": 1.5, "body": Vector2(0, -14), "orb": Vector2(0, -54),
		"orb_tex": "acorn", "flip": true, "weight": 1},
	"fox": {"theme": "forest", "type": "bottom", "motion": "hop", "tex": "fox_frame",
		"frames": 2, "speed": 80.0, "scale": 1.5, "body": Vector2(0, -14), "orb": Vector2(0, -56),
		"orb_tex": "acorn", "flip": true, "weight": 1},
	"hedgehog": {"theme": "forest", "type": "bottom", "motion": "hop", "tex": "hedgehog_frame",
		"frames": 2, "speed": 45.0, "scale": 1.5, "body": Vector2(0, -12), "orb": Vector2(0, -50),
		"orb_tex": "acorn", "flip": true, "weight": 1},
}

static var _tex_cache := {}
static var _factory: CreatureArtFactory


## 키 값 (없으면 기본값)
static func prop(kind: String, key: String, fallback: Variant = null) -> Variant:
	return (KINDS.get(kind, KINDS.jelly) as Dictionary).get(key, fallback)


## 테마·자리 타입에 맞는 종류들
static func kinds_for(theme_id: String, type: String) -> Array[String]:
	var out: Array[String] = []
	for k: String in KINDS:
		if KINDS[k].theme == theme_id and KINDS[k].type == type:
			out.append(k)
	return out


## 가중치 무작위로 한 종류 고르기 (없으면 기본: 바다 해파리 / 숲 나비)
static func pick(theme_id: String, type: String, rng: RandomNumberGenerator) -> String:
	var pool := kinds_for(theme_id, type)
	if pool.is_empty():
		return "butterfly" if theme_id == "forest" else "jelly"
	var total := 0.0
	for k in pool:
		total += float(KINDS[k].get("weight", 1))
	var roll := rng.randf() * total
	for k in pool:
		roll -= float(KINDS[k].get("weight", 1))
		if roll <= 0.0:
			return k
	return pool[-1]


## 종류·변형·프레임 텍스처 (종류별 한 번만 만들어 공유)
static func texture(kind: String, variant: int = 0, frame: int = 0) -> Texture2D:
	var key := "%s/%d/%d" % [kind, variant, frame]
	if not _tex_cache.has(key):
		if _factory == null:
			_factory = CreatureArtFactory.new()
		_tex_cache[key] = _factory.call(str(prop(kind, "tex", "jelly_frame")), variant, frame)
	return _tex_cache[key]


## 글자 방울 텍스처
static func orb_texture(orb_kind: String) -> Texture2D:
	var key := "orb/" + orb_kind
	if not _tex_cache.has(key):
		if _factory == null:
			_factory = CreatureArtFactory.new()
		match orb_kind:
			"dew":
				_tex_cache[key] = _factory.create_dewdrop_orb_texture()
			"acorn":
				_tex_cache[key] = _factory.create_acorn_orb_texture()
			_:
				_tex_cache[key] = _factory.create_letter_orb_texture()
	return _tex_cache[key]
