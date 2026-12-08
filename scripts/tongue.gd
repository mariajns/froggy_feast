class_name FrogTongue
extends MeshInstance3D

# Animated tube mesh sampled along a cubic Bezier curve. The mesh is rebuilt
# while extending and retracting; the pink sphere caps the moving tongue tip.
signal insect_caught(kind: String)

enum TongueState { IDLE, EXTENDING, HOLDING, RETRACTING }

@export var mouth_anchor: Marker3D
@export var extend_duration := 0.23
@export var hold_duration := 0.075
@export var retract_duration := 0.33
@export var bend_height := 0.065
@export var tongue_radius := 0.039
@export_range(8, 48, 1) var curve_segments := 25
@export_range(5, 16, 1) var tube_sides := 9

var mouth_open_amount := 0.0
var _state: TongueState = TongueState.IDLE
var _phase_time := 0.0
var _destination := Vector3.ZERO
var _tip_position := Vector3.ZERO
var _target_insect: Node3D
var _captured_insect: Node3D
var _captured_kind := ""
var _tip_mesh: MeshInstance3D


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.94, 0.37, 0.58)
	material.roughness = 0.62
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = material
	mesh = ArrayMesh.new()

	_tip_mesh = MeshInstance3D.new()
	_tip_mesh.name = "TongueTip"
	var sphere := SphereMesh.new()
	sphere.radius = tongue_radius * 1.10
	sphere.height = tongue_radius * 2.2
	_tip_mesh.mesh = sphere
	_tip_mesh.material_override = material
	add_child(_tip_mesh)
	visible = false
	_tip_mesh.visible = false


func can_fire() -> bool:
	return _state == TongueState.IDLE and mouth_anchor != null


func fire_at(world_target: Vector3, insect: Node3D = null) -> bool:
	if not can_fire():
		return false
	_destination = world_target
	_target_insect = insect
	_captured_insect = null
	_captured_kind = ""
	_phase_time = 0.0
	_state = TongueState.EXTENDING
	mouth_open_amount = 0.15
	visible = true
	_tip_mesh.visible = false  # Hide the tip while it is still inside the mouth.
	return true


func _process(delta: float) -> void:
	if _state == TongueState.IDLE:
		return
	if mouth_anchor == null:
		return

	_phase_time += delta
	var mouth_position := mouth_anchor.global_position

	match _state:
		TongueState.EXTENDING:
			# Track a moving insect until the tip arrives.
			if is_instance_valid(_target_insect):
				_destination = _target_insect.global_position
			var t := clampf(_phase_time / maxf(extend_duration, 0.01), 0.0, 1.0)
			var eased_t := 1.0 - pow(1.0 - t, 2.0)
			_tip_position = mouth_position.lerp(_destination, eased_t)
			mouth_open_amount = clampf(t * 5.0, 0.0, 1.0)
			if t >= 1.0:
				_capture_target()
				_state = TongueState.HOLDING
				_phase_time = 0.0

		TongueState.HOLDING:
			_tip_position = _destination
			mouth_open_amount = 1.0
			if _phase_time >= hold_duration:
				_state = TongueState.RETRACTING
				_phase_time = 0.0

		TongueState.RETRACTING:
			var t := clampf(_phase_time / maxf(retract_duration, 0.01), 0.0, 1.0)
			var eased_t := t * t * (3.0 - 2.0 * t)
			_tip_position = _destination.lerp(mouth_position, eased_t)
			mouth_open_amount = 1.0 - clampf((t - 0.55) / 0.45, 0.0, 1.0)
			if is_instance_valid(_captured_insect):
				_captured_insect.global_position = _tip_position
			if t >= 1.0:
				_finish_shot()
				return

	_draw_tongue(mouth_position, _tip_position)
	_tip_mesh.position = to_local(_tip_position)
	_tip_mesh.visible = mouth_position.distance_to(_tip_position) > 0.13


func _capture_target() -> void:
	if not is_instance_valid(_target_insect):
		return
	if not _target_insect.is_in_group("catchable_insects"):
		return
	if _target_insect.is_in_group("dragonflies"):
		_captured_kind = "dragonfly"
	elif _target_insect.is_in_group("flies"):
		_captured_kind = "fly"
	else:
		_captured_kind = "placeholder"

	_captured_insect = _target_insect
	if _captured_insect.has_method("catch_by_frog"):
		_captured_insect.call("catch_by_frog")
	else:
		_captured_insect.remove_from_group("catchable_insects")
		_captured_insect.set_process(false)
		_captured_insect.reparent(get_tree().current_scene, true)
	_captured_insect.global_position = _destination


func _finish_shot() -> void:
	if is_instance_valid(_captured_insect):
		_captured_insect.queue_free()
		insect_caught.emit(_captured_kind)
	_captured_insect = null
	_target_insect = null
	_state = TongueState.IDLE
	mouth_open_amount = 0.0
	visible = false
	_tip_mesh.visible = false
	mesh = ArrayMesh.new()


func _bezier(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var a := 1.0 - t
	return a * a * a * p0 + 3.0 * a * a * t * p1 + 3.0 * a * t * t * p2 + t * t * t * p3


func _bezier_tangent(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var a := 1.0 - t
	return 3.0 * a * a * (p1 - p0) + 6.0 * a * t * (p2 - p1) + 3.0 * t * t * (p3 - p2)


func _draw_tongue(start: Vector3, tip: Vector3) -> void:
	var separation := start.distance_to(tip)
	if separation < 0.025:
		mesh = ArrayMesh.new()
		return

	# Leave the mouth almost horizontally, slightly downwards, BEFORE curving
	# toward the insect. Otherwise the first part cuts through the upper lip.
	# The frog's model is oriented toward +X in the existing scene.
	var mouth_forward := Vector3.RIGHT
	var leave_distance := minf(0.30, separation * 0.24)
	var p1 := start + mouth_forward * leave_distance - Vector3.UP * minf(0.045, separation * 0.055)
	var p2 := start.lerp(tip, 0.71) + Vector3.UP * minf(bend_height, separation * 0.025)

	var rings: Array[PackedVector3Array] = []
	var ring_normals: Array[PackedVector3Array] = []
	for i in range(curve_segments + 1):
		var u := float(i) / float(curve_segments)
		var center := _bezier(start, p1, p2, tip, u)
		var tangent := _bezier_tangent(start, p1, p2, tip, u).normalized()
		var right := tangent.cross(Vector3.UP)
		if right.length_squared() < 0.0001:
			right = tangent.cross(Vector3.RIGHT)
		right = right.normalized()
		var above := right.cross(tangent).normalized()
		var radius := tongue_radius * (0.9 + 0.16 * sin(PI * u)) * (1.0 - 0.18 * u)
		var vertices_of_ring := PackedVector3Array()
		var normals_of_ring := PackedVector3Array()
		for j in range(tube_sides):
			var angle := TAU * float(j) / float(tube_sides)
			var normal := (right * cos(angle) + above * sin(angle)).normalized()
			vertices_of_ring.append(to_local(center + normal * radius))
			normals_of_ring.append(normal)
		rings.append(vertices_of_ring)
		ring_normals.append(normals_of_ring)

	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	for i in range(curve_segments):
		for j in range(tube_sides):
			var k := (j + 1) % tube_sides
			_append_triangle(verts, norms, rings[i][j], rings[i + 1][j], rings[i][k], ring_normals[i][j], ring_normals[i + 1][j], ring_normals[i][k])
			_append_triangle(verts, norms, rings[i][k], rings[i + 1][j], rings[i + 1][k], ring_normals[i][k], ring_normals[i + 1][j], ring_normals[i + 1][k])

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	var new_mesh := ArrayMesh.new()
	new_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh = new_mesh


func _append_triangle(verts: PackedVector3Array, norms: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void:
	verts.append_array(PackedVector3Array([a, b, c]))
	norms.append_array(PackedVector3Array([na, nb, nc]))
