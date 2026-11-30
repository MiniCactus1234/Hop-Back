
extends CharacterBody2D

@export var move_speed: float = 200.0
@export var acceleration: float = 1200.0
@export var friction: float = 1400.0
@export var jump_velocity: float = -500.0
@export var gravity: float = 1200.0
@export var coyote_time: float = 0.1
@export var jump_buffer_time: float = 0.1
@export var jump_cut_multiplier: float = 0.5
@export var fall_limit: float = 600.0
@export var zip_speed: float = 700.0
@export var hats: Array[Texture2D]
@export var tongue_reach: float = 120.0
@export var tongue_out_time: float = 0.08
@export var tongue_hold_time: float = 0.05
@export var tongue_back_time: float = 0.12
@export var tongue_sag: float = 10.0
@export var tongue_wobble: float = 6.0
@export var max_hold_time: float = 1.5
@export var hang_distance: float = 16.0

const TONGUE_POINTS := 8

@onready var tongue_ray: RayCast2D = $TongueRay
@onready var tongue: Line2D = $Tongue

var facing: int = 1
var spawn_position: Vector2

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

# Soft tongue animation state
var tongue_aim: Vector2 = Vector2.ZERO   # where the tongue tip goes (local space)
var tongue_time: float = -1.0            # < 0 means the tongue is not out
var tongue_holding: bool = false
var tongue_stuck: bool = false           # true if the tongue hit something sticky
var tongue_anchor: Vector2 = Vector2.ZERO  # global point the tongue is stuck to
var hold_timer: float = 0.0



func _ready() -> void:
	spawn_position = global_position
	setup_tongue_look()

	if GameData.hat == 0:
		$Hat.visible = false

	elif GameData.hat <= hats.size():
		$Hat.visible = true
		$Hat.texture = hats[GameData.hat - 1]

	else:
		$Hat.visible = false



func _physics_process(delta: float) -> void:

	# Respawn if the player falls too far
	if global_position.y > fall_limit:
		respawn()
		return

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Coyote time
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta

	# Player movement
	var direction := Input.get_axis("move_left", "move_right")

	if direction != 0:
		facing = int(direction)
		velocity.x = move_toward(
			velocity.x,
			direction * move_speed,
			acceleration * delta
		)
	else:
		velocity.x = move_toward(
			velocity.x,
			0,
			friction * delta
		)

	# Tongue ability
	if Input.is_action_just_pressed("tongue"):
		use_tongue()

	# Jump buffering
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta

	# Jump
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = jump_velocity
		coyote_timer = 0
		jump_buffer_timer = 0

	# Short jump when releasing the button early
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= jump_cut_multiplier

	# Holding the tongue on something sticky: reel in, then hang
	# Jump off while hanging
	if tongue_holding and tongue_stuck and Input.is_action_just_pressed("jump"):
		tongue_holding = false
		tongue_stuck = false
		velocity.y = jump_velocity
		# skip to the pull-back part so the tongue snaps back
		tongue_time = tongue_out_time + tongue_hold_time

	if tongue_holding and tongue_stuck:
		var to_anchor := tongue_anchor - global_position
		if to_anchor.length() > hang_distance:
			velocity = to_anchor.normalized() * zip_speed
		else:
			velocity = Vector2.ZERO

	# Move the player
	move_and_slide()

	# Bouncy platforms
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider = collision.get_collider()

		if collider.is_in_group("bouncy") and collision.get_normal().y < -0.7:
			velocity.y = collider.bounce()


func use_tongue() -> void:

	tongue_stuck = false
	tongue_holding = false

	# Aim at the closest valid target, or lick straight ahead
	var target := find_tongue_target()
	if target:
		tongue_aim = to_local(get_aim_point(target))
	else:
		tongue_aim = Vector2(100 * facing, -60)

	# Cast a little past the aim point so the ray reaches into the shape
	tongue_ray.target_position = tongue_aim + tongue_aim.normalized() * 8.0
	tongue_ray.force_raycast_update()

	if tongue_ray.is_colliding():
		var hit = tongue_ray.get_collider()
		tongue_aim = to_local(tongue_ray.get_collision_point())

		if hit.is_in_group("tongue_target"):
			hit.come_alive()

		if hit.is_in_group("sticky"):
			var hit_point = tongue_ray.get_collision_point()
			var dir = (hit_point - global_position).normalized()
			velocity = dir * zip_speed
			tongue_stuck = true
			tongue_anchor = hit_point

	# Start the soft tongue animation (drawn in _process)
	tongue_time = 0.0
	hold_timer = 0.0


# Returns the closest lickable thing in front of the frog, or null
func find_tongue_target() -> Node2D:
	var candidates: Array = get_tree().get_nodes_in_group("tongue_target")
	candidates.append_array(get_tree().get_nodes_in_group("sticky"))

	var best: Node2D = null
	var best_dist := tongue_reach

	for node in candidates:
		if not node is Node2D:
			continue

		var point := get_aim_point(node)
		var offset := point - global_position

		# no point zipping down to a branch (or the one we're standing on)
		if node.is_in_group("sticky") and offset.y > 0:
			continue

		# Must be in front of the frog
		if signf(offset.x) != facing:
			continue

		# Must be within reach, and closer than the best so far
		var dist := offset.length()
		if dist <= best_dist:
			best_dist = dist
			best = node

	return best


# The point to aim at: the centre of the target's collision shape if it has one
# (the sticky branch's shape is offset from its origin), otherwise its position
func get_aim_point(target: Node2D) -> Vector2:
	for child in target.get_children():
		if child is CollisionShape2D:
			return child.global_position
	return target.global_position


func _process(delta: float) -> void:
	if tongue_time < 0.0:
		return

	# If stuck, the tip stays on the anchor even while the frog moves
	if tongue_stuck:
		tongue_aim = to_local(tongue_anchor)

	var hold_start := tongue_out_time
	var hold_end := tongue_out_time + tongue_hold_time

	# Hold phase: wait here as long as J is held (with a time limit)
	if tongue_time >= hold_start and tongue_time < hold_end:
		if Input.is_action_pressed("tongue") and hold_timer < max_hold_time:
			tongue_holding = true
			hold_timer += delta
			draw_tongue(1.0, 0.0)
			return

	tongue_time += delta

	# Left the hold phase: let go
	if tongue_time >= hold_end:
		tongue_holding = false
		tongue_stuck = false

	var total := hold_end + tongue_back_time
	if tongue_time >= total:
		tongue_time = -1.0
		tongue.clear_points()
		return

	if tongue_time < hold_start:
		# Shooting out: sags in the middle, straightens as it arrives
		var t := tongue_time / tongue_out_time
		draw_tongue(ease(t, 0.4), tongue_sag * (1.0 - t))
	elif tongue_time < hold_end:
		# Quick tap: stays straight for a moment
		draw_tongue(1.0, 0.0)
	else:
		# Pulling back: wobbles, and the wobble fades out
		var t := (tongue_time - hold_end) / tongue_back_time
		draw_tongue(1.0 - t, tongue_wobble * sin(t * TAU * 2.0) * (1.0 - t))


# reach: how far out (0..1), bend: sideways offset in the middle
func draw_tongue(reach: float, bend: float) -> void:
	# Sideways direction (perpendicular to the tongue), pointing "down"
	var side := tongue_aim.normalized().orthogonal()
	if side.y < 0:
		side = -side

	tongue.clear_points()
	for i in TONGUE_POINTS:
		var f := i / float(TONGUE_POINTS - 1)
		var p := tongue_aim * f * reach
		p += side * sin(f * PI) * bend
		tongue.add_point(p)


# Thicker, rounded sticky tip
func setup_tongue_look() -> void:
	tongue.width = 5.0
	tongue.default_color = Color(0.95, 0.4, 0.55)
	tongue.begin_cap_mode = Line2D.LINE_CAP_ROUND
	tongue.end_cap_mode = Line2D.LINE_CAP_ROUND
	tongue.joint_mode = Line2D.LINE_JOINT_ROUND

	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.6))
	curve.add_point(Vector2(0.8, 0.8))
	curve.add_point(Vector2(1.0, 1.6))
	tongue.width_curve = curve


func respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO

	tongue_time = -1.0
	tongue_holding = false
	tongue_stuck = false
	tongue.clear_points()

	coyote_timer = 0.0
	jump_buffer_timer = 0.0
