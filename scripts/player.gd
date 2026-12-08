extends CharacterBody2D

#driving variables
@onready var left_skid_mark: Line2D = $LeftSkidMark
@onready var right_skid_mark: Line2D = $RightSkidMark
var skid_threshold = 80.0
var skid_point_spacing = 4.0
var is_skiding = false
var max_speed = 900.0
var acceleration = 180.0
var brakeing = 250.0
var reverse_speed = 120.0
var steering_speed = 2.5
var friction = 120.0
var speed = 0.0
var active_traction = 5.0
var tarmac_traction = 5.0
var dirt_traction = 3.0
var grass_traction = 4.0
var current_traction = 5.0
var steering_speed_fix = 300
@onready var frontsensor = get_node("FrontSensor")
@onready var backsensor = get_node("BackSensor")
var handbrake_active = false
var handbrake_decel = 500.0
var handbrake_traction = 0.6
var handbrake_steer_boost = 1.6
var sideways_velocity = Vector2.ZERO

#skid mark variables
var left_wheel_offset: Vector2
var right_wheel_offset: Vector2
var skid_parent: Node
var current_left_skid: Line2D = null
var current_right_skid: Line2D = null

#map variables (these change with the active stage)
var map_scale := 11.034
var map_image: Image
var map_size := Vector2.ZERO
var map_offset := Vector2.ZERO
var front_pixel_color: Color
var back_pixel_color: Color

const ASPHALT_COLOR := Color(0.5216, 0.5216, 0.5216)
const DIRT_COLOR := Color(0.6118, 0.3529, 0.2353)
const GRASS_COLOR := Color(0.1333, 0.6941, 0.298)
const COLOR_TOLERANCE := 0.12
const OUTLINE_MAX := 0.15


func is_close(a: Color, b: Color, tol: float) -> bool:
	return abs(a.r - b.r) < tol and abs(a.g - b.g) < tol and abs(a.b - b.b) < tol

func is_outline(c: Color) -> bool:
	return c.r < OUTLINE_MAX and c.g < OUTLINE_MAX and c.b < OUTLINE_MAX


func load_map(stage: String) -> void:
	var sprite: Sprite2D
	if stage == "2":
		sprite = $"../Stage2/Stage2"  # change to your stage 2 map's real path
		map_scale = 19.08
	else:
		sprite = $"../Stage/stage"
		map_scale = 11.034
	map_image = sprite.texture.get_image()
	map_size = Vector2(map_image.get_width(), map_image.get_height())
	map_offset = map_size * map_scale / 2.0 - sprite.global_position
	print("Map: ", stage, " size=", map_size, " scale=", map_scale, " offset=", map_offset)


#main driving functions
func _physics_process(delta: float) -> void:
	var frontpixel = (frontsensor.global_position + map_offset) / map_scale
	var backpixel = (backsensor.global_position + map_offset) / map_scale
	var map_rect := Rect2(Vector2.ZERO, map_size)

	if map_rect.has_point(frontpixel) and map_rect.has_point(backpixel):
		front_pixel_color = map_image.get_pixel(int(frontpixel.x), int(frontpixel.y))
		back_pixel_color = map_image.get_pixel(int(backpixel.x), int(backpixel.y))

		if is_outline(front_pixel_color) or is_outline(back_pixel_color):
			pass
		elif is_close(front_pixel_color, ASPHALT_COLOR, COLOR_TOLERANCE) and is_close(back_pixel_color, ASPHALT_COLOR, COLOR_TOLERANCE):
			current_traction = tarmac_traction
		elif is_close(front_pixel_color, DIRT_COLOR, COLOR_TOLERANCE) and is_close(back_pixel_color, DIRT_COLOR, COLOR_TOLERANCE):
			current_traction = dirt_traction
		elif is_close(front_pixel_color, GRASS_COLOR, COLOR_TOLERANCE) and is_close(back_pixel_color, GRASS_COLOR, COLOR_TOLERANCE):
			current_traction = grass_traction

		handbrake_active = Input.is_action_pressed("handbrake")
		if handbrake_active:
			active_traction = handbrake_traction
		else:
			active_traction = current_traction

		if Input.is_action_pressed("accelerate"):
			speed -= acceleration * delta
			speed = clamp(speed, -max_speed, reverse_speed)
		elif Input.is_action_pressed("brake"):
			if speed < 0:
				speed = move_toward(speed, 0, brakeing * delta)
			else:
				speed = move_toward(speed, reverse_speed, acceleration * delta)
		else:
			speed = move_toward(speed, 0, friction * delta)

		if handbrake_active:
			speed = move_toward(speed, 0, handbrake_decel * delta)

		var steering_factor = clampf(abs(speed) / steering_speed_fix, 0.0, 1.0)
		if handbrake_active:
			steering_factor *= handbrake_steer_boost

		if Input.is_action_pressed("steer_left"):
			rotation -= steering_speed * steering_factor * delta
		if Input.is_action_pressed("steer_right"):
			rotation += steering_speed * steering_factor * delta

		var direction = Vector2.UP.rotated(rotation)
		var forward_velocity = direction * -speed
		var sideways = Vector2(-direction.y, direction.x)
		sideways_velocity = sideways * velocity.dot(sideways)
		sideways_velocity = sideways_velocity.lerp(Vector2.ZERO, clampf(active_traction * delta, 0.0, 1.0))
		update_skid_marks()
		velocity = forward_velocity + sideways_velocity
	move_and_slide()


#skid marks
func update_skid_marks() -> void:
	if sideways_velocity.length() > skid_threshold:
		if not is_skiding:
			is_skiding = true
			current_left_skid = _create_skid_segment(left_skid_mark)
			current_right_skid = _create_skid_segment(right_skid_mark)
		_add_skid_point(current_left_skid, global_transform * left_wheel_offset)
		_add_skid_point(current_right_skid, global_transform * right_wheel_offset)
	else:
		is_skiding = false
		current_left_skid = null
		current_right_skid = null

func _create_skid_segment(template: Line2D) -> Line2D:
	var seg: Line2D = template.duplicate()
	seg.clear_points()
	seg.visible = true
	skid_parent.add_child(seg)
	# Place the line directly beneath the car in draw order
	skid_parent.move_child(seg, get_index())
	return seg

func _add_skid_point(seg: Line2D, world_pos: Vector2) -> void:
	if seg == null:
		return
	var local_pos = seg.to_local(world_pos)
	var count = seg.get_point_count()
	if count == 0 or seg.get_point_position(count - 1).distance_to(local_pos) >= skid_point_spacing:
		seg.add_point(local_pos)


func _ready() -> void:
	$"../MobileUI/Control".visible = GameSettings.control_mode == "mobile"
	left_wheel_offset = left_skid_mark.position
	right_wheel_offset = right_skid_mark.position
	skid_parent = get_parent()
	left_skid_mark.visible = false
	right_skid_mark.visible = false

	GameSettings.stage_changed.connect(load_map)
	load_map(GameSettings.active_stage)
	print(GameSettings.control_mode)
