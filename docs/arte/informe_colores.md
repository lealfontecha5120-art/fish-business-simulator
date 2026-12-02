# Informe de colores: paso a la paleta de arte

Generado por `tools/arte/paleta_colores.py` (Fase 11, Paso 1). La paleta está en `art/palette.tres` (36 colores, ver `docs/ESTILO.md`, sección 4.1).

## Resumen

| | Cantidad |
|---|---|
| Colores escritos en escenas, datos y código | 1518 (371 distintos) |
| Pasaron al color más cercano de la paleta | 1037 (216 distintos → 31 colores de la paleta) |
| Se dejaron igual a propósito | 481 (175 distintos) |

Cómo se elige: el color de la paleta más parecido para el ojo (distancia en el espacio de color OKLab), pesando más el tono que la luz: así un amarillo claro no se vuelve verde limón ni un sofá azul apagado se vuelve gris. Las fachadas de los edificios solo usan el grupo de fachadas (saturación de 25 a 55 %), y en Noruega el grupo de Noruega. Los demás objetos usan la carpintería, los techos y suelos, tres acentos de la interfaz (turquesa, naranja pez y dorado moneda) y el grupo del lugar: las fachadas en Colombia y los colores nórdicos (rojo falu, ocre nórdico y blanco nórdico) solo en Noruega; mar y roca sirven en cualquier lugar. Verde bien y rojo alerta quedan solo para los estados. Las formas no cambian.

**Aplicado** en el Paso 1 de la Fase 11 con `python3 tools/arte/paleta_colores.py --aplicar` (después se volvió a calcular todo desde los colores originales con la regla de fachadas y dando más peso al tono). Este informe se generó con los archivos de antes (commit del Paso 0), así que muestra el color original de cada cambio. La imagen `docs/arte/informe_colores.png` muestra cada color de antes al lado de su color de la paleta.

## Qué se dejó igual y por qué

| Motivo | Colores | Archivos |
|---|---|---|
| estado: suciedad o daño por arreglar | 170 | `world/renovation/local_esperanza.tscn` |
| sin color (valor vacío) | 68 | `npc/npc_visuals.gd`, `world/renovation/local_esperanza.tscn` |
| interfaz: se rehace con el tema final en el Paso 7 | 55 | `ui/city_map_menu.gd`, `ui/city_map_view.gd`, `ui/controls_panel.gd`, `ui/credits_page.gd` y 14 más |
| texto 3D: color de los tamaños de texto | 25 | `world/event_director.gd`, `world/fish_cart.tscn`, `world/shop/delivery_desk.gd`, `world/wholesaler.tscn` y 5 más |
| luz (Paso 4) | 20 | `world/renovation/casa_esperanza.tscn`, `world/renovation/local_esperanza.tscn`, `world/renovation/local_plaza.tscn`, `world/zones/barrio.tscn` y 4 más |
| cielo (Paso 4) | 15 | `world/zones/barrio.tscn`, `world/zones/floridablanca.tscn`, `world/zones/giron.tscn`, `world/zones/noruega.tscn` y 1 más |
| juego: tipo de cliente (ropa y sombrero) | 14 | `data/customers/boda.tres`, `data/customers/exigente.tres`, `data/customers/habitual.tres`, `data/customers/influencer.tres` y 3 más |
| luz y cielo (Paso 4) | 10 | `world/day_cycle.gd` |
| juego: color de cada especie | 9 | `data/species/bacalao.tres`, `data/species/bagre.tres`, `data/species/bocachico.tres`, `data/species/caballa.tres` y 5 más |
| símbolo: colores de la fiesta | 8 | `data/seasons/feria_bucaramanga.tres`, `data/seasons/semana_santa.tres` |
| personas: tonos de piel y pelo | 8 | `npc/npc_visuals.gd` |
| juego: el inspector se reconoce por su uniforme | 7 | `npc/inspector.gd`, `world/shop/shop_inspector_npc.gd` |
| juego: especies y frescura del pescado | 7 | `fish/fish_item.gd` |
| herramienta de prueba | 6 | `world/stress_test.gd` |
| juego: color del empleado | 6 | `world/shop/shop_assistant.gd`, `world/shop/shop_cleaner.gd` |
| juego: color de cada paso de la preparación | 5 | `world/cutting_board.gd` |
| transparente (vidrio, hielo o vista previa: material propio) | 5 | `world/fish_cart.tscn`, `world/renovation/local_esperanza.tscn` |
| símbolo: bandera de Colombia | 5 | `data/furniture/flag_colombia.tres`, `world/build/furniture_visual.gd` |
| estado: paciencia y globo del cliente | 5 | `npc/customer.gd` |
| fondo (Paso 4) | 3 | `world/renovation/casa_esperanza.tscn`, `world/renovation/local_esperanza.tscn`, `world/renovation/local_plaza.tscn` |
| estado: suciedad por limpiar (valores por defecto) | 3 | `world/renovation/reno_object.gd` |
| estado: mueble que cabe o no cabe | 3 | `world/build/build_mode.gd` |
| estado: luz encendida o apagada | 3 | `props/light_switch.gd` |
| juego: color de cada empleado | 3 | `data/employees/aseador.tres`, `data/employees/ayudante.tres`, `data/employees/repartidor.tres` |
| juego: el ladrón se reconoce por su ropa oscura | 3 | `npc/thief.gd` |
| personas: ojos | 2 | `npc/npc_visuals.gd`, `world/build/furniture_visual.gd` |
| juego: color del domiciliario | 2 | `world/shop/delivery_desk.gd` |
| juego: tipo de cliente (valor por defecto) | 2 | `data/customer_type.gd` |
| estado: dinero ganado | 1 | `world/money_popup.gd` |
| estado: mancha por limpiar | 1 | `world/shop/shop_mess.gd` |
| resaltado: teléfono que se puede usar | 1 | `world/shop/shop_phone.gd` |
| juego: pescado de prueba | 1 | `props/fish_placeholder.tscn` |
| valor por defecto (cada bloque tiene el suyo) | 1 | `props/greybox_block.gd` |
| hielo: tiene material propio | 1 | `props/ice_block.tscn` |
| juego: color de cada empleado (valor por defecto) | 1 | `data/employee_data.gd` |
| juego: color de cada especie (valor por defecto) | 1 | `data/fish_species.gd` |
| interfaz: fundido de pantalla | 1 | `autoload/screen_fade.gd` |

## Cambios grandes (para revisar en las capturas)

Distancia de 12 o más (el color se nota distinto).

| Antes | Ahora | Distancia |
|---|---|---|
| `#8C4C99` | Lila `#B9A3D6` | 23.7 |
| `#BF6B2E` | Ocre nórdico `#D9A441` | 15.0 |
| `#3373D9` | Azul añil `#2E4E8F` | 14.5 |
| `#6699E6` | Azul cielo `#8EC5E6` | 13.4 |
| `#2673CC` | Azul añil `#2E4E8F` | 13.0 |
| `#C7C7CC` | Cal blanca `#F4EFE6` | 12.4 |
| `#1F1A17` | Hierro `#33383F` | 12.0 |

## Cambios elegidos a mano

| Antes | Ahora | Por qué |
|---|---|---|
| `#2E3859` | Azul añil | pantalón azul de las personas: el más cercano es hierro, igual que el pantalón gris |
| `#8C4C99` | Lila | lonas moradas de la plaza: el más cercano es gris (roca) y la plaza perdería color |

## Qué cambió a qué

| Antes | Ahora (paleta) | Distancia | Veces | Dónde |
|---|---|---|---|---|
| `#3373D9` | Azul añil `#2E4E8F` | 14.5 | 1 | `world/season_decor.gd` |
| `#2673CC` | Azul añil `#2E4E8F` | 13.0 | 1 | `world/build/furniture_visual.gd` |
| `#2659A6` | Azul añil `#2E4E8F` | 4.4 | 1 | `world/zones/floridablanca.tscn` |
| `#264073` | Azul añil `#2E4E8F` | 6.0 | 1 | `world/zones/noruega.tscn` |
| `#2E3859` | Azul añil `#2E4E8F` | 10.3 | 1 | `npc/npc_visuals.gd` |
| `#2666A6` | Azul añil `#2E4E8F` | 7.2 | 1 | `npc/npc_visuals.gd` |
| `#1F4C73` | Azul añil `#2E4E8F` | 5.1 | 1 | `player/player.tscn` |
| `#333338` | Hierro `#33383F` | 1.7 | 31 | `data/furniture/register.tres`, `world/zones/noruega.tscn` |
| `#402E1F` | Hierro `#33383F` | 5.5 | 15 | `world/zones/noruega.tscn` |
| `#2E2E33` | Hierro `#33383F` | 3.7 | 12 | `world/zones/noruega.tscn` |
| `#1F1F1F` | Hierro `#33383F` | 10.2 | 9 | `world/fish_cart.tscn`, `world/wholesaler.tscn` |
| `#26262B` | Hierro `#33383F` | 6.7 | 3 | `data/furniture/stove.tres`, `world/zones/barrio.tscn` |
| `#1F2E26` | Hierro `#33383F` | 6.2 | 2 | `data/furniture/price_chalk.tres`, `world/fish_cart.tscn` |
| `#262626` | Hierro `#33383F` | 7.0 | 2 | `world/fish_cart.tscn` |
| `#403833` | Hierro `#33383F` | 2.9 | 2 | `world/season_decor.gd`, `world/zones/noruega.tscn` |
| `#333840` | Hierro `#33383F` | 0.1 | 2 | `world/zones/barrio.tscn` |
| `#332B26` | Hierro `#33383F` | 5.0 | 1 | `world/zones/barrio.tscn` |
| `#404047` | Hierro `#33383F` | 3.5 | 1 | `data/furniture/lamp.tres` |
| `#404045` | Hierro `#33383F` | 3.5 | 1 | `npc/npc_visuals.gd` |
| `#1F1A17` | Hierro `#33383F` | 12.0 | 1 | `npc/npc_visuals.gd` |
| `#9E734C` | Madera clara `#A8743F` | 2.3 | 28 | `world/zones/plaza.tscn` |
| `#B27340` | Madera clara `#A8743F` | 1.9 | 12 | `world/zones/plaza.tscn` |
| `#B88C59` | Madera clara `#A8743F` | 7.1 | 3 | `world/renovation/casa_esperanza.tscn`, `world/renovation/local_esperanza.tscn`, `world/renovation/local_plaza.tscn` |
| `#B8854C` | Madera clara `#A8743F` | 5.3 | 2 | `props/crate.tscn`, `world/wholesaler.tscn` |
| `#B2855C` | Madera clara `#A8743F` | 5.2 | 1 | `world/renovation/casa_esperanza.tscn` |
| `#995933` | Madera clara `#A8743F` | 7.6 | 1 | `world/zones/barrio.tscn` |
| `#99734C` | Madera clara `#A8743F` | 2.9 | 1 | `data/furniture/counter.tres` |
| `#996B42` | Madera clara `#A8743F` | 3.8 | 1 | `data/furniture/dining_table.tres` |
| `#B28052` | Madera clara `#A8743F` | 3.8 | 1 | `data/furniture/dining_table.tres` |
| `#B28C4C` | Madera clara `#A8743F` | 6.6 | 1 | `npc/npc_visuals.gd` |
| `#613D24` | Madera oscura `#6B4429` | 2.9 | 121 | `world/zones/giron.tscn` |
| `#593826` | Madera oscura `#6B4429` | 5.1 | 24 | `world/zones/barrio.tscn` |
| `#4C2E1A` | Madera oscura `#6B4429` | 9.2 | 24 | `world/zones/giron.tscn` |
| `#66472E` | Madera oscura `#6B4429` | 1.2 | 11 | `data/furniture/bench.tres`, `world/zones/floridablanca.tscn`, `world/zones/giron.tscn` |
| `#734C33` | Madera oscura `#6B4429` | 3.0 | 2 | `data/furniture/bed_double.tres`, `data/furniture/door.tres` |
| `#734C2E` | Madera oscura `#6B4429` | 2.9 | 1 | `world/fish_cart.tscn` |
| `#6B472E` | Madera oscura `#6B4429` | 1.0 | 1 | `world/renovation/local_esperanza.tscn` |
| `#4C3829` | Madera oscura `#6B4429` | 7.2 | 1 | `data/furniture/tv.tres` |
| `#597359` | Verde colonial `#2F6B4F` | 5.8 | 24 | `world/zones/giron.tscn` |
| `#266638` | Verde colonial `#2F6B4F` | 3.5 | 1 | `world/trash_can.tscn` |
| `#33734C` | Verde colonial `#2F6B4F` | 2.7 | 1 | `world/zones/giron.tscn` |
| `#80ADCC` | Azul cielo `#8EC5E6` | 7.0 | 80 | `world/zones/floridablanca.tscn` |
| `#B2B8BF` | Azul cielo `#8EC5E6` | 6.5 | 6 | `world/zones/floridablanca.tscn` |
| `#B2E0FF` | Azul cielo `#8EC5E6` | 8.9 | 4 | `world/renovation/casa_esperanza.tscn`, `world/renovation/local_plaza.tscn` |
| `#99BFE0` | Azul cielo `#8EC5E6` | 1.8 | 3 | `data/furniture/floor_blue.tres` |
| `#8CC7E6` | Azul cielo `#8EC5E6` | 0.6 | 2 | `world/zones/barrio.tscn` |
| `#99CCF2` | Azul cielo `#8EC5E6` | 2.7 | 1 | `world/renovation/renovation_site.gd` |
| `#B2D9F2` | Azul cielo `#8EC5E6` | 7.1 | 1 | `world/zones/barrio.tscn` |
| `#59B2E6` | Azul cielo `#8EC5E6` | 7.7 | 1 | `data/furniture/aquarium.tres` |
| `#99BFE6` | Azul cielo `#8EC5E6` | 1.8 | 1 | `data/furniture/fridge.tres` |
| `#BFD9F2` | Azul cielo `#8EC5E6` | 8.3 | 1 | `data/furniture/home_fridge.tres` |
| `#6699E6` | Azul cielo `#8EC5E6` | 13.4 | 1 | `data/furniture/tv.tres` |
| `#F2EDE0` | Cal blanca `#F4EFE6` | 0.8 | 24 | `world/zones/giron.tscn` |
| `#F2F2E6` | Cal blanca `#F4EFE6` | 0.9 | 12 | `world/build/furniture_visual.gd`, `world/event_director.gd`, `world/zones/barrio.tscn` |
| `#D9E0EB` | Cal blanca `#F4EFE6` | 5.7 | 9 | `data/furniture/cold_room.tres`, `data/furniture/display_small.tres`, `world/fish_cart.tscn` y 4 más |
| `#F2F2D9` | Cal blanca `#F4EFE6` | 2.2 | 8 | `world/zones/floridablanca.tscn`, `world/zones/plaza.tscn` |
| `#F2F0E6` | Cal blanca `#F4EFE6` | 0.3 | 7 | `world/renovation/casa_esperanza.tscn`, `world/renovation/local_plaza.tscn` |
| `#C7C7CC` | Cal blanca `#F4EFE6` | 12.4 | 7 | `world/zones/floridablanca.tscn` |
| `#D9D9D9` | Cal blanca `#F4EFE6` | 7.0 | 6 | `world/zones/barrio.tscn` |
| `#CCEBFF` | Cal blanca `#F4EFE6` | 6.3 | 6 | `world/zones/floridablanca.tscn`, `world/zones/giron.tscn`, `world/zones/plaza.tscn` |
| `#D1EDFF` | Cal blanca `#F4EFE6` | 5.5 | 5 | `data/furniture/display_large.tres`, `data/furniture/display_small.tres`, `data/furniture/ice_table.tres` y 2 más |
| `#D9D4C7` | Cal blanca `#F4EFE6` | 8.4 | 4 | `world/zones/floridablanca.tscn` |
| `#F5F2E6` | Cal blanca `#F4EFE6` | 0.9 | 3 | `world/zones/barrio.tscn` |
| `#F2F2FA` | Cal blanca `#F4EFE6` | 2.5 | 3 | `world/zones/floridablanca.tscn`, `world/zones/giron.tscn`, `world/zones/plaza.tscn` |
| `#F7F5EB` | Cal blanca `#F4EFE6` | 1.5 | 3 | `world/zones/giron.tscn` |
| `#EBE6D9` | Cal blanca `#F4EFE6` | 3.0 | 3 | `data/furniture/door.tres`, `data/furniture/wall.tres` |
| `#F0F0EB` | Cal blanca `#F4EFE6` | 0.8 | 3 | `data/furniture/floor_white.tres` |
| `#EDEDE6` | Cal blanca `#F4EFE6` | 1.1 | 2 | `world/cutting_board.gd`, `world/fish_cart.tscn` |
| `#F2F2F2` | Cal blanca `#F4EFE6` | 1.6 | 2 | `npc/npc_visuals.gd`, `world/wholesaler.tscn` |
| `#F2F2F7` | Cal blanca `#F4EFE6` | 2.2 | 2 | `data/furniture/freezer.tres`, `world/build/furniture_visual.gd` |
| `#E6E6EB` | Cal blanca `#F4EFE6` | 3.5 | 2 | `data/furniture/steel_table.tres`, `data/furniture/stove.tres` |
| `#D9EDFA` | Cal blanca `#F4EFE6` | 4.4 | 1 | `world/event_director.gd` |
| `#FAF2D9` | Cal blanca `#F4EFE6` | 2.3 | 1 | `world/fish_cart.tscn` |
| `#F2F7FF` | Cal blanca `#F4EFE6` | 3.3 | 1 | `world/fish_cart.tscn` |
| `#E0E0D9` | Cal blanca `#F4EFE6` | 4.8 | 1 | `world/renovation/local_esperanza.tscn` |
| `#D9DBE0` | Cal blanca `#F4EFE6` | 6.5 | 1 | `world/renovation/local_esperanza.tscn` |
| `#D9D9E0` | Cal blanca `#F4EFE6` | 7.1 | 1 | `world/renovation/local_esperanza.tscn` |
| `#DBD6CC` | Cal blanca `#F4EFE6` | 7.6 | 1 | `world/renovation/local_plaza.tscn` |
| `#E6E6E0` | Cal blanca `#F4EFE6` | 3.2 | 1 | `world/renovation/local_plaza.tscn` |
| `#F5F0E0` | Cal blanca `#F4EFE6` | 0.8 | 1 | `world/renovation/renovation_site.gd` |
| `#E0E0E6` | Cal blanca `#F4EFE6` | 4.8 | 1 | `world/zones/floridablanca.tscn` |
| `#CCD9E6` | Cal blanca `#F4EFE6` | 8.3 | 1 | `data/furniture/display_large.tres` |
| `#EBEDF2` | Cal blanca `#F4EFE6` | 2.2 | 1 | `data/furniture/fridge.tres` |
| `#F2F2F5` | Cal blanca `#F4EFE6` | 1.9 | 1 | `data/furniture/home_fridge.tres` |
| `#FAFAF2` | Cal blanca `#F4EFE6` | 3.0 | 1 | `data/furniture/price_chalk.tres` |
| `#F2F2ED` | Cal blanca `#F4EFE6` | 1.0 | 1 | `data/furniture/pro_board.tres` |
| `#D1D6DE` | Cal blanca `#F4EFE6` | 8.2 | 1 | `data/furniture/sink.tres` |
| `#F2664C` | Coral `#EE8E86` | 9.0 | 1 | `world/fish_cart.tscn` |
| `#E6DBC2` | Crema `#F1DDB2` | 2.6 | 17 | `world/zones/plaza.tscn` |
| `#FAE6C2` | Crema `#F1DDB2` | 2.9 | 6 | `world/renovation/casa_esperanza.tscn` |
| `#F2E6C7` | Crema `#F1DDB2` | 2.9 | 6 | `world/zones/plaza.tscn` |
| `#D9CCB2` | Crema `#F1DDB2` | 5.9 | 2 | `data/furniture/counter.tres`, `data/furniture/kitchen_counter.tres` |
| `#E6D9B2` | Crema `#F1DDB2` | 2.1 | 1 | `world/build/furniture_visual.gd` |
| `#EBD9B2` | Crema `#F1DDB2` | 1.5 | 1 | `data/furniture/armchair.tres` |
| `#FFEBA6` | Crema `#F1DDB2` | 4.8 | 1 | `data/furniture/lamp.tres` |
| `#D9BF8C` | Crema `#F1DDB2` | 8.9 | 1 | `data/furniture/sofa.tres` |
| `#8C4C99` | Lila `#B9A3D6` | 23.7 | 13 | `world/zones/plaza.tscn` |
| `#B299D9` | Lila `#B9A3D6` | 3.0 | 2 | `world/zones/barrio.tscn` |
| `#99D9A6` | Menta `#9ED5B8` | 3.1 | 4 | `world/zones/barrio.tscn` |
| `#A6E0BF` | Menta `#9ED5B8` | 3.2 | 1 | `world/renovation/renovation_site.gd` |
| `#FAD666` | Ocre `#E8B65A` | 8.6 | 4 | `world/zones/barrio.tscn` |
| `#FAA659` | Ocre `#E8B65A` | 4.7 | 4 | `world/zones/barrio.tscn` |
| `#E6BF73` | Ocre `#E8B65A` | 2.7 | 1 | `world/zones/barrio.tscn` |
| `#F29EB2` | Rosa colonial `#E7A5B8` | 2.2 | 2 | `world/zones/barrio.tscn` |
| `#F2B2BF` | Rosa colonial `#E7A5B8` | 3.9 | 1 | `world/renovation/renovation_site.gd` |
| `#D97352` | Terracota `#E08A5E` | 5.6 | 3 | `world/zones/barrio.tscn` |
| `#C77A5C` | Terracota `#E08A5E` | 6.1 | 3 | `data/furniture/floor_terracotta.tres` |
| `#D99973` | Terracota `#E08A5E` | 3.6 | 2 | `world/zones/barrio.tscn`, `world/zones/plaza.tscn` |
| `#E68C59` | Terracota `#E08A5E` | 1.3 | 2 | `world/zones/plaza.tscn` |
| `#E08C6B` | Terracota `#E08A5E` | 1.5 | 1 | `world/renovation/renovation_site.gd` |
| `#C78C6B` | Terracota `#E08A5E` | 4.3 | 1 | `world/zones/plaza.tscn` |
| `#F2E680` | Verde limón `#C6DC7A` | 6.7 | 1 | `world/zones/floridablanca.tscn` |
| `#FAD933` | Dorado moneda `#F5C542` | 5.3 | 16 | `world/zones/plaza.tscn` |
| `#F2BF40` | Dorado moneda `#F5C542` | 1.5 | 5 | `world/zones/plaza.tscn` |
| `#FACC40` | Dorado moneda `#F5C542` | 2.0 | 2 | `world/fish_cart.tscn` |
| `#F2CC33` | Dorado moneda `#F5C542` | 2.2 | 1 | `world/season_decor.gd` |
| `#FADB73` | Dorado moneda `#F5C542` | 5.9 | 1 | `world/renovation/renovation_site.gd` |
| `#FAC726` | Dorado moneda `#F5C542` | 1.7 | 1 | `data/furniture/hammock.tres` |
| `#FFE673` | Dorado moneda `#F5C542` | 8.3 | 1 | `data/furniture/sign_shop.tres` |
| `#F2CC4C` | Dorado moneda `#F5C542` | 1.7 | 1 | `npc/npc_visuals.gd` |
| `#F2D933` | Dorado moneda `#F5C542` | 5.3 | 1 | `npc/npc_visuals.gd` |
| `#F28C26` | Naranja pez `#F28C28` | 0.1 | 10 | `world/zones/plaza.tscn` |
| `#F28C33` | Naranja pez `#F28C28` | 0.6 | 3 | `player/player.tscn`, `world/zones/barrio.tscn`, `world/zones/plaza.tscn` |
| `#FF8C33` | Naranja pez `#F28C28` | 2.4 | 1 | `world/build/furniture_visual.gd` |
| `#D98C26` | Naranja pez `#F28C28` | 4.4 | 1 | `world/shop/delivery_desk.gd` |
| `#F28C4C` | Naranja pez `#F28C28` | 2.6 | 1 | `world/zones/barrio.tscn` |
| `#E68026` | Naranja pez `#F28C28` | 3.8 | 1 | `world/zones/floridablanca.tscn` |
| `#338CBF` | Turquesa `#1E9DB5` | 5.5 | 12 | `world/fish_cart.tscn`, `world/wholesaler.tscn`, `world/zones/plaza.tscn` |
| `#598CB2` | Turquesa `#1E9DB5` | 5.6 | 1 | `world/wholesaler.tscn` |
| `#4C99CC` | Turquesa `#1E9DB5` | 5.0 | 1 | `data/furniture_data.gd` |
| `#6699D9` | Turquesa `#1E9DB5` | 8.1 | 1 | `data/furniture/freezer.tres` |
| `#4C8CCC` | Turquesa `#1E9DB5` | 7.1 | 1 | `npc/npc_visuals.gd` |
| `#F2F2E6` | Blanco nórdico `#EDEFEA` | 1.4 | 60 | `world/zones/noruega.tscn` |
| `#F5F7FC` | Blanco nórdico `#EDEFEA` | 3.1 | 5 | `world/zones/noruega.tscn` |
| `#F2F5FA` | Blanco nórdico `#EDEFEA` | 2.4 | 4 | `world/zones/noruega.tscn` |
| `#E6E6E0` | Blanco nórdico `#EDEFEA` | 2.7 | 4 | `world/zones/noruega.tscn` |
| `#EDEBE0` | Blanco nórdico `#EDEFEA` | 1.4 | 2 | `world/zones/noruega.tscn` |
| `#F2F2F2` | Blanco nórdico `#EDEFEA` | 1.4 | 2 | `world/zones/noruega.tscn` |
| `#CCEBFF` | Blanco nórdico `#EDEFEA` | 5.3 | 2 | `world/zones/noruega.tscn` |
| `#D9D9D1` | Blanco nórdico `#EDEFEA` | 6.7 | 1 | `world/zones/noruega.tscn` |
| `#D9E0EB` | Blanco nórdico `#EDEFEA` | 4.9 | 1 | `world/zones/noruega.tscn` |
| `#F2F2FA` | Blanco nórdico `#EDEFEA` | 2.3 | 1 | `world/zones/noruega.tscn` |
| `#59738C` | Mar `#2F6F8F` | 4.7 | 5 | `world/zones/barrio.tscn`, `world/zones/floridablanca.tscn`, `world/zones/giron.tscn` y 2 más |
| `#2673A6` | Mar `#2F6F8F` | 3.5 | 4 | `data/furniture/sign_shop.tres`, `world/fish_cart.tscn`, `world/wholesaler.tscn` y 1 más |
| `#4C7399` | Mar `#2F6F8F` | 3.6 | 1 | `world/renovation/local_plaza.tscn` |
| `#4C80CC` | Mar `#2F6F8F` | 10.6 | 1 | `data/furniture/bed_single.tres` |
| `#4C80BF` | Mar `#2F6F8F` | 9.0 | 1 | `data/furniture/cold_room.tres` |
| `#598099` | Mar `#2F6F8F` | 7.0 | 1 | `data/furniture/sofa.tres` |
| `#BF6B2E` | Ocre nórdico `#D9A441` | 15.0 | 4 | `world/zones/noruega.tscn` |
| `#E0B847` | Ocre nórdico `#D9A441` | 5.1 | 3 | `world/zones/noruega.tscn` |
| `#616B73` | Roca `#6E7378` | 3.2 | 4 | `world/zones/noruega.tscn` |
| `#807A6B` | Roca `#6E7378` | 4.3 | 1 | `world/renovation/local_esperanza.tscn` |
| `#666669` | Roca `#6E7378` | 4.2 | 1 | `world/zones/floridablanca.tscn` |
| `#787570` | Roca `#6E7378` | 2.1 | 1 | `world/zones/floridablanca.tscn` |
| `#807061` | Roca `#6E7378` | 4.0 | 1 | `world/zones/giron.tscn` |
| `#737375` | Roca `#6E7378` | 0.8 | 1 | `world/zones/noruega.tscn` |
| `#666361` | Roca `#6E7378` | 5.2 | 1 | `world/zones/noruega.tscn` |
| `#66666B` | Roca `#6E7378` | 4.1 | 1 | `data/furniture/kitchen_counter.tres` |
| `#8C1F1A` | Rojo falu `#8E2F22` | 2.7 | 4 | `world/zones/noruega.tscn` |
| `#9E211A` | Rojo falu `#8E2F22` | 3.4 | 3 | `world/zones/noruega.tscn` |
| `#CCBDA3` | Acera `#B9B3A8` | 4.1 | 14 | `data/furniture_data.gd`, `world/renovation/local_esperanza.tscn` |
| `#BFBFCC` | Acera `#B9B3A8` | 5.3 | 5 | `world/renovation/local_esperanza.tscn`, `world/zones/floridablanca.tscn`, `world/zones/giron.tscn` y 2 más |
| `#B2B2BF` | Acera `#B9B3A8` | 3.4 | 2 | `world/build/furniture_visual.gd`, `world/zones/barrio.tscn` |
| `#A8A399` | Acera `#B9B3A8` | 5.1 | 2 | `world/zones/barrio.tscn` |
| `#CCCCCC` | Acera `#B9B3A8` | 7.8 | 1 | `data/furniture_data.gd` |
| `#B2B8BF` | Acera `#B9B3A8` | 3.1 | 1 | `data/furniture/ice_table.tres` |
| `#A6ADB8` | Acera `#B9B3A8` | 4.1 | 1 | `data/furniture/pro_board.tres` |
| `#C7CCD4` | Acera `#B9B3A8` | 8.0 | 1 | `data/furniture/steel_table.tres` |
| `#9E8F75` | Adoquín `#A08C74` | 0.8 | 1 | `world/season_decor.gd` |
| `#948A80` | Adoquín `#A08C74` | 2.6 | 1 | `world/zones/barrio.tscn` |
| `#8F806E` | Adoquín `#A08C74` | 4.6 | 1 | `world/zones/giron.tscn` |
| `#AD9985` | Adoquín `#A08C74` | 4.4 | 1 | `world/zones/plaza.tscn` |
| `#4C4C52` | Asfalto `#4A5058` | 1.3 | 19 | `world/build/furniture_visual.gd`, `world/event_director.gd`, `world/zones/floridablanca.tscn` y 2 más |
| `#4C4C4C` | Asfalto `#4A5058` | 1.9 | 12 | `world/fish_cart.tscn` |
| `#4C4C59` | Asfalto `#4A5058` | 1.2 | 4 | `world/zones/floridablanca.tscn`, `world/zones/giron.tscn`, `world/zones/noruega.tscn` y 1 más |
| `#474A4F` | Asfalto `#4A5058` | 2.1 | 1 | `world/zones/barrio.tscn` |
| `#47474C` | Asfalto `#4A5058` | 2.9 | 1 | `world/zones/floridablanca.tscn` |
| `#4C525C` | Asfalto `#4A5058` | 0.8 | 1 | `world/zones/floridablanca.tscn` |
| `#264C6B` | Asfalto `#4A5058` | 5.8 | 1 | `world/zones/noruega.tscn` |
| `#404C59` | Asfalto `#4A5058` | 2.0 | 1 | `world/zones/noruega.tscn` |
| `#4C4C54` | Asfalto `#4A5058` | 1.1 | 1 | `data/furniture/aquarium.tres` |
| `#264C40` | Asfalto `#4A5058` | 6.6 | 1 | `npc/npc_visuals.gd` |
| `#40994C` | Follaje `#4F9A4A` | 1.3 | 6 | `data/furniture/palm_large.tres`, `world/zones/floridablanca.tscn` |
| `#59A666` | Follaje `#4F9A4A` | 4.5 | 6 | `world/zones/plaza.tscn` |
| `#4C8C47` | Follaje `#4F9A4A` | 4.1 | 5 | `world/zones/giron.tscn` |
| `#4CB273` | Follaje `#4F9A4A` | 7.4 | 1 | `world/fish_cart.tscn` |
| `#33994C` | Follaje `#4F9A4A` | 2.1 | 1 | `world/season_decor.gd` |
| `#338C4C` | Follaje `#4F9A4A` | 5.1 | 1 | `world/trash_can.tscn` |
| `#739E61` | Follaje `#4F9A4A` | 5.2 | 1 | `world/zones/barrio.tscn` |
| `#4CA64C` | Follaje `#4F9A4A` | 3.4 | 1 | `data/furniture/plant.tres` |
| `#66B240` | Follaje claro `#84C062` | 6.0 | 16 | `world/zones/plaza.tscn` |
| `#4CCC80` | Follaje claro `#84C062` | 5.2 | 1 | `world/build/furniture_visual.gd` |
| `#66B273` | Follaje claro `#84C062` | 5.8 | 1 | `npc/npc_visuals.gd` |
| `#B85938` | Teja `#B5543A` | 1.4 | 26 | `world/zones/giron.tscn` |
| `#E63326` | Teja `#B5543A` | 9.5 | 12 | `world/zones/plaza.tscn` |
| `#E6594C` | Teja `#B5543A` | 9.7 | 7 | `world/zones/plaza.tscn` |
| `#D93326` | Teja `#B5543A` | 7.6 | 2 | `world/zones/noruega.tscn` |
| `#C76647` | Teja `#B5543A` | 5.6 | 2 | `world/zones/plaza.tscn` |
| `#D93333` | Teja `#B5543A` | 7.8 | 1 | `world/event_director.gd` |
| `#D94040` | Teja `#B5543A` | 7.3 | 1 | `world/season_decor.gd` |
| `#994026` | Teja `#B5543A` | 7.7 | 1 | `world/zones/giron.tscn` |
| `#BF5959` | Teja `#B5543A` | 4.3 | 1 | `data/furniture/bed_double.tres` |
| `#D93340` | Teja `#B5543A` | 8.1 | 1 | `data/furniture/hammock.tres` |
| `#B86640` | Teja `#B5543A` | 4.2 | 1 | `data/furniture/palm_large.tres` |
| `#D9594C` | Teja `#B5543A` | 7.4 | 1 | `npc/npc_visuals.gd` |
| `#735438` | Tierra `#7B5A3C` | 2.3 | 2 | `world/season_decor.gd`, `world/zones/noruega.tscn` |
| `#8C5938` | Tierra `#7B5A3C` | 3.1 | 2 | `data/furniture/plant.tres`, `world/renovation/casa_esperanza.tscn` |
| `#735233` | Tierra `#7B5A3C` | 2.9 | 2 | `world/build/furniture_visual.gd` |
| `#8C6640` | Tierra `#7B5A3C` | 4.7 | 2 | `world/zones/barrio.tscn` |
| `#805C38` | Tierra `#7B5A3C` | 1.1 | 2 | `world/zones/barrio.tscn` |
| `#805733` | Tierra `#7B5A3C` | 1.3 | 2 | `data/furniture/bookshelf.tres` |
| `#735940` | Tierra `#7B5A3C` | 1.5 | 1 | `world/renovation/local_esperanza.tscn` |
| `#6B5C4F` | Tierra `#7B5A3C` | 3.5 | 1 | `world/zones/giron.tscn` |
| `#8C5C40` | Tierra `#7B5A3C` | 3.3 | 1 | `data/furniture/armchair.tres` |
| `#8C613D` | Tierra `#7B5A3C` | 3.8 | 1 | `data/furniture/bed_single.tres` |
| `#8C6138` | Tierra `#7B5A3C` | 3.9 | 1 | `data/furniture/bench.tres` |
| `#8C6647` | Tierra `#7B5A3C` | 4.8 | 1 | `data/furniture/register.tres` |
| `#6B5C47` | Tierra `#7B5A3C` | 2.9 | 1 | `npc/npc_visuals.gd` |
| `#9EA8AD` | Zinc `#8C949C` | 6.4 | 3 | `data/furniture/floor_epoxy.tres` |
| `#99A8B2` | Zinc `#8C949C` | 6.2 | 1 | `world/event_director.gd` |
| `#A6A6B2` | Zinc `#8C949C` | 6.7 | 1 | `world/zones/barrio.tscn` |
| `#808C99` | Zinc `#8C949C` | 2.9 | 1 | `data/furniture/sink.tres` |
| `#999999` | Zinc `#8C949C` | 2.5 | 1 | `npc/npc_visuals.gd` |

## Uso de la paleta

| Color de la paleta | Veces |
|---|---|
| Cal blanca `#F4EFE6` | 127 |
| Crema `#F1DDB2` | 35 |
| Ocre `#E8B65A` | 9 |
| Terracota `#E08A5E` | 12 |
| Coral `#EE8E86` | 1 |
| Rosa colonial `#E7A5B8` | 3 |
| Lila `#B9A3D6` | 15 |
| Azul cielo `#8EC5E6` | 101 |
| Menta `#9ED5B8` | 5 |
| Verde limón `#C6DC7A` | 1 |
| Madera oscura `#6B4429` | 185 |
| Madera clara `#A8743F` | 51 |
| Verde colonial `#2F6B4F` | 26 |
| Azul añil `#2E4E8F` | 7 |
| Hierro `#33383F` | 82 |
| Teja `#B5543A` | 56 |
| Zinc `#8C949C` | 7 |
| Asfalto `#4A5058` | 42 |
| Acera `#B9B3A8` | 27 |
| Adoquín `#A08C74` | 4 |
| Follaje `#4F9A4A` | 22 |
| Follaje claro `#84C062` | 18 |
| Tierra `#7B5A3C` | 19 |
| Rojo falu `#8E2F22` | 7 |
| Ocre nórdico `#D9A441` | 7 |
| Blanco nórdico `#EDEFEA` | 82 |
| Mar `#2F6F8F` | 13 |
| Roca `#6E7378` | 11 |
| Azul noche `#12212F` | 0 |
| Azul panel `#1D3447` | 0 |
| Turquesa `#1E9DB5` | 16 |
| Naranja pez `#F28C28` | 17 |
| Dorado moneda `#F5C542` | 29 |
| Blanco hueso `#F5F7FA` | 0 |
| Verde bien `#5BBF6A` | 0 |
| Rojo alerta `#E05A4F` | 0 |
