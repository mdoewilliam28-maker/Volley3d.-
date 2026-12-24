extends Node3D

const COURT_L := 18.0
const COURT_W := 9.0
var player: CharacterBody3D
var ball: RigidBody3D
var teammates: Array[CharacterBody3D] = []
var opponents: Array[CharacterBody3D] = []
var home_score := 0
var away_score := 0
var rally := false
var move_touch := Vector2.ZERO
var touch_origin := Vector2.ZERO
var touch_active := false
var score_label: Label
var status_label: Label
var touch_layer: Control

func material(c: Color, rough := 0.7) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func box(parent: Node, label: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	parent.add_child(node)
	return node

func _ready() -> void:
	_build_world()
	_build_court()
	_build_players()
	_build_ball()
	_build_camera()
	_build_hud()
	_reset_rally("Tap SERVE to begin")

func _build_world() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.015, 0.035, 0.09)
	sky_mat.sky_horizon_color = Color(0.18, 0.23, 0.32)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.68, 0.82)
	env.ambient_light_energy = 0.7
	env_node.environment = env
	add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	sun.light_energy = 1.3
	add_child(sun)

func _build_court() -> void:
	var navy := material(Color("101b32"))
	var blue := material(Color("174b7d"))
	var white := material(Color("f4f6fb"))
	var gold := material(Color("e4b84d"), 0.35)
	box(self, "ArenaFloor", Vector3(34, 0.25, 24), Vector3(0, -0.22, 0), navy)
	var floor_body := StaticBody3D.new()
	floor_body.name = "CourtCollision"
	floor_body.position.y = -0.12
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(34, 0.24, 24)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	add_child(floor_body)
	box(self, "CourtSurface", Vector3(COURT_L, 0.12, COURT_W), Vector3(0, -0.08, 0), blue)
	for x in [-9.0, 0.0, 9.0]:
		box(self, "CourtLine", Vector3(0.055, 0.025, COURT_W), Vector3(x, -0.005, 0), white)
	for z in [-4.5, 4.5]:
		box(self, "CourtLine", Vector3(COURT_L, 0.025, 0.055), Vector3(0, -0.005, z), white)
	for x in [-3.0, 3.0]:
		box(self, "AttackLine", Vector3(0.045, 0.025, COURT_W), Vector3(x, -0.004, 0), white)
	box(self, "NetTape", Vector3(0.12, 0.12, 9.4), Vector3(0, 2.43, 0), white)
	box(self, "NetMesh", Vector3(0.045, 0.82, 9.35), Vector3(0, 1.96, 0), material(Color(0.8, 0.85, 0.95, 0.45)))
	for z in [-4.7, 4.7]:
		box(self, "NetPost", Vector3(0.14, 2.6, 0.14), Vector3(0, 1.3, z), gold)
	for side in [-1.0, 1.0]:
		for row in range(3):
			box(self, "Stand", Vector3(2.0, 0.42, 17.0), Vector3(side * (11.2 + row * 0.8), 0.35 + row * 0.48, 0), navy)
	box(self, "RoofBeam", Vector3(28, 0.35, 0.35), Vector3(0, 9, 0), gold)

func _make_player(team_color: Color, pos: Vector3, controlled := false) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.position = pos
	body.set_meta("home", pos)
	body.set_meta("controlled", controlled)
	var torso := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.36
	capsule.height = 1.65
	torso.mesh = capsule
	torso.position.y = 0.85
	torso.material_override = material(team_color, 0.45)
	body.add_child(torso)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.23
	sphere.height = 0.46
	head.mesh = sphere
	head.position.y = 1.78
	head.material_override = material(Color("8d5a3c"))
	body.add_child(head)
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.7
	collider.shape = shape
	collider.position.y = 0.85
	body.add_child(collider)
	add_child(body)
	return body

func _build_players() -> void:
	player = _make_player(Color("e5b84b"), Vector3(-5.5, 0, 0), true)
	for p in [Vector3(-7,0,-2.8), Vector3(-7,0,2.8), Vector3(-2.5,0,-3), Vector3(-2.5,0,3), Vector3(-1.2,0,0)]:
		teammates.append(_make_player(Color("e5b84b"), p))
	for p in [Vector3(5.5,0,0), Vector3(7,0,-2.8), Vector3(7,0,2.8), Vector3(2.5,0,-3), Vector3(2.5,0,3), Vector3(1.2,0,0)]:
		opponents.append(_make_player(Color("e85b63"), p))

func _build_ball() -> void:
	ball = RigidBody3D.new()
	ball.mass = 0.27
	ball.gravity_scale = 1.0
	ball.linear_damp = 0.08
	ball.angular_damp = 0.12
	ball.continuous_cd = true
	ball.contact_monitor = true
	ball.max_contacts_reported = 4
	var visual := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.22
	sphere.height = 0.44
	visual.mesh = sphere
	visual.material_override = material(Color("fff5e6"), 0.28)
	ball.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.22
	collision.shape = shape
	ball.add_child(collision)
	add_child(ball)
	ball.body_entered.connect(_on_ball_body_entered)

func _build_camera() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(-12.5, 9.5, 13.5)
	camera.look_at(Vector3(0, 1.2, 0), Vector3.UP)
	camera.current = true
	camera.fov = 55
	add_child(camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.custom_minimum_size = Vector2(270, 78)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	score_label = Label.new()
	score_label.text = "HOME  0  :  0  AWAY"
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 23)
	column.add_child(score_label)
	status_label = Label.new()
	status_label.text = "VOLLEY 3D • QUICK MATCH"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(status_label)
	var hint := Label.new()
	hint.text = "WASD move • SPACE jump • F serve • J spike • K set • L block"
	hint.position = Vector2(18, 105)
	layer.add_child(hint)
	touch_layer = Control.new()
	touch_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(touch_layer)
	touch_layer.gui_input.connect(_on_touch)
	_add_button("SERVE", Vector2(-145, -185), "serve")
	_add_button("SPIKE", Vector2(-145, -120), "spike")
	_add_button("SET", Vector2(-275, -120), "set")
	_add_button("BLOCK", Vector2(-275, -55), "block")
	_add_button("JUMP", Vector2(-145, -55), "jump")

func _add_button(caption: String, offset: Vector2, action: String) -> void:
	var b := Button.new()
	b.text = caption
	b.size = Vector2(115, 52)
	b.position = get_viewport().get_visible_rect().size + offset
	b.add_theme_font_size_override("font_size", 16)
	touch_layer.add_child(b)
	b.pressed.connect(_action.bind(action))

func _on_touch(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < get_viewport().get_visible_rect().size.x * 0.45:
			touch_active = true
			touch_origin = event.position
			move_touch = Vector2.ZERO
		elif not event.pressed:
			touch_active = false
			move_touch = Vector2.ZERO
	elif event is InputEventScreenDrag and touch_active:
		move_touch = ((event.position - touch_origin) / 75.0).limit_length(1.0)

func _physics_process(delta: float) -> void:
	_move_player(delta)
	_move_ai(delta)
	if rally and (ball.global_position.y < -1.0 or abs(ball.global_position.x) > 12.0):
		_award_point(ball.global_position.x > 0.0)

func _move_player(delta: float) -> void:
	var v := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	if move_touch.length() > 0.05:
		v = move_touch
	var d := Vector3(v.x, 0, v.y).normalized()
	player.velocity.x = d.x * 6.0
	player.velocity.z = d.z * 6.0
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()
	player.position.x = clamp(player.position.x, -8.6, -0.5)
	player.position.z = clamp(player.position.z, -4.1, 4.1)
	if Input.is_action_just_pressed("action_jump"):
		_jump()
	if Input.is_action_just_pressed("action_serve"):
		_serve()
	if Input.is_action_just_pressed("action_spike"):
		_hit(Vector3(10, 6, 0), "SPIKE")
	if Input.is_action_just_pressed("action_set"):
		_hit(Vector3(2, 9, 0), "SET")
	if Input.is_action_just_pressed("action_block"):
		_block()

func _move_ai(delta: float) -> void:
	if not rally:
		return
	for mate in teammates:
		var home: Vector3 = mate.get_meta("home")
		var target := home
		if ball.global_position.x < -0.5 and ball.global_position.y > 0.5:
			target = Vector3(clamp(ball.global_position.x - 1.2, -8.0, -1.0), 0, clamp(ball.global_position.z, -3.8, 3.8))
		mate.position = mate.position.move_toward(target, delta * 2.4)
	for rival in opponents:
		var home: Vector3 = rival.get_meta("home")
		var target := home
		if ball.global_position.x > 0.5 and ball.global_position.y > 0.5:
			target = Vector3(clamp(ball.global_position.x + 1.0, 1.0, 8.0), 0, clamp(ball.global_position.z, -3.8, 3.8))
		rival.position = rival.position.move_toward(target, delta * 2.0)
		if ball.global_position.x > 0 and ball.global_position.y > 1.3 and rival.position.distance_to(Vector3(ball.global_position.x, 0, ball.global_position.z)) < 1.5 and randf() < 0.012:
			ball.apply_central_impulse(Vector3(-7, 6.5, randf_range(-2, 2)))

func _jump() -> void:
	if player.is_on_floor():
		player.velocity.y = 8.0

func _serve() -> void:
	if rally:
		return
	ball.freeze = false
	ball.global_position = player.global_position + Vector3(0.9, 2.2, 0)
	ball.linear_velocity = Vector3(8, 7, randf_range(-1.2, 1.2))
	rally = true
	status_label.text = "RALLY IN PLAY"

func _hit(impulse: Vector3, action_name: String) -> void:
	if not rally or ball.global_position.distance_to(player.global_position + Vector3(0, 1, 0)) > 3.0:
		return
	ball.apply_central_impulse(impulse)
	status_label.text = action_name + "!"

func _block() -> void:
	if rally and ball.global_position.x > -1.8 and ball.global_position.x < 1.5 and ball.global_position.y > 1.2:
		ball.apply_central_impulse(Vector3(-7, 5.5, 0))
		status_label.text = "BLOCK!"

func _action(action: String) -> void:
	match action:
		"serve": _serve()
		"spike": _hit(Vector3(10, 6, 0), "SPIKE")
		"set": _hit(Vector3(2, 9, 0), "SET")
		"block": _block()
		"jump": _jump()

func _on_ball_body_entered(body: Node) -> void:
	if body.name == "CourtCollision" and rally:
		_award_point(ball.global_position.x > 0.0)

func _award_point(home_won: bool) -> void:
	if not rally:
		return
	rally = false
	if home_won:
		home_score += 1
	else:
		away_score += 1
	score_label.text = "HOME  %d  :  %d  AWAY" % [home_score, away_score]
	_reset_rally("POINT • Tap SERVE")

func _reset_rally(message: String) -> void:
	ball.freeze = true
	ball.global_position = Vector3(-5.5, 0.35, 0)
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO
	status_label.text = message
