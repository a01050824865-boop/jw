extends Node2D

const GhostScene = preload("res://Ghost.tscn")
const PlayerScene = preload("res://Player.tscn")
const SpawnEffectScript = preload("res://SpawnEffect.gd")

var dots = []
var score = 0
var stage_start_score = 0
var current_stage = 1
var font: Font
var ghost_spawned = [false, false, false, false]

var wall_drawer: Node2D
var dot_drawer: Node2D
var game_over_menu: CanvasLayer

func _ready():
	font = ThemeDB.fallback_font
	current_stage = MapData.selected_stage
	
	# Center the whole game view
	var viewport = get_viewport_rect().size
	var map_w = MapData.COLS * MapData.TILE_SIZE
	var map_h = MapData.ROWS * MapData.TILE_SIZE
	position = Vector2((viewport.x - map_w) / 2, (viewport.y - map_h) / 2)
	
	# 일시정지 메뉴 추가
	var pause_menu = CanvasLayer.new()
	pause_menu.set_script(preload("res://PauseMenu.gd"))
	add_child(pause_menu)
	
	# 게임오버 메뉴 추가
	game_over_menu = CanvasLayer.new()
	game_over_menu.set_script(preload("res://GameOverMenu.gd"))
	add_child(game_over_menu)
	
	# 드로어 노드 설정 (최적화용)
	wall_drawer = Node2D.new()
	add_child(wall_drawer)
	wall_drawer.draw.connect(self._on_wall_draw)
	
	dot_drawer = Node2D.new()
	add_child(dot_drawer)
	dot_drawer.draw.connect(self._on_dot_draw)
	
	start_stage()

func start_stage():
	# 기존 몬스터 및 플레이어 제거
	var old_player = get_node_or_null("Player")
	if old_player:
		remove_child(old_player)
		old_player.queue_free()
	for child in get_children():
		if child is Ghost:
			child.queue_free()
	
	# 변수 초기화
	dots.clear()
	ghost_spawned = [false, false, false, false]
	stage_start_score = score
	
	# 스테이지에 맞는 맵 전환
	MapData.set_stage(current_stage)
	
	# 플레이어 재생성
	var player = PlayerScene.instantiate()
	player.name = "Player"
	player.grid_pos = Vector2(14, 23)
	
	# 스테이지별 부스트 쿨타임 설정
	if current_stage == 1:
		player.boost_cooldown_max = 30.0
		player.boost_disabled = false
	elif current_stage == 2:
		player.boost_cooldown_max = 40.0
		player.boost_disabled = false
	elif current_stage == 3:
		player.boost_cooldown_max = 50.0
		player.boost_disabled = false
	elif current_stage == 4:
		player.boost_cooldown_max = 60.0
		player.boost_disabled = false
	else: # 5스테이지
		player.boost_cooldown_max = 0.0
		player.boost_disabled = true
	
	add_child(player)
	
	# Parse Map for dots
	for y in range(MapData.ROWS):
		for x in range(MapData.COLS):
			var tile = MapData.active_level[y][x]
			if tile == 2: # Dot
				dots.append({ "pos": Vector2(x, y), "type": "dot", "active": true })
			elif tile == 3: # Power Pellet
				dots.append({ "pos": Vector2(x, y), "type": "power", "active": true })
	
	# 시작할 때는 빨강색 몬스터(0번)만 소환
	spawn_ghost(0)
	
	# 추가 소환 조건 (스테이지가 2이상이라서 이미 점수가 높은 경우 다시 스폰)
	check_ghost_spawns()
	
	# 벽 그리기 1회 실행, 점 그리기 1회 실행
	wall_drawer.queue_redraw()
	dot_drawer.queue_redraw()

func next_stage():
	current_stage += 1
	MapData.selected_stage = current_stage
	start_stage()

var score_label: Label
var boost_panel: Panel
var boost_style: StyleBoxFlat
var boost_label: Label
var ui_setup_done: bool = false

func _setup_ui():
	if ui_setup_done: return
	ui_setup_done = true
	
	var ui_canvas = CanvasLayer.new()
	add_child(ui_canvas)
	
	score_label = Label.new()
	score_label.add_theme_font_size_override("font_size", 20)
	score_label.position = Vector2(10, 5)
	ui_canvas.add_child(score_label)
	
	boost_panel = Panel.new()
	boost_style = StyleBoxFlat.new()
	boost_style.border_width_bottom = 2
	boost_style.border_width_top = 2
	boost_style.border_width_left = 2
	boost_style.border_width_right = 2
	boost_style.border_color = Color.WHITE
	boost_panel.add_theme_stylebox_override("panel", boost_style)
	
	var viewport = get_viewport_rect().size
	boost_panel.position = Vector2(viewport.x - 170, 10)
	boost_panel.size = Vector2(160, 30)
	ui_canvas.add_child(boost_panel)
	
	boost_label = Label.new()
	boost_label.add_theme_font_size_override("font_size", 16)
	boost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	boost_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	boost_panel.add_child(boost_label)

func _process(_delta):
	_setup_ui()
	
	# Update UI text continuously without triggering full map redraw
	if score_label:
		score_label.text = "SCORE: " + str(score) + "   STAGE: " + str(current_stage)
		
	var player = get_node_or_null("Player")
	if player and boost_label and boost_style:
		if player.boost_disabled:
			boost_style.bg_color = Color(0.3, 0.0, 0.0) # Dark red
			boost_label.text = "BOOST (Q) DISABLED"
		elif player.boost_active:
			boost_style.bg_color = Color(0.2, 0.8, 0.2) # Green
			boost_label.text = "BOOST ON! (" + str(int(player.boost_time_left)) + "s)"
		elif player.boost_cooldown > 0:
			boost_style.bg_color = Color(0.4, 0.4, 0.4) # Gray
			boost_label.text = "CD: " + str(int(player.boost_cooldown)) + "s"
		else:
			boost_style.bg_color = Color(0.2, 0.5, 1.0) # Blue
			boost_label.text = "BOOST (Q) READY"
			
	# Check collisions with dots
	if player:
		var pg = player.grid_pos
		var active_dots_count = 0
		var ate_dot = false
		for d in dots:
			if d.active:
				if d.pos == pg:
					d.active = false
					ate_dot = true
					score += 10 if d.type == "dot" else 50
				else:
					active_dots_count += 1
					
		if ate_dot:
			# Map needs to be redrawn only when a dot is eaten
			dot_drawer.queue_redraw()
			check_ghost_spawns()
			
			if active_dots_count == 0:
				next_stage()
				return
	
	# Simple Player-Ghost collision check
	for child in get_children():
		if child is Ghost and player:
			if child.position.distance_to(player.position) < MapData.TILE_SIZE * 0.8 or child.grid_pos == player.grid_pos:
				game_over_menu.show_game_over()

func check_ghost_spawns():
	var current_stage_score = score - stage_start_score
	if current_stage_score >= 200 and not ghost_spawned[1]:
		spawn_ghost(1)
	if current_stage_score >= 750 and not ghost_spawned[2]:
		spawn_ghost(2)
	if current_stage_score >= 1200 and not ghost_spawned[3]:
		spawn_ghost(3)

func spawn_ghost(index: int):
	var player = get_node_or_null("Player")
	if not player: return
	var ghost_colors = [Color.RED, Color(1.0, 0.5, 0.5), Color.CYAN, Color.ORANGE]
	var ghost_starts = [Vector2(13, 11), Vector2(14, 11), Vector2(13, 11), Vector2(14, 11)]
	
	var ghost = GhostScene.instantiate()
	ghost.setup(ghost_starts[index], ghost_colors[index], player)
	
	if current_stage == 1:
		ghost.speed_multiplier = 0.7 
	elif current_stage == 2:
		ghost.speed_multiplier = 0.85 
	else:
		ghost.speed_multiplier = 1.0 + (current_stage - 3) * 0.15 
		
	add_child(ghost)
	ghost_spawned[index] = true
	
	var effect = Node2D.new()
	effect.set_script(SpawnEffectScript)
	var start_grid = ghost_starts[index]
	var spawn_world_pos = Vector2(
		start_grid.x * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0,
		start_grid.y * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0
	)
	effect.setup(spawn_world_pos, ghost_colors[index])
	add_child(effect)

func _on_wall_draw():
	# Draw Walls (한 번만 실행됨)
	for y in range(MapData.ROWS):
		for x in range(MapData.COLS):
			var tile = MapData.active_level[y][x]
			if tile == 1:
				var rect = Rect2(x * MapData.TILE_SIZE, y * MapData.TILE_SIZE, MapData.TILE_SIZE, MapData.TILE_SIZE)
				wall_drawer.draw_rect(rect, Color(0, 0, 0.8), false, 2.0)
				wall_drawer.draw_rect(rect.grow(-2), Color(0, 0, 0.4), true)
			elif tile == 4: # Gate
				var rect = Rect2(x * MapData.TILE_SIZE, y * MapData.TILE_SIZE + MapData.TILE_SIZE*0.4, MapData.TILE_SIZE, MapData.TILE_SIZE*0.2)
				wall_drawer.draw_rect(rect, Color.PINK, true)

func _on_dot_draw():
	# Draw Dots (점이 먹힐 때마다 실행됨)
	for d in dots:
		if d.active:
			var w_pos = Vector2(d.pos.x * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0, d.pos.y * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0)
			if d.type == "dot":
				dot_drawer.draw_circle(w_pos, MapData.TILE_SIZE * 0.15, Color(1, 0.8, 0.6))
			elif d.type == "power":
				dot_drawer.draw_circle(w_pos, MapData.TILE_SIZE * 0.35, Color(1, 0.8, 0.6))
