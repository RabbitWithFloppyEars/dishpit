extends CharacterBody3D
## First-person dishwasher.
## WASD move · mouse look · E to grab / rack / push / put up / talk / smoke · hold left click to spray.

# =====================================================================
#  TUNING - click the Player node in Godot and look in the Inspector.
#  Hover over a setting to read what it does.
# =====================================================================

@export_group("Moving")
## How fast you walk.
@export_range(0.5, 8.0, 0.1, "suffix:m/s") var walk_speed := 2.6
## How fast the mouse turns your head.
@export_range(0.0005, 0.01, 0.0001) var mouse_sensitivity := 0.0025
## How far you can grab and place things.
@export_range(0.5, 5.0, 0.1, "suffix:m") var reach := 2.0
## Clean plates you can carry at once.
@export_range(1, 20) var max_stack := 8

@export_group("Sprayer")
## How far the water reaches.
@export_range(0.3, 5.0, 0.1, "suffix:m") var spray_range := 1.8
## How wide the stream is.
@export_range(1.0, 45.0, 0.5, "suffix:°") var spray_cone_deg := 10.0
## How fast food breaks loose (1 = knocks off 1 toughness per second).
@export_range(0.1, 5.0, 0.05) var spray_break := 1.0
## How fast sauce rinses off.
@export_range(0.1, 5.0, 0.05) var spray_rinse := 0.7
## How hard the water pushes food that's already flying.
@export_range(0.0, 3.0, 0.05) var spray_push := 0.6
## Chance of splashing your own face when you spray a plate dead-on up close.
@export_range(0.0, 1.0, 0.01) var splash_chance := 0.15

@export_group("Stress effects")
## How far your aim wobbles at 100% stress (it starts at the "pulse from" stress on Main).
@export_range(0.0, 10.0, 0.1, "suffix:°") var aim_wobble := 2.5
## How much a carried stack shakes at 100% stress (starts at "shake from" on Main).
@export_range(0.0, 0.1, 0.001, "suffix:m") var hand_shake := 0.012
## Chance per second of dropping the top plate you're carrying, at 100% stress.
## At 80% stress it's about a fifth of this.
@export_range(0.0, 1.0, 0.005) var drop_chance := 0.05

@export_group("Upgrades (bought between shifts)")
## Better sprayer head: food comes off this many times faster.
@export_range(1.0, 4.0, 0.05) var sprayer_power := 1.6
## Better sprayer head: the stream is this many times wider.
@export_range(1.0, 3.0, 0.05) var sprayer_wider := 1.35
## Rubber gloves: splash chance is multiplied by this (0.25 = a quarter as many splashes).
@export_range(0.0, 1.0, 0.05) var gloves_splash := 0.25
## Non-slip shoes: you walk this many times faster.
@export_range(1.0, 2.0, 0.05) var shoes_speed := 1.25

var head: Node3D
var camera: Camera3D
var ray: RayCast3D
var hold_point: Node3D
var particles: CPUParticles3D
var held: Array[Plate] = []      # plates in your hands (a stack, if they're clean)
var spraying := false
var test_spray := false          # used by automated tests only
var _lever: Node3D
var _rig: Node3D
var _cig: Node3D
var _cig_smoke: CPUParticles3D
var _splash_cooldown := 0.0
var _playback: AudioStreamGeneratorPlayback
var _noise := 0.0
var _vol := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	_setup_input()
	_apply_upgrades()

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	col.shape = cap
	col.position.y = 0.85
	add_child(col)

	head = Node3D.new()
	head.position.y = 1.62
	add_child(head)
	camera = Camera3D.new()
	camera.fov = 75
	camera.near = 0.03
	camera.current = true
	head.add_child(camera)

	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -reach)
	ray.collision_mask = 1 | 2 | 4   # 2 = racks, 3 = coworkers
	ray.add_exception(self)
	camera.add_child(ray)

	hold_point = Node3D.new()
	hold_point.position = Vector3(-0.05, -0.36, -0.55)
	camera.add_child(hold_point)

	_build_sprayer()
	_build_cigarette()
	_build_audio()


func _setup_input() -> void:
	var keys := {
		"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"interact": [KEY_E],
	}
	for action in keys:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for k in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)
	if not InputMap.has_action("spray"):
		InputMap.add_action("spray")
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("spray", mb)


func _mat(c: Color, metal := 0.0, rough := 0.5) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	return m


func _part(mesh: PrimitiveMesh, m: Material, pos: Vector3, rot_deg := Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	mesh.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	(parent if parent else camera).add_child(mi)
	return mi


func _build_sprayer() -> void:
	# Modelled on the real one: chunky steel head and a green squeeze lever.
	var steel := _mat(Color(0.62, 0.64, 0.66), 0.7, 0.35)
	var green := _mat(Color(0.12, 0.32, 0.2), 0.0, 0.45)
	var rig := Node3D.new()
	rig.position = Vector3(0.2, -0.2, -0.42)
	camera.add_child(rig)
	_rig = rig

	var body := BoxMesh.new()
	body.size = Vector3(0.05, 0.06, 0.09)
	_part(body, steel, Vector3(0, 0.02, 0), Vector3.ZERO, rig)
	var nozzle := CylinderMesh.new()
	nozzle.top_radius = 0.022
	nozzle.bottom_radius = 0.026
	nozzle.height = 0.06
	_part(nozzle, green, Vector3(0, -0.02, -0.06), Vector3(-90, 0, 0), rig)
	var neck := CylinderMesh.new()
	neck.top_radius = 0.016
	neck.bottom_radius = 0.016
	neck.height = 0.08
	_part(neck, steel, Vector3(0, 0.08, 0.01), Vector3.ZERO, rig)
	# The green squeeze lever (it closes when you spray)
	_lever = Node3D.new()
	_lever.position = Vector3(0, 0.05, 0.05)
	rig.add_child(_lever)
	var lever := BoxMesh.new()
	lever.size = Vector3(0.03, 0.012, 0.13)
	_part(lever, green, Vector3(0, 0.0, -0.05), Vector3.ZERO, _lever)
	var tip := BoxMesh.new()
	tip.size = Vector3(0.03, 0.05, 0.012)
	_part(tip, green, Vector3(0, -0.025, -0.115), Vector3.ZERO, _lever)

	# Water
	particles = CPUParticles3D.new()
	particles.emitting = false
	particles.amount = 260
	particles.lifetime = 0.3
	particles.local_coords = false
	particles.direction = Vector3(0, 0, -1)
	particles.spread = 5.0
	particles.initial_velocity_min = 8.0
	particles.initial_velocity_max = 10.0
	particles.gravity = Vector3(0, -6, 0)
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.5
	var drop := SphereMesh.new()
	drop.radius = 0.005
	drop.height = 0.01
	drop.radial_segments = 6
	drop.rings = 3
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.82, 0.93, 1.0, 0.7)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.material = wm
	particles.mesh = drop
	var emit := Node3D.new()
	emit.position = Vector3(0.2, -0.22, -0.5)
	camera.add_child(emit)
	emit.add_child(particles)
	emit.basis = Basis.looking_at(Vector3(0, 0, -1.4) - emit.position)


func _build_audio() -> void:
	# Spray hiss made from filtered noise (swap for a real recording later).
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = 0.1
	var player := AudioStreamPlayer.new()
	player.stream = gen
	add_child(player)
	player.play()
	_playback = player.get_stream_playback() as AudioStreamGeneratorPlayback


func _build_cigarette() -> void:
	_cig = Node3D.new()
	_cig.position = Vector3(-0.16, -0.14, -0.38)
	_cig.rotation_degrees = Vector3(10, -60, 0)
	camera.add_child(_cig)
	var stick := CylinderMesh.new()
	stick.top_radius = 0.0045
	stick.bottom_radius = 0.0045
	stick.height = 0.08
	_part(stick, _mat(Color(0.95, 0.95, 0.92)), Vector3.ZERO, Vector3(0, 0, 90), _cig)
	var filter := CylinderMesh.new()
	filter.top_radius = 0.0047
	filter.bottom_radius = 0.0047
	filter.height = 0.022
	_part(filter, _mat(Color(0.85, 0.55, 0.25)), Vector3(0.05, 0, 0), Vector3(0, 0, 90), _cig)
	var ember := SphereMesh.new()
	ember.radius = 0.005
	ember.height = 0.01
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1, 0.4, 0.1)
	glow.emission_enabled = true
	glow.emission = Color(1, 0.35, 0.05)
	glow.emission_energy_multiplier = 3.0
	_part(ember, glow, Vector3(-0.041, 0, 0), Vector3.ZERO, _cig)
	_cig_smoke = CPUParticles3D.new()
	_cig_smoke.position = Vector3(-0.045, 0, 0)
	_cig_smoke.amount = 24
	_cig_smoke.lifetime = 2.0
	_cig_smoke.local_coords = false
	_cig_smoke.direction = Vector3.UP
	_cig_smoke.spread = 15.0
	_cig_smoke.initial_velocity_min = 0.05
	_cig_smoke.initial_velocity_max = 0.15
	_cig_smoke.gravity = Vector3(0.02, 0.12, 0)
	_cig_smoke.scale_amount_min = 0.3
	_cig_smoke.scale_amount_max = 1.2
	var puff := SphereMesh.new()
	puff.radius = 0.007
	puff.height = 0.014
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.85, 0.85, 0.85, 0.25)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material = sm
	_cig_smoke.mesh = puff
	_cig.add_child(_cig_smoke)
	_cig.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if get_parent().game_over or get_parent().talking:
		return
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-85), deg_to_rad(80))
	if event.is_action_pressed("interact"):
		_interact()


## What the crosshair is pointing at, within reach: [thing, point]
## thing is a Plate, a Rack, an Npc, or another collider (counter, makeline, crate...).
func _look() -> Array:
	ray.force_raycast_update()
	if not ray.is_colliding():
		return [null, Vector3.ZERO]
	var c := ray.get_collider()
	if c and c.has_meta("rack"):
		return [c.get_meta("rack"), ray.get_collision_point()]
	if c and c.has_meta("npc"):
		return [c.get_meta("npc"), ray.get_collision_point()]
	return [c, ray.get_collision_point()]


## The rack a thing belongs to (the rack itself, or a plate standing in it).
func _rack_of(thing) -> Rack:
	if thing is Rack:
		return thing
	if thing is Plate and thing.get_parent() is Rack:
		return thing.get_parent()
	return null


func _is_makeline(thing) -> bool:
	return thing is Node and thing.has_meta("makeline")


func _is_smoke_spot(thing) -> bool:
	return thing is Node and thing.has_meta("smoke")


func _interact() -> void:
	var main := get_parent()
	if main.smoking > 0.0:
		main.stop_smoke()   # E again = stub it out early
		return
	var look := _look()
	var thing = look[0]
	var point: Vector3 = look[1]

	if thing is Npc:
		if thing == main.chef_npc:
			thing.say(Dialogue.pick("chef talk"))
		else:
			thing.say()
		return
	if _is_smoke_spot(thing) and held.is_empty():
		if main.start_smoke():
			Sfx.play("lighter")
		return

	if not held.is_empty():
		var rack := _rack_of(thing)
		var clean_stack := held[0].clean
		if _is_makeline(thing):
			main.deliver(held.duplicate())
			for p in held:
				if is_instance_valid(p) and not p.is_queued_for_deletion():
					_drop_on(p, point + Vector3(0, 0.05, -0.15))
			_release_all()
		elif rack and main.is_clean_rack(rack) and clean_stack:
			if held.size() < max_stack:
				_pick(thing if thing is Plate else rack.plates()[0])   # one more on the stack
			else:
				main.set_hint("Hands full!")
		elif rack and rack == main.rack and not clean_stack:
			if rack.add_plate(held[0], point):
				Sfx.play("rack")
				main.add_stress(main.stress_rack)
				_release_all()
			else:
				main.notice(Dialogue.pick("notice rack full"))
		elif rack and rack == main.rack and clean_stack:
			main.notice(Dialogue.pick("notice clean plates"))
		elif thing and point.y < 0.2:
			# Aimed at the floor: you just let go. Gravity takes it from here.
			for p in held:
				p.state = "loose"
				p.freeze = false
				p.linear_velocity = velocity + Vector3.DOWN * 0.5
			_release_all()
		elif thing:
			for i in held.size():
				_drop_on(held[i], point + Vector3.UP * (0.03 + i * 0.022))
			Sfx.play("plate_down")
			_release_all()
		return

	var aimed_rack := _rack_of(thing)
	if aimed_rack and main.is_clean_rack(aimed_rack):
		var p: Plate = thing if thing is Plate else aimed_rack.plates()[0]
		_pick(p)
	elif aimed_rack:
		main.push_rack(aimed_rack)
	elif thing is Plate and thing.state in ["spot", "loose"]:
		_pick(main.top_plate(thing))   # grabbing a stack takes the top plate


func _pick(p: Plate) -> void:
	var main := get_parent()
	if p.state == "spot":
		main.plate_taken(p)
	if p.get_parent() is Rack:
		var r: Rack = p.get_parent()
		r.remove_plate(p)
		main.check_landing(r)
	p.state = "held"
	p.freeze = true
	held.append(p)
	Sfx.play("pickup")
	# Don't let plates you're carrying shove you around or block your aim
	add_collision_exception_with(p)
	p.add_collision_exception_with(self)
	ray.add_exception(p)


## Whatever you've bought between shifts (see game.gd).
func _apply_upgrades() -> void:
	if Game.has("sprayer"):
		spray_break *= sprayer_power
		spray_cone_deg *= sprayer_wider
	if Game.has("gloves"):
		splash_chance *= gloves_splash
	if Game.has("shoes"):
		walk_speed *= shoes_speed


# ---------------- Stress effects ----------------

var _t := 0.0

func _stress_effects(delta: float) -> void:
	var main := get_parent()
	_t += delta
	# Aim wobble: the view (and so the sprayer and your grab) drifts around a little
	var k: float = main.stress_amount(main.pulse_from)
	var w := deg_to_rad(aim_wobble) * k
	camera.rotation = Vector3(
		w * 0.6 * (sin(_t * 1.7) + 0.5 * sin(_t * 3.9 + 2.0)),
		w * 0.6 * (sin(_t * 1.3 + 1.0) + 0.5 * sin(_t * 3.1)), 0.0)
	# Shaky hands: small chance to drop the top plate
	var shake: float = main.stress_amount(main.shake_from)
	if shake > 0.0 and not held.is_empty() and randf() < drop_chance * shake * shake * delta:
		_drop_top()


## Where the i-th plate in your hands sits. Shaky hands make it tremble, the top of the stack the most.
func _held_transform(i: int) -> Transform3D:
	var main := get_parent()
	var pos := hold_point.global_position + Vector3.UP * i * 0.022
	var basis := Basis(Vector3.UP, rotation.y)
	var shake: float = main.stress_amount(main.shake_from)
	if shake > 0.0:
		var amt := hand_shake * shake * (1.0 + i * 0.25)
		pos += global_basis * Vector3(sin(_t * 47.0 + i) * amt, sin(_t * 59.0 + i * 2.0) * amt * 0.5, 0.0)
		basis = basis.rotated(global_basis.z, sin(_t * 23.0 + i) * amt * 4.0)
	return Transform3D(basis, pos)


## Your hands are shaking too much: the top plate slips off the stack. It falls (and breaks on the floor).
func _drop_top() -> void:
	var p: Plate = held.pop_back()
	if not is_instance_valid(p):
		return
	ray.remove_exception(p)
	p.state = "loose"
	p.freeze = false
	p.linear_velocity = velocity + global_basis * Vector3(randf_range(-0.4, 0.4), 0.2, -0.3)
	p.angular_velocity = Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
	get_parent().notice(Dialogue.pick("notice dropped plate"))


func _drop_on(p: Plate, pos: Vector3) -> void:
	p.global_transform = Transform3D(Basis(Vector3.UP, rotation.y), pos)
	p.state = "loose"
	p.freeze = false
	p.linear_velocity = Vector3.ZERO
	p.angular_velocity = Vector3.ZERO


func _release_all() -> void:
	for p in held:
		if is_instance_valid(p):
			ray.remove_exception(p)
	held.clear()


func _physics_process(delta: float) -> void:
	var main := get_parent()
	var frozen: bool = main.game_over or main.smoking > 0.0 or main.talking
	if not is_on_floor():
		velocity.y -= _gravity * delta
	var input := Vector2.ZERO if frozen else Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	velocity.x = dir.x * walk_speed
	velocity.z = dir.z * walk_speed
	move_and_slide()
	Sfx.loop("footsteps", is_on_floor() and Vector2(velocity.x, velocity.z).length() > 0.5)

	_stress_effects(delta)
	for i in held.size():
		held[i].global_transform = _held_transform(i)

	_cig.visible = main.smoking > 0.0
	_cig_smoke.emitting = _cig.visible
	_rig.visible = not _cig.visible   # put the sprayer down while you smoke
	_spray(delta, frozen)
	_update_hint()


func _spray(delta: float, frozen := false) -> void:
	spraying = not frozen and held.is_empty() and (test_spray or (Input.is_action_pressed("spray") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED))
	particles.emitting = spraying
	_lever.rotation_degrees.x = lerp(_lever.rotation_degrees.x, 14.0 if spraying else 0.0, 0.4)
	Sfx.loop("spray", spraying)
	_vol = lerp(_vol, 0.4 if spraying and not Sfx.has("spray") else 0.0, 0.25)   # built-in hiss if no spray file
	_splash_cooldown -= delta
	if not spraying:
		return

	var origin := camera.global_position
	var fwd := -camera.global_basis.z
	var cone := deg_to_rad(spray_cone_deg)
	var cos_cone := cos(cone)

	for p in get_tree().get_nodes_in_group("plates"):
		var plate := p as Plate
		if plate.state == "held" or plate.state == "washing":
			continue
		var to_plate := plate.global_position - origin
		var dist := to_plate.length()
		if dist > spray_range + plate.radius:
			continue
		# Sauce: rinses if the stream lands anywhere on the plate.
		# Hitting the face of the plate works better than hitting its edge.
		var off_angle := acos(clamp(to_plate.normalized().dot(fwd), -1.0, 1.0))
		if off_angle < cone + atan(plate.radius / dist) * 0.9:
			var normal := plate.global_basis.y
			var facing: float = max(0.35, abs(normal.dot(fwd)))
			plate.rinse(spray_rinse * facing * delta)
			if normal.dot(-fwd) > 0.9 and dist < 1.1 and _splash_cooldown <= 0.0 and randf() < splash_chance:
				_splash_cooldown = 0.4
				get_parent().splash()
		# Food stuck on the plate
		for mi in plate.chunks.duplicate():
			var v: Vector3 = mi.global_position - origin
			if v.length() > spray_range:
				continue
			var aim := v.normalized().dot(fwd)
			if aim > cos_cone:
				var centred: float = inverse_lerp(cos_cone, 1.0, aim)
				plate.blast(mi, spray_break * (0.6 + centred) * delta, fwd)

	# Food already flying: keep pushing it along the stream
	for f in get_tree().get_nodes_in_group("food"):
		var v: Vector3 = f.global_position - origin
		if v.length() < spray_range and v.normalized().dot(fwd) > cos_cone:
			f.sleeping = false
			f.apply_central_force(fwd * spray_push)


func _process(_delta: float) -> void:
	if _playback == null:
		return
	for i in _playback.get_frames_available():
		_noise = _noise * 0.55 + randf_range(-1.0, 1.0) * 0.45
		_playback.push_frame(Vector2.ONE * _noise * _vol)


func _update_hint() -> void:
	var main := get_parent()
	if main.game_over or main.talking:
		main.set_hint("")
		return
	if main.smoking > 0.0:
		main.set_hint("Smoke break... %d  ·  E: stub it out" % ceil(main.smoking))
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not test_spray:
		main.set_hint("Click to play  ·  Esc frees the mouse")
		return
	var thing = _look()[0]
	var rack := _rack_of(thing)
	if thing is Npc:
		main.set_hint("E: talk to " + thing.display_name)
	elif not held.is_empty():
		var clean: bool = held[0].clean
		if _is_makeline(thing):
			main.set_hint("E: put %d plate%s up on the makeline" % [held.size(), "" if held.size() == 1 else "s"])
		elif rack and main.is_clean_rack(rack) and clean:
			main.set_hint("E: grab another (%d/%d)" % [held.size(), max_stack])
		elif rack and rack == main.rack and not clean:
			main.set_hint("E: put it in the rack")
		elif clean:
			main.set_hint("Take the clean plates to the MAKELINE (%d in hand)" % held.size())
		elif _look()[1].y < 0.2 and thing:
			main.set_hint("E: drop it on the floor (it WILL break)")
		else:
			main.set_hint("E: put it down  ·  aim at the rack in the sink")
	elif _is_smoke_spot(thing):
		if main.stress < main.smoke_min_stress:
			main.set_hint("Smoke break: not yet (stress %d%%, Chef says no under %d%%)" % [main.stress, main.smoke_min_stress])
		else:
			main.set_hint("E: smoke break (stress %d%%)" % main.stress)
	elif rack and main.is_clean_rack(rack):
		main.set_hint("E: grab clean plates (%d in the rack)" % rack.plates().size())
	elif rack and rack == main.rack:
		var n: int = rack.plates().size()
		if n == 0:
			main.set_hint("Empty rack. Load dirty plates into it.")
		else:
			main.set_hint("Hold click: spray  ·  E: push rack into the machine (%d plates, %d still dirty)" % [n, rack.dirty_count()])
	elif thing is Plate and thing.state in ["spot", "loose"]:
		main.set_hint("E: pick up  ·  " + main.top_plate(thing).meal_name)
	else:
		main.set_hint("")
