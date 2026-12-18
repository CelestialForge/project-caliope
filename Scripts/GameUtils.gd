extends Node
class_name GameUtils

static func detect_click_or_touch(event: InputEvent) -> bool:
	if event.device == InputEvent.DEVICE_ID_EMULATION : return false
	var is_touch : bool = event is InputEventScreenTouch and event.is_pressed()
	var is_click : bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()
	return is_click or is_touch

static func vec2i_to_str(vec: Vector2i)->String:
	return "[%d, %d]" % [vec.x, vec.y]
