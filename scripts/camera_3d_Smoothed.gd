extends Camera3D

@export var camera_positions_root: Node3D
@export var legend_label: Label
@export var tilt_speed_deg: float = 45.0
@export var max_tilt_deg: float = 60.0
@export var transition_speed: float = 6.0

var _markers: Array[Marker3D] = []
var _current_index: int = 0
var _pitch_offset_deg: float = 0.0

func _ready() -> void:
	#gather all Marker3D type children automatically from given CameraPostions node
	if camera_positions_root:
		for child in camera_positions_root.get_children():
			if child is Marker3D:
				_markers.append(child)
	
	if not _markers.is_empty():
		global_transform = _markers[0].global_transform
	
	update_legend()

func _unhandled_input(event: InputEvent) -> void:
	if _markers.is_empty():
		return
	#switch cameras inside current CameraPositions array
	if event.is_action_pressed("ui_right"):
		_current_index = (_current_index + 1) % _markers.size()
		_pitch_offset_deg = 0.0 # Reset tilt when switching cameras
		update_legend()
	elif event.is_action_pressed("ui_left"):
		_current_index = (_current_index - 1 + _markers.size()) % _markers.size()
		_pitch_offset_deg = 0.0
		update_legend()

func _process(delta: float) -> void:
	if _markers.is_empty():
		return

	#handle camera tilt from input
	var tilt_input := Input.get_axis("ui_down", "ui_up")
	if tilt_input != 0.0:
		_pitch_offset_deg = clamp(_pitch_offset_deg + tilt_input * tilt_speed_deg * delta, -max_tilt_deg, max_tilt_deg)

	#smoothly glide to the active Marker3D and apply vertical tilt
	var target_marker := _markers[_current_index]
	var target_basis := target_marker.global_transform.basis.rotated(target_marker.global_transform.basis.x, deg_to_rad(_pitch_offset_deg))
	
	global_position = global_position.lerp(target_marker.global_position, transition_speed * delta)
	global_transform.basis = global_transform.basis.orthonormalized().slerp(target_basis.orthonormalized(), transition_speed * delta)

func update_legend() -> void:
	if not legend_label:
		return
	var view_name : String = _markers[_current_index].name if not _markers.is_empty() else "None"
	legend_label.text = (
		"Camera: %s (%d/%d)\n" % [view_name, _current_index + 1, _markers.size()]
		+ "[A / D or ← / →] Switch View\n"
		+ "[W / S or ↑ / ↓] Tilt Camera"
	)
