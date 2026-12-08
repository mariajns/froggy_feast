@tool #shows materials on 3D renderer
extends Node3D

@onready var body: MeshInstance3D = $DragonFly_body
@onready var eyes: MeshInstance3D = $DragonFly_eyes
@onready var wing_frontleft: MeshInstance3D = $DragonFly_wingFL
@onready var wing_frontright: MeshInstance3D = $DragonFly_wingFR
@onready var wing_backleft: MeshInstance3D = $DragonFly_wingBL
@onready var wing_backright: MeshInstance3D = $DragonFly_wingBR
@onready var legs_front: MeshInstance3D = $DragonFly_legsFrontPair
@onready var legs_middle: MeshInstance3D = $DragonFly_legsMiddlePair
@onready var legs_back: MeshInstance3D = $DragonFly_legsBackPair

@export var body_color: Color = Color(0.1, 0.45, 0.35):
	set(val):
		body_color = val
		apply_materials()

@export var eye_color: Color = Color(0.4, 0.05, 0.1):
	set(val):
		eye_color = val
		apply_materials()
		
@export var legs_color: Color = Color(0.315, 0.233, 0.22, 1.0):
	set(val):
		legs_color = val
		apply_materials()

@export var flap_speed: float = 35.0      	# Speed of the flap
@export var flap_angle_deg: float = 25.0  	# Max degrees up and down
@export var flight_speed: float = 4.0		# Dragonfly forward speed

var path_follower: PathFollow3D = null
var _time: float = 0.0
#variables for dragonfly on spot hover
var _state_timer: float = 0.0
var _is_hovering: bool = false
var _current_speed: float = 0.0

func _ready() -> void:
	apply_materials()
	if not Engine.is_editor_hint():
		add_to_group("catchable_insects")
		add_to_group("dragonflies")
	# Randomize initial state so dragonflies don't all stop at the exact same moment
	_is_hovering = randf() > 0.5
	_state_timer = randf_range(0.5, 2.5)
	_current_speed = 0.0 if _is_hovering else flight_speed

func apply_materials() -> void:
	if not is_node_ready():
		return
		
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = body_color
	body_mat.metallic = 0.7
	body_mat.roughness = 0.25
	body.set_surface_override_material(0, body_mat)

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = eye_color
	eye_mat.roughness = 0.1
	eyes.set_surface_override_material(0, eye_mat)
	
	var legs_mat := StandardMaterial3D.new()
	legs_mat.albedo_color = legs_color
	legs_mat.roughness = 0.5
	for leg in [legs_front, legs_middle, legs_back]:
		if leg:
			leg.set_surface_override_material(0, legs_mat)

	var wing_mat := StandardMaterial3D.new()
	wing_mat.albedo_color = Color(0.85, 0.95, 1.0, 0.35)
	wing_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wing_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	for wing in [wing_frontleft, wing_frontright, wing_backleft, wing_backright]:
		if wing:
			wing.set_surface_override_material(0, wing_mat)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#keeps insect wings still in editor
	if Engine.is_editor_hint():
		return 
	
	# 1. Hover / Dart State Timer
	_state_timer -= delta
	if _state_timer <= 0.0:
		_is_hovering = not _is_hovering
		if _is_hovering:
			_state_timer = randf_range(1.0, 2.8) # Hover pause duration
		else:
			_state_timer = randf_range(1.5, 4.0) # Forward flight burst duration

	# Smoothly accelerate/brake instead of snapping to a stop
	var target_speed := 0.0 if _is_hovering else flight_speed
	_current_speed = move_toward(_current_speed, target_speed, flight_speed * 3.0 * delta)

	# 2. Wing Flapping (wings buzz slightly faster and shallower when hovering!)
	var active_flap_speed := flap_speed * (1.15 if _is_hovering else 1.0)
	var active_flap_angle := flap_angle_deg * (0.8 if _is_hovering else 1.0)
	
	_time += delta * active_flap_speed
	var max_rad := deg_to_rad(active_flap_angle)
	var front_flap := sin(_time) * max_rad
	var back_flap := sin(_time - 1.2) * max_rad
	
	wing_frontleft.rotation.x = front_flap
	wing_frontright.rotation.x = -front_flap
	wing_backleft.rotation.x = back_flap
	wing_backright.rotation.x = -back_flap

	# 3. Path Movement + Local Hover Bobbing
	if path_follower:
		path_follower.progress += _current_speed * delta
		# Because dragonfly is a child of PathFollow3D, offset its local Y for gentle hovering
		position.y = sin(_time * 0.15) * (0.12 if _is_hovering else 0.04)


func catch_by_frog() -> void:
	# Preserve the insect's world transform, stop flight and free its empty path carrier.
	remove_from_group("catchable_insects")
	set_process(false)
	var previous_parent := get_parent()
	reparent(get_tree().current_scene, true)
	if previous_parent is PathFollow3D:
		previous_parent.queue_free()
