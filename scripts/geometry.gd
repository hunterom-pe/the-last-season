extends RefCounted


static func material(color: Color) -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = color
	surface.roughness = 0.94
	return surface


static func mesh(parent: Node3D, shape: Mesh, at: Vector3, surface: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = shape
	instance.material_override = surface
	instance.position = at
	parent.add_child(instance)
	return instance


static func box(
	parent: Node3D, size: Vector3, at: Vector3, surface: Material, solid := false
) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size
	var instance := mesh(parent, shape, at, surface)
	if solid:
		var collider := BoxShape3D.new()
		collider.size = size
		body(instance, collider)
	return instance


static func cylinder(
	parent: Node3D, lower: float, upper: float, height: float, at: Vector3, surface: Material
) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.bottom_radius = lower
	shape.top_radius = upper
	shape.height = height
	shape.radial_segments = 8
	shape.rings = 0
	return mesh(parent, shape, at, surface)


static func body(parent: Node3D, shape: Shape3D) -> StaticBody3D:
	var solid := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = shape
	solid.add_child(collider)
	parent.add_child(solid)
	return solid
