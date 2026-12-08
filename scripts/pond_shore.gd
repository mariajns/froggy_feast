extends Node3D

# A restrained shore dressing for the team's existing terrain shader.
# Nothing here changes the water, terrain mesh, or the original pond shape.
var rng := RandomNumberGenerator.new()
var pebble_material := StandardMaterial3D.new()
var stone_material := StandardMaterial3D.new()
var grass_material := StandardMaterial3D.new()
var dark_grass_material := StandardMaterial3D.new()
var stone_mesh := SphereMesh.new()
var blade_mesh := CylinderMesh.new()


func _ready() -> void:
	rng.seed = 20261208
	pebble_material.albedo_color = Color(0.51, 0.48, 0.39)
	stone_material.albedo_color = Color(0.38, 0.43, 0.36)
	grass_material.albedo_color = Color(0.28, 0.46, 0.20)
	dark_grass_material.albedo_color = Color(0.19, 0.36, 0.20)
	stone_mesh.radial_segments = 8
	stone_mesh.rings = 4
	blade_mesh.top_radius = 0.012
	blade_mesh.bottom_radius = 0.035
	blade_mesh.height = 1.0
	blade_mesh.radial_segments = 4

	# The terrain shader already makes an elliptical bank (radius 16 by 10).
	# Small stone patches and grass just outside that bank soften its edge.
	for i in range(24):
		var angle := TAU * (float(i) + rng.randf_range(-0.15, 0.15)) / 24.0
		var distance := rng.randf_range(1.13, 1.30)
		var point := Vector3(cos(angle) * 16.0 * distance, 0.25, sin(angle) * 10.0 * distance)
		_add_rock(point, rng.randf_range(0.36, 0.66), i % 3 == 0)
	for i in range(38):
		var angle := TAU * (float(i) + rng.randf_range(-0.22, 0.22)) / 38.0
		var distance := rng.randf_range(1.16, 1.37)
		var point := Vector3(cos(angle) * 16.0 * distance, 0.25, sin(angle) * 10.0 * distance)
		_add_grass(point)


func _add_rock(point: Vector3, size: float, mossy: bool) -> void:
	var rock := MeshInstance3D.new()
	rock.name = "ShoreStone"
	rock.mesh = stone_mesh
	rock.material_override = stone_material if mossy else pebble_material
	rock.position = point + Vector3(0, 0.055, 0)
	rock.scale = Vector3(size, size * 0.30, size * rng.randf_range(0.48, 0.77))
	rock.rotation.y = rng.randf_range(0, TAU)
	add_child(rock)


func _add_grass(point: Vector3) -> void:
	var cluster := Node3D.new()
	cluster.name = "ShoreGrass"
	cluster.position = point
	add_child(cluster)
	for j in range(3):
		var blade := MeshInstance3D.new()
		blade.name = "GrassBlade"
		blade.mesh = blade_mesh
		blade.material_override = grass_material if j != 1 else dark_grass_material
		blade.scale = Vector3(1, rng.randf_range(0.29, 0.64), 1)
		blade.position = Vector3((j - 1) * 0.09, blade.scale.y * 0.42, rng.randf_range(-0.08, 0.08))
		blade.rotation.z = (j - 1) * 0.20
		cluster.add_child(blade)
