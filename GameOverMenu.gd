extends CanvasLayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.8)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 30)
	center.add_child(vbox)
	
	var title = Label.new()
	title.text = "GAME OVER"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color.RED)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	var btn_restart = Button.new()
	btn_restart.text = "다시시작하기"
	btn_restart.add_theme_font_size_override("font_size", 32)
	btn_restart.custom_minimum_size = Vector2(300, 60)
	btn_restart.pressed.connect(self._on_restart_pressed)
	vbox.add_child(btn_restart)
	
	var btn_menu = Button.new()
	btn_menu.text = "메뉴화면으로 가기"
	btn_menu.add_theme_font_size_override("font_size", 32)
	btn_menu.custom_minimum_size = Vector2(300, 60)
	btn_menu.pressed.connect(self._on_menu_pressed)
	vbox.add_child(btn_menu)

func show_game_over():
	visible = true
	get_tree().paused = true

func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://StageSelect.tscn")
