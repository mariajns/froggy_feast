extends Node3D

# Main game loop; the existing pond, water, frog GLB and insect paths are kept.
const CLICK_RADIUS: float = 60.0 # screen pixels: forgiving for small flying insects
const MAX_REACH: float = 12.5

@onready var game_camera: Camera3D = $Camera3D
@onready var tongue: FrogTongue = $Tongue3D
@onready var mouth: FrogMouthController = $FrogPlaceholder/MouthController
@onready var mouth_marker: Marker3D = $FrogPlaceholder/TongueOrigin
@onready var score_label: Label = $CanvasLayer/ScoreLabel
@onready var help_label: Label = $CanvasLayer/HelpLabel
@onready var feedback_label: Label = $CanvasLayer/FeedbackLabel
@onready var aiming_label: Label = $CanvasLayer/AimLabel

var score := 0
var missed := 0
var mouth_test_open := false

# Prefer the tongue attachment point included in the team's actual frog GLB.
# If that node is not imported, the editable TongueOrigin marker is used instead.
@export var auto_align_tongue_origin := true
# Offset from the imported anchor: the model's anchor is close to the upper lip.
# Keep the tongue below that lip, slightly in front of the mouth opening.
@export_range(0.0, 0.30, 0.005) var tongue_lower := 0.145
@export_range(0.0, 0.30, 0.005) var tongue_forward := 0.065


func _ready() -> void:
	_align_tongue_to_frog()
	tongue.insect_caught.connect(_on_insect_caught)
	_update_hud()
	feedback_label.text = "Catch the flying insects!"


func _align_tongue_to_frog() -> void:
	if not auto_align_tongue_origin:
		return
	var frog_model := $FrogPlaceholder/FroggyFeast_Editable_Frog_003 as Node3D
	var attachment := frog_model.find_child("TongueAnchor*", true, false) as Node3D
	if attachment == null:
		# Safe fallback: the scene still has an editable manual marker.
		return
	var forward := frog_model.global_transform.basis.z.normalized()
	var up := frog_model.global_transform.basis.y.normalized()
	mouth_marker.global_position = attachment.global_position - up * tongue_lower + forward * tongue_forward


func _process(_delta: float) -> void:
	mouth.set_openness(1.0 if mouth_test_open else tongue.mouth_open_amount)

	# Highlight targets close to the pointer without changing teammates' fly scripts.
	var mouse_pos := get_viewport().get_mouse_position()
	var nearest := _find_insect_at(mouse_pos)
	aiming_label.position = mouse_pos + Vector2(12, -14)
	aiming_label.text = "+" if nearest == null else "✦"
	aiming_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78) if nearest == null else Color(0.55, 1.0, 0.53))


func _unhandled_input(event: InputEvent) -> void:
	# M lets the team check the imported mouth morph without catching an insect.
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.keycode == KEY_M:
			mouth_test_open = not mouth_test_open
			feedback_label.text = "Mouth test: OPEN" if mouth_test_open else "Mouth test: CLOSED"
			return
	if not (event is InputEventMouseButton):
		return
	var click := event as InputEventMouseButton
	if click.button_index != MOUSE_BUTTON_LEFT or not click.pressed:
		return
	if not tongue.can_fire():
		return

	var target := _find_insect_at(click.position)
	var destination: Vector3
	if target != null:
		destination = target.global_position
		feedback_label.text = "Nice aim!"
	else:
		destination = _point_in_front_of_camera(click.position)
		missed += 1
		feedback_label.text = "Miss! Try aiming closer to an insect."
		_update_hud()

	var from_mouth := mouth_marker.global_position
	var offset := destination - from_mouth
	if offset.length() > MAX_REACH:
		destination = from_mouth + offset.normalized() * MAX_REACH
		# An out-of-range insect counts as a miss, not a capture.
		target = null
	if tongue.fire_at(destination, target):
		get_viewport().set_input_as_handled()


func _find_insect_at(mouse_position: Vector2) -> Node3D:
	var candidate: Node3D = null
	var best_pixels := CLICK_RADIUS
	for node in get_tree().get_nodes_in_group("catchable_insects"):
		if not (node is Node3D):
			continue
		var insect := node as Node3D
		if not is_instance_valid(insect) or not insect.is_visible_in_tree():
			continue
		if game_camera.is_position_behind(insect.global_position):
			continue
		if insect.global_position.distance_to(mouth_marker.global_position) > MAX_REACH:
			continue
		var screen_pos := game_camera.unproject_position(insect.global_position)
		var pixels := screen_pos.distance_to(mouse_position)
		if pixels < best_pixels:
			best_pixels = pixels
			candidate = insect
	return candidate


func _point_in_front_of_camera(mouse_position: Vector2) -> Vector3:
	# The ray intersects a plane facing the camera, so misses still visibly
	# extend into the scene instead of disappearing behind the water surface.
	var ray_origin := game_camera.project_ray_origin(mouse_position)
	var ray_direction := game_camera.project_ray_normal(mouse_position)
	var normal := -game_camera.global_transform.basis.z
	var target_plane_point := mouth_marker.global_position + normal * 5.0
	var denom := ray_direction.dot(normal)
	if absf(denom) < 0.0001:
		return target_plane_point
	var along_ray := (target_plane_point - ray_origin).dot(normal) / denom
	return ray_origin + ray_direction * maxf(0.1, along_ray)


func _on_insect_caught(kind: String) -> void:
	var points := 3 if kind == "fly" else 1
	score += points
	feedback_label.text = "+%d  •  Nice catch!" % points
	_update_hud()

	# Keep the scene populated so catching insects remains playable.
	if kind == "dragonfly":
		$DragonflyGenerator.spawn_random_dragonfly()
	elif kind == "fly":
		$FlyGenerator.spawn_random_fly()


func _update_hud() -> void:
	score_label.text = "FROGGY FEAST     %d pts   ·   %d misses" % [score, missed]
	help_label.text = "Click to catch  ·  ← → switch view  ·  ↑ ↓ tilt  ·  M mouth test"
