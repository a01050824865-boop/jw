extends Node2D

var color: Color
var duration: float = 0.6
var time_passed: float = 0.0
var particles = []

func setup(spawn_pos: Vector2, effect_color: Color):
	position = spawn_pos
	color = effect_color
	
	# Create burst particles
	for i in range(16):
		var angle = randf() * PI * 2
		var speed = randf_range(60, 180)
		var velocity = Vector2(cos(angle), sin(angle)) * speed
		var size = randf_range(4.0, 8.0)
		particles.append({
			"pos": Vector2.ZERO,
			"vel": velocity,
			"size": size
		})

func _process(delta):
	time_passed += delta
	if time_passed >= duration:
		queue_free()
		return
		
	# Update particle positions and velocities
	for p in particles:
		p.pos += p.vel * delta
		p.vel *= 0.94 # drag
		
	queue_redraw()

func _draw():
	var t = time_passed / duration
	var alpha = 1.0 - t
	var particle_color = Color(color.r, color.g, color.b, alpha)
	var bright_color = Color(color.r * 1.5, color.g * 1.5, color.b * 1.5, alpha)
	
	# Draw a glowing center flash
	draw_circle(Vector2.ZERO, (1.0 - t) * 15.0, Color(1, 1, 1, alpha * 0.8))
	
	# Draw main expanding ring (shockwave)
	var ring_radius = t * 45.0
	draw_arc(Vector2.ZERO, ring_radius, 0, PI * 2, 32, bright_color, 3.0, true)
	
	# Draw outer thinner ring
	if t > 0.1:
		var outer_radius = (t - 0.1) * 60.0
		draw_arc(Vector2.ZERO, outer_radius, 0, PI * 2, 32, Color(color.r, color.g, color.b, alpha * 0.5), 1.5, true)
	
	# Draw burst particles
	for p in particles:
		draw_circle(p.pos, p.size * alpha, particle_color)
