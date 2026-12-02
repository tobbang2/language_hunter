extends Camera2D
## 고양이 다이버를 부드럽게 따라가되, 현재 코스의 활성 맵(OceanWorld.active_bounds) 밖이 화면에 보이지 않게 제한한다.

@export var target_path: NodePath = ^"../CatDiver"
@export var follow_speed := 4.5

var target: Node2D


func _ready() -> void:
	target = get_node_or_null(target_path) as Node2D
	# 다이버가 이번 프레임 이동을 끝낸 뒤 따라가도록 늦게 처리
	process_priority = 10
	if target:
		global_position = _clamp_to_world(target.global_position)
	else:
		global_position = _clamp_to_world(global_position)


func _process(delta: float) -> void:
	if target:
		global_position = global_position.lerp(target.global_position, minf(1.0, follow_speed * delta))
	global_position = _clamp_to_world(global_position)


## 뷰포트 절반 크기(기준 683x512 → 341.5, 256)만큼 활성 영역 안쪽으로 카메라 중심을 제한 (매 프레임 다시 읽는다)
func _clamp_to_world(p: Vector2) -> Vector2:
	var half := get_viewport_rect().size * 0.5 / zoom
	var area := OceanWorld.active_bounds
	var lo := area.position + half
	var hi := area.end - half
	return Vector2(
		clampf(p.x, lo.x, maxf(lo.x, hi.x)),
		clampf(p.y, lo.y, maxf(lo.y, hi.y)))
