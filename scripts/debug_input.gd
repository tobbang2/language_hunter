class_name DebugInput
extends RefCounted
## 입력 디버그 로그. 콘솔에 "[DEBUG_INPUT] <초> <내용>" 으로 남긴다 (글자 수집 단계·슬롯 상태·입력 잠금 변화·
## 터치를 가로챈 UI 노드). 웹 빌드에서는 브라우저 개발자 콘솔에 찍힌다. enabled = false 로 끈다.

static var enabled := true


static func trace(msg: String) -> void:
	if enabled:
		print("[DEBUG_INPUT] %.2f %s" % [Time.get_ticks_msec() / 1000.0, msg])
