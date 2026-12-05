# La prueba con personas: el paquete

Todo lo de esta carpeta es para la prueba de una hora con 5 personas (la tarea del dueño antes de enviar la demo a
revisión). La guía completa está en [`docs/PRUEBAS_JUGADORES.md`](../../PRUEBAS_JUGADORES.md); esto es lo práctico.

## Preparar (10 minutos)
1. Descomprima `marketing/paquete_steam/builds/FishBusinessSimulator.zip` en una carpeta del computador de la prueba
   (no hay que exportar nada). Si el juego ya se abrió en ese computador, borre su carpeta para que salga como la
   primera vez: `%APPDATA%\Godot\app_userdata\Fish Business Simulator\`.
2. Imprima un [`FORMULARIO.md`](FORMULARIO.md) por jugador (o ábralo en el celular).
3. Tenga un reloj a la vista. Si el jugador deja, grabe la pantalla con `Win + G`.

## Durante
Siga la sección 2 de la guía: observar sin ayudar, que diga en voz alta lo que piensa, F8 si encuentra un error. Al
empezar, el juego pregunta "¿Nos ayuda a mejorar el juego?": si el jugador dice que sí, queda el registro de la sesión.

## Después: dónde dejar los resultados
Una carpeta por fecha y, dentro, una por jugador (el nombre que quiera, sin apellidos):

```
docs/beta/personas/2027-04-10/ana/
    FORMULARIO.md            (o una foto de la hoja)
    sesion_2027-04-10_15-02.txt   (de la carpeta "registro" del juego, si el jugador dejó copiarla)
    reporte_.../             (cada F8, si hubo)
    prueba_<fecha>.txt       (la Prueba de rendimiento, de la carpeta "rendimiento")
```

Súbalos al repositorio (o páseselos a Claude en la próxima sesión). Claude corre
`python3 tools/prueba_personas/resumir_sesiones.py docs/beta/personas/2027-04-10` (escribe `RESUMEN.md` en esa
carpeta: primera venta, atascos y dónde, flechas, F8 y en qué momento cerró cada uno) y convierte lo que se repite en
problemas de `docs/beta/PROBLEMAS.md`. **Lo que dicen las personas manda sobre los robots.**

Nada de esto se envía por internet: los archivos los copia usted, con permiso de cada jugador.
