extends Area2D
class_name Player

const SPEED = 150.0

var grid_pos: Vector2 = Vector2(14, 23)
var direction: Vector2 = Vector2.LEFT
var next_direction: Vector2 = Vector2.ZERO
var mouth_angle: float = 0.0
var mouth_opening: bool = true

func _ready():
	position = get_world_pos(grid_pos)

func _process(delta):
	# Animate mouth
	if mouth_opening:
		mouth_angle += delta * 4.0
		if mouth_angle > PI/4.0:
			mouth_angle = PI/4.0
			mouth_opening = false
	else:
		mouth_angle -= delta * 4.0
		if mouth_angle < 0.05:
			mouth_angle = 0.05
			mouth_opening = true
	queue_redraw()
	
	# Input (WASD and Arrow keys)
	# Using separate 'if' statements without 'elif' fixes the issue where holding one key blocks another.
	if Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		if direction != Vector2.UP: next_direction = Vector2.UP
	if Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		if direction != Vector2.DOWN: next_direction = Vector2.DOWN
	if Input.is_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"):
		if direction != Vector2.LEFT: next_direction = Vector2.LEFT
	if Input.is_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"):
		if direction != Vector2.RIGHT: next_direction = Vector2.RIGHT
	
	var target_pos = get_world_pos(grid_pos)
	
	# If we are exactly at our destination grid center
	if position.is_equal_approx(target_pos):
		# 1. Try to turn to next_direction
		if next_direction != Vector2.ZERO and can_move(next_direction):
			direction = next_direction
			next_direction = Vector2.ZERO
		
		# 2. If we can move in our current direction, update our target grid
		if can_move(direction):
			grid_pos += direction
			
			# Handle tunnel wrap logically
			if grid_pos.x < 0:
				grid_pos.x = MapData.COLS - 1
				position = get_world_pos(Vector2(MapData.COLS, grid_pos.y)) # teleport visual to right edge
			elif grid_pos.x >= MapData.COLS:
				grid_pos.x = 0
				position = get_world_pos(Vector2(-1, grid_pos.y)) # teleport visual to left edge
				
			target_pos = get_world_pos(grid_pos)
	else:
		# We are mid-transit between tiles.
		# Allow instant 180-degree reversal
		if next_direction == -direction and next_direction != Vector2.ZERO:
			# Revert the target grid_pos back to where we came from
			grid_pos -= direction
			direction = next_direction
			next_direction = Vector2.ZERO
			target_pos = get_world_pos(grid_pos)

	# Safely move toward the target position without overshooting
	if not position.is_equal_approx(target_pos):
		position = position.move_toward(target_pos, SPEED * delta)

func get_world_pos(g_pos: Vector2) -> Vector2:
	return Vector2(g_pos.x * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0, g_pos.y * MapData.TILE_SIZE + MapData.TILE_SIZE/2.0)

func can_move(dir: Vector2) -> bool:
	var next_grid = grid_pos + dir
	# Tunnel wrap
	if next_grid.x < 0 or next_grid.x >= MapData.COLS: return true
	return MapData.get_tile(next_grid) != 1 # 1 is wall



func _draw():
	var radius = MapData.TILE_SIZE * 0.7
	
	if mouth_angle < 0.01:
		draw_circle(Vector2.ZERO, radius, Color.YELLOW)
		return
		
	var start_angle = mouth_angle
	var end_angle = PI * 2 - mouth_angle
	
	var rot = 0.0
	if direction == Vector2.UP: rot = -PI/2
	elif direction == Vector2.DOWN: rot = PI/2
	elif direction == Vector2.LEFT: rot = PI
	
	var segments = 32
	for i in range(segments):
		var t1 = float(i) / segments
		var t2 = float(i + 1) / segments
		var a1 = rot + lerp(start_angle, end_angle, t1)
		var a2 = rot + lerp(start_angle, end_angle, t2)
		var p1 = Vector2(cos(a1), sin(a1)) * radius
		var p2 = Vector2(cos(a2), sin(a2)) * radius
		# Draw each slice of the pie as a guaranteed safe triangle
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO, p1, p2]), Color.YELLOW)
