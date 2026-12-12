extends Node3D

# Decorative pond plants kept intentionally light-weight.
# This restores only the cattail / "water sausage" feel around the pond,
# plus the small floating lily pads. No stones or shore grass are added.
var random := RandomNumberGenerator.new()
var reed_material := StandardMaterial3D.new()
var leaf_material := StandardMaterial3D.new()
var cattail_material := StandardMaterial3D.new()
var pad_material := StandardMaterial3D.new()
const FLOATER_SCRIPT = preload("res://scripts/floater.gd")


func _ready() -> void:
	random.seed = 20261208
	#reed_material.albedo_color = Color(0.25, 0.48, 0.22)
	#leaf_material.albedo_color = Color(0.38, 0.63, 0.27)
	#cattail_material.albedo_color = Color(0.37, 0.24, 0.14)
	pad_material.albedo_color = Color(0.29, 0.57, 0.31)
	# Bring back the "water sausages" around the pond, but keep the rest clean.
	#for cluster in [
		#{"pos": Vector3(-7.2, -0.05, -2.8), "count": 5},
		#{"pos": Vector3(-6.6, -0.05, 2.9), "count": 4},
		#{"pos": Vector3(-1.8, -0.05, 4.9), "count": 4},
		#{"pos": Vector3(3.4, -0.05, 5.3), "count": 5},
		#{"pos": Vector3(7.0, -0.05, 2.4), "count": 5},
		#{"pos": Vector3(7.7, -0.05, -2.5), "count": 4},
		#{"pos": Vector3(2.1, -0.05, -5.4), "count": 5},
		#{"pos": Vector3(-3.7, -0.05, -5.0), "count": 4}
	#]:
		#_add_reeds(cluster["pos"], cluster["count"])
	for spot in [Vector3(0.6, -0.12, 2.7), Vector3(4.5, -0.12, -2.4), Vector3(6.6, -0.12, 3.1)]:
		_add_small_pad(spot)


#func _add_reeds(centre: Vector3, amount: int) -> void:
	#var group := Node3D.new()
	#group.name = "ReedCluster"
	#group.position = centre
	#add_child(group)
	#for i in range(amount):
		#var x := random.randf_range(-0.4, 0.4)
		#var z := random.randf_range(-0.4, 0.4)
		#var height := random.randf_range(0.67, 1.35)
		#var stem := MeshInstance3D.new()
		#stem.name = "Reed"
		#var cylinder := CylinderMesh.new()
		#cylinder.top_radius = 0.017
		#cylinder.bottom_radius = 0.042
		#cylinder.height = height
		#cylinder.radial_segments = 5
		#stem.mesh = cylinder
		#stem.material_override = reed_material
		#stem.position = Vector3(x, height * 0.5, z)
		#stem.rotation.z = random.randf_range(-0.19, 0.19)
		#group.add_child(stem)
		#if i % 2 == 0:
			#var cattail := MeshInstance3D.new()
			#cattail.name = "Cattail"
			#var tip_mesh := CapsuleMesh.new()
			#tip_mesh.radius = 0.065
			#tip_mesh.height = 0.28
			#tip_mesh.radial_segments = 6
			#tip_mesh.rings = 2
			#cattail.mesh = tip_mesh
			#cattail.material_override = cattail_material
			#cattail.position = Vector3(x, height + 0.06, z)
			#group.add_child(cattail)
		#for side in [-1, 1]:
			#var leaf := MeshInstance3D.new()
			#leaf.name = "ReedLeaf"
			#var leaf_mesh := SphereMesh.new()
			#leaf_mesh.radial_segments = 5
			#leaf_mesh.rings = 3
			#leaf.mesh = leaf_mesh
			#leaf.material_override = leaf_material
			#leaf.position = Vector3(x + side * 0.1, height * 0.28, z)
			#leaf.scale = Vector3(0.08, height * 0.31, 0.035)
			#leaf.rotation.z = side * random.randf_range(0.35, 0.8)
			#group.add_child(leaf)


func _add_small_pad(centre: Vector3) -> void:
	var pad := MeshInstance3D.new()
	pad.name = "SmallLilyPad"
	var mesh := CylinderMesh.new()
	mesh.top_radius = random.randf_range(0.35, 0.57)
	mesh.bottom_radius = mesh.top_radius
	mesh.height = 0.035
	mesh.radial_segments = 12
	pad.mesh = mesh
	pad.position = centre
	pad.material_override = pad_material
	# Use the team's existing water-following floater script, just like
	# the large lily pad, rather than inventing another wave formula.
	pad.set_script(FLOATER_SCRIPT)
	pad.set("water", get_parent().get_node("Pond"))
	pad.set("bob_strength", 1.0)
	pad.set("tilt_strength", 1.0)
	pad.set("sample_distance", 0.38)
	add_child(pad)
