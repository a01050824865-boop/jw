extends Area2D
class_name Ghost

const SPEED = 130.0

@export var ghost_color: Color = Color.RED
var grid_pos: Vector2
var direction: Vector2 = Vector2.UP
var spawn_pos: Vector2
var wave_offset: float = 0.0

var player_ref: Node2D = null

func setup(start_grid_pos: Vector2, color: Color, player_node: Node2D = null):
	grid_pos = start_grid_pos
	ghost_color = color
	player_ref = player_node
	position = get_world_pos(grid_pos)

func _process(delta):
	wave_offset += delta * 15.0
	queue_redraw()
	
	var target_pos = get_world_pos(grid_pos)
	
	if position.is_equal_approx(target_pos):
		var possible_dirs = []
		var dirs = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
		
		# Collect occupied grid positions of other ghosts
		var occupied = []
		for sibling in get_parent().get_children():
			if sibling != self:
				occupied.append(sibling.grid_pos)
		
		# Ghosts normally cannot reverse direction
		for d in dirs:
			if d != -direction and can_move(d):
				var next_grid = grid_pos + d
				if next_grid in occupied:
					continue
				possible_dirs.append(d)
				
		# If it's a dead end, reverse direction
		# If no forward options, try to reverse direction
		if possible_dirs.size() == 0 and can_move(-direction):
			possible_dirs.append(-direction)
		# If still no options (e.g., all surrounding tiles occupied), pick a random valid move
		if possible_dirs.size() == 0:
			for d in dirs:
				if can_move(d):
					possible_dirs.append(d)
		if possible_dirs.size() > 0:
			var best_dir = possible_dirs[0]
			var target_grid = grid_pos
			
			if player_ref != null:
				var pg = player_ref.grid_pos
				var pd = player_ref.direction
				
				if ghost_color == Color.RED:
					target_grid = pg # Blinky: Direct chase
				elif ghost_color == Color(1.0, 0.5, 0.5):
					target_grid = pg + pd * 4 # Pinky: Intercept 4 tiles ahead
				else:
					target_grid = Vector2(randi() % MapData.COLS, randi() % MapData.ROWS) # Random wander
					
			var min_dist = INF
			for d in possible_dirs:
				var test_grid = grid_pos + d
				var test_dist = test_grid.distance_squared_to(target_grid)
				if test_dist < min_dist:
					min_dist = test_dist
					best_dir = d
					
			direction = best_dir
			grid_pos += direction
			
			# Tunnel wrap
			if grid_pos.x < 0:
				grid_pos.x = MapData.COLS - 1
				position = get_world_pos(Vector2(MapData.COLS, grid_pos.y))
			elif grid_pos.x >= MapData.COLS:
				grid_pos.x = 0
				position = get_world_pos(Vector2(-1, grid_pos.y))
				
			target_pos = get_world_pos(grid_pos)

	if not position.is_equal_approx(target_pos):
		position = position.move_toward(target_pos, SPEED * delta)

func get_world_pos(g_pos: Vector2) -> Vector2:
	return Vector2(g_pos.x * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0, g_pos.y * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0)

func can_move(dir: Vector2) -> bool:
	var next_grid = grid_pos + dir
	if next_grid.x < 0 or next_grid.x >= MapData.COLS: return true
	return MapData.get_tile(next_grid) != 1

func _draw():
	var size = MapData.TILE_SIZE * 0.7
	var points = PackedVector2Array()
	
	# Top semi-circle
	var segments = 16
	for i in range(segments + 1):
		var angle = PI + (float(i) / segments) * PI
		points.append(Vector2(cos(angle), sin(angle)) * size)
	
	# Wavy bottom
	var w_segments = 5
	var w_width = (size * 2.0) / w_segments
	points.append(Vector2(size, size))
	for i in range(1, w_segments):
		var y_off = size - (abs(sin(wave_offset + float(i)*1.5)) * size * 0.3)
		points.append(Vector2(size - (i * w_width), y_off))
	points.append(Vector2(-size, size))
	
	draw_colored_polygon(points, ghost_color)
	
	# Eyes
	draw_circle(Vector2(-size*0.4, -size*0.2), size*0.3, Color.WHITE)
	draw_circle(Vector2(size*0.4, -size*0.2), size*0.3, Color.WHITE)
	
	# Pupils (look direction)
	var pupil_offset = direction * size * 0.15
	draw_circle(Vector2(-size*0.4, -size*0.2) + pupil_offset, size*0.15, Color.BLUE)
	draw_circle(Vector2(size*0.4, -size*0.2) + pupil_offset, size*0.15, Color.BLUE)
