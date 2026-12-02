# Cómo revisar y probar el juego (guía para el equipo)

No hace falta saber programar. Su trabajo es **jugar, observar y contarme**.

## A. Preparación (una sola vez, ~30 minutos)

1. **Cuenta de GitHub**: cada uno debe tener una (gratis) en github.com.
2. **Conectar GitHub con Claude**: en https://claude.ai/connect-github conecte su cuenta e instale la app de Claude en el repositorio.
3. **Crear el repositorio** (solo uno de los dos):
   - En GitHub: botón **New repository** → nombre `fish-business-simulator` → **Private** → *Create* (vacío, sin README).
   - En **Settings → Collaborators**, invite a la otra persona.
   - Envíeme el nombre exacto, por ejemplo `su-usuario/fish-business-simulator`.
4. **Instalar GitHub Desktop** (desktop.github.com). Sirve para descargar el proyecto sin usar comandos.
   - *File → Clone repository* → elija el repositorio → elija una carpeta (por ejemplo `Documentos\FishBusiness`).
5. **Instalar Godot 4.7.2** (versión estándar, **no** la .NET). Puede bajarlo de https://godotengine.org/download/archive/4.7.2-stable/ (Windows 64-bit) o directamente de GitHub: https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_win64.exe.zip. Descomprima el .zip: no se instala, es un solo .exe. Ambos deben usar exactamente esta versión.

## B. Cada vez que yo entregue algo

1. En **GitHub Desktop**:
   - Arriba elija la **rama** que le indique (por ejemplo `fase-1`).
   - Pulse **Fetch origin** y luego **Pull**.
2. Abra **Godot** → **Importar** → busque `project.godot` dentro de la carpeta → *Abrir*.
   - La primera vez tarda un poco porque importa los archivos.
3. Pulse **F5** (o el botón ▶ de arriba a la derecha) para jugar.
4. Siga la **lista de pruebas** que le daré en cada entrega. Marque ✅ o ❌ en cada punto.
5. Si algo falla:
   - Tome una **captura de pantalla** con `Win + Shift + S`.
   - Para un video corto, use `Win + G` (barra de juegos de Windows).
   - Si hay error, abra en Godot el panel de abajo **"Depurador" → "Errores"**, haga clic derecho → copiar, y péguemelo.

## B2. La partida guardada
- El juego se guarda solo **cada noche** (al pulsar "Dormir").
- Para empezar de cero: menú principal → **Nueva partida** → confirmar.
- Archivo en Windows: `%APPDATA%\Godot\app_userdata\Fish Business Simulator\partida_1.json` (y `partida_2.json`, `partida_3.json` para las otras ranuras). Si algo falla al cargar, envíeme ese archivo.

## C. Cómo reportarme (copie y llene esta plantilla)

```
FASE: 
QUIÉN PROBÓ: 
PC: (la suya / la del compañero)
FPS promedio que vi: 

LISTA DE PRUEBAS:
1. ✅/❌ ...
2. ✅/❌ ...

ERRORES (uno por uno):
- Qué hice: 
- Qué esperaba: 
- Qué pasó: 
- Captura/error copiado: 

DIVERSIÓN (1 a 5): 
Lo que más me gustó: 
Lo que me aburrió o confundió: 
Ideas: 

¿APRUEBO LA FASE? Sí / No (qué falta)
```

## D. Reparto sugerido entre los dos

| Persona A | Persona B |
|---|---|
| Juega y llena la lista de pruebas | Juega sin leer las instrucciones (así se prueba si el juego se entiende solo) |
| Revisa números: precios, tiempos, dificultad | Revisa lo visual: estilo, colores, assets, que se parezca a la referencia |
| Busca assets de modelos 3D | Busca sonidos y música |

**Consejo**: si alguno de los dos tiene acceso a un PC más débil (parecido a una GTX 1050), pruebe también ahí. Esa es la prueba de los requisitos mínimos.

## E. Qué revisar en la FASE 0 (ahora)

1. Lea `docs/GDD.md`. ¿Es el juego que imagina? Anote lo que cambiaría.
2. Lea `docs/DECISIONES.md` (todas aprobadas el 2026-12-01).
3. Moneda: dólar (US$) — aprobada (D-011).
4. Revise `docs/ROADMAP.md`. ¿El orden de las fases le parece bien?
5. Busque en Steam "Fish Business Simulator" para ver si ya existe un juego con ese nombre.
