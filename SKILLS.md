# Las ocho skills por dentro

Lee las instrucciones de cada descarga antes de instalarla. Cada paquete contiene una sola carpeta con su archivo `SKILL.md`. No se ejecutan scripts ni se solicitan claves.

## Modelado 3D

[Descargar blender-props.zip](blender-props.zip?raw=true) · `blender-props`

Modelar o corregir una pieza de juego en Blender, con proporciones, uniones, pivote y exportación comprobables. Úsala cuando se pida un objeto o kit de piezas, no para distribuir un escenario completo.

Convierte una medida del encargo en referencia. Para un farol colgante puede ser la altura total o el diámetro del aro. Documenta qué dimensión conoces y cuáles estimas. Si hay una sola foto, fija la cámara antes de ajustar la silueta y marca la parte trasera como inferida.

1. Separa las piezas por función y movimiento. Un cuerpo torneado se construye a partir de un perfil, un cable a partir de una curva y un patrón circular a partir de una unidad repetida. Comprueba los huecos en vista lateral.
2. Ajusta el ancho del bisel al grosor de la pieza más fina que toca. Si una esquina se hunde, revisa escala y segmentos antes de añadir subdivisión. Comprueba la lectura bajo una luz rasante.
3. Deja un original editable con modificadores. Prepara la copia de exportación con el pivote donde el artista va a agarrar, girar o encajar la pieza. Usa nombres que distingan los módulos.
4. Si tienes Blender disponible, reimporta el archivo en una escena limpia. Compara una dimensión, dirección frontal, orientación de normales y texturas. Anota triángulos evaluados por objeto, excluyendo cámaras y luces.

Entrega el modelo o el procedimiento reproducible, una vista en contexto y el resultado de la comprobación. Si solo puedes escribir Python, indica la versión prevista y cómo ejecutarlo en un archivo nuevo.

## Mapas y entornos

[Descargar roblox-entornos.zip](roblox-entornos.zip?raw=true) · `roblox-entornos`

Diseñar o revisar zonas jugables de Roblox Studio ensambladas con MeshParts y Terrain. Úsala para circulación, cobertura, colocación modular y rendimiento de escenarios.

Identifica el lugar de destino y las convenciones del proyecto. Si hay varias experiencias abiertas y el encargo no identifica una, confirma el destino antes de editar. Trabaja primero sobre una zona delimitada.

- Dibuja en planta el objetivo, las rutas de entrada y salida, las vistas largas y dónde se puede romper la línea de visión. Prueba los recorridos con el avatar y la habilidad de mayor alcance del juego.
- Mide una puerta y una escalera con el rig real. Fija las uniones de la arquitectura sobre una retícula. Reserva variaciones de giro y escala para vegetación, escombros y objetos sin encaje fijo.
- Para cada pieza describe nombre, pivote, dimensiones y colisión. Distingue la malla de fondo del suelo jugable. Prueba que una colisión convexa no cierre un túnel o una puerta.
- Si generas distribución procedural, expón la semilla. Usa rayos que solo incluyan los suelos válidos, descarta pendientes excesivas y comprueba el volumen ocupado antes de aceptar una instancia. Etiqueta los objetos generados para poder repetir la prueba sin duplicarlos.
- Aísla la edición y prepara una forma de deshacerla. Conserva el terreno existente fuera de la zona. Separa la configuración global de iluminación del montaje.

Devuelve una planta con medidas, un inventario de piezas y una prueba desde la cámara del jugador. Documenta los puntos en los que la cámara atraviesa geometría y los recorridos que aún requieren prueba en Studio.

## VFX de combate

[Descargar vfx-impacto.zip](vfx-impacto.zip?raw=true) · `vfx-impacto`

Diseñar efectos de combate con anticipación, impacto y disipación en Roblox u otro motor. Úsala para golpes, explosiones, estelas y ataques de área con una variante ligera.

Ancla el diseño al instante real del golpe. Si el usuario no ha indicado tiempos, propone un punto de partida editable. Separa la señal de peligro, la confirmación de impacto y la decoración.

| Capa | Ventana de ejemplo | Lectura |
| --- | --- | --- |
| Anticipación | −180 a 0 ms | Un arco que se recoge señala la dirección. |
| Contacto | 0 a 55 ms | Un destello breve marca el punto exacto. |
| Expansión | 30 a 210 ms | Un anillo se abre sobre la normal de la superficie. |
| Residuo | 100 a 460 ms | Las partículas pierden energía sin tapar la siguiente acción. |

En Roblox, vincula el origen a un Attachment y usa emisión puntual para las ráfagas. Mantén en el servidor las decisiones de daño. Sincroniza el efecto local con un evento o marcador existente y evita duplicarlo si llega la confirmación de red.

En calidad baja, conserva el aviso, el arco de dirección y el contacto. Recorta primero las capas transparentes grandes y los residuos. Limita la vibración de cámara y ofrece una opción de movimiento reducido. Detén emisores y conexiones al cancelar y libera las instancias al terminar la última partícula.

Entrega una tabla de tiempos y el plan de limpieza. Prueba el efecto en fondo claro y oscuro, con dos jugadores superpuestos y con una cancelación antes del golpe. Informa por separado de las pruebas ejecutadas y propuestas.

## Interfaces de juego

[Descargar ui-inventario.zip](ui-inventario.zip?raw=true) · `ui-inventario`

Crear o auditar interfaces de inventario, tienda, equipo y menús en Figma, web o Roblox. Úsala para navegación, componentes, estados y adaptación al dispositivo.

Empieza por la decisión que debe tomar el jugador. En una comparación de objetos, muestra qué cambia al equipar antes de dedicar espacio a descripciones largas. Respeta las convenciones de la interfaz existente.

1. Define las acciones primarias, el camino para volver y el foco inicial. Traza un recorrido que funcione con toque, ratón y mando. Al cerrar un modal, devuelve el foco al control de origen.
2. Describe un componente reutilizable con nombre, icono, cantidad, selección y disponibilidad. Distingue selección de equipamiento y de acción bloqueada mediante texto o forma además de color.
3. Diseña los estados vacío, carga, error con reintento, inventario lleno y datos incompletos. Conserva la selección tras una actualización siempre que el objeto siga existiendo.
4. En pantalla estrecha, sustituye columnas que ya no caben por una lista y una ficha accesible. Verifica el último elemento desplazable, los márgenes seguros y el texto más largo del idioma de destino.
5. Para Roblox, revisa jerarquía, orden de dibujo y elección de contenedores antes de escribir Luau. Deja la validación de precios, saldo, propiedad y recompensas en el servidor.

Entrega un esquema de componentes, una transición de estados y dos composiciones con medidas. Si dispones de un prototipo, comprueba los controles con el método de entrada correspondiente e identifica el primer paso que falla.

## HUD en combate

[Descargar hud-combate.zip](hud-combate.zip?raw=true) · `hud-combate`

Reorganizar la información visible durante la partida. Úsala para salud, energía, objetivo, habilidades, recargas y controles táctiles que deben convivir con combate y VFX.

Reserva el centro de la cámara para apuntar, leer la animación rival y ver las amenazas del suelo. Obtén una captura con combate activo. Si solo hay una maqueta vacía, advierte que falta comprobar la oclusión.

- Clasifica los datos por urgencia. Mantén visibles los que cambian una decisión inmediata. Reduce o agrupa avisos secundarios cuando entra una alerta crítica.
- Para una habilidad, especifica los estados lista, en uso, recargando, sin recurso y bloqueada. Usa forma o texto como segunda señal. Una cuenta atrás debe llegar a cero sin bailar horizontalmente.
- Separa los indicadores de los botones táctiles. Comprueba las esquinas con áreas seguras y los controles nativos. Evita que el pulgar que activa una habilidad tape su objetivo.
- En Roblox, escucha cambios del estado replicado y limpia conexiones al reaparecer el personaje. Actualiza el temporizador visible con la precisión que realmente muestra. Mantén la autorización del uso de la habilidad en el servidor.
- Somete la interfaz a tres escenas de estrés. Combina vida baja y recarga, un destello blanco, y una notificación larga con un objetivo activo.

Devuelve el mapa de anclajes y prioridades, una propuesta para pantalla estrecha y la lista de colisiones encontradas. Indica qué sigue siendo legible sin depender del color ni del sonido.

## GFX y miniaturas

[Descargar gfx-portadas.zip](gfx-portadas.zip?raw=true) · `gfx-portadas`

Dirigir renders promocionales, iconos y miniaturas de videojuegos. Úsala para composición de cámara, iluminación, materiales y lectura en tamaños pequeños.

Confirma el formato de publicación y qué tiene que reconocer una persona en un segundo. Si la imagen muestra una habilidad o un objeto, conserva la silueta y el aspecto que el jugador encontrará en la experiencia.

1. Prepara dos encuadres con la misma acción. En uno deja respirar la silueta y en el otro acerca la cámara al gesto principal. Compara ambos reducidos al tamaño donde los verá la audiencia.
2. Ordena el contraste por zonas. Separa el sujeto con una luz lateral o de contorno motivada por el entorno. Baja el brillo de efectos que compiten con la cara, herramienta o punto de impacto.
3. Comprueba la imagen en escala de grises. Si dos superficies se funden, cambia el valor del fondo o la dirección de luz antes de aumentar la saturación.
4. Si lleva texto, reserva espacio desde la cámara y mantén la tipografía en una capa editable. Para iconos con transparencia, revisa el borde sobre blanco y sobre negro.
5. Guarda el original editable y una copia de entrega con el tamaño y espacio de color solicitados. Cuando generes alternativas, cambia una sola variable de composición por prueba.

Incluye una miniatura de control y explica cuál de las dos variantes mantiene mejor el foco. Distingue los elementos modelados, los recursos de terceros y las tareas de composición pendientes.

## Sprites y flipbooks

[Descargar flipbook-vfx.zip](flipbook-vfx.zip?raw=true) · `flipbook-vfx`

Preparar o diagnosticar una hoja de sprites animada para partículas, humo, impactos o energía. Úsala cuando se necesiten fotogramas, transparencia, continuidad o una cuadrícula de texturas.

Define si el efecto ocurre una vez o debe repetirse. Fija tamaño de celda, número de fotogramas, duración, punto de registro y orden de lectura antes de dibujar.

- Ejemplo de arranque. Una textura de 1024 × 1024 con 4 columnas y 4 filas contiene 16 celdas de 256 × 256. Si cada fotograma dura lo mismo y el efecto completo dura 0,5 s, la cadencia es de 32 fotogramas por segundo.
- Mantén el origen del efecto en el mismo punto de la celda. Deja espacio transparente entre los extremos visibles y el borde para evitar que el filtrado mezcle fotogramas vecinos.
- Para una ráfaga única, utiliza una expansión inicial rápida y una cola más suave. En un ciclo, prueba varias vueltas y revisa el salto del último al primero sin duplicar la pose de enlace.
- Revisa el canal alfa y el color de los píxeles limítrofes sobre fondos claros y oscuros. Comprueba también una vista reducida. Si aparecen costuras, corrige el margen y el muestreo antes de retocar el dibujo.
- En Roblox, comprueba la cuadrícula que acepta el emisor y configura su modo de reproducción. Conserva un fotograma representativo para dispositivos en los que el flipbook se desactive.

Entrega la hoja o su especificación, una tabla de fotogramas con el intervalo de cada fase y los parámetros de reproducción. Aclara si has visto la animación en el motor.

## Animación de personajes

[Descargar animacion-acciones.zip](animacion-acciones.zip?raw=true) · `animacion-acciones`

Planificar o revisar ataques, esquivas y locomoción de personajes en Blender o Roblox Studio. Úsala para poses, contactos, arcos y sincronización de animación con eventos de juego.

Identifica el rig, la frecuencia de trabajo y quién controla el desplazamiento del personaje. Separa la traslación del personaje en el juego del movimiento local de cadera para evitar que ambas capas sumen el mismo avance.

1. Marca poses de reposo, preparación, contacto, continuación e interrupción. En una esquiva, especifica qué pie soporta el peso antes del impulso y cuál frena al aterrizar.
2. Traza el arco del punto de interés, por ejemplo el extremo del arma. Conserva los cambios de dirección intencionados y revisa los saltos bruscos por interpolación.
3. Comprueba los pies en coordenadas del mundo durante cada apoyo. Si resbalan, revisa la raíz y la cadena de la pierna antes de añadir claves a cada hueso.
4. Coordina los marcadores de sonido y VFX con el evento visual. Mantén el cálculo de daño y la ventana válida de la acción bajo control del juego.
5. Revisa a velocidad normal y lenta, con el rig de destino y mezclas de entrada y salida. Prueba la transición desde carrera y una cancelación en recuperación.

Entrega una tabla con fotograma, tiempo, apoyo, pose y evento. Expón la convención de inicio del contador para convertir entre fotogramas y segundos. Identifica las comprobaciones que aún necesitan el rig o el motor.

