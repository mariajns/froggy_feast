extends Node3D

@export var water: Water
@export var bob_strength := 1.0
@export var tilt_strength := 2.0
@export var sample_distance := 0.5

var rest_y: float
var rest_rotation: Vector3


func _ready() -> void:
	rest_y = global_position.y
	rest_rotation = rotation


func _process(_delta: float) -> void:
	if water == null:
		return

	var p := global_position
	var e := sample_distance

	var h0 := water.get_wave_height(p);
	var h_px := water.get_wave_height(p + Vector3(e, 0, 0));
	var h_nx := water.get_wave_height(p - Vector3(e, 0, 0));
	var h_pz := water.get_wave_height(p + Vector3(0, 0, e));
	var h_nz := water.get_wave_height(p - Vector3(0, 0, e));

	var surface := (h0 + h_px + h_nx + h_pz + h_nz) / 5.0
	global_position.y = rest_y + (surface - water.global_position.y) * bob_strength

	var slope_x := (h_px - h_nx) / (2.0 * e)
	var slope_z := (h_pz - h_nz) / (2.0 * e)

	rotation.z = rest_rotation.z + atan(slope_x) * tilt_strength
	rotation.x = rest_rotation.x - atan(slope_z) * tilt_strength
