# Fase 20: la tienda, el tráiler y la demo del Next Fest (aspecto 5)

> Cuarta fase del modo autónomo. Rama `fase-20`, que sale de `fase-19`. Toma de `docs/beta/PROBLEMAS.md` lo de la
> tienda, el tráiler y la demo (P-03, P-15 a P-19, P-30, P-31, P-48 y P-51) y arma el paquete de Steam
> (`marketing/paquete_steam/`). Las reglas de siempre: pruebas en verde con pruebas nuevas para lo nuevo, todas las
> vistas bajo 450 llamadas de dibujo, las partidas de las Fases 10 a 16 cargan, textos en español e inglés, solo
> licencias CC0, CC-BY u OFL (anotadas en `docs/CREDITOS.md` antes de usarlas), contenido congelado. Todo lo que se mide
> con "jugadores" o "jurado" es **simulado** (robots y agentes que no hicieron el trabajo). **Nada se publica**: se
> redacta y se deja listo; el dueño publica.

## Resumen para el dueño

**Estado: en curso.** Esta fase deja lista la vitrina del juego:
- la demo para el Steam Next Fest de junio de 2027 (7 días del primer acto), exportada y probada;
- un tráiler de unos 50 segundos grabado con el juego;
- las cápsulas (las imágenes de la tienda), las capturas y los textos de la página en español e inglés;
- la carpeta `marketing/paquete_steam/` con la guía paso a paso para llenar Steamworks copiando y pegando, y los
  borradores de anuncios, redes, correos y kit de prensa (sin enviar).

**Qué tiene que hacer usted ahora**: nada.

## Las fechas del Next Fest (verificadas el 4 de diciembre de 2026)

La página de Steamworks (`partner.steamgames.com`) no se pudo abrir desde el servidor de trabajo (está fuera de la red
permitida); las fechas salen de una búsqueda en la web que cita esa página y de sitios de noticias:

| Qué | Fecha | Fuente |
|---|---|---|
| Steam Next Fest de junio de 2027 | Del 14 de junio (10:00, hora del Pacífico) al 21 de junio | Steamworks, página "Steam Next Fest: June 2027" (citada por el buscador) |
| Inscribirse | Hasta el 25 de abril de 2027, 23:59 (hora del Pacífico) | La misma página |
| Demo y página "Próximamente" a revisión, para salir en la vista previa para la prensa | 17 de mayo de 2027 | KeenGamer y Steam Page Analyzer (una tercera fuente dice 10 y 24 de mayo) |
| Todo lo que pide el festival | 31 de mayo de 2027 | KeenGamer y Steam Page Analyzer |
| Vista previa para la prensa | Desde el 3 de junio de 2027 | KeenGamer y Steam Page Analyzer |
| Shop Keeper Fest 2027 (fiesta temática de tiendas) | Del 25 de enero al 1 de febrero de 2027 | PC Gamer y otros (calendario de Valve de la primera mitad de 2027) |

- Enlaces: https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027 (oficial),
  https://www.keengamer.com/articles/news/valve-cancels-the-february-2027-steam-next-fest/,
  https://www.steampageanalyzer.com/blog/steam-next-fest-february-2027,
  https://www.pcgamer.com/games/steam-reveals-all-the-sale-dates-and-themed-events-for-the-first-half-of-2027/ y
  https://partner.steamgames.com/doc/marketing/upcoming_events/themed_sales/shop_keep_2027 (oficial, Shop Keeper Fest).
- El Next Fest de febrero de 2027 se canceló; el de junio sigue en pie, pero un medio pide tomar sus fechas como
  provisionales. **El dueño debe confirmarlas en Steamworks** al entrar (la guía lo dice en su primer paso).
- Solo entran juegos sin lanzar: el juego no puede salir antes del 14 de junio de 2027 (con el lanzamiento hacia
  septiembre, no hay problema).
- **Shop Keeper Fest**: cae del 25 de enero al 1 de febrero de 2027 y pide una página de Steam ya publicada. El dueño no
  tiene todavía la cuenta de Steamworks (y la página tarda en revisarse), así que lo más probable es que no alcance. Las
  respuestas quedan escritas por si se abre otra fiesta de tiendas más adelante.

## La meta (sección 5 del encargo)

| # | Aspecto | Meta | Cómo se mide |
|---|---|---|---|
| 5 | Tienda | Tráiler de unos 50 s grabado; cápsulas, capturas y textos aprobados por el jurado; un subagente que no conoce el juego dice de qué trata viendo solo la cápsula principal | El tráiler en MP4 (duración, sonoridad, tomas); el jurado (reseñador de Steam, jugador nuevo, traductor de inglés) aprueba con 4 de 5 o más; la prueba de la cápsula con un agente nuevo que solo ve la imagen |

## Los problemas que toma (de `docs/beta/PROBLEMAS.md`)

| ID | Pts | Problema | Paso |
|---|---|---|---|
| P-03 | 9 | El segundo acto se ve de prototipo (exportadora vacía, montañas lisas, aurora como mancha, muelle de cajas, líneas iguales desde arriba) | 2 |
| P-15 | 6 | El fin de la demo vende un juego más chico (16 logros, sin la finca) | 3 |
| P-16 | 6 | ¿Acceso anticipado o 1.0? Cada documento dice otra cosa | 1 |
| P-17 | 6 | El tráiler esconde la mitad del juego y no muestra el trabajo | 4 |
| P-18 | 6 | Capturas sin acción ni interfaz; cápsulas con el logo pegado sobre una captura | 5 |
| P-19 | 6 | La página promete lo que no se ve, está en Markdown y tiene notas internas | 6 |
| P-30 | 4 | La demo promete la plaza, pero casi nadie llega en 7 días | 3 |
| P-31 | 4 | El rendimiento nunca se midió en un PC real ni en una Steam Deck | 7 (`tools/medir_mi_pc.bat`) |
| P-48 | 3 | Dólares en Bucaramanga: nada lo explica | 6 |
| P-51 | 2 | La Prueba de rendimiento muestra la finca también en la demo | 3 |

## Pasos

| Paso | Qué | Cómo se sabe que está hecho |
|---|---|---|
| 0 | **Medir antes**: la prueba de la cápsula principal con un agente que no conoce el juego; la demo exportada con su prueba de humo y los perfiles en sus 7 días; el estado del tráiler y de la página | Los números en "Mediciones" |
| 1 | **Acceso anticipado o 1.0 (P-16)**: elegir una, con su decisión, y decirla igual en la página, las notas, el tráiler y el menú | Una búsqueda en el repositorio no encuentra la otra |
| 2 | **Arte del segundo acto para la vitrina (P-03)**: la exportadora llena, montañas con forma, aurora en cortinas, el muelle con grúas, cada línea con su color; solo CC0 o hecho en el proyecto | Capturas antes y después; la finca bajo 450 llamadas de dibujo |
| 3 | **La demo (P-15, P-30, P-51)**: el cierre nombra los 26 logros y el segundo acto; la plaza al alcance en 7 días o el texto que no la prometa; la Prueba de rendimiento sin la finca en la demo; exportada y con su prueba de humo | Pruebas y la prueba de humo de "Windows Demo"; los perfiles en 7 días |
| 4 | **El tráiler (P-17)**: guion nuevo con la finca y con tomas jugando de verdad (las manos, la plata en el HUD, construir, los sonidos del juego); grabado con el Movie Maker de Godot y montado con ffmpeg; unos 50 s | El MP4 en español y en inglés, su duración y su sonoridad medidas, y una tira de cuadros revisada |
| 5 | **Capturas y cápsulas (P-18)**: capturas con interfaz y por idioma, la tabla a mitad del trabajo, la finca en su mejor luz; una cápsula armada a propósito (escena del juego con espacio para el logo); todos los tamaños que pide Steam | La revisión visual de cada imagen y la prueba de la cápsula |
| 6 | **Los textos de la página (P-19, P-48)**: reescritos en español e inglés, sin promesas que no se ven, en BBCode, con los precios en dólares explicados | El jurado (reseñador y traductor) |
| 7 | **El paquete de Steam** (`marketing/paquete_steam/`): la guía paso a paso, las imágenes, el tráiler, las capturas, los íconos de los logros, la configuración de SteamPipe para el juego y la demo, las respuestas para el Next Fest, los borradores (anuncio, 10 publicaciones con su clip, correo a creadores en español y en inglés, kit de prensa en HTML) y `tools/medir_mi_pc.bat` (P-31) | Cada archivo de la lista de la sección 7 del encargo existe y el jurado lo revisó |
| 8 | **Jurado**: reseñador exigente de Steam, jugador nuevo (la cápsula sola y después la página), traductor nativo de inglés; hasta 3 rondas | 4 de 5 o más; la prueba de la cápsula acierta |
| 9 | **Cierre**: este documento, `docs/beta/PROBLEMAS.md`, `docs/DECISIONES.md`, la hoja de ruta y `docs/ESTADO_AUTONOMO.md` | Subido a `fase-20` |

## Mediciones (todas simuladas)

(Se llenan en el Paso 0 y al final.)

## Lo hecho

(Se llena paso a paso.)

## Pendiente
- Todo (la fase recién empieza).
