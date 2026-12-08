extends Node3D

# Temporary movement until the insect flight paths are implemented.
@export var flight_speed: float = 1.0
@export var flight_width: float = 0.7
@export var flight_height: float = 0.25
@export var phase: float = 0.0

var starting_position: Vector3
var elapsed: float = 0.0


func _ready() -> void:
	starting_position = position
	add_to_group("catchable_insects")


func _process(delta: float) -> void:
	elapsed += delta
	position = starting_position + Vector3(
		sin(elapsed * flight_speed + phase) * flight_width,
		sin(elapsed * flight_speed * 1.4 + phase) * flight_height,
		0.0
	)


func catch_by_frog() -> void:
	# Preserve the insect's world transform, stop flight and free its empty path carrier.
	remove_from_group("catchable_insects")
	set_process(false)
	var previous_parent := get_parent()
	reparent(get_tree().current_scene, true)
	if previous_parent is PathFollow3D:
		previous_parent.queue_free()
