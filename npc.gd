class_name Npc
extends Node3D
## A coworker. Walks along a list of points, can carry plates or pans,
## smokes, and says things in a speech bubble. Simple blocky look for now.

signal arrived

const WALK_SPEED := 1.5

var display_name := ""
var line := ""
var voice := ""          # sound name for their catchphrase, e.g. "sarah_omg"
var carrying := 0
var _path: Array = []
var _bob_t := 0.0
var _body: Node3D
var _bubble: Label3D
var _bubble_t := 0.0
var _stack: Node3D
var _cig: Node3D
var _cig_smoke: CPUParticles3D


## look keys (all optional except shirt, pants, skin):
##   sleeves "short" | hair + hair_style "ponytail"/"short" | flatbill | toque
##   mustache | goatee | tattoos (true) | apron + apron_style "waist"/"bib" | scale
func setup(n: String, role: String, says: String, look: Dictionary) -> void:
	display_name = n
	line = says
	_body = Node3D.new()
	_body.scale = Vector3.ONE * look.get("scale", 1.0)
	add_child(_body)
	_part(_capsule(0.13, 0.85), look.pants, Vector3(-0.09, 0.42, 0))
	_part(_capsule(0.13, 0.85), look.pants, Vector3(0.09, 0.42, 0))
	_part(_capsule(0.22, 0.7), look.shirt, Vector3(0, 1.12, 0))

	if look.get("apron"):
		var apron := BoxMesh.new()
		if look.get("apron_style", "waist") == "bib":
			apron.size = Vector3(0.38, 0.95, 0.03)
			_part(apron, look.apron, Vector3(0, 0.98, -0.225))
		else:
			apron.size = Vector3(0.4, 0.34, 0.03)
			_part(apron, look.apron, Vector3(0, 0.72, -0.215))
			var pocket := BoxMesh.new()
			pocket.size = Vector3(0.3, 0.1, 0.01)
			_part(pocket, look.apron.lightened(0.15), Vector3(0, 0.7, -0.235))

	for s in [-1, 1]:
		if look.get("sleeves") == "short":
			_part(_capsule(0.07, 0.24), look.shirt, Vector3(s * 0.26, 1.34, -0.02), Vector3(-10, 0, s * 8))
			var arm := _part(_capsule(0.055, 0.5), look.skin, Vector3(s * 0.27, 1.1, -0.06), Vector3(-20, 0, s * 8))
			if look.get("tattoos"):
				_tattoo(arm)
		else:
			_part(_capsule(0.06, 0.55), look.shirt, Vector3(s * 0.26, 1.15, -0.05), Vector3(-20, 0, s * 8))

	var head := SphereMesh.new()
	head.radius = 0.13
	head.height = 0.28
	_part(head, look.skin, Vector3(0, 1.62, 0))
	var neck := _part(_capsule(0.06, 0.16), look.skin, Vector3(0, 1.48, 0))
	if look.get("tattoos"):
		_tattoo(neck, 6)
	var eye := SphereMesh.new()
	eye.radius = 0.018
	eye.height = 0.036
	for s in [-1, 1]:
		_part(eye, Color(0.05, 0.05, 0.05), Vector3(s * 0.045, 1.65, -0.118))

	if look.get("hair"):
		if look.get("hair_style", "ponytail") == "short":
			var hair := SphereMesh.new()
			hair.radius = 0.136
			hair.height = 0.22
			_part(hair, look.hair, Vector3(0, 1.66, 0.025))
			var burn := BoxMesh.new()
			burn.size = Vector3(0.02, 0.07, 0.04)
			for s in [-1, 1]:
				_part(burn, look.hair, Vector3(s * 0.125, 1.6, -0.02))
		else:
			var hair := SphereMesh.new()
			hair.radius = 0.135
			hair.height = 0.2
			_part(hair, look.hair, Vector3(0, 1.7, 0.02))
			var tail := SphereMesh.new()
			tail.radius = 0.06
			tail.height = 0.2
			_part(tail, look.hair, Vector3(0, 1.6, 0.15), Vector3(30, 0, 0))
	if look.get("mustache"):
		var stache := BoxMesh.new()
		stache.size = Vector3(0.1, 0.022, 0.025)
		_part(stache, look.mustache, Vector3(0, 1.585, -0.122))
	if look.get("goatee"):
		var goatee := BoxMesh.new()
		goatee.size = Vector3(0.06, 0.06, 0.03)
		_part(goatee, look.goatee, Vector3(0, 1.52, -0.11))
	if look.get("flatbill"):
		var crown := SphereMesh.new()
		crown.radius = 0.14
		crown.height = 0.17
		_part(crown, look.flatbill, Vector3(0, 1.72, 0))
		var bill := BoxMesh.new()
		bill.size = Vector3(0.22, 0.012, 0.15)
		_part(bill, look.flatbill, Vector3(0, 1.73, -0.19))   # dead flat, sticker still on
		var sticker := BoxMesh.new()
		sticker.size = Vector3(0.04, 0.002, 0.04)
		_part(sticker, Color(0.85, 0.75, 0.2), Vector3(0.05, 1.737, -0.2))
	if look.get("toque"):
		var band := CylinderMesh.new()
		band.top_radius = 0.13
		band.bottom_radius = 0.13
		band.height = 0.1
		_part(band, look.toque, Vector3(0, 1.74, 0))
		var puff := CylinderMesh.new()
		puff.top_radius = 0.17
		puff.bottom_radius = 0.12
		puff.height = 0.22
		_part(puff, look.toque, Vector3(0, 1.9, 0))

	_stack = Node3D.new()
	_stack.position = Vector3(0, 1.0, -0.35)
	add_child(_stack)

	# Cigarette (in the mouth) for smoke breaks
	_cig = Node3D.new()
	_cig.position = Vector3(0.03, 1.57, -0.15)
	_cig.rotation_degrees = Vector3(0, 20, -10)
	add_child(_cig)
	var stick := CylinderMesh.new()
	stick.top_radius = 0.006
	stick.bottom_radius = 0.006
	stick.height = 0.08
	var stick_mi := _part(stick, Color(0.95, 0.95, 0.92), Vector3(0, 0, -0.04), Vector3(90, 0, 0), _cig)
	stick_mi.name = "Stick"
	var ember := SphereMesh.new()
	ember.radius = 0.007
	ember.height = 0.014
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1, 0.4, 0.1)
	glow.emission_enabled = true
	glow.emission = Color(1, 0.35, 0.05)
	glow.emission_energy_multiplier = 3.0
	ember.material = glow
	var ember_mi := MeshInstance3D.new()
	ember_mi.mesh = ember
	ember_mi.position = Vector3(0, 0, -0.08)
	_cig.add_child(ember_mi)
	_cig_smoke = _smoke_particles()
	_cig_smoke.position = Vector3(0, 0, -0.08)
	_cig.add_child(_cig_smoke)
	_cig.visible = false

	var tag := Label3D.new()
	tag.text = "%s\n%s" % [n, role]
	tag.font_size = 28
	tag.pixel_size = 0.0025
	tag.outline_size = 6
	tag.modulate = Color(0.85, 0.85, 0.85)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.position.y = 2.02 * look.get("scale", 1.0) + (0.15 if look.get("toque") else 0.0)
	add_child(tag)

	_bubble = Label3D.new()
	_bubble.pixel_size = 0.004
	_bubble.outline_size = 14
	_bubble.modulate = Color(1, 1, 1)
	_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_bubble.no_depth_test = true
	_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble.width = 700
	_bubble.position.y = tag.position.y + 0.3
	_bubble.visible = false
	add_child(_bubble)

	# Something for the crosshair to hit (layer 3, so nobody bumps into it)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	body.collision_mask = 0
	body.set_meta("npc", self)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.8
	cs.shape = cap
	cs.position.y = 0.9
	body.add_child(cs)
	add_child(body)


func _capsule(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	return c


func _part(mesh: PrimitiveMesh, colour: Color, pos: Vector3, rot := Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = colour
	m.roughness = 0.7
	mesh.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot
	(parent if parent else _body).add_child(mi)
	return mi


## Ink: dark patches scattered over a limb.
func _tattoo(limb: MeshInstance3D, count := 14) -> void:
	var inks := [Color(0.05, 0.18, 0.22), Color(0.04, 0.05, 0.1), Color(0.55, 0.06, 0.06), Color(0.06, 0.28, 0.1), Color(0.35, 0.2, 0.5)]
	var r: float = limb.mesh.radius
	var h: float = limb.mesh.height
	for i in count:
		var a := randf() * TAU
		var y := randf_range(-h * 0.35, h * 0.35)
		var patch := SphereMesh.new()
		patch.radius = randf_range(0.02, 0.032)
		patch.height = patch.radius * 2.0
		patch.radial_segments = 8
		patch.rings = 4
		_part(patch, inks.pick_random(), Vector3(cos(a) * r * 0.78, y, sin(a) * r * 0.78), Vector3.ZERO, limb)


func _smoke_particles() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 24
	p.lifetime = 2.2
	p.local_coords = false
	p.direction = Vector3.UP
	p.spread = 15.0
	p.initial_velocity_min = 0.05
	p.initial_velocity_max = 0.15
	p.gravity = Vector3(0.02, 0.12, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 2.0
	var puff := SphereMesh.new()
	puff.radius = 0.015
	puff.height = 0.03
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.85, 0.85, 0.85, 0.25)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material = sm
	p.mesh = puff
	p.emitting = false
	return p


## Walk through these points in order, then emit `arrived`.
func walk(points: Array) -> void:
	_path = points.duplicate()


func is_walking() -> bool:
	return not _path.is_empty()


func face(dir: Vector3) -> void:
	rotation.y = atan2(-dir.x, -dir.z)


func say(text := "", seconds := 2.5) -> void:
	if text == "" and voice != "":
		Sfx.play(voice, global_position + Vector3.UP * 1.6)
	_bubble.text = text if text != "" else line
	_bubble.font_size = 64 if _bubble.text.length() <= 14 else 40
	_bubble.visible = true
	_bubble_t = seconds


func smoke(on: bool) -> void:
	_cig.visible = on
	_cig_smoke.emitting = on


## Show a stack of plates or pans in their hands. kind: "dinner", "bread" or "pan".
func carry(n: int, kind := "dinner") -> void:
	carrying = n
	for c in _stack.get_children():
		c.queue_free()
	for i in n:
		var m := CylinderMesh.new()
		m.top_radius = {"dinner": 0.13, "bread": 0.085, "pan": 0.12, "bowl": 0.085}[kind]
		m.bottom_radius = m.top_radius * 0.75
		m.height = 0.02 if kind != "pan" else 0.04
		var mat := StandardMaterial3D.new()
		if kind == "pan":
			mat.albedo_color = Color(0.22, 0.22, 0.24)
			mat.metallic = 0.6
		else:
			mat.albedo_color = Color(0.75, 0.62, 0.48) if i % 2 == 0 else Color(0.85, 0.8, 0.7)
		m.material = mat
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.position.y = i * 0.026
		_stack.add_child(mi)
		if kind == "pan":
			var h := BoxMesh.new()
			h.size = Vector3(0.03, 0.015, 0.18)
			h.material = mat
			var hm := MeshInstance3D.new()
			hm.mesh = h
			hm.position = Vector3(0, i * 0.026 + 0.01, 0.2)
			_stack.add_child(hm)


func _process(delta: float) -> void:
	if _bubble_t > 0.0:
		_bubble_t -= delta
		if _bubble_t <= 0.0:
			_bubble.visible = false
	if _path.is_empty():
		_body.position.y = lerp(_body.position.y, 0.0, 0.2)
		return
	var target: Vector3 = _path[0]
	var to := target - global_position
	to.y = 0
	if to.length() < 0.05:
		_path.pop_front()
		if _path.is_empty():
			arrived.emit()
		return
	var step: float = min(to.length(), WALK_SPEED * delta)
	global_position += to.normalized() * step
	var want := atan2(-to.x, -to.z)
	rotation.y = lerp_angle(rotation.y, want, 0.2)
	_bob_t += delta * 9.0
	_body.position.y = abs(sin(_bob_t)) * 0.04
