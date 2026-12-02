class_name Food
extends RigidBody3D
## Food that has been blasted off a plate and is now flying / falling.
## While food is still on a plate it's just a mesh attached to the plate (see plate.gd).

# kind -> [size (Vector3; y == 0 means a ball of radius x), colour, toughness (seconds of direct spray)]
const KINDS := {
	"pea":     [Vector3(0.012, 0, 0), Color(0.37, 0.68, 0.23), 0.12],
	"crumb":   [Vector3(0.014, 0.008, 0.01), Color(0.78, 0.6, 0.36), 0.08],
	"rice":    [Vector3(0.02, 0.01, 0.01), Color(0.97, 0.96, 0.9), 0.35],
	"noodle":  [Vector3(0.08, 0.01, 0.01), Color(0.94, 0.82, 0.48), 0.3],
	"fry":     [Vector3(0.06, 0.014, 0.014), Color(0.91, 0.71, 0.28), 0.15],
	"bone":    [Vector3(0.055, 0.014, 0.014), Color(0.94, 0.9, 0.82), 0.12],
	"lettuce": [Vector3(0.05, 0.008, 0.04), Color(0.56, 0.82, 0.42), 0.25],
	"crust":   [Vector3(0.05, 0.01, 0.04), Color(0.55, 0.33, 0.14), 1.1],
	"egg":     [Vector3(0.026, 0, 0), Color(1.0, 0.82, 0.24), 1.2],
	"butter":  [Vector3(0.034, 0.012, 0.026), Color(1.0, 0.93, 0.6), 1.8],
}

var kind := "pea"
var floor_time := 0.0
var gone := false


static func make_mesh(k: String) -> Mesh:
	var d: Array = KINDS[k]
	var size: Vector3 = d[0]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = d[1]
	mat.roughness = 0.35 if k == "butter" else 0.55
	var m: PrimitiveMesh
	if size.y == 0.0:
		var s := SphereMesh.new()
		s.radius = size.x
		s.height = size.x * (0.7 if k == "egg" else 2.0)
		s.radial_segments = 12
		s.rings = 6
		m = s
	else:
		var b := BoxMesh.new()
		b.size = size
		m = b
	m.material = mat
	return m


## Half the height of the food, so it can sit on top of a plate.
static func half_height(k: String) -> float:
	var size: Vector3 = KINDS[k][0]
	if size.y == 0.0:
		return size.x * (0.35 if k == "egg" else 1.0)
	return size.y * 0.5


static func make_shape(k: String) -> Shape3D:
	var size: Vector3 = KINDS[k][0]
	if size.y == 0.0:
		var s := SphereShape3D.new()
		s.radius = size.x * (0.6 if k == "egg" else 1.0)
		return s
	var b := BoxShape3D.new()
	b.size = size
	return b


func setup(k: String) -> void:
	kind = k
	add_to_group("food")
	var mi := MeshInstance3D.new()
	mi.mesh = make_mesh(k)
	add_child(mi)
	var cs := CollisionShape3D.new()
	cs.shape = make_shape(k)
	add_child(cs)
	mass = 0.012
	linear_damp = 0.4
	angular_damp = 1.0
	continuous_cd = true
	var pm := PhysicsMaterial.new()
	pm.friction = 0.6
	pm.bounce = 0.2
	physics_material_override = pm


## Shrink away and delete (down the drain, or swept off the floor).
func vanish() -> void:
	if gone:
		return
	gone = true
	remove_from_group("food")
	collision_layer = 0
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3.ONE * 0.01, 0.3)
	tw.tween_callback(queue_free)
