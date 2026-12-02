extends Node
## Herramienta: dibuja el logo del juego (ui/game_logo.gd) en una imagen PNG con fondo
## transparente, para las cápsulas de Steam (tools/marketing/capsulas.py).
## Uso (con pantalla o Xvfb): godot --path . res://tools/marketing/render_logo.tscn -- <archivo.png> [escala]

const BASE := Vector2i(600, 160)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://logo.png"
	var scale := float(args[1]) if args.size() > 1 else 3.0
	var vp := SubViewport.new()
	vp.transparent_bg = true
	vp.size = Vector2i(Vector2(BASE) * scale)
	# La interfaz se dibuja a su tamaño de siempre y se agranda con la letra nítida.
	vp.size_2d_override = BASE
	vp.size_2d_override_stretch = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var logo := GameLogo.new()
	logo.position = Vector2(8, 4)
	logo.size = Vector2(BASE) - Vector2(16, 8)
	vp.add_child(logo)
	for i in 4:
		await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out)
	print("Logo: ", out)
	get_tree().quit()
