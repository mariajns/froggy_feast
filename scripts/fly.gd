@tool #shows materials on 3D renderer
extends Node3D

@onready var body: MeshInstance3D = $FlyBody
@onready var eyes: MeshInstance3D = $FlyEyes
@onready var head: MeshInstance3D = $FlyHead
@onready var wing_left: MeshInstance3D = $FlyWing_left
@onready var wing_right: MeshInstance3D = $FlyWing_right
@onready var legs_front: MeshInstance3D = $FlyLegs_front
@onready var legs_middle: MeshInstance3D = $FlyLegs_middle
@onready var legs_back: MeshInstance3D = $FlyLegs_back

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

@export var flap_speed: float = 150.0      	# Speed of the flap
@export var flap_angle_deg: float = 40.0  	# Max degrees up and down
@export var flight_speed: float = 10.0		# Fly forward speed

var path_follower: PathFollow3D = null
var _time: float = 0.0

func _ready() -> void:
	apply_materials()
	if not Engine.is_editor_hint():
		add_to_group("catchable_insects")
		add_to_group("flies")	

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
	
	for wing in [wing_left, wing_right]:
		if wing:
			wing.set_surface_override_material(0, wing_mat)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#keeps insect wings still in editor
	if Engine.is_editor_hint():
		return 

	_time += delta * flap_speed
	
	# 1. Wing Flapping
	var front_flap := sin(_time) * deg_to_rad(flap_angle_deg)
	
	wing_left.rotation.z = front_flap
	#wing_left.rotation.x = front_flap
	wing_right.rotation.z = front_flap
	#wing_right.rotation.x = front_flap

	# 2. Path Movement
	if path_follower:
		path_follower.progress += flight_speed * delta


func catch_by_frog() -> void:
	# Preserve the insect's world transform, stop flight and free its empty path carrier.
	remove_from_group("catchable_insects")
	set_process(false)
	var previous_parent := get_parent()
	reparent(get_tree().current_scene, true)
	if previous_parent is PathFollow3D:
		previous_parent.queue_free()
