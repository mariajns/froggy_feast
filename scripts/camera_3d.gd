extends Camera3D

@export var camera_positions: Array[Marker3D] = []
# Camera tilt settings
@export var pitch_speed: float = 30.0
@export var min_pitch: float = -20.0
@export var max_pitch: float = 60.0
@export var pitch_angle: float = 15.0

# All views aim toward the same gameplay area, not along a fixed world axis.
# Camera markers themselves still control where each view is placed.
@export var look_target: Vector3 = Vector3(2.3, 1.5, 0.0)

var current_position: int = 0


func _ready() -> void:
	make_current()
	move_to_position(current_position)

func _process(delta: float) -> void:
	#üles nool -> vaata kõrgemale
	#alla nool -> vaata madalamale
	var pitch_input = Input.get_axis("ui_down", "ui_up")

	if pitch_input != 0:
		pitch_angle += pitch_input * pitch_speed * delta

		pitch_angle = clampf(
			pitch_angle,
			min_pitch,
			max_pitch
		)

		update_camera_rotation()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return

	if event.is_action_pressed("ui_right"):
		change_position(1)

	elif event.is_action_pressed("ui_left"):
		change_position(-1)

#muuda kaamera positsioon markerite järjendi abil
func change_position(direction: int) -> void:
	if camera_positions.is_empty():
		return

	current_position = wrapi(
		current_position + direction,
		0,
		camera_positions.size()
	)

	move_to_position(current_position)


func move_to_position(index: int) -> void:
	if camera_positions.is_empty():
		return

	var point = camera_positions[index]
	if point == null:
		return

	global_position = point.global_position
	# Calculate a suitable initial tilt for this particular camera position.
	# Up/down arrow keys can then fine-tune the angle as before.
	var to_target := look_target - global_position
	var horizontal_distance := Vector2(to_target.x, to_target.z).length()
	pitch_angle = clampf(
		rad_to_deg(atan2(to_target.y, horizontal_distance)),
		min_pitch,
		max_pitch
	)
	update_camera_rotation()


func update_camera_rotation() -> void:
	# For side views the camera must turn toward the play area in X and Z,
	# not always point along +X. Keep the existing vertical tilt controls.
	var horizontal := look_target - global_position
	horizontal.y = 0.0
	if horizontal.length_squared() < 0.0001:
		horizontal = Vector3.RIGHT
	horizontal = horizontal.normalized()
	var tilt := deg_to_rad(pitch_angle)
	var direction := horizontal * cos(tilt) + Vector3.UP * sin(tilt)
	look_at(global_position + direction, Vector3.UP)
