# Steam: qué hay listo y qué falta

El juego ya tiene todo lo necesario **dentro del código** para Steam. Falta lo que solo pueden hacer ustedes: la cuenta de Steamworks y el número de la aplicación (App ID).

## Qué ya está hecho
- **Logros**: 16 logros en `data/achievements/`, cada uno con su nombre de Steam (`steam_api_name`, por ejemplo `ACH_FIRST_SALE`). Cuando un logro se desbloquea en el juego, se envía a Steam. Si se ganó antes de tener Steam, se envía al abrir el juego con Steam.
- **Sin Steam el juego funciona igual**. En el editor, en las pruebas o en otras tiendas, la parte de Steam simplemente no hace nada (`autoload/steam_service.gd`).
- **Versión demo**: la exportación "Windows Demo" (ver [EXPORTAR.md](EXPORTAR.md)) dura 7 días e incluye solo el barrio, la plaza y el local de La Esperanza. Al final invita a agregar el juego a la lista de deseos.
- **Guardado**: la partida, las opciones y los logros son archivos pequeños, listos para la nube de Steam (ver abajo).

## Pasos (en orden)
1. **Cuenta de Steamworks**: https://partner.steamgames.com. Piden datos de identidad, fiscales y bancarios. La tarifa es de **US$100 por juego**; se recupera cuando el juego vende US$1.000.
2. **Crear la aplicación**: Steamworks les da un **App ID** (un número). Si quieren publicar una demo aparte, Steam les da otro App ID para la demo.
3. **Página de la tienda en "Próximamente" lo antes posible**: capturas, descripción en español e inglés, tráiler e imágenes *capsule*. Las listas de deseos se empiezan a acumular desde ese momento.
4. **Logros en Steamworks**: en *Stats & Achievements*, creen los 16 logros con **exactamente** estos nombres de API:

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

   Los textos en español e inglés están en `translations/textos.csv` (claves `ACH_...` y `ACH_..._DESC`). Hay **íconos borrador** de cada logro en `marketing/logros/` (256×256: `NOMBRE.png` desbloqueado y `NOMBRE_bloqueado.png` en gris), hechos con `tools/marketing/iconos_logros.py`. Confirmen el tamaño en Steamworks al subirlos; para el lanzamiento se pueden reemplazar por unos dibujados a mano.
5. **Instalar GodotSteam** (complemento gratuito que conecta Godot con Steam): en Godot, pestaña **AssetLib**, buscar "GodotSteam GDExtension" (la versión para Godot 4.7) e instalarlo. Me avisan cuando esté, porque hay que revisar que su versión coincida con el código.
6. **Poner el App ID**: Proyecto → Configuración del proyecto → active "Configuración avanzada" → sección **fish_business** → `steam_app_id` = su número. Para probar, Steam debe estar abierto.
7. **Nube de Steam** (Steam Cloud): en Steamworks, *Steam Cloud* → *Auto-Cloud*, ruta raíz `WinAppDataRoaming`, subcarpeta `Godot/app_userdata/Fish Business Simulator`, archivos `partida_*.json` (las tres ranuras de partida, con sus copias `partida_*.json.bak`), `logros.json` y `settings.cfg`.
8. **Subir el juego**: exportar (ver [EXPORTAR.md](EXPORTAR.md)) y subirlo con SteamPipe (la herramienta de Steamworks). Primero a una rama privada para probar.
9. **Steam Next Fest**: con la demo lista, inscribirse al siguiente Next Fest (se hace con meses de anticipación desde Steamworks).

## En la página de Steam
- Requisitos mínimos (GTX 1050 / R9 270X): escribir **"Vulkan, DirectX 12 u OpenGL 3.3"** en vez de "DirectX 11". Godot 4 no usa DirectX 11. Si la tarjeta no soporta Vulkan ni DirectX 12, el juego cambia solo a OpenGL.
- Idiomas: español e inglés (interfaz y textos). Sin voces.

## Steam Deck
- El juego se puede jugar completo con los controles de la Deck. Las ayudas muestran los botones del mando (A, B, X, Y, LB, RB…) al usarlos.
- La primera vez, en la pantalla de la Deck (1280×800) empieza en pantalla completa y con el texto al 120 %.
- Para la revisión de Valve ("Steam Deck Verified"): en Steamworks se pide desde la página de la aplicación, después de publicar. Prueben antes en una Deck si pueden.
