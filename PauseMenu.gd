extends CanvasLayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	
	var btn = Button.new()
	btn.text = "메뉴화면으로 가기"
	btn.add_theme_font_size_override("font_size", 32)
	btn.custom_minimum_size = Vector2(300, 80)
	btn.pressed.connect(self._on_menu_button_pressed)
	center.add_child(btn)

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		visible = not visible
		get_tree().paused = visible

func _on_menu_button_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://StageSelect.tscn")
