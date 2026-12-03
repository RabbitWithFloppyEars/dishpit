class_name Plate
extends RigidBody3D
## A dirty dish. Two types so far, both straight from the real dish pit:
##   dinner - big white plate, leftovers from a meal
##   bread  - small green scalloped plate, crumbs and a stubborn butter pat
##   bowl   - blue soup bowl (day 3+), deeper, soup and noodle leftovers
## Food on the plate is attached as meshes; spraying wears each piece down
## until it breaks loose and becomes a flying Food body. Sauce (grime) rinses off.

signal became_clean(plate: Plate)

const TYPES := {
	"dinner": {"radius": 0.13, "clean": Color(0.97, 0.97, 0.95), "sides": 40},
	"bread":  {"radius": 0.085, "clean": Color(0.6, 0.74, 0.46), "sides": 14},
	"pan":    {"radius": 0.12, "clean": Color(0.32, 0.32, 0.34), "sides": 28},
	"bowl":   {"radius": 0.085, "clean": Color(0.55, 0.72, 0.88), "sides": 24, "height": 0.055, "bottom": 0.55},
}
const DIRTY_TINT := Color(0.55, 0.42, 0.3)
const THICK := 0.02

const BOWL_MEALS := [
	["Ramen dregs", ["noodle", "noodle", "egg", "lettuce"]],
	["Chili, mostly crust now", ["crust", "crust", "rice", "pea"]],
	["Soup of the day (night)", ["noodle", "pea", "lettuce", "rice"]],
]

const DINNER_MEALS := [
	["Spaghetti carnage", ["noodle", "noodle", "noodle", "pea"]],
	["Peas. So many peas.", ["pea", "pea", "pea", "rice"]],
	["Burger & fry graveyard", ["fry", "fry", "lettuce", "crust"]],
	["Wing bones", ["bone", "bone", "bone", "pea"]],
	["Fried rice explosion", ["rice", "rice", "pea", "egg"]],
	["Brunch crime scene", ["egg", "crust", "lettuce", "fry"]],
]

var type := "dinner"
var radius := 0.13
var meal_name := ""
var grime := 1.0
var clean := false
## where the plate is: "spot" (dirty pile), "held", "racked", "loose" (lying somewhere), "washing"
var state := "loose"
var spot_index := -1
var chunks: Array[MeshInstance3D] = []
var mat: StandardMaterial3D
var _label: Label3D


func setup(t: String) -> void:
	type = t
	radius = TYPES[t].radius
	add_to_group("plates")
	mass = 0.45
	continuous_cd = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, -0.03, 0)  # low centre of mass so it doesn't flip
	angular_damp = 3.0
	var pm := PhysicsMaterial.new()
	pm.friction = 0.9
	pm.bounce = 0.0
	physics_material_override = pm

	mat = StandardMaterial3D.new()
	mat.roughness = 0.22
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius * TYPES[t].get("bottom", 0.72)
	mesh.height = height()
	mesh.radial_segments = TYPES[t].sides
	mesh.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	add_child(mi)
	if t == "pan":
		mat.metallic = 0.6
		var handle := BoxMesh.new()
		handle.size = Vector3(0.03, 0.014, 0.17)
		handle.material = mat
		var hm := MeshInstance3D.new()
		hm.mesh = handle
		hm.position = Vector3(0, 0.004, -(radius + 0.08))   # handle sticks up out of the rack
		add_child(hm)

	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height()
	cs.shape = shape
	add_child(cs)

	_label = Label3D.new()
	_label.text = "CLEAN!"
	_label.font_size = 40
	_label.pixel_size = 0.0022
	_label.outline_size = 10
	_label.modulate = Color(0.35, 0.85, 1.0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.visible = false
	add_child(_label)

	if t == "pan":
		meal_name = ["Burnt sauté pan", "Joel's egg pan", "Pan of shame"].pick_random()
		for i in randi_range(5, 9):
			_add_chunk(["crust", "crust", "egg", "rice"].pick_random(), 0.6)
	elif t == "bread":
		meal_name = "Bread plate"
		if randf() < 0.85:
			_add_chunk("butter", 0.35)
			meal_name = "Bread plate (with butter, obviously)"
		if randf() < 0.3:
			_add_chunk("butter", 0.35)
		for i in randi_range(3, 8):
			_add_chunk("crumb", 0.7)
	elif t == "bowl":
		var meal: Array = BOWL_MEALS.pick_random()
		meal_name = meal[0]
		for i in randi_range(4, 7):
			_add_chunk(meal[1].pick_random(), 0.55)
	else:
		var meal: Array = DINNER_MEALS.pick_random()
		meal_name = meal[0]
		for i in randi_range(6, 11):
			_add_chunk(meal[1].pick_random(), 0.62)
	_update_colour()


## How tall this dish is (bowls are deeper than plates).
func height() -> float:
	return TYPES[type].get("height", THICK)


func _add_chunk(k: String, spread: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = Food.make_mesh(k)
	var a := randf() * TAU
	var r := sqrt(randf()) * radius * spread
	mi.position = Vector3(cos(a) * r, height() * 0.5 + Food.half_height(k), sin(a) * r)
	mi.rotation.y = randf() * TAU
	mi.set_meta("kind", k)
	mi.set_meta("hp", Food.KINDS[k][2] * randf_range(0.8, 1.2))
	add_child(mi)
	chunks.append(mi)


## Spray hitting one piece of food. When it breaks loose it flies off along the spray.
func blast(mi: MeshInstance3D, amount: float, push: Vector3) -> void:
	var hp: float = mi.get_meta("hp") - amount
	mi.set_meta("hp", hp)
	if hp > 0.0:
		mi.rotation.y += randf_range(-0.06, 0.06)  # wiggle so you can see it working
		return
	chunks.erase(mi)
	var f := Food.new()
	f.setup(mi.get_meta("kind"))
	get_tree().get_first_node_in_group("world").add_child(f)
	f.global_transform = mi.global_transform
	f.linear_velocity = push * randf_range(1.2, 2.2) + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
	f.angular_velocity = Vector3(randf_range(-8, 8), randf_range(-8, 8), randf_range(-8, 8))
	mi.queue_free()
	_check_clean()


func rinse(amount: float) -> void:
	if grime <= 0.0:
		return
	grime = max(0.0, grime - amount)
	_update_colour()
	_check_clean()


func _check_clean() -> void:
	if clean or grime > 0.0 or chunks.size() > 0:
		return
	clean = true
	_update_colour()
	_label.position = Vector3(0, 0.05, 0)
	_label.visible = true
	_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(_label, "position:y", 0.2, 0.9)
	tw.parallel().tween_property(_label, "modulate:a", 0.0, 0.9).set_delay(0.4)
	tw.tween_callback(_label.hide)
	became_clean.emit(self)


## How dirty it is, 0..1, for the HUD.
func dirt_left() -> float:
	var food := 0.0
	for c in chunks:
		food += 0.15
	return clamp(grime * 0.5 + food, 0.0, 1.0)


func _update_colour() -> void:
	var tint := DIRTY_TINT.darkened(0.5) if type == "pan" else DIRTY_TINT
	mat.albedo_color = TYPES[type].clean.lerp(tint, grime * 0.5)
