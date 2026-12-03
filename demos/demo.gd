extends Node3D

## Minimal end-to-end demo: spawner -> belt conveyor -> diffuse sensor -> despawner.
## Open it in the editor and press the Start Simulation shortcut, or run the
## scene directly (it starts the simulation automatically when not in the editor).


func _ready() -> void:
	var camera: Camera3D = $Camera3D
	camera.look_at_from_position(Vector3(7, 5, 8), Vector3(2.5, 0.8, 0), Vector3.UP)

	var spawner: BoxSpawner = $BoxSpawner
	spawner.conveyor = $BeltConveyor

	if not Engine.is_editor_hint():
		Simulation.start()
