# Fish Business Simulator — Documento de Diseño (GDD)

> Documento vivo. Versión 0.1 (Fase 0), actualizado en la Fase 13 con el segundo acto (sección 18). Todo número marcado como *provisional* se ajusta con la hoja de balance.

## 1. Ficha

| Campo | Valor |
|---|---|
| Título | **Fish Business Simulator** (verificar en Steam que no exista otro igual antes de crear la página) |
| Género | Simulador de gestión + renovación |
| Plataforma | PC Windows 10/11 64-bit (Steam). Linux/Steam Deck como extra futuro |
| Motor | Godot 4 (GDScript) |
| Cámara | Primera persona (principal) y tercera persona (alternable) |
| Estilo | Low-poly limpio y luminoso, en la línea de *Supermarket Simulator* (sin copiar sus assets) |
| Modelo de negocio | Juego de pago único en Steam. Sin microtransacciones |
| Idiomas | Español (base) e inglés al lanzamiento |
| Equipo | 2 personas (1 h/día cada una: pruebas, decisiones, arte) + Claude (código, diseño, documentación) |

## 2. Visión

> Empiezas vendiendo pescado con una carretilla en las calles del Área Metropolitana de Bucaramanga y, a fuerza de trabajo, terminas con tu pescadería, tu casa y una empresa que llega hasta los puertos de Noruega.
>
> **Segundo acto** (Fases 13 a 15): con la pescadería terminada te mudas a Noruega, compras una finca con un galpón viejo y una banda que todavía funciona, y levantas, línea por línea, la mayor empresa de pescado del país (sección 18).

## 3. Pilares

1. **Satisfacción**: escamar, filetear, fregar y reparar se siente bien (sonido, animación, partículas, respuesta inmediata).
2. **Progresión visible**: siempre sabes cuál es tu próxima mejora y te falta poco para lograrla.
3. **Economía justa**: el esfuerzo y las buenas decisiones se pagan; no hay grind aburrido.
4. **De la calle al imperio**: cada etapa se siente distinta.
5. **Relajante y accesible**: tutorial gradual, castigos suaves, modo relajado.

## 4. Ambientación

### 4.1 Colombia — Área Metropolitana de Bucaramanga (juego principal)
Ciudad ficticia inspirada en Bucaramanga, Floridablanca, Girón y Piedecuesta. Los nombres de barrios, negocios y personajes son **inventados**; solo se usan nombres de municipios como referencia geográfica.

Detalle importante de ambientación: Santander no tiene mar. El pescado llega del río Magdalena (Barrancabermeja) y de la costa Caribe en camiones refrigerados. Esto justifica el sistema de **mayorista + frescura + hielo**.

Temporadas con impacto en la demanda: **Semana Santa** (pico enorme: llegan más familias, cada cliente pide un pescado más —menos el regateador y la influenciadora—, se busca más bocachico y bagre y el mayorista sube los precios), la **Feria de Bucaramanga** (más gente, más buses de turistas y más ladrones), la **quincena** (el día de pago, cada 15 días: llega más gente y con más ganas de comprar; si cae en una fiesta, gana la fiesta), diciembre/fin de año, puentes festivos y temporada de lluvias. Se anuncian en el resumen unos días antes y en la barra de arriba el día que empiezan (Fase 12, Paso 6).

### 4.2 Noruega (contenido avanzado y segundo acto)
Un puerto pesquero ficticio inspirado en Bergen, con clima frío, auroras, salmón, bacalao (skrei), arenque y cangrejo real. Primero es una zona de calle a la que se viaja con la carretilla, con el permiso de exportación (D-050). Al terminar la pescadería, el jugador compra una **finca** en las afueras y empieza el **segundo acto**: el tycoon de la empresa de pescado (sección 18). La sucursal y la importación a Colombia de la versión 0.1 se reemplazaron por eso (D-260).

## 5. Bucles de juego

| Escala | Bucle |
|---|---|
| Minuto a minuto | Atender cliente → pesar → preparar el corte → cobrar → reponer exhibición/hielo |
| Día | Madrugar al mayorista → comprar según previsión → montar el puesto → vender → cerrar, limpiar, revisar ganancias |
| Semana | Elegir mejoras, pagar gastos, aprovechar eventos y temporadas |
| Largo plazo | Subir de etapa, comprar terreno, renovar, construir, comprar casa, contratar, expandirse a nuevas zonas y a Noruega |

## 6. Etapas del negocio

| # | Etapa | Qué cambia |
|---|---|---|
| 1 | **Carretilla** | Capacidad pequeña, hielo limitado, venta ambulante y permiso municipal |
| 2 | **Triciclo con toldo** | Más capacidad, sombra (más frescura) y acceso a más calles |
| 3 | **Puesto en plaza de mercado** | Ubicación fija, vitrina, clientes habituales y arriendo |
| 4 | **Local propio** | Compra de terreno (menú estilo Sims), renovación (estilo House Flipper) y construcción |
| 5 | **Pescadería grande + casa** | Cámara fría, empleados, inspecciones sanitarias, casa propia |
| 6 | **Distribuidora** | Venta a restaurantes, delivery, sucursales en otras zonas |
| 7 | **Internacional** | Noruega: la calle con la carretilla y, al terminar la pescadería, la finca y la empresa (segundo acto, sección 18) |

## 7. Zonas y clientes

> **Fase 3**: los valores actuales y probados de zonas, clientes, clima y eventos están en [balance/BALANCE.md](balance/BALANCE.md), que es la fuente oficial de números. Esta sección describe la intención de diseño.

### 7.1 Zonas (valores *provisionales*)

| Zona (nombre de trabajo) | Desbloqueo | Flujo base (clientes/h) | Poder adquisitivo | Prefiere |
|---|---|---|---|---|
| Barrio popular "La Esperanza" | Inicio | 8 | Bajo | Mojarra, bocachico, precio bajo |
| Plaza de mercado central | Etapa 2 | 14 | Bajo-medio | Variedad, regateo |
| Casco colonial (Girón) | Etapa 3 | 10 (×2 fines de semana) | Medio | Turistas, pescado frito/preparado |
| Residencial (Floridablanca) | Etapa 4 | 9 | Medio-alto | Filetes limpios, higiene alta |
| Zona comercial | Etapa 5 | 16 | Medio | Rapidez, empacado |
| Zona exclusiva | Etapa 5 + reputación 4★ | 6 | Alto | Salmón, mariscos, cortes premium |
| Puerto noruego | Etapa 7 | 12 | Muy alto | Salmón, bacalao, cangrejo real |

### 7.2 Llegada progresiva
```
clientes_por_hora = flujo_base_zona
                  × mult_reputación   (1★ = 0.5 … 5★ = 2.0)
                  × mult_hora         (mañana alta, mediodía media, tarde baja)
                  × mult_clima        (lluvia 0.6)
                  × mult_temporada    (Semana Santa 2.5)
                  × mult_publicidad   (volantes, letrero, redes)
                  × mult_atractivo    (limpieza + decoración + variedad)
```

### 7.3 Tipos de cliente
| Tipo | Paciencia | Presupuesto | Comportamiento |
|---|---|---|---|
| Vecina habitual | Alta | Bajo | Vuelve si la tratas bien y da propina pequeña |
| Regateador | Media | Bajo | Pide descuento; si aceptas, ganas fidelidad pero menos dinero |
| Turista | Media | Medio | Paga más por preparados |
| Restaurantero | Baja | Alto | Compra por kilos y exige calidad |
| Exigente | Baja | Alto | Revisa frescura e higiene y deja reseña |
| Señora del sancocho | Alta | Medio | Viene por bocachico, bagre o cachama, casi siempre en postas, y deja buena propina |
| Chef de restaurante | Baja | Alto | Pide pargo o corvina en filete y paga hasta un 25 % más; poca paciencia |
| Mercado de la semana | Alta | Bajo | Compra 2 o 3 pescados enteros o limpios para toda la semana |
| Ladrón ocasional | — | — | Evento raro. Se previene con vitrina o empleado |

Satisfacción = f(tiempo de espera, calidad, precio vs. referencia de la zona, higiene, corte correcto). Afecta reputación y propinas.

## 8. Producto: pescado

### 8.1 Especies iniciales (Colombia)
| Especie | Origen | Rareza | Notas |
|---|---|---|---|
| Mojarra roja (tilapia) | Cultivo | Común | La más vendida, barata |
| Bocachico | Río Magdalena | Común | Muchas espinas, ideal para frito |
| Bagre | Río Magdalena | Poco común | Para "viudo" y postas |
| Cachama | Cultivo | Común | Económica |
| Trucha | Cultivo de zona fría | Poco común | Filete |
| Pargo rojo | Costa Caribe | Poco común | Premium para restaurantes |
| Róbalo | Costa | Raro | Caro |
| Sierra / corvina | Costa | Poco común | Postas |
| Camarón | Costa | Poco común | Marisco, requiere más hielo |

Noruega añade: salmón, bacalao (skrei) y caballa en la calle; en la planta del segundo acto, además, arenque, trucha, fletán, gamba nórdica y cangrejo real (D-268).

### 8.2 Frescura y calidad
- Cada pieza tiene un valor de **frescura (100 → 0)** que baja con el tiempo. Con calor baja más rápido; con hielo, vitrina o cámara fría, mucho más lento.
- Calidad: **Fresco (≥80) / Bueno (≥50) / Regular (≥25) / Malo (<25)**. El pescado malo no se debe vender: si alguien lo compra, baja la reputación.
- El hielo es un consumible con costo.

### 8.3 Preparación (minijuegos cortos en primera persona)
1. **Pesar** en la balanza (la precisión mejora con una balanza mejor).
2. **Escamar**: arrastrar el escamador sobre el pescado. Las escamas saltan con partículas y sonido.
3. **Eviscerar/limpiar**.
4. **Cortar** según el pedido: entero, postas, filete o mariposa. Hay una guía de corte; si fallas, desperdicias.
5. **Empacar** con hielo y bolsa.

La calidad del corte y el desperdicio dependen de la herramienta y de la habilidad del jugador.

## 9. Herramientas y mejoras

| Herramienta | Niveles (ejemplo) | Mejora |
|---|---|---|
| Cuchillo | Básico → Cocina → Fileteador → Inoxidable → Profesional | Velocidad, menos desperdicio |
| Escamador | Manual → Cepillo → Eléctrico → Industrial | Velocidad de escamado |
| Balanza | Colgante → Mecánica → Digital → Con impresora de etiquetas | Precisión, confianza del cliente |
| Conservación | Icopor → Nevera portátil → Vitrina refrigerada → Cámara fría | Frescura |
| Tabla | Madera → Polietileno → Mesa de acero | Higiene |
| Uniforme | Ropa común → Delantal → Uniforme completo | Higiene y reputación |
| Vehículo | Carretilla → Triciclo → Puesto → Camioneta de reparto | Capacidad y zonas |

## 10. Economía

- **Moneda**: **dólar (US$)** en todo el juego (Colombia y Noruega).
- Precio de compra en el mayorista: varía cada día ±15 % y depende de la temporada.
- El jugador **fija su precio de venta** por kilo (como en Supermarket Simulator). Cada zona tiene un precio de referencia y, si te pasas mucho, el cliente no compra.
- **Gastos**: permiso municipal, hielo, arriendo, servicios, sueldos e impuestos.
- **Banco** (etapa 4+): préstamo e hipoteca con intereses.
- Objetivos de ritmo (*provisional*):
  - La 1.ª mejora (cuchillo) se compra en ~20 min de juego.
  - El triciclo en ~1,5 h.
  - El primer local en ~5–6 h.
  - La casa en ~10 h.
  - Noruega en ~25–30 h.
  - Medido en la Fase 12 (Paso 5) con el robot de la partida completa, que sigue la lista de misiones como un
    jugador nuevo: el local en unas 2 h (día 10 a 13), la pescadería abierta en 3 a 3,5 h (día 18 a 20), la casa
    en unas 6,5 h (día 37) y Noruega en unas 10 h (día 55 o 56), con tres semillas. Contando todas las novedades,
    algo nuevo cada 10 u 11 minutos y ningún tramo de más de 45 minutos; contando solo lo nuevo, cada 15 o 16
    minutos, con algunos ahorros de 48 a 64 minutos (ver `docs/balance/RITMO.md`). La partida a Noruega quedó
    más corta que la meta de arriba: se prefirió quitar esperas a estirarla con ahorros sin nada en medio (D-196).

## 11. Renovación y limpieza (inspirado en House Flipper)
- Los locales y casas en venta pueden estar **abandonados**: son más baratos, pero hay que arreglarlos.
- **Limpiar**: manchas, basura, moho, telarañas, vidrios sucios y mal olor (con indicador visual).
- **Reparar**: tuberías, cableado, paredes, piso, puertas, ventanas y techo (minijuegos de 10 a 40 s).
- **Remodelar**: demoler paredes, pintar, enchapar, cambiar piso.
- **Lista de tareas** con % de avance. Al completarla, el local sube de valor y de atractivo.
- **Antes / después** con una foto automática al terminar.

## 12. Compra de terreno y construcción (inspirado en Los Sims 4)
- Menú **"Mapa del barrio"**: vista aérea de la zona con lotes marcados. Al pasar el ratón por un lote se ve su ficha con tamaño, precio, tipo (comercial/residencial), estado (vacío/abandonado/listo), flujo de clientes estimado e impuesto. Tiene botón **Comprar**.
- **Modo construir**: cámara aérea libre, rejilla, paredes, pisos, techos, puertas y ventanas.
- **Modo comprar/decorar**: catálogo por categorías (refrigeración, exhibición, preparación, caja, decoración, letreros) con vista previa y rotación.
- Normas: zonas de preparación, almacén, atención y baño. Las inspecciones sanitarias evalúan la distribución y la limpieza.

## 13. Casa propia
- Se compra en un terreno residencial con el mismo menú, y se renueva y decora igual.
- Necesidades simples: **energía** y **ánimo** (sin hambre ni baño, para no agobiar). Dormir bien en una buena cama da un bono de velocidad al día siguiente.
- Se puede cocinar el pescado propio para obtener bonificaciones temporales.

## 14. Controles (PC)
| Acción | Teclado/ratón | Mando |
|---|---|---|
| Moverse | WASD | Stick izq. |
| Mirar | Ratón | Stick der. |
| Interactuar / usar herramienta | Clic izq. / E | A / RT |
| Acción secundaria | Clic der. | LT |
| Cambiar cámara 1.ª/3.ª | V | Y |
| Inventario / tablet de gestión | Tab | Select |
| Modo construir | B | — |

## 15. Estilo visual y audio
- Referencia: *Supermarket Simulator* (Nokta Games). Usa low-poly semirrealista y limpio, con colores saturados suaves, iluminación brillante y amable, interfaz clara con iconos grandes y la primera persona como protagonista. **No se copia ningún asset, logo ni interfaz exacta.**
- Ambiente colombiano: fachadas coloridas, toldos, motos, música ambiental tropical suave (licencia libre).
- Ambiente noruego: casas de madera de colores, nieve y muelles.
- Audio de alta prioridad: escamado, corte, hielo, caja registradora y bullicio de mercado.

## 16. Requisitos técnicos

| | Mínimo | Recomendado (equipo de desarrollo) |
|---|---|---|
| SO | Windows 10 64-bit | Windows 10/11 64-bit |
| CPU | i5-3550 / Ryzen 5 2500X | i7-11400H |
| RAM | 8 GB | 16 GB+ |
| GPU | GTX 1050 / R9 270X | RTX 3050 4 GB |
| Gráficos | Vulkan o DirectX 12 (ver DECISIONES D-007) | — |
| Objetivo | 60 FPS en calidad Baja a 1080p (30 FPS como piso absoluto) | 60 FPS en Alta a 1080p |

Presupuesto técnico: modelos low-poly, texturas ≤1K (atlas), máximo ~150 NPC simultáneos en la zona más grande, LOD y oclusión, e iluminación principalmente horneada o simple.

## 17. Alcance

**MVP / Acceso Anticipado (Fases 1 a 7)**: etapas 1 a 5, cuatro zonas de Colombia, ~10 especies, herramientas, renovación, compra de terreno, construcción, casa, guardado, español e inglés.

**Lanzamiento 1.0 (Fases 8 y 9)**: empleados, delivery, distribuidora, zonas restantes, Noruega, misiones, logros de Steam y pulido.

**Segundo acto (Fases 13 a 15)**: el tycoon de Noruega (sección 18).

**Versión 1.0 (Fase 16)**: el arte final de la planta (Conveyor Kit y Factory Kit de Kenney, CC0), el montacargas del
surtidor y las gaviotas, la ayuda del segundo acto, la tienda y el kit de pruebas con la finca, la versión 1.0.0 con
sus notas y la exportación de prueba ([fases/FASE_16.md](fases/FASE_16.md); decisiones D-309 en adelante).

**Fuera de alcance**: multijugador, versión móvil y DLC.

## 18. Segundo acto: la empresa de pescado en Noruega (Fases 13 a 15)

> Diseño completo y números provisionales en [fases/FASE_13.md](fases/FASE_13.md); lo que sigue en
> [FASE_14.md](fases/FASE_14.md) y [FASE_15.md](fases/FASE_15.md). Decisiones D-260 a D-308.

- **La llegada**: con la pescadería abierta y el permiso de Noruega se ofrece la finca (*prov.* $2.000). Comprarla
  es mudarse (el viaje es de ida). La pescadería queda con un encargado que manda una remesa cada noche y se puede
  vender. Se conservan el dinero (en dólares), los logros, los récords, el libro de cuentas y las herramientas del
  jugador.
- **La banda industrial**: en el centro de la finca, una banda con estaciones en orden (recepción y pesaje,
  eviscerado, corte, la máquina de la especie y empaque). En la banda viajan bandejas (una bandeja, una caja). Al
  principio el jugador hace todo a mano (mirar la estación y mantener pulsado) y la primera caja se vende en menos de
  un minuto; después contrata operarios que trabajan cada estación, y cada contratación y cada mejora le quita una
  tarea. Los cuellos de botella se ven: bandejas acumuladas y un letrero naranja con ícono.
- **Una máquina por especie**, en ocho líneas fijas de especies noruegas: la enlatadora de la caballa, el marinado
  en frascos del arenque, el secadero y saladero del bacalao, el ahumadero de la trucha, la fileteadora con rayos X
  del salmón, la sierra del fletán, el cocedor y la peladora de la gamba y los tanques del cangrejo real.
- **La empresa crece por etapas**, cada una con su puerta y su precio a la vista: galpón en la finca, nave, planta
  con muelle, complejo industrial, flota y acuicultura y exportadora. El final es "la mayor empresa de pescado de
  Noruega", con una escena de cierre y el modo infinito; se puede vender la empresa y volver a empezar desde la finca
  con socios que suben las ganancias.
- **Las etapas de la Fase 14** (números medidos, D-284): la **nave** ($20.000: bacalao y trucha, la subasta del puerto
  con precios que cambian cada día, pescado de primera ×2 y ejemplares trofeo ×5, el surtidor con su montacargas),
  la **planta con muelle** ($120.000: salmón y fletán, un pedido por día con +25 % por caja y a veces el restaurante
  con estrella ×3 por filete muy fresco, la inspección que da el sello de calidad +10 % y la marca) y el **complejo
  industrial** ($600.000: gamba y cangrejo real, el jefe de planta con operarios ×1,5 y días que lleva él, y el
  laboratorio de frío, empaque y automatización). Cada línea suelta subproductos (aceite, huevas, piel, harina) que se
  venden solos cada noche. La **libreta** junta las 8 especies en sus 3 grados y las 8 máquinas (cada casilla nueva da
  un premio). En la finca: **velocidad del juego** ×1 a ×3, **vista desde arriba** sin techos (B) e "ir a la línea".
  Ritmo medido: la nave hacia el día 11 de la finca, la planta hacia el 30, el complejo hacia el 49 y la línea 8 hacia
  el 56 (unas 10 horas).
- **La mayor empresa de Noruega (Fase 15)**: con las ocho líneas, la **flota y la acuicultura** ($6.000.000: barcos que
  pagan más las cajas de las líneas de pesca hasta la cuota del día y jaulas que suben la trucha y el salmón) y la
  **exportadora** ($15.000.000: rutas a Japón, España y Estados Unidos con sus barcos de carga). Las **temporadas de la
  planta** (sol de medianoche, skrei, gamba, noche polar con auroras y cangrejo real) cambian qué paga más. **El
  final**: con la exportadora, un día de $7.500.000 de ganancia es "la mayor empresa de pescado de Noruega", con una
  escena de cierre que sale una vez; después se sigue jugando (modo infinito). Desde el complejo se puede **vender la
  empresa a los socios** y volver a empezar en la finca: cada socio suma un 2 % al precio de cada caja (D-296 a D-300).
  Ritmo medido: la flota hacia el día 59 de la finca, la exportadora hacia el 69 y el final hacia el 78.
- **Tableros por línea** con cada mejora en "antes → después" (valor de la caja, velocidad de los operarios y de la
  máquina, cuarto frío) y los camiones por hora para toda la planta. Ganancia por caja ×2 en cada línea nueva.
- **Sin** averías, energía como recurso, ganancias mientras no se juega ni nada que pida apretar más. Pago único: todo
  se gana jugando (D-010).
