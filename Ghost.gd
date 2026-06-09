extends Area2D
class_name Ghost

const SPEED = 130.0

@export var ghost_color: Color = Color.RED
var grid_pos: Vector2
var direction: Vector2 = Vector2.UP
var spawn_pos: Vector2
var wave_offset: float = 0.0
var speed_multiplier: float = 1.0

var player_ref: Node2D = null

func setup(start_grid_pos: Vector2, color: Color, player_node: Node2D = null):
	grid_pos = start_grid_pos
	ghost_color = color
	player_ref = player_node
	position = get_world_pos(grid_pos)

func _is_inside_house() -> bool:
	return grid_pos.y >= 12 and grid_pos.y <= 15 and grid_pos.x >= 10 and grid_pos.x <= 17

var stuck_timer: float = 0.0

func _process(delta):
	wave_offset += delta * 15.0
	queue_redraw()
	
	var target_pos = get_world_pos(grid_pos)
	
	if position.is_equal_approx(target_pos):
		stuck_timer = 0.0  # 정상 도달했으면 타이머 초기화
		var possible_dirs = []
		var dirs = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
		
		# 집 내부에서는 occupied 체크 생략 → 서로 겹칠 수 있어 교착 방지
		var inside_house = _is_inside_house()
		
		var occupied = []
		if not inside_house:
			for sibling in get_parent().get_children():
				if sibling != self and sibling is Ghost:
					occupied.append(sibling.grid_pos)
		
		# 방향 전환 불가 (U턴) 제약은 집 밖에서만 적용
		for d in dirs:
			if inside_house:
				# 집 안: U턴 포함 모든 이동 가능 방향 허용
				if can_move(d):
					possible_dirs.append(d)
			else:
				if d != -direction and can_move(d):
					var next_grid = grid_pos + d
					if next_grid not in occupied:
						possible_dirs.append(d)
		
		# 막힌 경우: U턴 시도 (집 밖)
		if possible_dirs.size() == 0 and not inside_house and can_move(-direction):
			possible_dirs.append(-direction)
		# 그래도 막힌 경우: 제약 없이 모든 방향 탐색
		if possible_dirs.size() == 0:
			for d in dirs:
				if can_move(d):
					possible_dirs.append(d)
					
		if possible_dirs.size() > 0:
			var best_dir = possible_dirs[0]
			var target_grid = grid_pos
			
			# 집 내부: 탈출구(14, 11) 방향으로 강제 유도
			if inside_house:
				target_grid = Vector2(14, 11)
			elif player_ref != null:
				var pg = player_ref.grid_pos
				var pd = player_ref.direction
				
				var current_stage = 2
				if get_parent() and "current_stage" in get_parent():
					current_stage = get_parent().current_stage
				
				var is_dumb = (current_stage == 1 and randf() < 0.6)
				
				if is_dumb or ghost_color == Color.CYAN or ghost_color == Color.ORANGE:
					target_grid = Vector2(randi() % MapData.COLS, randi() % MapData.ROWS)
				elif ghost_color == Color.RED:
					target_grid = pg
				elif ghost_color == Color(1.0, 0.5, 0.5):
					target_grid = pg + pd * 4
					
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
	else:
		# 타겟 위치로 이동 중인데 2초 이상 도달 못하면 강제로 순간이동 (완전 막힌 경우 대비)
		stuck_timer += delta
		if stuck_timer > 2.0:
			stuck_timer = 0.0
			position = get_world_pos(grid_pos)

	if not position.is_equal_approx(target_pos):
		position = position.move_toward(target_pos, SPEED * speed_multiplier * delta)

func get_world_pos(g_pos: Vector2) -> Vector2:
	return Vector2(g_pos.x * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0, g_pos.y * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0)

func can_move(dir: Vector2) -> bool:
	var next_grid = grid_pos + dir
	if next_grid.x < 0 or next_grid.x >= MapData.COLS: return true
	var tile = MapData.get_tile(next_grid)
	if tile == 1: return false
	
	# 집 밖일 때 문(4)으로 들어가는 것 방지
	if tile == 4 and not _is_inside_house():
		return false
		
	return true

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
