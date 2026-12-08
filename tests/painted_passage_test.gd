extends SceneTree
var elapsed := 0.0
func _initialize() -> void:
	call_deferred("run")
func _process(delta: float) -> bool:
	elapsed += delta
	if elapsed > 90:
		push_error("Parchment Harbor timed out during startup")
		quit(1)
	return false
func run() -> void:
	var game = load("res://scenes/painted_passage.tscn").instantiate()
	root.add_child(game)
	while not game.ready_to_sail:
		await process_frame
	assert(game is Node3D)
	assert(game.vessel is Node3D)
	assert(game.safe_leg(game.DEPARTURE, Vector3(-1,0,1)))
	assert(not game.safe_leg(game.DEPARTURE, Vector3(5,0,-3.5)))
	game.destination = Vector3(-1,0,1)
	game.underway = true
	for i in range(200):
		game._process(0.05)
	assert(not game.underway)
	assert(Vector2(game.vessel.position.x,game.vessel.position.z).distance_to(Vector2(-1,1)) < 0.1)
	assert(game.safe_leg(game.vessel.position, game.PORT))
	game.destination = game.PORT
	game.underway = true
	game.paused = true
	var before: Vector3 = game.vessel.position
	game._process(0.05)
	assert(game.vessel.position.distance_to(before) < 0.02)
	game.paused = false
	for i in range(200):
		game._process(0.05)
	assert(game.arrived)
	game.vessel.position = game.DEPARTURE
	game.pitch = 60
	game.update_camera()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/parchment-harbor-3d.png")
	game.yaw = 35
	game.pitch = 35
	game.update_camera()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/parchment-harbor-orbit.png")
	print("PASS: 3D startup, water navigation, land rejection, movement, pause, harbor arrival, two orbit views")
	quit()
