extends Node3D

## 为场景中的所有 MeshInstance3D 自动生成碰撞体（三角形网格碰撞）

func _ready() -> void:
	generate_collision_recursive(self)

func generate_collision_recursive(node: Node) -> void:
	for child in node.get_children():
		if child is MeshInstance3D and child.mesh:
			_create_collision_for_mesh(child)
		generate_collision_recursive(child)

func _create_collision_for_mesh(mesh_instance: MeshInstance3D) -> void:
	# 检查是否已经有碰撞体
	for child in mesh_instance.get_children():
		if child is StaticBody3D:
			return

	var static_body := StaticBody3D.new()
	static_body.name = "CollisionBody"
	mesh_instance.add_child(static_body)
	static_body.owner = get_tree().edited_scene_root if is_instance_valid(get_tree().edited_scene_root) else null

	var collision_shape := CollisionShape3D.new()
	collision_shape.name = "CollisionShape"
	collision_shape.shape = mesh_instance.mesh.create_trimesh_shape()
	static_body.add_child(collision_shape)
	collision_shape.owner = get_tree().edited_scene_root if is_instance_valid(get_tree().edited_scene_root) else null

	# 让碰撞体跟随网格的变换
	static_body.transform = Transform3D.IDENTITY
	collision_shape.transform = Transform3D.IDENTITY
