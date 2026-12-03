class_name ShopFronts
extends RefCounted
## Frentes de la ferretería y del local en venta (Fase 12, G6; n.º 12 de la lista de G0: entre casas con
## balcones eran cajas). Solo dibujo, en una malla por frente: los choques y los letreros no cambian.
## - Ferretería: zócalo, cornisa, cortina metálica a medio subir, toldo inclinado a rayas y productos en la vitrina.
## - Local en venta: zócalo y cornisa, cortina metálica cerrada en la puerta, manchas y grietas en el revoque.

const ZINC := Color(0.549, 0.5804, 0.6118)


static func decorate(site: Node3D) -> void:
	var shop := site.get_node_or_null("ToolShop") as Node3D
	if shop and shop.get_node_or_null("Front") is GreyboxBlock:
		_tool_shop(shop)
	var local := site.get_node_or_null("LocalForSale") as Node3D
	if local and local.get_node_or_null("Facade") is GreyboxBlock:
		_for_sale(local)


static func _tool_shop(shop: Node3D) -> void:
	var front := shop.get_node("Front") as GreyboxBlock
	var size := front.size
	var face := front.position.z + size.z * 0.5
	var mb := MeshBuilder.new()
	var base := front.color
	# Zócalo y cornisa.
	mb.add_box(Vector3(size.x + 0.04, 0.32, 0.06), Vector3(0, 0.16, face + 0.02), base.darkened(0.35))
	mb.add_box(Vector3(size.x + 0.12, 0.12, 0.14), Vector3(0, size.y - 0.06, face + 0.05), Palette.color("cal_blanca"))
	# Cortina metálica a medio subir, encima de la vitrina (con sus costillas).
	var window := shop.get_node_or_null("Window") as GreyboxBlock
	# Los bloques se apoyan en su posición (la base).
	var top := window.position.y + window.size.y if window else 1.9
	mb.add_box(Vector3(size.x * 0.86, 0.36, 0.05), Vector3(0, top + 0.2, face + 0.03), ZINC)
	for k in 5:
		mb.add_box(Vector3(size.x * 0.86, 0.015, 0.06), Vector3(0, top + 0.06 + k * 0.07, face + 0.035), ZINC.darkened(0.2))
	# Productos detrás del vidrio: tarros de pintura y herramientas colgadas.
	if window:
		var colors: Array[Color] = [Palette.color("coral"), Palette.color("azul_anil"), Palette.color("ocre"),
			Palette.color("verde_colonial"), Palette.color("teja")]
		var wy := window.position.y
		for i in 5:
			var x := -window.size.x * 0.4 + i * window.size.x * 0.2
			mb.add_cylinder(0.08, 0.16, Vector3(x, wy + 0.1, face - 0.06), colors[i])
			mb.add_box(Vector3(0.03, 0.22, 0.02), Vector3(x + 0.08, wy + 0.55, face - 0.06), ZINC.darkened(0.3))
	# Toldo inclinado a rayas (el de antes era una tabla plana): se esconde la tabla y se dibuja la lona.
	var awning := shop.get_node_or_null("Awning") as GreyboxBlock
	if awning:
		awning.visible = false
		var a_size := awning.size
		var stripes := 8
		for k in stripes:
			var w := a_size.x / stripes
			var color := awning.color if k % 2 == 0 else Palette.color("cal_blanca")
			mb.add_box(Vector3(w, 0.03, a_size.z), Vector3(-a_size.x * 0.5 + w * (k + 0.5), awning.position.y + a_size.y * 0.5,
				awning.position.z), color, Vector3(0.28, 0, 0))
		# Faldón del borde.
		for k in stripes:
			var w := a_size.x / stripes
			var color := awning.color if k % 2 == 0 else Palette.color("cal_blanca")
			mb.add_box(Vector3(w, 0.18, 0.02), Vector3(-a_size.x * 0.5 + w * (k + 0.5), awning.position.y - 0.24,
				awning.position.z + a_size.z * 0.48), color)
	var mi := mb.commit_to(shop, "ShopFront")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


static func _for_sale(local: Node3D) -> void:
	var facade := local.get_node("Facade") as GreyboxBlock
	var size := facade.size
	var face := facade.position.z + size.z * 0.5
	var mb := MeshBuilder.new()
	var base := facade.color
	mb.add_box(Vector3(size.x + 0.04, 0.35, 0.06), Vector3(0, 0.175, face + 0.02), base.darkened(0.3))
	mb.add_box(Vector3(size.x + 0.14, 0.14, 0.16), Vector3(0, size.y - 0.07, face + 0.06), base.lightened(0.12))
	# La puerta oscura pasa a ser una cortina metálica cerrada, oxidada abajo.
	var door := local.get_node_or_null("DoorDark") as GreyboxBlock
	if door:
		var d := door.size
		mb.add_box(Vector3(d.x + 0.1, d.y, 0.03), Vector3(door.position.x, d.y * 0.5, face + 0.035), ZINC.darkened(0.15))
		for k in int(d.y / 0.09):
			mb.add_box(Vector3(d.x + 0.1, 0.012, 0.04), Vector3(door.position.x, 0.06 + k * 0.09, face + 0.04),
				ZINC.darkened(0.32))
		mb.add_box(Vector3(d.x + 0.1, 0.4, 0.035), Vector3(door.position.x, 0.2, face + 0.038), Palette.color("teja").darkened(0.25))
		mb.add_box(Vector3(d.x + 0.2, 0.16, 0.1), Vector3(door.position.x, d.y + 0.08, face + 0.06), ZINC.darkened(0.35))
	# Revoque gastado: manchas de humedad y grietas.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in 9:
		var at := Vector3(rng.randf_range(-size.x * 0.45, size.x * 0.45), rng.randf_range(0.5, size.y - 0.4), face + 0.004)
		mb.add_box(Vector3(rng.randf_range(0.25, 0.7), rng.randf_range(0.15, 0.45), 0.004), at, base.darkened(rng.randf_range(0.1, 0.2)))
	for i in 4:
		var at := Vector3(rng.randf_range(-size.x * 0.45, size.x * 0.45), rng.randf_range(0.8, size.y - 0.5), face + 0.006)
		mb.add_box(Vector3(0.018, rng.randf_range(0.3, 0.7), 0.004), at, base.darkened(0.45), Vector3(0, 0, rng.randf_range(-0.5, 0.5)))
	var mi := mb.commit_to(local, "ShopFront")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
