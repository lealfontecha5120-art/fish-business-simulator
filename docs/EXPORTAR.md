# Exportar el juego para Windows (un .exe que se abre sin Godot)

La configuración ya está lista en `export_presets.cfg` con dos versiones:
- **Windows**: el juego completo → `builds/windows/FishBusinessSimulator.exe`.
- **Windows Demo**: la demo (7 días, barrio y plaza) → `builds/windows_demo/FishBusinessSimulatorDemo.exe`.

La carpeta `builds/` no se sube a GitHub (es muy pesada). Si quieren compartir el juego, compriman la carpeta y súbanla aparte.

## Pasos (la primera vez)
1. Abran el proyecto en Godot 4.7.2.
2. Menú **Editor → Administrar plantillas de exportación** → **Descargar e instalar**. Es una sola vez por computadora y pesa cerca de 1 GB.
3. Menú **Proyecto → Exportar**. Elijan **Windows** (o **Windows Demo**).
4. Pulsen **Exportar proyecto**, quiten la marca de **"Exportar con depuración"** y guarden. Sale un solo archivo `.exe`, con el juego dentro.
5. Copien el `.exe` a otra computadora y ábranlo. No necesita instalar nada.

El ícono del pez queda dentro del `.exe` sin hacer nada más: Godot 4.7 lo pone solo (ya no hace falta `rcedit`).

**No cambien** la opción *Proyecto → Configuración del proyecto → Editor → Exportar → Convertir recursos de
texto a binario* (está apagada a propósito). Si se enciende, la paleta de colores (`art/palette.tres`) pierde
sus datos al exportar y en el `.exe` todo lo que la usa sale de color magenta (D-214).

## Prueba de humo del juego exportado
Antes de compartir un `.exe`, comprueben que el juego exportado abre todos sus lugares sin errores. Desde la
carpeta del proyecto, en Linux o en la terminal de Git en Windows (necesita `godot` en la ruta):

```bash
tools/exportar/prueba_humo.sh
```

Exporta el paquete de la versión **Windows** (o la que se le pase, por ejemplo `"Windows Demo"`), lo abre
sin ventana con el menú y cada lugar del juego, y dice `OK` o `FALLA` en cada uno. Termina con
"Todo abre sin errores." si está bien.

## Prueba en el PC mínimo (pendiente desde la Fase 1)
Requisito mínimo: i5-3550 / Ryzen 5 2500X, 8 GB, GTX 1050 / R9 270X.
1. Abran el `.exe` en el PC más débil que tengan.
2. **F3** muestra los FPS. Prueben la calidad **Baja**, **Media** y **Alta** (Esc → Opciones).
3. Anoten los FPS en la calle (barrio y plaza), en la pescadería con clientes y en Noruega.
4. Si con calidad Baja no llega a 60 FPS, me pasan los números y lo optimizo.

## Qué pasa con tarjetas viejas
El juego usa Vulkan o DirectX 12. Si la tarjeta de video no los soporta, por ejemplo algunas AMD R9 270X, **cambia solo a OpenGL 3.3** (opción `rendering/rendering_device/fallback_to_opengl3`). Se ve un poco más simple, pero funciona.
