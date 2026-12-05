# Steam: qué hay listo y qué falta

El juego ya tiene todo lo necesario **dentro del código** para Steam. Falta lo que solo pueden hacer ustedes: la cuenta de Steamworks y el número de la aplicación (App ID).

> **La guía que se sigue es [`marketing/paquete_steam/GUIA_PASO_A_PASO.md`](../marketing/paquete_steam/GUIA_PASO_A_PASO.md)**
> (Fase 20): cada pantalla de Steamworks en orden, con lo que se copia en cada campo. Este documento explica
> por dentro lo que esa guía usa (logros, nube, demo, Steam Deck).

## Qué ya está hecho
- **Logros**: 26 logros en `data/achievements/` (los 10 últimos son del segundo acto, Fases 13 a 15), cada uno con su nombre de Steam (`steam_api_name`, por ejemplo `ACH_FIRST_SALE`). Cuando un logro se desbloquea en el juego, se envía a Steam. Si se ganó antes de tener Steam, se envía al abrir el juego con Steam.
- **Sin Steam el juego funciona igual**. En el editor, en las pruebas o en otras tiendas, la parte de Steam simplemente no hace nada (`autoload/steam_service.gd`).
- **Versión demo**: la exportación "Windows Demo" (ver [EXPORTAR.md](EXPORTAR.md)) dura 7 días e incluye solo el barrio, la plaza y el local de La Esperanza. El resumen de cada día dice cuántos quedan y el último día lo avisa al empezar. Al terminarlo, una página muestra lo que logró el jugador, lo que trae el juego completo y la invitación a agregarlo a la **lista de deseados**; con Steam abierto, un botón abre la página del juego completo en el overlay de Steam (sin navegador). La partida de la demo se puede seguir en el juego completo: es el mismo archivo, en la misma carpeta.
- **Guardado**: la partida y los logros son archivos pequeños, listos para la nube de Steam (ver abajo; las opciones se quedan en cada computadora).

## Pasos (en orden)
1. **Cuenta de Steamworks**: https://partner.steamgames.com. Piden datos de identidad, fiscales y bancarios. La tarifa es de **US$100 por juego**; se recupera cuando el juego vende US$1.000.
2. **Crear la aplicación**: Steamworks les da un **App ID** (un número). Si quieren publicar una demo aparte, Steam les da otro App ID para la demo.
3. **Página de la tienda en "Próximamente" lo antes posible**: capturas, descripción en español e inglés, tráiler e imágenes *capsule*. Las listas de deseos se empiezan a acumular desde ese momento.
4. **Logros en Steamworks**: en *Stats & Achievements*, creen los 26 logros con **exactamente** estos nombres de API:

| Nombre de API | Logro |
|---|---|
| ACH_FIRST_SALE | ¡Primera venta! |
| ACH_HUNDRED_FISH | Cien pescados |
| ACH_NAPA | La ñapa |
| ACH_FIVE_STARS | Cinco estrellas |
| ACH_RENOVATED | Manos a la obra |
| ACH_SHOP_OPEN | ¡Abierto! |
| ACH_BOSS | Jefe |
| ACH_DELIVERY | A domicilio |
| ACH_SPOTLESS | Impecable |
| ACH_HOME | Casa propia |
| ACH_ALL_COLOMBIA | Todo el Área Metropolitana |
| ACH_VIKING | Vikingo |
| ACH_TYCOON | Empresario del mar |
| ACH_PROFIT_STREAK | Semana redonda |
| ACH_RECORD_DAY | Día de récord |
| ACH_FERIA | Fiestero |
| ACH_FINCA | Nueva vida en Noruega |
| ACH_PLANT_CREW | Dueño de la banda |
| ACH_TWO_LINES | Dos líneas |
| ACH_THOUSAND_BOXES | Mil cajas |
| ACH_TROPHY | Ejemplar trofeo |
| ACH_STAR | Una estrella |
| ACH_EIGHT_LINES | Ocho líneas |
| ACH_NOTEBOOK | La libreta completa |
| ACH_FINAL | La mayor empresa de Noruega |
| ACH_PARTNERS | Socios |

   Los textos en español e inglés están en `translations/textos.csv` (claves `ACH_...` y `ACH_..._DESC`). Hay **íconos borrador** de cada logro en `marketing/logros/` (256×256: `NOMBRE.png` desbloqueado y `NOMBRE_bloqueado.png` en gris), hechos con `tools/marketing/iconos_logros.py`. Confirmen el tamaño en Steamworks al subirlos; para el lanzamiento se pueden reemplazar por unos dibujados a mano.
5. **GodotSteam es opcional (D-343)**: sin él el juego se vende, se sube y funciona igual, pero los logros no llegan a Steam y el botón de la lista de deseados del final de la demo no sale (queda la invitación escrita). Si se quiere, se instala con el Anexo A de la guía (unos 30 minutos): en Godot, pestaña **AssetLib**, "GodotSteam GDExtension" para Godot 4.7, y volver a exportar. Las pruebas del proyecto revisan que sin él no falle nada.
6. **Poner el App ID**: Proyecto → Configuración del proyecto → active "Configuración avanzada" → sección **fish_business** → `steam_app_id` = su número. Para probar, Steam debe estar abierto.
   - **Demo**: `steam_app_id.demo` = el App ID de la demo (la exportación "Windows Demo" usa ese número y el juego completo el de `steam_app_id`) y `steam_full_game_app_id` = el App ID del juego completo (el botón "Agregar a la lista de deseados" del final de la demo abre esa página; con 0 el botón no sale y queda solo la invitación escrita).
7. **Nube de Steam** (Steam Cloud): en Steamworks, *Steam Cloud* → *Auto-Cloud*, ruta raíz `WinAppDataRoaming`, subcarpeta `Godot/app_userdata/Fish Business Simulator`, sin subcarpetas, con tres patrones: `partida_*.json` (las tres ranuras de partida), `partida_*.json.bak` (sus copias) y `logros.json`. Cuota: 20 archivos y 2 MB (cada partida pesa menos de 100 KB).
   - **No** suban las opciones (`settings.cfg`): son de cada computadora (pantalla, calidad, teclas). En la Steam Deck el juego empieza en pantalla completa y con el texto al 120 % solo si no hay opciones guardadas, y unas opciones bajadas de un PC (en ventana, en Ultra) lo impedirían. Cada computadora guarda las suyas; las partidas y los logros sí viajan.
   - **No** pongan `*` ni agreguen las carpetas `registro/`, `reportes/`, `capturas/`, `fotos/`, `logs/` ni `partidas_danadas/`: el registro de la sesión y los reportes de F8 nunca deben salir de la computadora sin que el jugador lo decida (D-211), y las capturas pesan. Las fotos de antes y después de las obras (`fotos/`) se quedan en la computadora donde se tomaron: en otra, el tablero de obras sale sin ellas (el juego no falla). Una prueba (`tests/fase12_tests.gd`) revisa que esta lista siga coincidiendo con los archivos del juego.
   - La demo no necesita nube: su partida queda en la misma carpeta y el juego completo la encuentra.
8. **Subir el juego**: los paquetes ya exportados están en `marketing/paquete_steam/builds/` (juego y demo). Un doble clic en `marketing/paquete_steam/steampipe/subir_a_steam.bat` baja SteamCMD (de Valve), pide los App ID, los depósitos y el usuario, y sube los dos (ver su `LEEME.md`). La compilación queda en una rama privada hasta que la pongan en *default*. Si cambian el código, vuelvan a exportar (ver [EXPORTAR.md](EXPORTAR.md)).
9. **Steam Next Fest de junio de 2027**: inscripción hasta el 25 de abril; la demo y la página, a revisión hasta el 10 de mayo (todo lo demás, hasta el 24 de mayo; fechas de Steamworks revisadas en la Fase 23). Las respuestas escritas están en `marketing/paquete_steam/next_fest/RESPUESTAS.md`.

## En la página de Steam
- Requisitos mínimos (GTX 1050 / R9 270X): escribir **"Vulkan, DirectX 12 u OpenGL 3.3"** en vez de "DirectX 11". Godot 4 no usa DirectX 11. Si la tarjeta no soporta Vulkan ni DirectX 12, el juego cambia solo a OpenGL.
- Idiomas: español e inglés (interfaz y textos). Sin voces.

## Steam Deck
- El juego se puede jugar completo con los controles de la Deck. Las ayudas muestran los botones del mando al usarlos: con un mando de Xbox, A, B, X, Y, LB, RB…; en la Deck, los nombres de sus botones (L1, R1, Vista, Menú…).
- La primera vez, en la pantalla de la Deck (1280×800) empieza en pantalla completa y con el texto al 120 %.
- Para la revisión de Valve ("Steam Deck Verified"): en Steamworks se pide desde la página de la aplicación, después de publicar. Prueben antes en una Deck si pueden.

### Lista para la revisión de Valve (Fase 12, Paso 8)
Lo que Valve revisa para darle al juego el sello "Verificado" y cómo está:

| Qué revisa Valve | Cómo está | Cómo se comprobó |
|---|---|---|
| **Texto legible a 1280×800** (las letras más chicas, de unos 9 píxeles o más) | La letra más chica del juego (la de los detalles) tiene unos 11 píxeles de alto en las mayúsculas en la Deck con el texto al 120 %, que es como empieza ahí (16 píxeles es el tamaño de la letra; las mayúsculas miden menos). Ningún menú corta su texto, en español ni en inglés | Una prueba abre todos los menús a 1280×800 con el texto al 120 %, en los dos idiomas, y revisa que quepan (`tests/fase12_tests.gd`, Pasos 2 y 8); capturas en `docs/fases/fase12/paso8/` |
| **Botones del mando en pantalla** | Apenas se toca el mando, las ayudas en pantalla y los avisos muestran sus botones y no las teclas; con el teclado vuelven las teclas ("Cómo jugar" explica los dos, y "Cambiar teclas" muestra solo el teclado, porque los botones del mando no se cambian). Son **nombres escritos, no íconos dibujados**: con un mando de Xbox, A, B, X, Y, LB, RB, LT, RT, Back y Start; en la Deck (Steam pone `SteamDeck=1` al abrir el juego ahí), L1, R1, L2, R2, Vista y Menú, que es como se llaman sus botones (A, B, X, Y y la cruceta son iguales), también en la ayuda del mando, la del modo construir y "Cómo jugar". Valve pide que lo que se ve coincida con los botones de la Deck o con los de un mando de Xbox | Pruebas del mando (Fases 10 y 12; los nombres de la Deck, revisión del Paso 8). **Pendiente**: íconos dibujados con Steam Input, si Valve los pide |
| **Todo con los controles por defecto** | Se juega completo con el mando: menús, tabla, modo construir, mapa, teléfono y la página del fin de la demo. No hace falta el panel táctil ni tocar la pantalla (un roce del panel no cambia la ayuda a "teclado") | Pruebas del mando y de los menús (cada menú abre con el foco adentro y se cierra con B) |
| **Sin lanzadores externos** | El juego abre directo, sin lanzador ni cuenta aparte. El botón "Agregar a la lista de deseados" del final de la demo abre el overlay de Steam, no el navegador | — |
| **Teclado en pantalla** | El juego no tiene campos para escribir (una prueba lo vigila). Si algún día se agrega uno (por ejemplo, el nombre de la partida), debe abrir el teclado de Steam (`showGamepadTextInput` de GodotSteam) | `tests/fase12_tests.gd` (Paso 8) |
| **Pantalla y resolución** | 1280×800 (16:10) en pantalla completa; la interfaz se ajusta sola | Capturas a 1280×800 |
| **Rendimiento** | Sin medir en una Deck: la calidad Baja es la pensada para ella (en el servidor, la plaza llena en Baja dibuja menos que en Media) | **Pendiente**: medir con F3 en una Deck |

## Clasificaciones (Fase 15)
El plan pedía clasificaciones de Steam opcionales ("mayor ganancia en un día"). **No se hicieron**: subir un puntaje
manda datos del jugador a internet, y la regla del proyecto lo prohíbe (D-301). Quedan los récords locales del libro de
cuentas. Si el dueño lo aprueba más adelante, se agregan con Steamworks, apagadas de fábrica y con una opción para
encenderlas.
