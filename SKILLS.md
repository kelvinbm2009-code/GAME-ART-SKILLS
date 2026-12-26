<p align="center"><a href="README.md">Español</a> &nbsp; · &nbsp; <a href="EN.md">English</a> &nbsp; · &nbsp; <a href="DE.md">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md">Français</a> &nbsp; · &nbsp; <a href="RU.md">Русский</a></p>

[← GAME-ART-SKILLS](README.md) · [Tutorial del metro](README.md#metro) · [20 skills](README.md#skills) · [17 recomendaciones externas](README.md#market)

[Colecciones de arte](COLECCIONES.md) · [Claude y ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [Servidores MCP](MCP.md)

# Las 20 skills por dentro

Cada ZIP individual contiene un archivo `SKILL.md` con su nombre, descripción, cinco instrucciones breves y el procedimiento detallado en español. Las skills son texto. El [ejercicio de Luau](metro-check.luau) es independiente.

[Ver ejemplos para las 20 skills](EJEMPLOS.md) · [Guía de instalación](README.md#setup)

## Trazado y combate

[Descargar mapa-rutas.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-rutas.zip) · `mapa-rutas`

Diseñar recorridos, coberturas y líneas de visión para un mapa PvP de Roblox con varios accesos y desniveles. Úsala antes de colocar detalle.

- **Español** · Trazar una arena PvP. Compara dos accesos por longitud, tiempo y exposición. Comprueba si una sola habilidad bloquea ambos.
- **English** · Plan a PvP arena. Compare two paths by distance, time and exposure. Can one area attack cover both exits?
- **Deutsch** · Plane eine PvP-Arena. Vergleiche Länge, Zeit und Deckung zweier Wege. Kann ein Flächenangriff beide Ausgänge sperren?
- **Français** · Trace une arène JcJ. Compare la longueur, le temps et l’exposition de deux trajets. Une seule attaque de zone bloque-t-elle les deux sorties ?
- **Русский** · Спланируй PvP-арену. Сравни длину, время и укрытия на двух путях. Проверь, перекрывает ли одна атака оба выхода.

Dibuja en planta con coordenadas X/Z y anota la cota Y de cada acceso. Fija el tamaño del avatar y el alcance, radio y movilidad de la habilidad decisiva. Etiqueta las medidas que estás suponiendo.

Para cada par de objetivos, traza un recorrido expuesto y otro protegido. Suma las longitudes de cada tramo. Para una primera estimación divide por la velocidad medida y suma los tiempos de escaleras, puertas o saltos por separado. Mide de nuevo en el juego con la cámara real.

Desde ambos puntos de aparición comprueba si se ve al adversario al entrar. Desplaza cobertura hasta que rompa la vista sin cerrar el recorrido. Dibuja el círculo del ataque de área en la bifurcación y en los accesos. Si una sola activación bloquea las dos salidas, cambia su separación o el ángulo de entrada.

Devuelve planta acotada, tabla de distancia, tiempo y exposición por sentido, y una corrección prioritaria. Si falta el juego, entrega las estimaciones y un recorrido de prueba.

## Kit modular en Blender

[Descargar kit-arquitectura.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/kit-arquitectura.zip) · `kit-arquitectura`

Modelar fachadas, cornisas, tiendas y esquinas modulares en Blender para encajar y exportar a Roblox como mallas.

- **Español** · Modelar fachadas en Blender. Repite tres módulos de 8 studs y gira una esquina 90°. Revisa pivotes y juntas.
- **English** · Model a Blender facade. Snap three 8-stud bays together, turn the corner 90° and check origins and seams.
- **Deutsch** · Baue eine Fassade in Blender. Verbinde drei je 8 Studs breite Module, drehe die Ecke um 90° und prüfe Ursprünge und Fugen.
- **Français** · Modélise une façade dans Blender. Aligne trois modules de 8 studs, tourne l’angle de 90° et vérifie les origines et les raccords.
- **Русский** · Собери фасад в Blender из трёх секций по 8 студов. Поверни угол на 90° и проверь точки привязки и стыки.

Define el ancho base, la altura entre plantas y una convención de pivote en el extremo inferior de la junta. Marca el eje exterior. Calibra la conversión con una pieza importada en el motor antes de fabricar el resto.

Separa estructura, marcos hundidos, cristal y perfil de cornisa. Modela el perfil y las jambas con grosor real. Usa Array para repetir la crujía, Solidify para chapas, Curve para cables y Bevel solo donde la luz deba describir el borde. Revisa la escala antes de ajustar el bisel. Evita caras coplanares y extremos duplicados en los encuentros.

Diseña un módulo recto, una esquina y un remate. Haz una copia de exportación con los modificadores evaluados y conserva el original. Ensambla dos rectas y una esquina girada 90° en ambos sentidos, revisa normales, continuidad UV y huecos contra una luz posterior.

Entrega una tabla de piezas con medidas, pivote, orientación y número de usos. Si puedes editar Blender, proporciona el archivo y la comprobación de reimportación. Si solo puedes escribir Python, limita la generación a una colección propia y ofrece una ejecución repetible.

## Escaleras y acceso al metro

[Descargar acceso-metro.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/acceso-metro.zip) · `acceso-metro`

Resolver cambios de nivel en Blender y Roblox con escaleras, barandillas, descansillos, huecos, cámara y colisión transitables.

- **Español** · Modelar la escalera. Divide el desnivel en contrahuellas y revisa cámara y colisión bajo el techo.
- **English** · Build a subway stair. Divide the rise into equal risers, count the landing separately and check the camera and collision under the ceiling.
- **Deutsch** · Baue eine U-Bahn-Treppe. Teile die Höhe in gleiche Steigungen, zähle das Podest separat und prüfe Kamera und Kollision unter der Decke.
- **Français** · Modélise un escalier de métro. Répartis le dénivelé en contremarches égales, compte le palier à part et vérifie caméra et collisions sous le plafond.
- **Русский** · Построй лестницу в метро. Раздели перепад на равные подъёмы, отдельно учти площадку. Проверь камеру и столкновения под потолком.

Mide la diferencia vertical, la longitud disponible y la altura del avatar. Divide la subida en contrahuellas iguales. Indica si el rellano superior cuenta como última huella. Calcula por separado la longitud de los descansillos y la proyección de cada tramo.

Traza la sección del túnel desde la entrada hasta la salida. Comprueba el espacio sobre la cabeza en la arista del techo y a mitad de tramo. Prueba la cámara sobre ambos hombros durante el giro. Conserva dos vías de retirada cuando el diseño de combate lo pida.

En Blender construye un perfil de peldaño con frente, canto y bisel. Repite el módulo en dos ejes con Array. Usa una curva con sección para el pasamanos y una carcasa con espesor para la marquesina. Divide la colisión del hueco en superficies laterales y suelo transitables. Un volumen convexo que atraviese la abertura bloquea el paso.

Entrega un corte con cotas y una lista de pruebas para bajar, subir, cambiar de dirección y salir junto a la barandilla. Compara el desnivel real reimportado con el previsto. Marca las pruebas pendientes.

## Terreno y vegetación

[Descargar relieve-natural.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/relieve-natural.zip) · `relieve-natural`

Esculpir laderas y taludes con distribución de mallas por pendiente, exclusión y semilla reproducible en Roblox o Blender.

- **Español** · Plantar una ladera. Fija la semilla, filtra la pendiente y protege el camino con el tamaño real de cada huella.
- **English** · Plant a slope. Fix the seed, filter by slope and keep scaled footprints off the path. Repeat to check identical positions.
- **Deutsch** · Begrüne einen Hang. Fixiere den Startwert, filtere nach Neigung und halte den Weg auch nach Skalierung frei. Vergleiche zwei Durchläufe.
- **Français** · Végétalise une pente. Fixe la graine, filtre les inclinaisons et protège le chemin selon l’emprise réelle des objets. Compare deux passes.
- **Русский** · Озеленяй склон с фиксированным зерном. Фильтруй уклон и учитывай размер растений после масштабирования. Сверь позиции двух проходов.

Delimita el área editable y protege caminos, edificios, bordes de agua y bocas de túnel con una máscara. Muestrea la cota existente a lo largo del borde. Mezcla el perfil nuevo con esa cota mediante una franja suave y prueba el drenaje antes de añadir ruido de detalle.

Separa manchas de vegetación de objetos individuales. Fija una semilla y un orden estable de candidatos. Obtén el suelo válido con un rayo descendente filtrado, descarta impactos ausentes y calcula la inclinación con la normal frente al eje vertical. Ajusta el límite por especie.

Usa la huella ya escalada al medir separación. Como inicio para objetos orgánicos varía el tamaño entre 0,85 y 1,15 y el giro alrededor de la vertical. Ajusta la base al terreno en varios puntos. Evita enterrar troncos o inclinar árboles con la normal de una ladera fuerte. Usa mallas con silueta y variantes reconocibles.

Devuelve semilla, densidad, máscara y conteos de aceptados y descartados. Repite con la misma semilla sobre una copia limpia. Al regenerar sustituye solo lo que pertenece a esa pasada. Conserva una forma de restaurar los vóxeles intervenidos.

## UV y materiales urbanos

[Descargar mapa-materiales.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-materiales.zip) · `mapa-materiales`

Preparar un atlas, una banda de molduras y materiales PBR repetibles para calles y fachadas de Blender destinadas a Roblox.

- **Español** · Unir pavimento y fachada. Iguala la densidad UV y observa la costura bajo luz rasante.
- **English** · Texture a street kit. Match pixels per stud across seams, allow atlas padding and inspect the join in grazing light.
- **Deutsch** · Texturiere ein Straßenset. Gleiche die Pixeldichte pro Stud an, lasse Platz zwischen UV-Inseln und prüfe die Naht im Streiflicht.
- **Français** · Texture un kit urbain. Harmonise les pixels par stud, espace les îlots UV et inspecte le raccord en lumière rasante.
- **Русский** · Настрой текстуры улицы. Выровняй число пикселей на студ, оставь поля между UV-островами и проверь шов при боковом свете.

Selecciona una pieza patrón y una vista a distancia de juego. Divide la resolución útil de la textura entre la longitud cubierta para comparar texeles por unidad. Usa una cuadrícula UV en dos módulos vecinos y corrige la deformación antes de hornear.

Reserva bandas para zócalo, metal pintado y moldura. Mantén margen entre islas para los niveles reducidos de textura. Coloca cortes en uniones físicas. Alinea flechas, letras y desgaste direccional antes de reutilizar UV espejadas.

Distingue asfalto húmedo, pintura vial y metal mediante rugosidad, orientación del detalle y respuesta a la luz. Conserva juntas y rebajes donde se acumularía agua. Revisa que el brillo no esté pintado de forma permanente en el albedo. Prepara mapas compatibles con el destino y verifica la orientación de normales en una muestra.

Entrega distribución del atlas, densidades previstas y prueba bajo luz neutra y rasante. Reimporta dos piezas contiguas y mira la costura desde la acera y desde la distancia de combate.

## Iluminación nocturna

[Descargar luz-nocturna.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/luz-nocturna.zip) · `luz-nocturna`

Iluminar mapas de noche en Blender o Roblox Studio manteniendo visibles rutas, señales y siluetas durante combate.

- **Español** · Iluminar el acceso. Compara la silueta desde la misma cámara en gris y sin brillo.
- **English** · Light a night entrance. Lock exposure and camera, then check the silhouette in grayscale with bloom off.
- **Deutsch** · Beleuchte den Eingang bei Nacht. Fixiere Kamera und Belichtung und prüfe die Silhouette in Graustufen ohne Bloom.
- **Français** · Éclaire une entrée de nuit. Fige la caméra et l’exposition, puis vérifie la silhouette en niveaux de gris sans halo.
- **Русский** · Освети ночной вход. Зафиксируй камеру и экспозицию, проверь силуэт в оттенках серого без свечения.

Guarda una referencia de exposición y encuadre. Define un punto de llegada, una silueta jugable y el plano más lejano. Comienza con el posprocesado desactivado en la copia de prueba. Separa la masa del cielo, el fondo y el personaje en escala de grises.

Ilumina primero los cambios de cota. Reserva los acentos más intensos para el acceso o la amenaza y comprueba que la pintura del paso de peatones no se quema. Distingue superficies emisivas de fuentes que iluminan las caras cercanas. Agrupa luces por función para probar su coste.

Añade niebla progresiva para cerrar el horizonte, después brillo con umbral controlado y al final corrección de color. Evalúa foco y profundidad de campo con la cámara real. Evita que una toma promocional desenfoque el juego. Conserva el camino legible con efectos reducidos.

Entrega tres tomas comparables con parámetros, un plan de reversión y el primer cambio que harías si desaparece la silueta. No sustituyas los ajustes globales del lugar sin guardar sus valores.

## Rendimiento de escenarios

[Descargar mapa-rendimiento.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-rendimiento.zip) · `mapa-rendimiento`

Diagnosticar tirones, carga de mallas, colisiones y coste visual de un mapa grande de Roblox en dispositivos modestos.

- **Español** · Medir tirones. Repite el recorrido y compara la mediana y el p95 al cambiar una sola capa.
- **English** · Profile a level. Repeat the same route on one device, change one layer and compare median and p95 frame time in ms.
- **Deutsch** · Miss die Leistung. Wiederhole die Strecke auf demselben Gerät, ändere eine Ebene und vergleiche Median und 95. Perzentil der Framezeit in ms.
- **Français** · Mesure les ralentissements. Refais le même trajet sur le même appareil, modifie une seule couche et compare médiane et 95e centile du temps par image.
- **Русский** · Измерь время кадра в мс. Повтори маршрут на том же устройстве, меняя один слой. Сравни медиану и 95-й процентиль.

Fija versión, dispositivo, calidad y recorrido. Separa entrada en frío de recorrido con recursos cargados. Registra varias pasadas con la cámara en idénticos puntos y una interacción representativa. Si no hay mediciones, entrega el protocolo con los campos vacíos.

Anota mediana y percentil 95 del tiempo por cuadro en milisegundos. Para el objetivo de fps usa 1000 dividido por fps como presupuesto orientativo. Usa MicroProfiler para distinguir coste de scripts, física y render. Un recuento de polígonos por sí solo no localiza el cuello de botella.

Compara una variable cada vez. Prueba retirar transparencias de gran área, simplificar colisión de adornos, reutilizar mallas, reducir sombras lejanas o sustituir interiores distantes por fachadas. Conserva la lectura de siluetas y las colisiones necesarias. Si el proyecto usa streaming, prueba un regreso rápido al punto inicial y una aparición en terreno todavía en carga.

Entrega tabla antes y después, coste visual de cada cambio y cómo revertirlo. Distingue emulación de pantalla de mediciones en hardware real.

## Mapas y entornos

[Descargar roblox-entornos.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/roblox-entornos.zip) · `roblox-entornos`

Diseñar o revisar zonas jugables de Roblox Studio ensambladas con MeshParts y Terrain. Úsala para circulación, cobertura, colocación modular y rendimiento de escenarios.

- **Español** · Montar MeshParts sobre Terrain. Verifica escala, pendiente, colisiones y regeneración sin duplicados.
- **English** · Assemble MeshParts on Terrain. Check player scale, ground normals and occupied volumes. Run twice to catch duplicates.
- **Deutsch** · Platziere MeshParts auf Terrain. Prüfe Maßstab, Bodennormalen und belegten Raum. Teste einen zweiten Lauf auf Duplikate.
- **Français** · Dispose des MeshParts sur Terrain. Vérifie l’échelle, les normales du sol et le volume occupé. Relance pour repérer les doublons.
- **Русский** · Размести MeshPart на Terrain. Проверь масштаб, нормали и занятые объёмы. Повторный запуск не должен создавать копии.

Identifica el lugar de destino y las convenciones del proyecto. Si hay varias experiencias abiertas y el encargo no identifica una, confirma el destino antes de editar. Trabaja primero sobre una zona delimitada.

- Dibuja en planta el objetivo, las rutas de entrada y salida, las vistas largas y dónde se puede romper la línea de visión. Prueba los recorridos con el avatar y la habilidad de mayor alcance del juego.
- Mide una puerta y una escalera con el rig real. Fija las uniones de la arquitectura sobre una retícula. Reserva variaciones de giro y escala para vegetación, escombros y objetos sin encaje fijo.
- Para cada pieza describe nombre, pivote, dimensiones y colisión. Distingue la malla de fondo del suelo jugable. Prueba que una colisión convexa no cierre un túnel o una puerta.
- Si generas distribución procedural, expón la semilla. Usa rayos que solo incluyan los suelos válidos, descarta pendientes excesivas y comprueba el volumen ocupado antes de aceptar una instancia. Etiqueta los objetos generados para poder repetir la prueba sin duplicarlos.
- Aísla la edición y prepara una forma de deshacerla. Conserva el terreno existente fuera de la zona. Separa la configuración global de iluminación del montaje.

Devuelve una planta con medidas, un inventario de piezas y una prueba desde la cámara del jugador. Documenta los puntos en los que la cámara atraviesa geometría y los recorridos que aún requieren prueba en Studio.

## Modelado 3D

[Descargar blender-props.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/blender-props.zip) · `blender-props`

Modelar o corregir una pieza de juego en Blender, con proporciones, uniones, pivote y exportación comprobables. Úsala cuando se pida un objeto o kit de piezas, no para distribuir un escenario completo.

- **Español** · Modelar un objeto. Conserva los modificadores y mide la pieza reimportada y su pivote.
- **English** · Build a game prop. Keep the modifier stack editable. Reimport a copy and compare its dimensions, pivot and orientation.
- **Deutsch** · Modelliere ein Requisit. Behalte die Modifikatoren bei. Importiere eine Kopie erneut und vergleiche Maße, Drehpunkt und Ausrichtung.
- **Français** · Crée un accessoire. Garde les modificateurs éditables. Réimporte une copie et compare dimensions, pivot et orientation.
- **Русский** · Смоделируй предмет. Сохрани модификаторы. Импортируй копию и сравни размеры, точку вращения и ориентацию.

Convierte una medida del encargo en referencia. Para un farol colgante puede ser la altura total o el diámetro del aro. Documenta qué dimensión conoces y cuáles estimas. Si hay una sola foto, fija la cámara antes de ajustar la silueta y marca la parte trasera como inferida.

1. Separa las piezas por función y movimiento. Un cuerpo torneado se construye a partir de un perfil, un cable a partir de una curva y un patrón circular a partir de una unidad repetida. Comprueba los huecos en vista lateral.
2. Ajusta el ancho del bisel al grosor de la pieza más fina que toca. Si una esquina se hunde, revisa escala y segmentos antes de añadir subdivisión. Comprueba la lectura bajo una luz rasante.
3. Deja un original editable con modificadores. Prepara la copia de exportación con el pivote donde el artista va a agarrar, girar o encajar la pieza. Usa nombres que distingan los módulos.
4. Si tienes Blender disponible, reimporta el archivo en una escena limpia. Compara una dimensión, dirección frontal, orientación de normales y texturas. Anota triángulos evaluados por objeto, excluyendo cámaras y luces.

Entrega el modelo o el procedimiento reproducible, una vista en contexto y el resultado de la comprobación. Si solo puedes escribir Python, indica la versión prevista y cómo ejecutarlo en un archivo nuevo.

## VFX de combate

[Descargar vfx-impacto.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/vfx-impacto.zip) · `vfx-impacto`

Diseñar efectos de combate con anticipación, impacto y disipación en Roblox u otro motor. Úsala para golpes, explosiones, estelas y ataques de área con una variante ligera.

- **Español** · Sincronizar un impacto. Fija el contacto en 0 ms y comprueba la silueta con dos ataques simultáneos.
- **English** · Time a hit. Set contact to 0 ms, separate anticipation from decay and check visibility with two overlapping attacks.
- **Deutsch** · Plane einen Treffer. Setze den Kontakt auf 0 ms, trenne Vorwarnung und Ausklang und prüfe die Sicht bei zwei gleichzeitigen Angriffen.
- **Français** · Synchronise un impact. Place le contact à 0 ms, sépare anticipation et dissipation et contrôle la lisibilité de deux attaques simultanées.
- **Русский** · Синхронизируй удар. Прими контакт за 0 мс, раздели замах и затухание. Проверь видимость при двух атаках сразу.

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

## Lluvia, vapor y ambiente

[Descargar vfx-ambiente.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/vfx-ambiente.zip) · `vfx-ambiente`

Crear VFX ambientales de lluvia, vapor o polvo en escenarios de Roblox con zonas cubiertas, transiciones y un modo de bajo coste.

- **Español** · Crear lluvia bajo marquesinas. Limita la emisión en interiores y comprueba el cruce al entrar y salir.
- **English** · Make rain respect shelter. Fade emission at the canopy, account for live drops and cross the threshold both ways.
- **Deutsch** · Erzeuge Regen unter freiem Himmel. Blende die Emission am Vordach aus, beachte vorhandene Tropfen und teste beide Richtungen.
- **Français** · Crée de la pluie. Atténue l’émission sous l’auvent, tiens compte des gouttes encore actives et franchis le seuil dans les deux sens.
- **Русский** · Настрой дождь. Плавно прекрати эмиссию под навесом, учти оставшиеся капли и пройди под навес в обе стороны.

Divide el efecto por distancia y causa. Para lluvia distingue trazos próximos, salpicaduras de contacto y bruma lejana. Para vapor fija la fuente, deriva y disipación. Determina qué capas pueden ser locales y cuáles comunican un peligro compartido.

Usa zonas interiores o muestreos espaciados de cobertura. Evita crear una prueba de colisión por cada gota. Al entrar bajo techo limita la nueva emisión y gestiona las partículas ya vivas. Suaviza el cambio en el umbral. Ajusta el volumen visible al recorrido de cámara sin que la lluvia parezca pegada a la pantalla.

Estima cuántas partículas siguen vivas con tasa por segundo multiplicada por vida media en estado estable. Considera también el área transparente superpuesta. En móvil conserva una señal de dirección y los contactos cercanos. Reduce antes la niebla que cubre toda la pantalla.

Entrega tabla por capa, desencadenante, transición y limpieza. Prueba cruce de puerta en ambos sentidos, teletransporte y reaparición. Verifica que no se acumulen emisores.

## Sprites y flipbooks

[Descargar flipbook-vfx.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/flipbook-vfx.zip) · `flipbook-vfx`

Preparar o diagnosticar una hoja de sprites animada para partículas, humo, impactos o energía. Úsala cuando se necesiten fotogramas, transparencia, continuidad o una cuadrícula de texturas.

- **Español** · Animar humo en una hoja de sprites. Fija el registro, el margen y el orden. Revisa el bucle a tamaño real.
- **English** · Animate a smoke sheet. Lock the anchor, padding and frame order. Inspect the loop at game size for texture bleed.
- **Deutsch** · Animiere Rauch als Spritebogen. Fixiere Anker, Abstand und Bildfolge. Prüfe die Schleife in Spielgröße auf überlaufende Ränder.
- **Français** · Anime une planche de fumée. Fixe le repère, les marges et l’ordre des images. Vérifie la boucle à taille réelle et les débordements.
- **Русский** · Подготовь спрайты дыма. Зафиксируй опору, поля и порядок кадров. Проверь стык цикла и соседние пиксели в игровом масштабе.

Define si el efecto ocurre una vez o debe repetirse. Fija tamaño de celda, número de fotogramas, duración, punto de registro y orden de lectura antes de dibujar.

- Ejemplo de arranque. Una textura de 1024 × 1024 con 4 columnas y 4 filas contiene 16 celdas de 256 × 256. Si cada fotograma dura lo mismo y el efecto completo dura 0,5 s, la cadencia es de 32 fotogramas por segundo.
- Mantén el origen del efecto en el mismo punto de la celda. Deja espacio transparente entre los extremos visibles y el borde para evitar que el filtrado mezcle fotogramas vecinos.
- Para una ráfaga única, utiliza una expansión inicial rápida y una cola más suave. En un ciclo, prueba varias vueltas y revisa el salto del último al primero sin duplicar la pose de enlace.
- Revisa el canal alfa y el color de los píxeles limítrofes sobre fondos claros y oscuros. Comprueba también una vista reducida. Si aparecen costuras, corrige el margen y el muestreo antes de retocar el dibujo.
- En Roblox, comprueba la cuadrícula que acepta el emisor y configura su modo de reproducción. Conserva un fotograma representativo para dispositivos en los que el flipbook se desactive.

Entrega la hoja o su especificación, una tabla de fotogramas con el intervalo de cada fase y los parámetros de reproducción. Aclara si has visto la animación en el motor.

## Animación de personajes

[Descargar animacion-acciones.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/animacion-acciones.zip) · `animacion-acciones`

Planificar o revisar ataques, esquivas y locomoción de personajes en Blender o Roblox Studio. Úsala para poses, contactos, arcos y sincronización de animación con eventos de juego.

- **Español** · Pulir una esquiva. Revisa los apoyos en el mundo y evita aplicar dos veces el movimiento de raíz.
- **English** · Polish a dodge. Track planted feet in world space, check root motion runs once and test the transition from running.
- **Deutsch** · Verfeinere das Ausweichen. Prüfe Standfüße im Weltraum, einmalige Wurzelbewegung und den Übergang aus dem Lauf.
- **Français** · Ajuste une esquive. Vérifie les appuis dans le repère du monde, le déplacement unique de la racine et la transition depuis la course.
- **Русский** · Отладь уклонение. Проверь стопы в мировых координатах, однократное смещение корня и переход из бега.

Identifica el rig, la frecuencia de trabajo y quién controla el desplazamiento del personaje. Separa la traslación del personaje en el juego del movimiento local de cadera para evitar que ambas capas sumen el mismo avance.

1. Marca poses de reposo, preparación, contacto, continuación e interrupción. En una esquiva, especifica qué pie soporta el peso antes del impulso y cuál frena al aterrizar.
2. Traza el arco del punto de interés, por ejemplo el extremo del arma. Conserva los cambios de dirección intencionados y revisa los saltos bruscos por interpolación.
3. Comprueba los pies en coordenadas del mundo durante cada apoyo. Si resbalan, revisa la raíz y la cadena de la pierna antes de añadir claves a cada hueso.
4. Coordina los marcadores de sonido y VFX con el evento visual. Mantén el cálculo de daño y la ventana válida de la acción bajo control del juego.
5. Revisa a velocidad normal y lenta, con el rig de destino y mezclas de entrada y salida. Prueba la transición desde carrera y una cancelación en recuperación.

Entrega una tabla con fotograma, tiempo, apoyo, pose y evento. Expón la convención de inicio del contador para convertir entre fotogramas y segundos. Identifica las comprobaciones que aún necesitan el rig o el motor.

## GFX y miniaturas

[Descargar gfx-portadas.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/gfx-portadas.zip) · `gfx-portadas`

Dirigir renders promocionales, iconos y miniaturas de videojuegos. Úsala para composición de cámara, iluminación, materiales y lectura en tamaños pequeños.

- **Español** · Diseñar una miniatura. Define el foco y reduce la imagen para probar contorno y título.
- **English** · Compose a thumbnail. Choose one focal point and reduce the image to test the silhouette and title in grayscale.
- **Deutsch** · Gestalte ein Vorschaubild. Wähle einen Blickfang und prüfe Silhouette und Titel verkleinert in Graustufen.
- **Français** · Compose une miniature. Choisis un point focal et vérifie la silhouette et le titre en petit format et en niveaux de gris.
- **Русский** · Собери обложку. Выбери главный объект и проверь силуэт и заголовок на маленькой чёрно-белой копии.

Confirma el formato de publicación y qué tiene que reconocer una persona en un segundo. Si la imagen muestra una habilidad o un objeto, conserva la silueta y el aspecto que el jugador encontrará en la experiencia.

1. Prepara dos encuadres con la misma acción. En uno deja respirar la silueta y en el otro acerca la cámara al gesto principal. Compara ambos reducidos al tamaño donde los verá la audiencia.
2. Ordena el contraste por zonas. Separa el sujeto con una luz lateral o de contorno motivada por el entorno. Baja el brillo de efectos que compiten con la cara, herramienta o punto de impacto.
3. Comprueba la imagen en escala de grises. Si dos superficies se funden, cambia el valor del fondo o la dirección de luz antes de aumentar la saturación.
4. Si lleva texto, reserva espacio desde la cámara y mantén la tipografía en una capa editable. Para iconos con transparencia, revisa el borde sobre blanco y sobre negro.
5. Guarda el original editable y una copia de entrega con el tamaño y espacio de color solicitados. Cuando generes alternativas, cambia una sola variable de composición por prueba.

Incluye una miniatura de control y explica cuál de las dos variantes mantiene mejor el foco. Distingue los elementos modelados, los recursos de terceros y las tareas de composición pendientes.

## Interfaces de juego

[Descargar ui-inventario.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/ui-inventario.zip) · `ui-inventario`

Crear o auditar interfaces de inventario, tienda, equipo y menús en Figma, web o Roblox. Úsala para navegación, componentes, estados y adaptación al dispositivo.

- **Español** · Diseñar un inventario. Compara objetos y devuelve el foco tras cancelar con mando o toque.
- **English** · Design an inventory. Compare two items and verify that cancel returns focus to the selected slot with gamepad or touch.
- **Deutsch** · Entwirf ein Inventar. Vergleiche zwei Objekte und prüfe nach Abbruch per Controller oder Touch, ob der gewählte Platz wieder aktiv ist.
- **Français** · Conçois un inventaire. Compare deux objets et vérifie que l’annulation rend le focus à la case choisie à la manette ou au toucher.
- **Русский** · Спроектируй инвентарь. Сравни два предмета и проверь возврат фокуса к выбранной ячейке после отмены на геймпаде и сенсорном экране.

Empieza por la decisión que debe tomar el jugador. En una comparación de objetos, muestra qué cambia al equipar antes de dedicar espacio a descripciones largas. Respeta las convenciones de la interfaz existente.

1. Define las acciones primarias, el camino para volver y el foco inicial. Traza un recorrido que funcione con toque, ratón y mando. Al cerrar un modal, devuelve el foco al control de origen.
2. Describe un componente reutilizable con nombre, icono, cantidad, selección y disponibilidad. Distingue selección de equipamiento y de acción bloqueada mediante texto o forma además de color.
3. Diseña los estados vacío, carga, error con reintento, inventario lleno y datos incompletos. Conserva la selección tras una actualización siempre que el objeto siga existiendo.
4. En pantalla estrecha, sustituye columnas que ya no caben por una lista y una ficha accesible. Verifica el último elemento desplazable, los márgenes seguros y el texto más largo del idioma de destino.
5. Para Roblox, revisa jerarquía, orden de dibujo y elección de contenedores antes de escribir Luau. Deja la validación de precios, saldo, propiedad y recompensas en el servidor.

Entrega un esquema de componentes, una transición de estados y dos composiciones con medidas. Si dispones de un prototipo, comprueba los controles con el método de entrada correspondiente e identifica el primer paso que falla.

## HUD en combate

[Descargar hud-combate.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/hud-combate.zip) · `hud-combate`

Reorganizar la información visible durante la partida. Úsala para salud, energía, objetivo, habilidades, recargas y controles táctiles que deben convivir con combate y VFX.

- **Español** · Organizar salud y recargas. Prueba los botones táctiles con rivales y VFX en pantalla.
- **English** · Lay out health and cooldowns. Keep the center clear. Test touch controls with an enemy and active VFX on screen.
- **Deutsch** · Ordne Leben und Abklingzeiten an. Halte die Mitte frei. Prüfe Touchflächen bei sichtbarem Gegner und aktiven Effekten.
- **Français** · Place la vie et les temps de recharge. Dégage le centre et teste les commandes tactiles en présence d’un adversaire et d’effets.
- **Русский** · Размести здоровье и перезарядку. Оставь центр свободным и проверь сенсорные кнопки во время боя с эффектами.

Reserva el centro de la cámara para apuntar, leer la animación rival y ver las amenazas del suelo. Obtén una captura con combate activo. Si solo hay una maqueta vacía, advierte que falta comprobar la oclusión.

- Clasifica los datos por urgencia. Mantén visibles los que cambian una decisión inmediata. Reduce o agrupa avisos secundarios cuando entra una alerta crítica.
- Para una habilidad, especifica los estados lista, en uso, recargando, sin recurso y bloqueada. Usa forma o texto como segunda señal. Una cuenta atrás debe llegar a cero sin bailar horizontalmente.
- Separa los indicadores de los botones táctiles. Comprueba las esquinas con áreas seguras y los controles nativos. Evita que el pulgar que activa una habilidad tape su objetivo.
- En Roblox, escucha cambios del estado replicado y limpia conexiones al reaparecer el personaje. Actualiza el temporizador visible con la precisión que realmente muestra. Mantén la autorización del uso de la habilidad en el servidor.
- Somete la interfaz a tres escenas de estrés. Combina vida baja y recarga, un destello blanco, y una notificación larga con un objetivo activo.

Devuelve el mapa de anclajes y prioridades, una propuesta para pantalla estrecha y la lista de colisiones encontradas. Indica qué sigue siendo legible sin depender del color ni del sonido.

## HUD de rutas y objetivos

[Descargar hud-navegacion.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/hud-navegacion.zip) · `hud-navegacion`

Diseñar un indicador de objetivo o minimapa para navegar entre niveles, incluidos accesos de metro, objetivos fuera de cámara y controles móviles.

- **Español** · Guiar entre plantas. Señala primero la escalera y comprueba el indicador al girar 180°.
- **English** · Guide players between floors. Point to the reachable stairs first. Test a 180° turn, safe margins and arrival.
- **Deutsch** · Führe durch mehrere Etagen. Markiere zuerst die erreichbare Treppe. Prüfe eine 180°-Drehung, sichere Ränder und Ankunft.
- **Français** · Guide le joueur entre deux étages. Indique d’abord l’escalier accessible. Teste un demi-tour, les marges et l’arrivée.
- **Русский** · Проведи игрока между этажами. Сначала укажи доступную лестницу. Проверь разворот на 180°, отступы и прибытие.

Fija si el mapa gira con la cámara o conserva el norte. Distingue posición del jugador, dirección de la mirada y siguiente paso alcanzable. Si el destino está bajo una calle cerrada, apunta a la escalera adecuada hasta llegar a la entrada.

Define los estados visible, tras la cámara, fuera de pantalla, en otra planta, alcanzado y sin datos. Recorta al rectángulo seguro descontando el radio del icono y las zonas de interacción. Revisa los cuadrantes con objetivos detrás de la cámara. Usa una pequeña histéresis para evitar saltos en el borde.

Expresa desnivel con símbolo y etiqueta. Conserva la retícula y el área táctil de salto. Agrupa destinos coincidentes y reduce avisos durante el combate sin ocultar el objetivo actual. Prueba el nombre más largo en todos los tamaños.

Devuelve un esquema de anclajes y pruebas al girar 180°, bajar un tramo y reaparecer. Comprueba que el indicador no sigue apuntando a un destino anterior.

## Calidad de vida y accesibilidad

[Descargar qol-jugador.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/qol-jugador.zip) · `qol-jugador`

Reducir fricción de uso en controles, ajustes, diálogos y reapariciones de juegos de Roblox para teclado, mando y pantalla táctil.

- **Español** · Reducir pasos repetitivos. Mide acciones antes y después y prueba cancelación, latencia y reaparición.
- **English** · Reduce repetitive input. Count actions before and after. Test cancel, network delay, long labels and respawn.
- **Deutsch** · Reduziere wiederholte Eingaben. Zähle Aktionen vorher und nachher. Teste Abbruch, Verzögerung, lange Texte und Wiedereinstieg.
- **Français** · Réduis les manipulations répétées. Compte les actions avant et après. Teste annulation, latence, libellés longs et réapparition.
- **Русский** · Упрости повторяющиеся действия. Сравни число нажатий. Проверь отмену, задержку сети, длинные надписи и возрождение.

Describe una tarea repetida y mide acciones, esperas, errores y puntos sin salida. Identifica qué decisión necesita confirmación y qué gesto se repite sin aportar información. Mantén confirmación y reversión adecuadas para las acciones con coste.

Dibuja el flujo desde el control de entrada hasta el regreso al juego. Define foco tras cerrar, alternativa a mantener pulsado, respuesta con latencia y señal para una acción rechazada. Conserva una opción de movimiento reducido y etiquetas además del color.

Respeta la configuración de usuario y la persistencia existentes. Separa preferencia visual local y estado autoritativo. Evita que una espera de red deje controles permanentemente desactivados. Comprueba que reabrir el panel no duplica conexiones.

Entrega comparativa de acciones antes y después. Prueba retroceso, cambio de dispositivo, idioma largo y reaparición con el panel abierto. Documenta los límites de la prueba.

## Sistemas de juego en Luau

[Descargar luau-sistemas.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/luau-sistemas.zip) · `luau-sistemas`

Implementar y revisar servicios o controladores de Roblox en Luau respetando el framework, tipos, remotos y autoridad del servidor.

- **Español** · Revisar sistemas de Roblox. Mantén los remotos. Valida en servidor y prueba una compra duplicada.
- **English** · Review Roblox systems. Preserve existing remotes. Validate state and cost on the server and replay a purchase to catch double grants.
- **Deutsch** · Prüfe Roblox-Systeme. Behalte bestehende Remotes bei. Prüfe Zustand und Preis auf dem Server und teste eine doppelte Kaufanfrage.
- **Français** · Révise un système Roblox. Conserve les événements existants. Valide état et prix côté serveur et rejoue un achat pour détecter les doublons.
- **Русский** · Проверь систему Roblox. Сохрани удалённые события. Проверь состояние и цену на сервере и повтори запрос покупки, чтобы исключить двойную выдачу.

Localiza el punto de entrada, dependencias, esquema de datos y rutas de los eventos. Documenta emisor, receptor y propietario del estado. Mantén la persistencia y el contrato existente. Si hay varias experiencias abiertas, identifica el destino antes de editar.

Separa en una función comprobable la regla de juego y deja las instancias al adaptador del motor. Usa tipos para entradas, resultados y estados opcionales conforme al proyecto. Comprueba Luau y las bibliotecas en Context7 cuando esté disponible y valida las API del motor en Creator Hub sin enviar código privado.

El cliente expresa intención. Valida en el servidor tipo, rango, estado, permisos, distancia y frecuencia cuando afecten a progreso, inventario o recompensas. Deriva costes y cantidades de datos de servidor. Evita efectos dobles si se repite una operación y considera la concurrencia si alguna llamada cede la ejecución.

Entrega el cambio mínimo con rutas, prueba de la regla y ensayo cliente/servidor. Cubre éxito, dato ausente, solicitud duplicada y reaparición. Libera conexiones y comunica qué comprobaste de verdad.

## Lua, Luau y pruebas

[Descargar lua-pruebas.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/lua-pruebas.zip) · `lua-pruebas`

Depurar módulos de Lua o Luau y aislar regresiones mediante un ejemplo mínimo reproducible y pruebas de borde.

- **Español** · Depurar Lua y Luau. Aísla una función y prueba los dos lados de un límite con reloj simulado.
- **English** · Debug Lua or Luau. Identify the runtime. Isolate a pure function and test before, at and after a deadline with a fake clock.
- **Deutsch** · Teste Lua oder Luau. Bestimme die Laufzeitumgebung. Isoliere eine reine Funktion und teste mit simulierter Uhr vor, an und nach der Grenze.
- **Français** · Débogue Lua ou Luau. Identifie l’environnement, isole une fonction pure et teste avant, à et après l’échéance avec une horloge simulée.
- **Русский** · Отладь Lua или Luau. Определи среду, изолируй чистую функцию и проверь её до, в момент и после порога с тестовыми часами.

Identifica el intérprete exacto, su versión y el entorno anfitrión. Distingue Lua estándar, Luau independiente y Roblox Studio. No introduzcas anotaciones de Luau en Lua estándar ni dependencias de Roblox en el intérprete independiente.

Reduce el fallo a una función con entradas y salidas observables. Inyecta reloj, azar y acceso al motor cuando impidan reproducirlo. Declara unidades, límites inclusivos y tratamiento de valores ausentes. Si una tabla puede contener huecos, evita asumir que su longitud indica el último índice válido.

Escribe el caso que falla antes de modificar la función. Incluye el instante anterior, exacto y posterior al límite, un valor ausente y una segunda llamada. Corrige el origen y ejecuta el mismo conjunto sin modificar los resultados esperados para hacerlos pasar.

Devuelve causa, parche pequeño, versión, comandos y resultados reales. Si el intérprete no está disponible, incluye la tabla esperada y diferencia análisis estático de ejecución.
