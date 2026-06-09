extends Control

const YELLOW = Color(1.0, 0.95, 0.0)
const BLUE   = Color(0.1, 0.2, 1.0)
const CYAN   = Color(0.0, 1.0, 1.0)
const PINK   = Color(1.0, 0.4, 0.8)
const ORANGE = Color(1.0, 0.6, 0.0)
const WHITE  = Color.WHITE
const BLACK  = Color.BLACK

var blink_timer: float = 0.0
var blink_visible: bool = true
var dot_offset: float = 0.0
var font: Font

# Ghost animation state
var ghost_x: float = -40.0

func _ready():
	font = ThemeDB.fallback_font

	# Stage buttons positioned manually
	var vp = get_viewport_rect().size
	var btn_w = 280
	var btn_h = 52
	var spacing = 16
	var total_h = 5 * btn_h + 4 * spacing
	var start_y = (vp.y - total_h) / 2 + 60
	var center_x = vp.x / 2

	var ghost_colors = [Color.RED, Color(1.0,0.5,0.5), CYAN, ORANGE, Color(1.0,0.4,0.8)]
	var stage_names = ["STAGE  1", "STAGE  2", "STAGE  3", "STAGE  4", "STAGE  5"]

	for i in range(5):
		var btn = _make_retro_button(stage_names[i], ghost_colors[i])
		btn.position = Vector2(center_x - btn_w / 2.0, start_y + i * (btn_h + spacing))
		btn.custom_minimum_size = Vector2(btn_w, btn_h)
		btn.pressed.connect(self._on_stage_selected.bind(i + 1))
		add_child(btn)

func _make_retro_button(label_text: String, accent: Color) -> Button:
	var btn = Button.new()
	btn.text = label_text
	btn.add_theme_font_size_override("font_size", 26)
	btn.add_theme_color_override("font_color", YELLOW)
	btn.add_theme_color_override("font_hover_color", BLACK)
	btn.add_theme_color_override("font_pressed_color", BLACK)

	var normal_sb = StyleBoxFlat.new()
	normal_sb.bg_color = Color(0.0, 0.0, 0.15)
	normal_sb.border_color = accent
	normal_sb.border_width_left   = 3
	normal_sb.border_width_right  = 3
	normal_sb.border_width_top    = 3
	normal_sb.border_width_bottom = 3
	normal_sb.corner_radius_top_left     = 0
	normal_sb.corner_radius_top_right    = 0
	normal_sb.corner_radius_bottom_left  = 0
	normal_sb.corner_radius_bottom_right = 0

	var hover_sb = StyleBoxFlat.new()
	hover_sb.bg_color = accent
	hover_sb.border_color = WHITE
	hover_sb.border_width_left   = 3
	hover_sb.border_width_right  = 3
	hover_sb.border_width_top    = 3
	hover_sb.border_width_bottom = 3

	var pressed_sb = StyleBoxFlat.new()
	pressed_sb.bg_color = WHITE
	pressed_sb.border_color = accent
	pressed_sb.border_width_left   = 3
	pressed_sb.border_width_right  = 3
	pressed_sb.border_width_top    = 3
	pressed_sb.border_width_bottom = 3

	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", normal_sb)
	return btn

func _process(delta):
	blink_timer += delta
	if blink_timer >= 0.55:
		blink_timer = 0.0
		blink_visible = !blink_visible
	dot_offset += delta * 60.0
	ghost_x += delta * 90.0
	var vp = get_viewport_rect().size
	if ghost_x > vp.x + 40:
		ghost_x = -40.0
	queue_redraw()

func _draw():
	var vp = get_viewport_rect().size
	var cx = vp.x / 2.0

	# ── 1. Black background ──
	draw_rect(Rect2(Vector2.ZERO, vp), BLACK)

	# ── 2. Giant Faint Background Icons ──
	var faint_col = Color(0.12, 0.12, 0.12)
	var faint_col2 = Color(0.15, 0.15, 0.15)
	
	# Top left Pac-Man
	_draw_pacman(Vector2(vp.x * 0.15, vp.y * 0.25), faint_col, 160.0, -PI/6)
	# Bottom right Ghost
	_draw_ghost(Vector2(vp.x * 0.85, vp.y * 0.75), faint_col2, 140.0)
	# Top right Ghost
	_draw_ghost(Vector2(vp.x * 0.80, vp.y * 0.20), faint_col, 80.0)
	# Bottom left Pac-Man
	_draw_pacman(Vector2(vp.x * 0.20, vp.y * 0.80), faint_col2, 100.0, PI/4)

	# ── Scrolling dot trail (top and bottom borders) ──
	for i in range(40):
		var x = fmod(i * 20.0 + dot_offset, vp.x)
		draw_circle(Vector2(x, 18), 4.0, YELLOW)
		draw_circle(Vector2(x, vp.y - 18), 4.0, YELLOW)

	# ── Title: PAC-MAN ──
	var title = "PAC-MAN"
	var title_size = 64
	var title_w = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x
	# Shadow
	draw_string(font, Vector2(cx - title_w / 2 + 3, 82), title,
		HORIZONTAL_ALIGNMENT_LEFT, -1, title_size, Color(0.8, 0.6, 0.0, 0.5))
	# Main yellow
	draw_string(font, Vector2(cx - title_w / 2, 80), title,
		HORIZONTAL_ALIGNMENT_LEFT, -1, title_size, YELLOW)

	# ── Subtitle ──
	var sub = "- STAGE SELECT -"
	var sub_size = 22
	var sub_w = font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size).x
	draw_string(font, Vector2(cx - sub_w / 2, 108), sub,
		HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size, CYAN)

	# ── Blinking "INSERT COIN" at bottom ──
	if blink_visible:
		var coin = ">>> PRESS TO START <<<"
		var coin_size = 20
		var coin_w = font.get_string_size(coin, HORIZONTAL_ALIGNMENT_LEFT, -1, coin_size).x
		draw_string(font, Vector2(cx - coin_w / 2, vp.y - 38), coin,
			HORIZONTAL_ALIGNMENT_LEFT, -1, coin_size, PINK)

	# ── Score/credits line ──
	draw_string(font, Vector2(20, vp.y - 10), "HIGH SCORE: 99990",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.5, 0.5, 0.5))
	draw_string(font, Vector2(vp.x - 120, vp.y - 10), "CREDIT  0",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.5, 0.5, 0.5))

	# ── Animated ghost marching across bottom ──
	_draw_ghost(Vector2(ghost_x, vp.y - 70), Color.RED, 14.0)

	# ── Pac-Man chasing ghost ──
	var pac_x = ghost_x - 55.0
	_draw_pacman(Vector2(pac_x, vp.y - 70), YELLOW, 13.0, 0.0)

func _draw_ghost(pos: Vector2, color: Color, s: float = 14.0):
	var pts = PackedVector2Array()
	for i in range(9):
		var angle = PI + (float(i) / 8.0) * PI
		pts.append(pos + Vector2(cos(angle), sin(angle)) * s)
	pts.append(pos + Vector2(s, s))
	pts.append(pos + Vector2(s * 0.5, s * 0.6))
	pts.append(pos + Vector2(0, s))
	pts.append(pos + Vector2(-s * 0.5, s * 0.6))
	pts.append(pos + Vector2(-s, s))
	draw_colored_polygon(pts, color)
	
	var eye_col = WHITE if color.r > 0.2 or color.g > 0.2 or color.b > 0.2 else Color(0.2, 0.2, 0.2)
	var pupil_col = BLUE if color.r > 0.2 or color.g > 0.2 or color.b > 0.2 else Color(0.1, 0.1, 0.1)
	draw_circle(pos + Vector2(-s * 0.35, -s * 0.15), s * 0.28, eye_col)
	draw_circle(pos + Vector2( s * 0.35, -s * 0.15), s * 0.28, eye_col)
	draw_circle(pos + Vector2(-s * 0.35, -s * 0.15), s * 0.13, pupil_col)
	draw_circle(pos + Vector2( s * 0.35, -s * 0.15), s * 0.13, pupil_col)

func _draw_pacman(pos: Vector2, color: Color, r: float = 13.0, rot: float = 0.0):
	var mouth = 0.3
	for i in range(24):
		var t1 = float(i) / 24.0
		var t2 = float(i + 1) / 24.0
		var a1 = rot + mouth + lerp(0.0, PI * 2 - mouth * 2, t1)
		var a2 = rot + mouth + lerp(0.0, PI * 2 - mouth * 2, t2)
		var p1 = pos + Vector2(cos(a1), sin(a1)) * r
		var p2 = pos + Vector2(cos(a2), sin(a2)) * r
		draw_colored_polygon(PackedVector2Array([pos, p1, p2]), color)

func _on_stage_selected(stage: int):
	MapData.selected_stage = stage
	get_tree().change_scene_to_file("res://Main.tscn")
