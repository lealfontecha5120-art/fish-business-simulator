# Agregar modelos 3D gratuitos (CC0) al juego

Hoy todo se dibuja con figuras hechas dentro del proyecto: personas, pescados, muebles y edificios. No hay problemas de licencia. Para que se vea más profesional, el juego ya acepta **modelos 3D de packs gratuitos** sin programar nada.

## Packs recomendados (licencia CC0: uso comercial libre, sin pedir permiso)
| Pack | Para qué | Enlace |
|---|---|---|
| Kenney – Furniture Kit | Muebles de la casa (cama, sofá, televisor, cocina) | https://kenney.nl/assets/furniture-kit |
| Kenney – Food Kit | Pescados y comida | https://kenney.nl/assets/food-kit |
| Kenney – Mini Characters | Clientes, empleados e inspector | https://kenney.nl/assets/mini-characters-1 |
| Kenney – City Kit (Commercial) | Edificios de las zonas | https://kenney.nl/assets/city-kit-commercial |
| Quaternius – Ultimate Fish Pack (o similar) | Pescados más detallados | https://quaternius.com |

Desde este entorno no pude descargarlos: el sistema de permisos lo bloqueó. Ustedes los pueden bajar desde su navegador en un minuto.

## Cómo agregarlos
1. Descarguen el `.zip` del pack desde su navegador y descomprímanlo.
2. Copien la carpeta de modelos (los archivos **`.glb`**) dentro del proyecto, en `assets/models/<nombre-del-pack>/`. Por ejemplo, `assets/models/kenney_furniture/`.
3. Agreguen una línea en `docs/CREDITOS.md` con el pack, el autor, el enlace y la licencia (CC0).
4. Abran Godot, esperen a que importe y conecten cada modelo así:
   - **Muebles**: abran `data/furniture/<mueble>.tres` (por ejemplo `sofa.tres`).
     - En el Inspector, arrastren el `.glb` a **Model Scene**.
     - En **Model Size** pongan lo que mide el modelo en metros (ancho, alto, fondo). Así se ajusta a su espacio en la rejilla.
   - **Clientes**: abran `data/customers/<tipo>.tres` y agreguen uno o varios `.glb` en **Model Scenes**. Debe medir unos 1.7 m y mirar hacia −Z. Si hay varios, cada cliente sale con uno al azar.
   - **Pescados**: abran `data/species/<especie>.tres` y pongan el `.glb` en **Model Scene**. Debe medir 1 m de largo y la cabeza mirar hacia −X; el juego lo escala al tamaño de la especie. Las postas, los filetes y los empaques se siguen dibujando con figuras.
5. Prueben con **F6**. Si algo queda girado o del tamaño equivocado, me dicen el pack y lo ajusto.
6. En GitHub Desktop: **Commit** y **Push**. Así, en la próxima sesión, puedo terminar de conectar todo y ajustar escalas y colores.

**Otra opción**: suban los `.zip` al repositorio, en una carpeta `assets/descargas/`, y me piden que los conecte yo.
