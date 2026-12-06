# Steamworks paso a paso: copiar y pegar

Esta guía lleva de la cuenta nueva de Steamworks a la página "Próximamente", la demo en el Next Fest y el
lanzamiento. Cada paso dice **dónde** se hace, **qué se copia** y **qué archivo se sube**. Todo lo que se copia está en
esta carpeta (`marketing/paquete_steam/`) o en `docs/TIENDA_STEAM.md`.

> **Antes de empezar**
> - Steam cambia sus pantallas de vez en cuando. Si un nombre no coincide, busque el más parecido: los campos son
>   los mismos. Los tamaños de imagen los muestra Steamworks al lado de cada casilla; si alguno cambió, avise a Claude
>   y se rehacen con `python3 tools/marketing/capsulas.py`.
> - Esta guía se escribió sin entrar a Steamworks (Claude no tiene cuenta ni puede iniciar sesión). Los nombres de
>   las pantallas son los de la documentación pública de Steamworks a diciembre de 2026.

| Paso | Qué | Tiempo |
|---|---|---|
| 1 | Cuenta de Steamworks y la tarifa (tarea 1 de su lista) | 45 min |
| 2 | Crear la aplicación | 5 min |
| 3 | La página de la tienda: textos | 20 min |
| 4 | La página de la tienda: imágenes y tráiler | 20 min |
| 5 | Clasificación por edad | 10 min |
| 6 | Precio | 5 min |
| 7 | Instalación, nube y subir el juego (tarea 4) | 25 min |
| 8 | La demo | 15 min |
| 9 | Enviar a revisión y el Next Fest (tareas 3 y 5) | 10 min |
| 10 | El día del lanzamiento | 10 min |

## Paso 0: confirmar las fechas
En https://partner.steamgames.com/doc/marketing/upcoming_events abra **Steam Next Fest: June 2027** y confirme:
- inscripción hasta el **25 de abril de 2027**;
- demo y página a revisión hasta el **10 de mayo de 2027** (para la vista previa de la prensa); todo lo demás, hasta
  el **24 de mayo**;
- el festival, del **14 al 21 de junio de 2027**.
Si cambió algo, lo nuevo manda: anótelo aquí.

## Paso 1: la cuenta (tarea 1 de `docs/TAREAS_DEL_DUENO.md`)
https://partner.steamgames.com → **Únase a Steamworks**. Pide nombre legal, datos fiscales (formulario de impuestos
de EE. UU., que en Colombia se llena como "no estadounidense"), cuenta bancaria y verificación de identidad. La
tarifa de **Steam Direct es de US$100 por juego** y se recupera cuando el juego vende US$1.000. La verificación puede
tardar unos días: hágalo con tiempo.

## Paso 2: crear la aplicación
Steamworks → **Panel** → "Crear nueva aplicación" (o, al pagar Steam Direct, el formulario de la aplicación nueva).
- **Nombre**: `Fish Business Simulator`
- Anote el **App ID** (un número). Lo pide `steampipe/subir_a_steam.bat` en el paso 7.

## Paso 3: la página de la tienda, los textos
Steamworks → su aplicación → **Editar página de la tienda**. Todo está en `docs/TIENDA_STEAM.md`; los bloques en gris
se copian tal cual.

**Pestaña "Información básica"**
| Campo | Valor |
|---|---|
| Nombre | `Fish Business Simulator` |
| Desarrollador | Su nombre o el de su estudio |
| Editor (publisher) | El mismo |
| Fecha de lanzamiento | "Próximamente" o "Septiembre de 2027" (solo mes) |
| Idiomas | Español: Interfaz ✓, Subtítulos ✓, Voces ✗ · Inglés: Interfaz ✓, Subtítulos ✓, Voces ✗ |
| Compatibilidad con mando | "Compatibilidad completa con mando" (Xbox, PlayStation y Steam Deck) |
| Géneros | Simulación, Casual, Indie |
| Acceso Anticipado | **No** (D-341) |

**Pestaña "Descripción"** (primero en **inglés**, el idioma base; después cambie el idioma de la pestaña a
**español** y pegue el bloque en español):
- Descripción corta: el bloque "Descripción corta".
- Acerca de este juego: el bloque "Acerca de este juego".
- Las animaciones de esa sección: en el editor de "Acerca de este juego", el botón de subir imágenes. Con la pestaña
  en inglés, suba los GIF de `gifs/en/` (`tabla_en.gif`, `regateo_en.gif`, `antes_despues_en.gif`, `planta_en.gif`,
  `flota_en.gif`); con la pestaña en español, los de `gifs/es/` (`tabla_es.gif`, `regateo_es.gif`,
  `antes_despues_es.gif`, `planta_es.gif`, `flota_es.gif`). Son de 616 px de ancho y cada uno va donde lo indica
  `docs/TIENDA_STEAM.md`. Steam los muestra en bucle.

**Pestaña "Requisitos del sistema"**: la tabla de `docs/TIENDA_STEAM.md` (Windows, mínimos y recomendados; "Notas
adicionales" va en su casilla).

**Etiquetas**: en la página de la tienda (con su sesión), "Etiquetas" → "Administrar etiquetas" y ponga, en este orden:
`Simulation, Management, Business, Shop Keeper, Economy, Building, Casual, Singleplayer, First-Person, Third Person,
Indie, Colorful, Stylized, Relaxing, Cozy, Controller`.

## Paso 4: la página de la tienda, imágenes y tráiler
Steamworks → su aplicación → **Editar página de la tienda → Recursos gráficos**. Cada archivo está en `imagenes/`:

| Casilla de Steam | Archivo | Tamaño |
|---|---|---|
| Cápsula de cabecera (Header capsule) | `imagenes/cabecera_920x430.png` | 920×430 |
| Cápsula pequeña (Small capsule) | `imagenes/pequena_462x174.png` | 462×174 |
| Cápsula principal (Main capsule) | `imagenes/principal_1232x706.png` | 1232×706 |
| Cápsula vertical (Vertical capsule) | `imagenes/vertical_748x896.png` | 748×896 |
| Fondo de la página (opcional) | `imagenes/fondo_pagina_1438x810.png` | 1438×810 |
| Cápsula de la biblioteca | `imagenes/biblioteca_600x900.png` | 600×900 |
| Cabecera de la biblioteca | `imagenes/cabecera_920x430.png` (la misma) | 920×430 |
| Héroe de la biblioteca (sin texto) | `imagenes/biblioteca_fondo_3840x1240.png` | 3840×1240 |
| Logo de la biblioteca (transparente) | `imagenes/biblioteca_logo_1280x720.png` | 1280×720 |
| Ícono de la comunidad | `imagenes/icono_comunidad_184x184.jpg` | 184×184 |

**Capturas** (misma pestaña, "Capturas de pantalla"): suba las de `capturas/es/` con el idioma **español** y las de
`capturas/en/` con el idioma **inglés**, en el orden de su número (`01_…`, `02_…`). Las cuatro primeras son las que
Steam muestra al pasar el ratón sobre la cápsula: la venta, la tabla, la aurora con la flota y la planta de Noruega.

**Tráiler** (pestaña "Tráileres" o "Videos"): suba `trailer/trailer_en.mp4` (en "Idioma", inglés) y
`trailer/trailer_es.mp4` (español). Nombre: `Tráiler de anuncio` / `Announcement Trailer`. Márquelo para que salga
primero.

## Paso 5: la clasificación por edad
Steamworks → su aplicación → **Encuesta de contenido** (Content Survey) y el cuestionario de clasificación (IARC).
Respuestas (el juego no tiene nada de esto):
- Violencia, sangre, terror, lenguaje vulgar, contenido sexual, drogas, alcohol o tabaco: **No** (se corta pescado
  en una tabla de cocina; no hay sangre ni violencia).
- Apuestas o juegos de azar, compras dentro del juego, moneda del juego que se compre con dinero real: **No**.
- Interacción entre usuarios, chat, contenido creado por usuarios, compartir la ubicación: **No** (un jugador, sin
  conexión).
- El resultado esperado es "Para todos" / "E" / "PEGI 3".

## Paso 6: el precio
Steamworks → su aplicación → **Precios** (Pricing) → "Proponer precio".
- Precio base: **US$14.99** (la razón está en `docs/TIENDA_STEAM.md`).
- Acepte los precios recomendados de Steam para las demás monedas.
- Descuento de lanzamiento (opcional, se pide aparte en "Descuentos"): 10 % la primera semana.

## Paso 7: instalación, nube y subir el juego (tarea 4)
1. **Instalación → General** → "Agregar nueva opción de inicio":
   - Ejecutable: `FishBusinessSimulator.exe` · Sistema operativo: **Windows** · Arquitectura: **64 bits** ·
     Tipo: "Iniciar (predeterminado)".
2. **SteamPipe → Depots**: el depot que creó Steam (su número es el App ID + 1): idioma "Todos los idiomas",
   sistema operativo **Windows**. Guarde.
3. **Steam Cloud** (opcional pero recomendado: las partidas viajan entre computadores). Steamworks → **Steam Cloud**:
   - Cuota: **2 MB** y **20 archivos**.
   - Activar **Auto-Cloud** con: raíz `WinAppDataRoaming`, subcarpeta `Godot/app_userdata/Fish Business Simulator`,
     patrones `partida_*.json`, `partida_*.json.bak` y `logros.json`, sin subcarpetas. Nada más (las opciones y los
     registros se quedan en cada PC: `docs/STEAM.md`).
4. **Publique** los cambios: **Publicar** → "Preparar para publicar" → "Publicar en Steam" (escriba la frase que pide).
5. **Subir**: doble clic en `steampipe/subir_a_steam.bat` (ver `steampipe/LEEME.md`). Pide el App ID, el depot, el de la
   demo si ya la creó (paso 8) y su usuario; la clave y el código de Steam Guard los pide SteamCMD.
6. En Steamworks → **SteamPipe → Compilaciones**: la compilación nueva → "Establecer compilación en la rama:
   **default**" → Vista previa → Confirmar.

**Si `subir_a_steam.bat` falla** (no se probó en Windows): SteamPipe también deja subir un `.zip` desde el navegador
(SteamPipe → Compilaciones → "Subir" o "Upload a zip"): suba `builds/FishBusinessSimulator.zip` al depot del juego.

## Paso 8: la demo
1. Steamworks → su aplicación → **Paquetes y DLC asociados** → "Crear demo" (o "Demo" → "Crear"). Anote el **App ID de
   la demo**.
2. Su página: Steamworks → la aplicación de la demo → **Editar página de la tienda**. La descripción va en
   `next_fest/RESPUESTAS.md` ("Descripción de la demo"); las imágenes, las mismas del paso 4 (Steam permite usar las
   del juego).
3. **Instalación → General**: ejecutable `FishBusinessSimulatorDemo.exe`, Windows, 64 bits. **SteamPipe → Depots**:
   Windows, todos los idiomas. Publique (como en el paso 7.4).
4. Vuelva a correr `steampipe/subir_a_steam.bat`, esta vez con el App ID de la demo, y marque su compilación en
   "default".

## Paso 9: enviar a revisión y el Next Fest (tareas 3 y 5)
1. **Página "Próximamente"**: Steamworks → su aplicación → "Lista de tareas de la página de la tienda" (Store Page
   checklist) → cuando todo esté en verde → **Enviar a revisión**. Valve tarda de 3 a 5 días hábiles. Con la página
   aprobada, publíquela: "Publicar página como Próximamente". **Las listas de deseados empiezan a sumar ese día.**
2. **La demo**: lo mismo desde la aplicación de la demo (su página y su compilación). Antes del **10 de mayo de 2027**
   y **después de la prueba con personas** (tarea 2 de su lista: es obligatoria antes de este envío).
3. **Next Fest**: Steamworks → "Eventos de Steam" → **Steam Next Fest: June 2027** → "Register" antes del **25 de abril**.
   Las respuestas están en `next_fest/RESPUESTAS.md`.

## Paso 10: el día del lanzamiento
1. La página tiene que llevar al menos **2 semanas** visible como "Próximamente" antes de salir.
2. Steamworks → su aplicación → **Lista de tareas para el lanzamiento** → "Enviar compilación a revisión" (unos días
   antes). Con la aprobación, ponga la fecha y pulse **Lanzar** ese día.
3. Publique el anuncio de `borradores/anuncio_steam.md` (cambie "ya tiene página" por "ya salió") y las publicaciones
   de `borradores/redes.md`.

## Anexo A (opcional): los logros en Steam (unos 30 minutos)
El juego tiene 26 logros que ya funcionan **dentro** del juego. Para que también salgan en Steam hace falta
**GodotSteam**, un complemento gratuito que Claude no pudo bajar (D-343):
1. Instale Godot 4.7.2 (https://godotengine.org) y abra la carpeta del proyecto.
2. Pestaña **AssetLib** → busque "GodotSteam GDExtension" → instale la versión para Godot 4.7.
3. Proyecto → Configuración del proyecto → "Configuración avanzada" → sección **fish_business**:
   `steam_app_id` = su App ID; `steam_app_id.demo` = el de la demo; `steam_full_game_app_id` = el del juego.
4. Editor → Administrar plantillas de exportación → Descargar. Después Proyecto → Exportar → **Windows** y
   **Windows Demo** (sin "Exportar con depuración"). Comprima cada `.exe` en un `.zip` con el mismo nombre que los de
   `builds/` y reemplácelos.
5. En Steamworks → **Estadísticas y logros**: cree los 26 logros con los nombres de API de `docs/STEAM.md`, sus textos
   (`translations/textos.csv`, claves `ACH_…`) y sus íconos (`../logros/NOMBRE.png` y `NOMBRE_bloqueado.png`). Publique.
6. Suba de nuevo con `steampipe/subir_a_steam.bat`.

## Anexo B: si prefiere Acceso Anticipado
El juego está planeado como versión 1.0 (D-341). Si cambia de idea, en "Información básica" marque Acceso
Anticipado: Steam pide responder por qué, qué tiene hoy y cuánto durará. Respuestas cortas: "El juego se puede jugar
completo (los dos actos y el final). Queremos escuchar a los jugadores para pulir el ritmo y la dificultad antes de
la versión 1.0, en unos 6 meses. El precio no subirá."
