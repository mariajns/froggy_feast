extends Node3D

# Visual layer for the existing floating LilyPad. Its original floater script,
# mesh and water interaction are deliberately left in place.
const LEAF_RADIUS := 1.34


func _ready() -> void:
	_add_leaf_surface()
	_add_veins()
	_add_small_flower()


func _add_leaf_surface() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector3(-0.08, 0.077, 0.0)
	var segments := 52
	for i in range(segments):
		var a := -PI + TAU * float(i) / float(segments)
		var b := -PI + TAU * float(i + 1) / float(segments)
		# Leave a small notch on the right edge, as real lily pads have.
		if absf(wrapf((a + b) * 0.5 + PI, 0.0, TAU) - PI) < 0.22:
			continue
		var radius_a := LEAF_RADIUS * (1.0 + 0.026 * sin(a * 7.0))
		var radius_b := LEAF_RADIUS * (1.0 + 0.026 * sin(b * 7.0))
		var edge_a := center + Vector3(cos(a) * radius_a, -0.006, sin(a) * radius_a)
		var edge_b := center + Vector3(cos(b) * radius_b, -0.006, sin(b) * radius_b)
		var tint := 0.09 * sin(float(i) * 1.8)
		var base := Color(0.28 + tint, 0.57 + tint * 0.7, 0.28 + tint * 0.25)
		for vert in [center, edge_b, edge_a]:
			surface.set_normal(Vector3.UP)
			surface.set_color(base.lightened(0.07) if vert == center else base)
			surface.add_vertex(vert)
	var leaf := MeshInstance3D.new()
	leaf.name = "LilyLeafTop"
	leaf.mesh = surface.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.85
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaf.material_override = material
	add_child(leaf)


func _add_veins() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.47, 0.72, 0.35)
	material.roughness = 0.85
	for i in range(11):
		var angle := TAU * float(i) / 11.0 + 0.23
		if absf(wrapf(angle + PI, 0.0, TAU) - PI) < 0.32:
			continue
		var begin := Vector3(-0.08, 0.086, 0.0)
		var end := begin + Vector3(cos(angle) * 1.13, 0.0, sin(angle) * 1.13)
		_add_stem("LeafVein", begin, end, 0.012, material)


func _add_stem(object_name: String, start: Vector3, end: Vector3, width: float, material: Material) -> void:
	var direction := end - start
	if direction.length_squared() < 0.00001:
		return
	var stem := MeshInstance3D.new()
	stem.name = object_name
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = width
	cylinder.bottom_radius = width
	cylinder.height = direction.length()
	cylinder.radial_segments = 5
	stem.mesh = cylinder
	stem.material_override = material
	stem.position = (start + end) * 0.5
	stem.quaternion = Quaternion(Vector3.UP, direction.normalized())
	add_child(stem)


func _add_small_flower() -> void:
	# Keep the blossom near the edge so it does not interfere with the frog.
	var flower := Node3D.new()
	flower.name = "SmallLilyFlower"
	flower.position = Vector3(-0.93, 0.12, 0.73)
	add_child(flower)
	var petals := StandardMaterial3D.new()
	petals.albedo_color = Color(1.0, 0.86, 0.91)
	petals.roughness = 0.75
	var middle := StandardMaterial3D.new()
	middle.albedo_color = Color(1.0, 0.78, 0.24)
	for i in range(6):
		var a := TAU * float(i) / 6.0
		var petal := MeshInstance3D.new()
		petal.name = "Petal"
		var petal_mesh := SphereMesh.new()
		petal_mesh.radial_segments = 7
		petal_mesh.rings = 4
		petal.mesh = petal_mesh
		petal.material_override = petals
		petal.position = Vector3(cos(a) * 0.115, 0.065, sin(a) * 0.115)
		petal.scale = Vector3(0.09, 0.035, 0.17)
		petal.rotation.y = -a + PI * 0.5
		flower.add_child(petal)
	var heart := MeshInstance3D.new()
	heart.name = "FlowerCentre"
	var sphere := SphereMesh.new()
	sphere.radial_segments = 8
	sphere.rings = 4
	heart.mesh = sphere
	heart.scale = Vector3(0.085, 0.05, 0.085)
	heart.position.y = 0.088
	heart.material_override = middle
	flower.add_child(heart)
