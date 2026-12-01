class_name ShopPhone
extends StaticBody3D
## Teléfono de la pescadería: se llama al mayorista y el pedido llega a las neveras y vitrinas.


static func create() -> ShopPhone:
	var phone := ShopPhone.new()
	phone.name = "Phone"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.35, 0.45, 0.12)
	shape.shape = box
	phone.add_child(shape)
	var mesh := MeshInstance3D.new()
	var phone_mesh := BoxMesh.new()
	phone_mesh.size = Vector3(0.25, 0.35, 0.08)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.2, 0.2)
	phone_mesh.material = mat
	mesh.mesh = phone_mesh
	phone.add_child(mesh)
	var label := Label3D.new()
	label.text = "SHOP_PHONE_LABEL"
	label.position = Vector3(0, 0.35, 0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.003
	label.font_size = 36
	label.outline_size = 10
	phone.add_child(label)
	label.add_to_group(NpcVisuals.BUBBLE_GROUP)  # se oculta en el modo foto
	return phone


func get_interaction_text() -> String:
	return "%s\n%s" % [tr("PROMPT_PHONE"), tr("PROMPT_PHONE_PRICES")]


func interact(_player: Node) -> void:
	get_tree().call_group("menu_host", "open_menu", "wholesale")


## Clic derecho: cambiar los precios de venta (como la pizarra de la calle).
func secondary_interact(_player: Node) -> void:
	get_tree().call_group("menu_host", "open_menu", "prices")
