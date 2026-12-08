extends Node3D

@export var fly_scene: PackedScene
@export var available_paths: Array[Path3D] = []
@export var spawn_count: int = 20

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
	if not fly_scene or available_paths.is_empty():
		push_warning("Assign fly_scene and at least one Path3D in the Inspector!")
		return

	for i in range(spawn_count):
		spawn_random_fly()

func spawn_random_fly() -> void:
	# 1. Pick a random flight path and create a PathFollow3D carrier on it
	var chosen_path: Path3D = available_paths.pick_random()
	var follower := PathFollow3D.new()
	follower.rotation_mode = PathFollow3D.ROTATION_ORIENTED # Automatically faces forward & banks into curves!
	follower.loop = true
	chosen_path.add_child(follower)
	
	# Start at a random spot along the curve so they don't clump together
	follower.progress_ratio = randf()

	# 2. Instantiate the dragonfly and randomize size, speed, and color
	var fly := fly_scene.instantiate()
	follower.add_child(fly)
	
	var random_scale := randf_range(0.15, 0.30)
	fly.scale = Vector3.ONE * random_scale
	fly.body_color = species_colors.pick_random()
	fly.eye_color = fly.body_color.darkened(0.45)
	fly.flight_speed = randf_range(10.0, 15.0)
	fly.flap_speed = randf_range(30.0, 42.0)
	
	# Link the dragonfly to its curve follower
	fly.path_follower = follower

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass
