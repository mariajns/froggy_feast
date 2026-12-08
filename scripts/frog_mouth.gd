class_name FrogMouthController
extends Node3D

# Finds the imported MouthOpen blend shapes in the frog GLB. The imported GLB
# contains several animations; driving the blend shapes directly keeps the
# mouth in sync with the procedural tongue instead of relying on clip timing.
var _mouth_parts: Array[Dictionary] = []

func _ready() -> void:
	_collect_mouth_parts(get_parent())
	if _mouth_parts.is_empty():
		push_warning("Froggy Feast: MouthOpen blend shapes were not found on the frog model.")
	set_openness(0.0)


func _collect_mouth_parts(node: Node) -> void:
	for child in node.get_children():
		if child == self:
			continue
		if child is AnimationPlayer:
			# Stop imported animations from overriding the blend shape values.
			child.stop()
		if child is MeshInstance3D:
			var instance := child as MeshInstance3D
			var shape_index := instance.find_blend_shape_by_name(&"MouthOpen")
			if shape_index >= 0:
				_mouth_parts.append({"instance": instance, "index": shape_index})
		_collect_mouth_parts(child)


func set_openness(amount: float) -> void:
	var value := clampf(amount, 0.0, 1.0)
	for entry in _mouth_parts:
		var part: MeshInstance3D = entry["instance"]
		if is_instance_valid(part):
			part.set_blend_shape_value(entry["index"], value)
