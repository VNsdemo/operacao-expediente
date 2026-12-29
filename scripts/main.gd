extends Node3D
## First visual/technical slice: one press and one conveyor.
## This scene validates the asset pipeline, machine animation, camera framing
## and a visible item flow before the full factory and management simulation.

const PRESS_PATH := "res://assets/3d/conveyor-works/press-machine.glb"
const BELT_PATH := "res://assets/3d/conveyor-works/belt-straight.glb"

var _press_player: AnimationPlayer
var _status_label: Label


func _ready() -> void:
	_create_environment()
	_create_floor()
	_create_camera()
	_create_hud()
	_create_production_cell()


func _create_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#202a32")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#c6d0d8")
	environment.ambient_light_energy = 0.8
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)

	var key_light := DirectionalLight3D.new()
	key_light.name = "KeyLight"
	key_light.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	key_light.light_energy = 1.45
	key_light.shadow_enabled = true
	add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.name = "SoftFill"
	fill_light.position = Vector3(-4.0, 5.0, 1.0)
	fill_light.light_color = Color("#d4e3f2")
	fill_light.light_energy = 0.7
	fill_light.omni_range = 12.0
	add_child(fill_light)


func _create_floor() -> void:
	var floor := MeshInstance3D.new()
	floor.name = "TemporaryFloor"
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(14.0, 12.0)

	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("#6e7478")
	floor_material.roughness = 0.92

	floor.mesh = floor_mesh
	floor.material_override = floor_material
	floor.position = Vector3(0.0, -0.035, 0.8)
	add_child(floor)


func _create_production_cell() -> void:
	var press_scene := load(PRESS_PATH) as PackedScene
	var belt_scene := load(BELT_PATH) as PackedScene

	if press_scene == null:
		_set_status("Asset ausente: prensa. Execute tools/bootstrap_assets.ps1.")
		push_warning("Prensa não encontrada em " + PRESS_PATH)
		return

	var press := press_scene.instantiate() as Node3D
	press.name = "PressMachine"
	add_child(press)

	_press_player = press.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if _press_player != null and _press_player.has_animation("ram_close") and _press_player.has_animation("ram_open"):
		var close_clip := _press_player.get_animation("ram_close")
		var open_clip := _press_player.get_animation("ram_open")
		close_clip.loop_mode = Animation.LOOP_NONE
		open_clip.loop_mode = Animation.LOOP_NONE
		_press_player.speed_scale = 0.9
		_run_press_cycle()
	else:
		push_warning("A prensa foi carregada, mas as animações ram_close/ram_open não foram encontradas.")

	if belt_scene == null:
		_set_status("Prensa carregada. Asset ausente: esteira.")
		push_warning("Esteira não encontrada em " + BELT_PATH)
		return

	var belt := belt_scene.instantiate() as Node3D
	belt.name = "ConveyorBelt"
	# Confirmed sockets align the press output with the conveyor input.
	belt.position = Vector3(0.0, 0.0, 2.5)
	add_child(belt)

	_set_status("Célula de produção carregada • prensa + esteira")
	_run_product_flow()


func _run_press_cycle() -> void:
	while is_instance_valid(_press_player) and _press_player.is_inside_tree():
		_press_player.play("ram_close")
		await _press_player.animation_finished
		if not is_instance_valid(_press_player) or not _press_player.is_inside_tree():
			return

		await get_tree().create_timer(0.3).timeout
		if not is_instance_valid(_press_player) or not _press_player.is_inside_tree():
			return

		_press_player.play("ram_open")
		await _press_player.animation_finished
		if not is_instance_valid(_press_player) or not _press_player.is_inside_tree():
			return

		await get_tree().create_timer(0.8).timeout


func _run_product_flow() -> void:
	while is_inside_tree():
		await get_tree().create_timer(2.1).timeout
		if not is_inside_tree():
			return

		var product := MeshInstance3D.new()
		product.name = "TestProduct"
		var product_mesh := BoxMesh.new()
		product_mesh.size = Vector3(0.28, 0.12, 0.28)

		var product_material := StandardMaterial3D.new()
		product_material.albedo_color = Color("#d7b27d")
		product_material.roughness = 0.78
		product.mesh = product_mesh
		product.material_override = product_material
		product.position = Vector3(0.0, 0.62, 1.7)
		add_child(product)

		var movement := create_tween()
		movement.tween_property(product, "position:z", 3.25, 2.2)
		await movement.finished

		if is_instance_valid(product):
			product.queue_free()


func _create_camera() -> void:
	var camera := Camera3D.new()
	camera.name = "FactoryCamera"
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = 38.0
	camera.near = 0.05
	camera.far = 100.0
	camera.position = Vector3(8.0, 7.0, 8.5)
	add_child(camera)
	camera.look_at(Vector3(0.0, 1.25, 1.1), Vector3.UP)
	camera.current = true


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PrototypeHUD"
	add_child(layer)

	var panel := PanelContainer.new()
	panel.position = Vector2(24.0, 24.0)
	panel.custom_minimum_size = Vector2(390.0, 108.0)
	layer.add_child(panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.09, 0.94)
	style.border_color = Color("#657783")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 13.0
	style.content_margin_bottom = 13.0
	panel.add_theme_stylebox_override("panel", style)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	panel.add_child(layout)

	var title := Label.new()
	title.text = "OPERAÇÃO EXPEDIENTE  /  TESTE DE CÉLULA"
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color("#f1f4f6"))
	layout.add_child(title)

	_status_label = Label.new()
	_status_label.text = "Carregando modelos..."
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", Color("#a9bbc6"))
	layout.add_child(_status_label)


func _set_status(message: String) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = message
