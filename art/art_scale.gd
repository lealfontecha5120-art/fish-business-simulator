class_name ArtScale
## Tabla de escala del arte (docs/ESTILO.md, sección 4.2). 1 unidad = 1 metro.
## Todo modelo nuevo (propio o de un pack) se calibra a estas medidas. Las pruebas de la
## Fase 11 revisan que puertas y techos las cumplan y que se pueda pasar por todas las puertas.

## Altura de los ojos del jugador (la cámara de primera persona).
const EYE_HEIGHT := 1.6
## Estatura de las personas: varía entre estas dos (la cápsula de choque no cambia).
const PERSON_MIN := 1.55
const PERSON_MAX := 1.85
## Puerta sencilla (alto x ancho del hueco) y ancho de la puerta doble (locales).
const DOOR_HEIGHT := 2.1
const DOOR_WIDTH := 0.9
const DOUBLE_DOOR_WIDTH := 1.6
## Ventana (ancho x alto) y altura del alféizar desde el piso.
const WINDOW_SIZE := Vector2(1.2, 1.0)
const WINDOW_SILL := 0.9
## Alto de cada planta de una casa o edificio, y del techo de los interiores.
const STOREY := 3.0
const CEILING := 3.0
## Mostrador o mesa de preparación.
const COUNTER := 0.95
## Vitrina (mínimo y máximo).
const DISPLAY_MIN := 1.1
const DISPLAY_MAX := 1.2
## Nevera (mínimo y máximo).
const FRIDGE_MIN := 1.9
const FRIDGE_MAX := 2.0
## Superficie de la carretilla: ancho x fondo, y su altura.
const CART_SURFACE := Vector2(1.0, 0.8)
const CART_HEIGHT := 0.95
## Rejilla del modo construir (no cambia).
const GRID := 0.5
