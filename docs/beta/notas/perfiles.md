# Lo que muestran los seis perfiles (simulados), primer acto

> **Simulado**: son robots con perfiles (`tests/perfiles.gd`) que juegan en las escenas de verdad, 120 días cada uno.
> Los registros están en `docs/beta/perfiles/`. Los tramos sin novedad se recontaron desde la lista de novedades de
> cada registro (el registro de estas corridas, hecho antes de un arreglo del Paso 6, sumaba tramos repetidos).

## Resumen por perfil (120 días)

| Perfil | Seg. por pescado | Primera venta | Clientes perdidos (días 11 a 60) | Reputación el día 60 | Hasta dónde llegó | Tramo más largo sin novedad |
|---|---|---|---|---|---|---|
| Novata casual | 12 | 1,3 min | 45 % | 0,05 | Primera mejora (día 82) | 400 min (más uno de 328 a mitad del acto) |
| Jugador de simuladores | 6 | 0,6 min | 5 % | 1,70 (cayó de 5 a 0 sin plata) | Casa propia (día 42) | 598 min (el final, sin plata) |
| Impaciente | 5 (deja ir 25 %) | 0,5 min | 27 % | 1,31 | Triciclo (día 54) | 673 min (el final) |
| Solo mando | 8 | 0,6 min | 19 % | 1,23 | Triciclo (día 29) | 788 min (de la hora 6:33 a la 19:41) |
| Steam Deck | 8 | 0,6 min | 20 % | 1,64 | Triciclo (día 24) | 841 min (de la hora 6:44 a la 20:45) |
| Completista | 7 (sin errores de precio) | 0,6 min | 8 % (15 % hasta el día 30) | 5,00 | Noruega (día 71, a las 12:41 de juego) | 97 min (hasta "Su propio local") |

## Lo que se encontró

- [ALTA, siempre para quien vaya a 8 s por pescado y se equivoque un poco] **El pozo de la reputación: los jugadores
  lentos nunca llegan al local.** Cada cliente que se cansa de esperar quita 0,1 de reputación; cada venta da entre 0,01 y 0,025.
  Si se va más o menos 1 de cada 7 clientes, la reputación baja sin parar. Los perfiles Solo mando y Steam Deck (8 s
  por pescado, sin dejar ir a nadie a propósito) pierden entre el 15 y el 20 % de los clientes en la plaza; su
  reputación baja de 4 a 1,2–1,6 y el local pide 3: se quedan con el triciclo desde el día 24 o 29 hasta el 120, con
  unos $2.800 en el bolsillo el día 120 (el local cuesta $400) y 13 horas sin nada nuevo. La novata (12 s) pierde el 45 % y queda en 0. El completista (7 s, sin errores de precio) pierde el 15 % hasta el día 30 y aun así sube a 4,2: el borde está entre
  7 y 8 s por pescado con un 5 % de errores. El robot de balance de siempre va a 4 s por pescado: el juego solo se probó a un ritmo que una persona nueva no tiene. Nada en
  el juego le dice al jugador por qué no vienen clientes ni qué hacer. → Fase 19 (economía: ningún bloqueo) y Fase 18
  (primera hora: un aviso que explique la reputación).
- [ALTA, a veces] **La plata puede quedar negativa y sin salida.** El jugador de simuladores (compra apenas puede)
  gastó todo la noche del día 47 y amaneció el 48 con −$17: sin plata no compra pescado, la pescadería no vende (0
  clientes atendidos desde el día 49), los sueldos y los servicios siguen bajando la plata ($36 por día, hasta −$2.459
  el día 120) y la reputación cae de 5 a 0. No hay salida: ni aviso que diga qué hacer, ni crédito del mayorista, ni
  despido automático. → Fase 18 (estabilidad: "ningún bloqueo") y Fase 19 (economía: "ningún bloqueo por dinero").
- [MEDIA, siempre en los perfiles] Todos terminan el primer acto con un tramo final de 6 a 14 horas sin novedad. En
  los de mando y Deck es el pozo de la reputación (arriba); en el de simuladores, la plata negativa; en el impaciente,
  las dos cosas a medias. Una parte puede ser del robot (sigue en la pescadería aunque ya no avance). → Fase 19.
- [MEDIA] Tramos de más de 20 minutos sin novedad aun en la mitad del acto, con todos los perfiles: el de simuladores,
  de 7:49 a 10:15 (146 min) hasta "Pescadería con historia"; el impaciente, cuatro de 60 a 94 minutos; el de mando y
  el de Deck, de 76 a 116 minutos hasta "Semana Santa". La meta de la Fase 19 es ninguno de más de 30 con la novata.
- Bien: todos venden su primer pescado antes de 5 minutos (de 0,5 a 1,3 min); ningún error ni aviso del motor en
  ninguna corrida; el robot de mando y el de Deck hacen todo el acto con eventos del mando sin quedar trabados en un
  menú (sus atascos de más de 2 minutos vendiendo son 5 y 6 en 120 días).
