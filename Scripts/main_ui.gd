extends Control
class_name MainUI


signal button_click(index:int)

@onready var rebuild_btn: Button = $HBoxContainer/NinePatchRect/MarginContainer/VBoxContainer/RebuildButton

func _on_button_button_up(index: int) -> void:
	button_click.emit(index)
	close_window()

func _on_scrnbtn_button_up() -> void:
	close_window()
	pass # Replace with function body.

func open_window(show_rebuild: bool)->void:
	visible = true
	rebuild_btn.visible = show_rebuild

func close_window()->void:
	visible = false
