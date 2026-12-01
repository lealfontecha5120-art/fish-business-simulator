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

Si el `.exe` no muestra el ícono del pez: **Editor → Configuración del editor → Exportar → Windows → rcedit**. Ahí se indica dónde está `rcedit.exe` (programa gratuito de Electron en GitHub). Esto no afecta al juego, solo al ícono del archivo.

## Prueba en el PC mínimo (pendiente desde la Fase 1)
Requisito mínimo: i5-3550 / Ryzen 5 2500X, 8 GB, GTX 1050 / R9 270X.
1. Abran el `.exe` en el PC más débil que tengan.
2. **F3** muestra los FPS. Prueben la calidad **Baja**, **Media** y **Alta** (Esc → Opciones).
3. Anoten los FPS en la calle (barrio y plaza), en la pescadería con clientes y en Noruega.
4. Si con calidad Baja no llega a 60 FPS, me pasan los números y lo optimizo.

## Qué pasa con tarjetas viejas
El juego usa Vulkan o DirectX 12. Si la tarjeta de video no los soporta, por ejemplo algunas AMD R9 270X, **cambia solo a OpenGL 3.3** (opción `rendering/rendering_device/fallback_to_opengl3`). Se ve un poco más simple, pero funciona.
