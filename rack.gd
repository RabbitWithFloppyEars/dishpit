class_name Rack
extends Node3D
## A peg rack. Plates stand up in two rows, facing you, like in the real dish pit.
## The rack's origin is the bottom-centre of the rack.

const SIZE := 0.5                 # 50 x 50 cm, standard dish rack
const COLS := [-0.125, 0.125]     # left and right row
const SLOTS_PER_COL := 6
const SLOT_GAP := 0.07
const LEAN := 0.12                # plates lean back a little

var slots := {}                   # Vector2i(col, slot) -> Plate


func _ready() -> void:
	add_to_group("racks")
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.11, 0.11, 0.12)
	dark.roughness = 0.6

	# Base grid
	for i in 7:
		var off := -SIZE / 2 + i * SIZE / 6
		_box(Vector3(SIZE, 0.012, 0.012), Vector3(0, 0.006, off), dark)
		_box(Vector3(0.012, 0.012, SIZE), Vector3(off, 0.006, 0), dark)
	# Rim
	for s in [-1, 1]:
		_box(Vector3(SIZE, 0.09, 0.015), Vector3(0, 0.045, s * SIZE / 2), dark)
		_box(Vector3(0.015, 0.09, SIZE), Vector3(s * SIZE / 2, 0.045, 0), dark)
	# Pegs between the slots
	for cx in COLS:
		for i in SLOTS_PER_COL + 1:
			var z := _slot_z(i) - SLOT_GAP / 2
			for px in [-0.07, 0.0, 0.07]:
				_box(Vector3(0.008, 0.06, 0.008), Vector3(cx + px, 0.042, z), dark)

	# Invisible box the crosshair can hit (layer 2, so food and plates ignore it)
	var body := StaticBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	body.set_meta("rack", self)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(SIZE, 0.12, SIZE)
	cs.shape = shape
	cs.position.y = 0.06
	body.add_child(cs)
	add_child(body)


func _box(size: Vector3, pos: Vector3, m: Material) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	b.material = m
	mi.mesh = b
	mi.position = pos
	add_child(mi)


func _slot_z(i: int) -> float:
	return -SIZE / 2 + 0.06 + i * SLOT_GAP


## Put a plate in the free slot nearest to where you aimed. Returns false if full.
func add_plate(plate: Plate, aim_point: Vector3) -> bool:
	var local := to_local(aim_point)
	var best := Vector2i(-1, -1)
	var best_d := INF
	for c in COLS.size():
		for i in SLOTS_PER_COL:
			var key := Vector2i(c, i)
			if slots.has(key):
				continue
			var d := Vector2(COLS[c] - local.x, _slot_z(i) - local.z).length()
			if d < best_d:
				best_d = d
				best = key
	if best.x < 0:
		return false
	slots[best] = plate
	plate.state = "racked"
	plate.freeze = true
	plate.linear_velocity = Vector3.ZERO
	plate.reparent(self)
	var stand := Basis(Vector3.RIGHT, PI / 2 - LEAN)
	var pos := Vector3(COLS[best.x], 0.014 + plate.radius * cos(LEAN), _slot_z(best.y))
	var tw := create_tween()
	tw.tween_property(plate, "transform", Transform3D(stand, pos), 0.15)
	return true


func remove_plate(plate: Plate) -> void:
	for k in slots.keys():
		if slots[k] == plate:
			slots.erase(k)
	plate.reparent(get_tree().get_first_node_in_group("world"))


func plates() -> Array:
	return slots.values()


func dirty_count() -> int:
	var n := 0
	for p in slots.values():
		if not p.clean:
			n += 1
	return n


func capacity() -> int:
	return COLS.size() * SLOTS_PER_COL
