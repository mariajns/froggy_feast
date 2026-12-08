extends Node3D

@export var dragonfly_scene: PackedScene
@export var available_paths: Array[Path3D] = []
@export var spawn_count: int = 8

# Curated color palettes for realistic dragonfly species (Emerald, Emperor Blue, Scarlet Darter, Amber)
var species_colors: Array[Color] = [
	Color(0.10, 0.55, 0.35), # Emerald Green
	Color(0.12, 0.40, 0.85), # Emperor Blue
	Color(0.80, 0.15, 0.12), # Scarlet Red
	Color(0.85, 0.55, 0.10), # Golden Amber
	Color(0.45, 0.20, 0.70)  # Violet Skimmer
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not dragonfly_scene or available_paths.is_empty():
		push_warning("Assign dragonfly_scene and at least one Path3D in the Inspector!")
		return

	for i in range(spawn_count):
		spawn_random_dragonfly()

func spawn_random_dragonfly() -> void:
	# 1. Pick a random flight path and create a PathFollow3D carrier on it
	var chosen_path: Path3D = available_paths.pick_random()
	var follower := PathFollow3D.new()
	follower.rotation_mode = PathFollow3D.ROTATION_ORIENTED # Automatically faces forward & banks into curves!
	follower.loop = true
	chosen_path.add_child(follower)
	
	# Start at a random spot along the curve so they don't clump together
	follower.progress_ratio = randf()

	# 2. Instantiate the dragonfly and randomize size, speed, and color
	var dfly := dragonfly_scene.instantiate()
	follower.add_child(dfly)
	
	var random_scale := randf_range(0.65, 1.45)
	dfly.scale = Vector3.ONE * random_scale
	dfly.body_color = species_colors.pick_random()
	dfly.eye_color = dfly.body_color.darkened(0.45)
	dfly.flight_speed = randf_range(2.5, 6.0)
	dfly.flap_speed = randf_range(30.0, 42.0)
	
	# Link the dragonfly to its curve follower
	dfly.path_follower = follower

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass
