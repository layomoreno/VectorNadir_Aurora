# Vector Nadir · Aurora 1.2.1

Rail shooter 3D original para **Visual Computing**. Pilotas el Peregrino por el Cinturón Índigo, el Cañón Vesper, el Bastión Nadir y el Umbral Aurora. El Nexo de Asedio cierra la campaña con tres fases. Puedes elegir entre cinco dificultades o practicar un encuentro desde **Tab**.

Aurora 1.2.1 usa el animador predeterminado de P3D durante la carga. Así se evita el reinicio del animador JOGL que podía bloquear Aurora 1.2 con `Waited 5000ms` al abrir el juego. El paso fijo de simulación sigue siendo de 1/60 s.

## Colisiones, entradas y cómo jugar

- Abre **Cómo jugar** desde el menú principal o desde la pausa. **G** abre la guía durante el vuelo y **Esc** vuelve a la pausa con la misión en el mismo punto.
- Esquiva o destruye los asteroides con marcas ámbar. El impacto de un asteroide destruye el Peregrino incluso mientras gira. Chocar con un caza daña el casco, destruye al rival y desplaza el Peregrino. Se comprueba el movimiento relativo del fuselaje y las alas a lo largo del paso de simulación.
- Los cazas empiezan físicamente al fondo y se acercan durante unos 2,55 s a su tamaño real. Los destellos muestran la aproximación. Las unidades forman escalones y empiezan a disparar cuando completan la entrada.
- Los cazas se distinguen por la silueta y el color. El vuelo recto lleva acentos ámbar, el zigzag alas largas azules, la embestida un morro rojo reforzado, la formación V estabilizadores verdes y el centinela góndolas violetas.
- Los asteroides tienen nueve mallas retenidas. Los anillos triangulados producen formas alargadas, achatadas e irregulares. Los cráteres, las vetas minerales y el giro varían según una semilla fija.

## Investigación y cambios de Aurora

| Referencia en Star Fox 64 | Aplicación en Vector Nadir |
|---|---|
| Oleadas sobre rieles y arenas de vuelo libre | Campaña de cuatro sectores sobre rieles y práctica directa por sector o jefe |
| Cazas destructibles y disparo cargado con daño de área | Destello, partículas y fragmentos al derribar un caza. La onda de su reactor puede destruir cazas cercanos y provocar otra explosión |
| Rutas alternativas según el resultado de la misión | Ruta lineal ampliada con un cuarto sector original y cinco dificultades elegibles |
| Fijación de blancos y giro para repeler disparos | Misil con munición propia y giro que devuelve el proyectil |

Fuentes de la investigación: [manual original de Nintendo 64](https://www.nintendo.com/eu/media/downloads/games_8/emanuals/nintendo_8/Manual_Nintendo64_LylatWars_EN.pdf), [reseña de Nintendo Life](https://www.nintendolife.com/reviews/n64/star-fox-64) y [análisis del alcance del disparo cargado](https://gamefaqs.gamespot.com/n64/198759-star-fox-64/faqs/54820).

- **Reacción en cadena.** Destruye un caza con fuego directo y su reactor libera una segunda onda tras 0,15 s. La onda usa distancia elipsoidal en el espacio de vuelo y puede iniciar hasta tres eslabones. Las bajas resultantes suman un bono y aparecen en el informe. Los choques y las bombas conservan su explosión visual.
- **Centinela.** El quinto comportamiento fija el lugar donde va a disparar. Al ver la marca ámbar, sal del área antes de que lleguen sus dos proyectiles. Su malla parte de prismas triangulados y dos módulos de disparo a los lados.
- **Umbral Aurora.** Añade una zona con pilones y luces violetas, cielo procedural, tres aros, oleadas con centinelas y pista musical propia. El panel incluye accesos separados a **Aurora** y **Nexo**.

## El Peregrino y el hangar

El caza original Peregrino tiene fuselaje trazado por secciones, alas en flecha con perfil alar, dos estabilizadores verticales, cabina vidriada y motores con toberas iluminadas. El shader usa un acabado reflectante para la cabina y acabados difusos y metálicos para el fuselaje. La estela sigue la posición de las dos toberas durante el giro.

Abre **Hangar** desde el menú o con **H** para inspeccionar la nave en 3D. Usa **←** y **→** para girarla. Pulsa **Esc** o **Volver** para regresar. Los menús de pausa, créditos y resultado se pueden manejar con el ratón y conservan sus atajos.

## Dificultad y récords

Usa el ratón, las flechas izquierda y derecha o los números **1–5** en el menú. La dificultad se fija al despegar. Cambia la frecuencia y el tamaño de las oleadas, la rapidez de los proyectiles, el daño recibido, la recuperación y la resistencia del Nexo.

| Modo | Pulsos al despegar | Misiles al despegar | Blindaje inicial del Nexo |
|---|---:|---:|---:|
| Cadete | 3 | 3 | 320 |
| Piloto | 2 | 2 | 410 |
| Veterano | 2 | 2 | 451 |
| Élite | 1 | 2 | 504 |
| Leyenda | 1 | 1 | 566 |

**Piloto** es el modo de referencia. **Cadete** da más tiempo de reacción y más suministros. **Veterano** añade refuerzos y acelera los proyectiles. **Élite** añade blindaje a los interceptores. **Leyenda** añade dos refuerzos por oleada, reduce los suministros y amplía el abanico inicial del Nexo de cinco a siete proyectiles.

El menú muestra el récord de la dificultad seleccionada. Aurora guarda las puntuaciones de su campaña en una clasificación propia. Las partidas de práctica quedan fuera de la clasificación.

## Presentación de los sectores

- El Cinturón Índigo tiene nebulosa, un planeta anillado y estrellas con paralaje.
- El cañón tiene crestas en capas y un ocaso con balizas ámbar.
- La base tiene una luna con cráteres, un perfil de torres y luces de aproximación sobre el riel.
- Aurora combina un planeta violeta, una banda de luz generada por ruido y pilones ensamblados sobre el riel.
- Los cielos, discos y halos se generan al arrancar. Los cambios de sector mezclan la atmósfera y el HUD adapta el color del encabezado. El shader de postproceso añade un destello lateral al mantener el impulso.

## Novedades de la segunda versión

- **Misil guiado.** Mantén **Q** apuntando hacia un blanco. El marcador verde indica el progreso de fijación. Al aparecer **SUELTA Q**, suelta la tecla para lanzar. En Piloto, la nave empieza con dos misiles y recupera una carga cada nueve segundos hasta sumar cuatro.
- **Aros de rescate.** Atraviesa los tres aros verdes de cada sector. Cada aro repone un misil y suma puntos. Completar la ruta repara el casco según la dificultad y añade un pulso si hay espacio. Los accesos de práctica de **Tab** permiten entrar directamente a cualquier sector.
- **Deflexión.** Si un proyectil pasa cerca de la nave durante el giro con **Shift**, lo devuelve y suma puntos. El giro conserva su invulnerabilidad.
- **Nexo.** Las ráfagas anuncian su punto de mira con una marca coral. Sal de esa zona antes de que termine la carga. Los misiles del Nexo conservan su trayectoria propia. La destrucción del jefe se desarrolla en varias explosiones.
- **Informe de vuelo.** La pantalla de resultado muestra precisión del láser, mayor combo, aros, misiles lanzados y disparos devueltos.

## Ejecutar en macOS

1. Instala o abre [Processing 4 para Apple Silicon](https://processing.org/download/macos/). Selecciona el modo **Java**.
2. En **Sketch → Import Library → Manage Libraries** instala **Minim**, **ControlP5** y **Box2D for Processing**. Esta entrega compiló con Processing **4.5.7**, Minim **2.2.2**, ControlP5 **2.2.6** y Box2D for Processing **0.4**.
3. Descomprime el proyecto y abre **`VectorNadir/VectorNadir.pde`**. Conserva juntos el archivo de entrada, las demás pestañas y la carpeta `data`. Pulsa **Run**.

Si una biblioteca falta en el gestor, descarga su ZIP oficial. En las preferencias de Processing consulta la ubicación del **Sketchbook**. Copia cada carpeta descomprimida que contiene `library.properties` y el subdirectorio `library/` a `<Sketchbook>/libraries/`. Después reinicia Processing. También puedes colocar los JAR de los tres subdirectorios `library/` en una sola carpeta `VectorNadir/code/` para cargar las bibliotecas únicamente en este sketch.

| Biblioteca | Descarga |
|---|---|
| Minim | [minim_for_processing.zip](https://code.compartmental.net/minim/distro/minim_for_processing.zip) |
| ControlP5 | [controlP5.zip](https://www.sojamo.de/libraries/controlP5/controlP5.zip) |
| Box2D for Processing | [box2d_processing.zip](https://github.com/shiffman/Box2D-for-Processing/releases/latest/download/box2d_processing.zip) |

Si el IDE muestra **Sketchbook folder disappeared**, acepta el aviso y elige una carpeta de sketches existente y con permiso de escritura en las preferencias. El sketch guarda los récords de Aurora en `record-aurora.json` junto al código.

## Controles

| Tecla | Acción |
|---|---|
| Enter | Iniciar o volver a jugar |
| H | Abrir o cerrar el hangar |
| G | Abrir o cerrar la guía de vuelo |
| ← y → en el hangar | Girar la nave |
| 1–5, ←/→ o clic | Elegir dificultad en el menú |
| WASD o flechas | Mover la nave en el plano de vuelo |
| Espacio | Disparar continuamente |
| Shift | Giro de 360° con 0,68 s de invulnerabilidad y 1,32 s de recarga |
| X | Acelerar mientras se mantiene pulsada |
| Q | Mantener para fijar un blanco y soltar para lanzar un misil |
| B | Consumir una bomba de pulso |
| C | Alternar seguimiento, cabina y cámara amplia |
| P | Pausar o reanudar |
| Tab | Mostrar u ocultar la depuración |
| R | Reiniciar la misión |
| M | Volver al menú |
| K | Abrir créditos desde el menú o la pantalla de resultado |
| Esc | Pausar o continuar durante el vuelo; regresar desde el hangar o los créditos |

Los cubos **celestes** restauran 38 puntos de casco, los **dorados** activan el cañón doble y los **coral** reponen una bomba. Una baja prolonga el combo durante cuatro segundos. Las oleadas ganan tamaño, velocidad y cadencia entre sectores.

## Arquitectura y autoverificación por tema

`Main.pde` ejecuta la simulación en pasos de 1/60 s, coordina estados y dirige el render. En cada imagen se renderizan geometría y partículas en un buffer P3D. Se aplica el postproceso y después se dibujan el HUD y ControlP5. Las posiciones comparten un mismo eje de avance en profundidad. La curva añade desplazamientos en X e Y a la cámara y a los objetos de la ruta.

| Tema del curso | Pestaña y función | Cómo mostrarlo |
|---|---|---|
| 1. Partículas | [Particles.pde](Particles.pde) · `thrust()`, `burst()`, `batch()`, `drawStars()`. [Weapons.pde](Weapons.pde) · `draw()`. | Dispara y acierta a un dron. Observa la estela, las chispas, el fuego y el humo; muévete para ver el parallax de las estrellas. |
| 2. Transformaciones | [Player.pde](Player.pde) · `draw()`. [Boss.pde](Boss.pde) · `draw()`. [HUD.pde](HUD.pde) · `cockpitFrame()`. | Combina movimiento lateral con Shift. En el jefe, señala la rotación de alas y cañones respecto al cuerpo. |
| 3. Física | [Physics.pde](Physics.pde) · `burst()`, `blast()`, `update()`. | Destruye varios blancos en el cañón y usa B con escombros presentes. El panel muestra el número de cuerpos de Box2D. |
| 4. Modelado | [Level.pde](Level.pde) · `Mesh.bake()`, `makeTerrain()`, `optionalModel()`, `exportObj()`. [Player.pde](Player.pde) y [Boss.pde](Boss.pde) · `exportMesh()`. | Desactiva las mallas desde el panel y compara la versión simplificada. Exporta la nave, el interceptor y el jefe a `exports/`. |
| 5. Splines | [Level.pde](Level.pde) · `catmull()`. [Enemy.pde](Enemy.pde) · `casteljau()`, `update()`. [Weapons.pde](Weapons.pde) · `missile()`, `update()`. | Desactiva las splines para comparar el riel recto y los misiles lineales. En la segunda fase vuelve a activarlas para observar los misiles guiados. |
| 6. Cámara y proyección | [CameraRig.pde](CameraRig.pde) · `update()`, `apply()`. [Shaders.pde](Shaders.pde) · `projectAim()`. | Cambia de vista con C y mantén X para ampliar el FOV. Recibir daño activa el shake. |
| 7. GLSL | [Shaders.pde](Shaders.pde) · `beginWorld()`, `present()`. [fog.glsl](data/shaders/fog.glsl), [aberration.glsl](data/shaders/aberration.glsl), [glow.glsl](data/shaders/glow.glsl), [shockwave.glsl](data/shaders/shockwave.glsl). | En el cañón compara la niebla. Recibe un impacto para ver la separación de RGB y usa B para comparar la onda de choque con la del jefe al caer. |
| 8. Iluminación | [phong.glsl](data/shaders/phong.glsl) · `main()`, `pointLight()`. [Shaders.pde](Shaders.pde) · `beginWorld()`. | Activa y desactiva Phong durante un combate. El shader combina luz direccional y hasta dos luces recientes de explosiones. |
| 9. Texturas y tela | [Textures.pde](Textures.pde) · `makeHull()`, `reactionDiffusion()`, `Ribbon.update()`. [phong.glsl](data/shaders/phong.glsl) · `main()`. | Compara el casco metálico, el patrón Gray–Scott del cañón y del jefe, y la cinta que ondea al mover la nave. |
| 10. Audio | [Audio.pde](Audio.pde) · `makeOsc()`, `update()`, `effect()`. | Ajusta el volumen con el deslizador. Escucha el cambio de música al saltar de sector y los efectos de láser, explosión, alarma y recogida. |

### Pestañas de juego

| Archivo | Responsabilidad |
|---|---|
| [VectorNadir.pde](VectorNadir.pde) | Entrada del sketch e imports |
| [Main.pde](Main.pde) | Bucle fijo, estados, entradas, puntuación y persistencia |
| [Player.pde](Player.pde) | Movimiento, giro, energía y mejoras |
| [FighterModel.pde](FighterModel.pde) | Geometría, materiales, visor, toberas y luces del Peregrino |
| [Enemy.pde](Enemy.pde) | Vuelo recto, zigzag, kamikaze y formación en V |
| [Boss.pde](Boss.pde) | Nexo, transiciones de fase, patrones de ataque y final |
| [Weapons.pde](Weapons.pde) | Proyectiles, misiles con fijación, deflexión y bombas |
| [Rings.pde](Rings.pde) | Aros de rescate, malla anular, colisiones y premios |
| [Particles.pde](Particles.pde) | Pools, estelas, explosiones, puntos de luz y estrellas |
| [Physics.pde](Physics.pde) | Escombros y cuerpos rígidos en el plano XY de Box2D, con profundidad visual propia |
| [FlightContacts.pde](FlightContacts.pde) | Colisión continua del casco y las alas con cazas y asteroides |
| [FlightGuide.pde](FlightGuide.pde) | Guía de vuelo desde el menú y la pausa |
| [Level.pde](Level.pde) | Catmull–Rom, oleadas, obstáculos, mejoras, mallas y OBJ |
| [Difficulty.pde](Difficulty.pde) | Cinco configuraciones de vuelo y récords por modo |
| [ReactorField.pde](ReactorField.pde) | Ondas reutilizables, daño de área y puntuación de cadena |
| [SectorArt.pde](SectorArt.pde) | Cielos, astros procedurales y luces de navegación |
| [CameraRig.pde](CameraRig.pde) | Seguimiento, cabina, cámara amplia, FOV y shake |
| [Shaders.pde](Shaders.pde) | Composición, materiales y uniformes GLSL |
| [Textures.pde](Textures.pde) | Metal, cerámica, Gray–Scott y cinta Verlet |
| [Audio.pde](Audio.pde) | Osciladores, ruido rosa, secuencias y efectos de Minim |
| [HUD.pde](HUD.pde) | Pantallas, controles visibles, mira y barras |
| [Debug.pde](Debug.pde) | Diez interruptores, volumen, telemetría, exportación y práctica |

Para importar modelos propios, pon `player.obj`, `enemy.obj` o `boss.obj` en `data/`. Céntralos en el origen y adapta el tamaño a la malla exportada correspondiente. Si el archivo falta, el juego genera la malla. El eje Y positivo apunta hacia abajo. Las geometrías de jugador e interceptor se construyen con el morro hacia Z negativo. Los OBJ exportados contienen malla y UV en coordenadas locales.

## Guion para la demo

1. **Hangar, vuelo y controles.** Abre el hangar y gira la nave para observar el perfil del ala, la cabina y las toberas. Arranca desde el menú. Atraviesa los primeros aros, fija un dron con Q y suelta para lanzar. Usa Shift para devolver un disparo. Mantén X y pulsa C para mostrar los cambios de FOV y de cámara.
2. **Cadena y Aurora.** Dispara al caza central cuando aparezca la formación V. Observa los aros expansivos y la bonificación. Abre **Tab → AURORA** y esquiva el aviso ámbar del centinela. Compara niebla, Phong y texturas con el panel.
3. **Jefe.** Abre Tab y pulsa **NEXO**. En la primera fase muestra cómo la alerta fija el punto de mira antes del abanico de disparos. En la segunda, los misiles Bézier. En la tercera, las ráfagas aceleradas. La explosión final activa luces puntuales, humo y la onda de choque.
4. **Entrega técnica.** Abre el panel, enseña FPS y cuerpos activos, y pulsa **EXPORTAR LAS TRES MALLAS OBJ**. Termina con R para demostrar el reinicio.

## Alcance de las pruebas

- **Compilación:** el sketch se preprocesó con Processing 4.5.7 y se compiló con el JDK incluido y las tres bibliotecas instaladas.
- **Lógica:** un controlador automático con invulnerabilidad recorrió los cuatro sectores y derrotó al Nexo con disparos en las cinco dificultades. Las comprobaciones específicas cubrieron impacto láser, partículas, fragmentos físicos, propagación y alcance de la cadena, aviso y disparo doble del centinela, reinicio y separación de récords de práctica.
- **Aurora 1.2:** pruebas de golpe frontal contra un asteroide, contacto de ala con un caza, pasada lateral segura, aproximación continua y apertura y cierre de la guía con teclado y ratón.
- **Render:** una ejecución instrumentada en Processing generó capturas del menú, los cuatro sectores, la reacción en cadena, el panel, el Nexo y la pantalla de victoria.
- **Rendimiento:** el panel muestra FPS y contadores en vivo. El objetivo de render es 60 FPS.
