# Reseñador exigente de Steam, Fase 27, ronda 2: caras y fondo de Girón

> **Simulado.** Lo escribió un agente (Claude) en el papel de reseñador exigente de Steam, en una sesión aparte que no
> hizo este trabajo y no es el revisor de la ronda 1. Juzgó **solo** las 20 capturas de `docs/beta/medidas/fase27/antes/`
> y `despues/` (después de los arreglos de la ronda 1; las de antes, rehechas con el código de antes) y leyó la ronda 1.
> No cambió nada del repositorio. Abajo va su respuesta tal cual.

Ya miré las 20 capturas. Amplié las caras de los retratos, las de la fila (2 y 2b) y el fondo de Girón. No toqué nada del repositorio.

## 1. Notas
- **¿Las personas se ven con cara y gesto, de juego profesional?** **3,5 / 5.** Antes era un 2.
- **¿El fondo de Girón dejó de verse como cajas lisas?** **3 / 5.** Antes era un 1,5.

## 2. Por qué
- **Caras:** ahora las caras tienen gesto de verdad. Los ojos tienen iris marrón, párpados y mirada de lado en "impaciente". Las cejas se mueven: fruncidas en "brava" y en techito en "triste". Las bocas tienen forma, y en "contenta" hay sonrisa abierta con mejillas. Los cuerpos también acompañan: manos en la cintura en brava, brazos cruzados en impaciente y manos abiertas en regateando.
- **Lo que sigue siendo amateur:** la cara sigue siendo una calcomanía sobre una cabeza lisa. Las mejillas son discos rosados pegados. En "neutra", "contenta" y "triste" los cuerpos siguen siendo el mismo maniquí con brazos rectos.
- **Girón:** el fondo ya se lee como pueblo: casas blancas con tejado a dos aguas, zócalo verde azulado, una torre con cruz, árboles y alturas distintas. Pero son fachadas planas con ventanas de recorte, los tejados son losas color malva y la niebla las deja lavadas. No usan el mismo lenguaje que la calle de primer plano (balcones de madera, teja naranja).

## 3. ¿Se notan las expresiones a la distancia de juego?
**En parte.**
- **En 2b:** se ve la boca abierta de la clienta que regatea. El señor de gorra mira de lado, pero solo se nota ampliando.
- **En 2:** la regateadora ahora muestra boca abierta con dientes, y eso sí se distingue de la "antes". Pero su cara mide unos 30 px, y los impacientes (gorra y gafas) se leen por los brazos cruzados y la barra, no por la cara.
- **En resumen:** a 1:1 la cara aporta poco. El gesto lo carga el cuerpo.

## 4. Hallazgos

| # | Gravedad | Qué se ve mal | Captura | Arreglo sugerido |
|---|---|---|---|---|
| 1 | Alta | A distancia de juego la cara casi no comunica; los impacientes se ven neutros sin ampliar. | 2, 2b | Rasgos más grandes y gruesos según la distancia, o un icono o gesto de cuerpo más marcado (pie golpeando, mirar el reloj). |
| 2 | Media | El fondo de Girón: fachadas planas sin balcones de madera ni aleros. Las "molduras" sobre las ventanas son rayitas. Los tejados son losas sueltas color malva, apiladas como platos. | 3, 3b | Uno o dos balcones de madera y aleros por casa, y la misma teja naranja de la calle. |
| 3 | Media | La niebla lava el fondo a gris y lila, y no combina con el colorido del primer plano. | 3, 3b | Niebla más suave o cálida. |
| 4 | Media | La carpeta rosada de la señora de la derecha atraviesa en diagonal el torso morado de su vecina. | 1_brava | Esconder el objeto en esa pose o ajustar el agarre. |
| 5 | Media | La coleta de la mujer de pelo largo es una losa plana y rectangular que sale detrás de la cabeza. | 1_triste | Modelar la coleta con volumen o ajustar su giro cuando baja la cabeza. |
| 6 | Media | Neutra, contenta y triste tienen el mismo cuerpo de maniquí con brazos rectos. | 1_neutra, 1_contenta, 1_triste | Hombros caídos en triste y un leve rebote o brazos sueltos en contenta. |
| 7 | Baja | A la clienta de la izquierda se le cambia el pelo en "contenta": desaparece el moño y queda como un casco. | 1_contenta | Revisar el pelo cuando la cabeza se inclina hacia atrás. |
| 8 | Baja | Las gafas de sol del señor del sombrero se corren hacia el borde de la cara; un lente queda casi fuera del rostro. Los lentes siguen opacos. | 1_triste (también 1_brava) | Fijar las gafas a la cabeza al girar y hacerlas algo translúcidas. |
| 9 | Baja | Las mejillas son discos que sobresalen de la cabeza, como pegatinas. | 1_* | Integrarlas como tono de piel, sin relieve. |
| 10 | Baja | Los dientes de la regateadora a distancia parecen dos colmillos sueltos. | 2 | Una sola franja blanca más ancha. |
| 11 | Baja | La clienta de gafas sigue con una visera o flequillo negro que sale de lado. | 2 | Revisar ese pelo desde ese ángulo. |
| 12 | Baja | Hay objetos cortados en el borde de la toma: el cubo o cesta de la izquierda y la mano de la derecha. | 1_impaciente, 1_contenta, 1_regateando | Encuadre más abierto. |

No vi ojos que atraviesen gafas, pelo ni sombrero, ni caras que floten. Los párpados no se salen de la cara.

## 5. Lo que pidió la ronda 1
- **Arreglado:** impaciente frente a triste (ahora se distinguen bien: la impaciente tiene ojos abiertos mirando de lado y boca torcida; la triste, cejas en techito y mirada baja); pose de cuerpo en brava, impaciente y regateando; la boca tiene más forma; la caja que atravesaba el torso ya no se ve en impaciente ni en regateando; la torre de la iglesia se ve más al fondo del eje de la calle; la fila de fachadas se rompió con alturas distintas.
- **A medias:** distancia de juego (solo mejoró la regateadora); gafas de sol (marco más fino, pero lentes igual de opacos y ahora se corren); pose de cuerpo (sigue faltando en triste y contenta); objeto que atraviesa el cuerpo (apareció uno nuevo en brava, la carpeta rosada).
- **No arreglado:** balcones de madera y aleros en el fondo; teja naranja (siguen color malva); niebla que lava el fondo; visera de la clienta de gafas; cortes del encuadre.

## 6. Para subir un punto
- **Caras, de 3,5 a 4,5:** que la emoción se lea a 1:1 en la captura 2, con rasgos que se agranden según la distancia; pose de cuerpo en triste y contenta; arreglar la carpeta que atraviesa el torso, la coleta plana y las gafas que se corren; mejillas sin relieve.
- **Girón, de 3 a 4:** balcones de madera y aleros en el fondo; teja naranja como la de la calle; niebla más suave o cálida para que no parezca un telón pintado.
