extends "res://scripts/explorer_chart.gd"
## Fully 3D parchment study. All terrain paint is generated from procedural fields.
const DEPARTURE := Vector3(-3.0, 0.0, 3.5)
const PORT := Vector3(3.0, 0.0, -1.3)
var vessel: Node3D
var destination := DEPARTURE
var underway := false
var paused := false
var arrived := false
var ready_to_sail := false
var voyage_status: Label
var prop_materials := {}

func _ready() -> void:
	surface_shader_path = "res://shaders/passage_chart.gdshader"
	static_shader_path = "res://shaders/passage_static_bake.gdshader"
	land_shader_path = "res://shaders/passage_land_bake.gdshader"
	billboard_flora = false
	controls_open = false
	await super._ready()
	sliders["wave_height"].value = 0.3
	sliders["wave_speed"].value = 0.45
	pitch = 60.0
	camera.size = 14.0
	update_camera()
	build_fort()
	build_woodland()
	vessel = preload("res://scripts/player_ship.gd").new()
	vessel.name = "SailingShip3D"
	vessel.position = DEPARTURE
	add_child(vessel)
	var layer := CanvasLayer.new()
	add_child(layer)
	voyage_status = Label.new()
	voyage_status.text = "PARCHMENT HARBOR · Double-click water to sail · Space: pause · Reach the harbor pier"
	voyage_status.position = Vector2(20, 48)
	voyage_status.add_theme_color_override("font_color", Color("e3cda1"))
	layer.add_child(voyage_status)
	ready_to_sail = true

func _process(delta: float) -> void:
	if not paused:
		super._process(delta)
	if not ready_to_sail:
		return
	if underway and not paused:
		var next := vessel.position.move_toward(destination, delta * 0.8)
		if safe_leg(vessel.position, next):
			var direction := destination - vessel.position
			if direction.length() > 0.03:
				vessel.rotation.y = lerp_angle(vessel.rotation.y, atan2(-direction.x, -direction.z), minf(delta * 3.0, 1.0))
			vessel.position = next
			if Vector2(next.x, next.z).distance_to(Vector2(destination.x, destination.z)) < 0.04:
				underway = false
				voyage_status.text = "At anchor · Double-click water for the next leg"
			if not arrived and Vector2(next.x, next.z).distance_to(Vector2(PORT.x, PORT.z)) < 0.5:
				arrived = true
				underway = false
				voyage_status.text = "Safe harbor · Passage complete · Double-click to explore further"
		else:
			underway = false
			voyage_status.text = "Shallows ahead · Choose a clear passage"
	vessel.position.y = 0.035 + sin(wave_clock * 1.4) * 0.012
	vessel.rotation.z = sin(wave_clock * 1.1) * 0.018

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		paused = not paused
		return
	if ready_to_sail and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and event.double_click:
		var target = ground_point(event.position)
		if target != null:
			if safe_leg(vessel.position, target):
				destination = target
				underway = true
				voyage_status.text = "Under way to the plotted position · Space: pause"
			else:
				voyage_status.text = "That leg crosses land or rocks · Choose a shorter clear leg"
		return
	super._unhandled_input(event)

func sample_ground(p: Vector3) -> Color:
	var uv := Vector2(p.x, p.z) / CHART_SIZE + Vector2(0.5, 0.5)
	return baked_land.get_pixel(clampi(int(uv.x * baked_land.get_width()), 0, baked_land.get_width() - 1), clampi(int(uv.y * baked_land.get_height()), 0, baked_land.get_height() - 1))

func safe_leg(a: Vector3, b: Vector3) -> bool:
	var steps := maxi(1, ceili(a.distance_to(b) / 0.06))
	for i in range(steps + 1):
		var p := a.lerp(b, float(i) / steps)
		if absf(p.x) > 8.3 or absf(p.z) > 5.5:
			return false
		for offset in [Vector3.ZERO, Vector3(0.2,0,0), Vector3(-0.2,0,0), Vector3(0,0,0.2), Vector3(0,0,-0.2)]:
			if sample_ground(p + offset).g > 0.1:
				return false
	return true

func ink_material(color: String, masonry := false) -> ShaderMaterial:
	var key := color + str(masonry)
	if prop_materials.has(key):
		return prop_materials[key]
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/passage_object.gdshader")
	mat.set_shader_parameter("pigment", Color(color))
	mat.set_shader_parameter("masonry", 1.0 if masonry else 0.0)
	var outline := ShaderMaterial.new()
	outline.shader = preload("res://shaders/passage_outline.gdshader")
	mat.next_pass = outline
	prop_materials[key] = mat
	return mat

func solid(mesh: Mesh, at: Vector3, color: String, masonry := false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = ink_material(color, masonry)
	node.position = at
	add_child(node)
	return node

func block(at: Vector3, dimensions: Vector3, color: String, masonry := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	return solid(mesh, at, color, masonry)

func build_fort() -> void:
	var base := Vector3(5.0, 0, -3.5)
	base.y = sample_ground(base).r + 0.04
	block(base, Vector3(2.7, 0.16, 2.0), "b5a17a", true)
	for side in [-1.0, 1.0]:
		block(base + Vector3(side * 1.3, 0.38, 0), Vector3(0.16, 0.7, 2.0), "b7a481", true)
		block(base + Vector3(0, 0.38, side * 0.95), Vector3(2.6, 0.7, 0.16), "b7a481", true)
		for j in range(10):
			block(base + Vector3(-1.22 + j * 0.27, 0.80, side * 0.95), Vector3(0.13, 0.16, 0.18), "c1ae86", true)
		for z in [-0.95, 0.95]:
			var tower := CylinderMesh.new()
			tower.top_radius = 0.29
			tower.bottom_radius = 0.34
			tower.height = 1.08
			tower.radial_segments = 12
			var at := base + Vector3(side * 1.3, 0.54, z)
			solid(tower, at, "bba680", true)
			for k in range(8):
				var angle := k * TAU / 8
				block(at + Vector3(cos(angle)*0.24, 0.59, sin(angle)*0.24), Vector3(0.12,0.17,0.12), "c9b58f", true)
	for x in [-0.65, 0.55]:
		block(base + Vector3(x, 0.25, 0), Vector3(0.65, 0.45, 0.95), "c4ae84", true)
		var roof := PrismMesh.new()
		roof.size = Vector3(0.8, 0.35, 1.1)
		solid(roof, base + Vector3(x, 0.63, 0), "a06b43")
	# Timber pier projects from the southwest approach into open water.
	block(Vector3(3.4, 0.19, -1.95), Vector3(0.45, 0.12, 1.15), "93794e")
	for z in [-2.4, -1.8, -1.4]:
		for x in [3.17, 3.63]:
			block(Vector3(x, 0.03, z), Vector3(0.065, 0.5, 0.065), "685334")

func build_woodland() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 84
	var crown := SphereMesh.new()
	crown.radial_segments = 7
	crown.rings = 4
	crown.radius = 0.22
	crown.height = 0.36
	for i in range(1700):
		var p := Vector3(rng.randf_range(-9,9), 0, rng.randf_range(-6,6))
		var ground := sample_ground(p)
		if ground.g < 0.4 or ground.g > 0.65 or ground.b < 0.44:
			continue
		if p.x > 3.1 and p.z < -1.4:
			continue
		p.y = ground.r
		block(p + Vector3(0,0.18,0), Vector3(0.045,0.36,0.045), "65543a")
		var shade: String = ["77794a", "676d42", "858354", "596240"][rng.randi_range(0,3)]
		for j in range(3):
			var tuft := solid(crown, p + Vector3(rng.randf_range(-0.12,0.12),0.32 + j * 0.055,rng.randf_range(-0.12,0.12)), shade)
			tuft.scale = Vector3.ONE * rng.randf_range(0.8,1.25)
