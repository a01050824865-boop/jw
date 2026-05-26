extends Node2D

const GhostScene = preload("res://Ghost.tscn")
const PlayerScene = preload("res://Player.tscn")

var dots = []
var score = 0
var font: Font

func _ready():
	font = ThemeDB.fallback_font
	# Center the whole game view
	var viewport = get_viewport_rect().size
	var map_w = MapData.COLS * MapData.TILE_SIZE
	var map_h = MapData.ROWS * MapData.TILE_SIZE
	position = Vector2((viewport.x - map_w) / 2, (viewport.y - map_h) / 2)
	# Spawn Player
	var player = PlayerScene.instantiate()
	player.name = "Player"
	player.grid_pos = Vector2(14, 23)
	add_child(player)
	# Spawn Ghosts
	var ghost_colors = [Color.RED, Color(1.0, 0.5, 0.5), Color.CYAN, Color.ORANGE]
	var ghost_starts = [Vector2(13, 11), Vector2(14, 11), Vector2(13, 13), Vector2(14, 13)]
	for i in range(4):
		var ghost = GhostScene.instantiate()
		ghost.setup(ghost_starts[i], ghost_colors[i], player)
		add_child(ghost)

	# Parse Map for dots
	for y in range(MapData.ROWS):
		for x in range(MapData.COLS):
			var tile = MapData.LEVEL[y][x]
			if tile == 2: # Dot
				dots.append({ "pos": Vector2(x, y), "type": "dot", "active": true })
			elif tile == 3: # Power Pellet
				dots.append({ "pos": Vector2(x, y), "type": "power", "active": true })

func _process(_delta):
	# Check collisions with dots
	var player = get_node_or_null("Player")
	if player:
		var pg = player.grid_pos
		for d in dots:
			if d.active and d.pos == pg:
				d.active = false
				score += 10 if d.type == "dot" else 50
				queue_redraw()
	
	# Simple Player-Ghost collision check
	for child in get_children():
		if child is Ghost and player:
			if child.position.distance_to(player.position) < MapData.TILE_SIZE * 0.8 or child.grid_pos == player.grid_pos:
				# Game Over simple restart
				get_tree().reload_current_scene()

func _draw():
	# Draw Walls
	for y in range(MapData.ROWS):
		for x in range(MapData.COLS):
			var tile = MapData.LEVEL[y][x]
			if tile == 1:
				var rect = Rect2(x * MapData.TILE_SIZE, y * MapData.TILE_SIZE, MapData.TILE_SIZE, MapData.TILE_SIZE)
				# Draw smooth walls (we just draw solid blue rects for now, or slightly rounded)
				draw_rect(rect, Color(0, 0, 0.8), false, 2.0)
				# Inner fill
				draw_rect(rect.grow(-2), Color(0, 0, 0.4), true)
			elif tile == 4: # Gate
				var rect = Rect2(x * MapData.TILE_SIZE, y * MapData.TILE_SIZE + MapData.TILE_SIZE*0.4, MapData.TILE_SIZE, MapData.TILE_SIZE*0.2)
				draw_rect(rect, Color.PINK, true)
	
	# Draw Dots
	for d in dots:
		if d.active:
			var w_pos = Vector2(d.pos.x * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0, d.pos.y * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0)
			if d.type == "dot":
				draw_circle(w_pos, MapData.TILE_SIZE * 0.15, Color(1, 0.8, 0.6))
			elif d.type == "power":
				draw_circle(w_pos, MapData.TILE_SIZE * 0.35, Color(1, 0.8, 0.6))

	# Draw Score
	if font:
		draw_string(font, Vector2(10, 20), "SCORE: " + str(score), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
