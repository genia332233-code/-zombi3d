extends Node3D

var lane := 1
var score := 0
var game_over := false
var player: MeshInstance3D
var road: MeshInstance3D
var obstacles: Array[Node3D] = []
var spawn_timer := 0.0
var speed := 11.0
var ui: Label
var help: Label
var touch_start := Vector2.ZERO
var touch_active := false

func _ready() -> void:
	_make_world()
	_make_player()
	_make_ui()
	spawn_timer = 1.0

func _make_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	env.environment = environment
	add_child(env)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -25, 0)
	light.light_energy = 1.2
	add_child(light)
	var ground := _box(Vector3(18, 0.3, 100), Color(0.18, 0.55, 0.22))
	ground.position = Vector3(0, -0.35, -35)
	add_child(ground)
	road = _box(Vector3(8, 0.2, 100), Color(0.16, 0.17, 0.2))
	road.position = Vector3(0, -0.15, -35)
	add_child(road)
	for x in [-1.33, 1.33]:
		var stripe := _box(Vector3(0.08, 0.03, 100), Color(0.95, 0.88, 0.45))
		stripe.position = Vector3(x, -0.02, -35)
		add_child(stripe)

func _make_player() -> void:
	player = _box(Vector3(0.8, 1.5, 0.7), Color(0.15, 0.55, 1.0))
	player.position = Vector3(0, 0.85, 3)
	add_child(player)
	var head := _box(Vector3(0.55, 0.55, 0.55), Color(1.0, 0.75, 0.52))
	head.position = Vector3(0, 1.05, 0)
	player.add_child(head)

func _make_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Label.new()
	ui.position = Vector2(24, 30)
	ui.add_theme_font_size_override("font_size", 34)
	ui.text = "Команда: 1   Очки: 0"
	layer.add_child(ui)
	help = Label.new()
	help.position = Vector2(24, 1120)
	help.add_theme_font_size_override("font_size", 25)
	help.text = "Свайп ← →, чтобы двигаться"
	layer.add_child(help)

func _box(size: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	node.material_override = mat
	return node

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if game_over:
				get_tree().reload_current_scene()
				return
			touch_start = event.position
			touch_active = true
		else:
			if touch_active and not game_over:
				var swipe: Vector2 = event.position - touch_start
				if absf(swipe.x) > 50.0 and absf(swipe.x) > absf(swipe.y):
					lane = clampi(lane + (1 if swipe.x < 0 else -1), 0, 2)
			touch_active = false
		return
	if game_over:
		return
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_LEFT or event.keycode == KEY_A:
			lane = maxi(0, lane - 1)
		elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
			lane = mini(2, lane + 1)

func _process(delta: float) -> void:
	if game_over:
		return
	var target_x := float(lane - 1) * 2.2
	player.position.x = move_toward(player.position.x, target_x, delta * 12.0)
	spawn_timer -= delta
	if spawn_timer <= 0:
		_spawn_zombie()
		spawn_timer = maxf(0.55, 1.5 - score * 0.008)
	for item in obstacles:
		item.position.z += speed * delta
		if item.position.z > 5.0:
			item.queue_free()
			obstacles.erase(item)
			continue
		if absf(item.position.z - player.position.z) < 0.85 and absf(item.position.x - player.position.x) < 0.85:
			_end_game()
	score += int(delta * 10)
	ui.text = "Очки: %d" % score

func _spawn_zombie() -> void:
	var zombie := _box(Vector3(0.9, 1.6, 0.8), Color(0.25, 0.8, 0.28))
	zombie.position = Vector3(float(randi_range(0, 2) - 1) * 2.2, 0.8, -35)
	add_child(zombie)
	obstacles.append(zombie)

func _end_game() -> void:
	game_over = true
	help.text = "Игра окончена! Коснись экрана для повтора"
