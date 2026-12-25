# Cambios de BrawlMacro

## 50.6.33

### Inicio de Brawlhalla y detección

- En TCT y SP, con **Abrir Brawlhalla al iniciar** activado, **Iniciar** abre el juego desde Steam o trae al frente su ventana, incluso si está minimizada. Funciona al reanudar y al volver a iniciar. Mientras el juego carga, el macro espera su ventana sin repetir la petición a Steam.
- Los clics en el panel principal, el historial y el modo mini conservan el foco del juego mientras el macro está activo. La lectura de los píxeles visibles continúa al cambiar de ventana. Windows y Alt+Tab siguen deteniendo las acciones.
- Cada perfil espera su propia señal de salida. Se corrige el fallo que provocaba clics repetidos, agotaba el tiempo de espera e impedía sumar la secuencia. El lector comprueba la confirmación cada 50 ms y descarta la imagen anterior al clic.
- Un cambio de resolución al abrir el juego ya no interrumpe el arranque del lector. El panel de temas libera el procesamiento de eventos al terminar para que las esperas del macro permitan atender los botones y atajos.

### Historial y rastro del ratón

- El historial y el visor vuelven a distinguir las etiquetas originales de cada paso, como **play**, **playbob**, **gamedone1**, **gamedone2** y **gamedone3**. Se recuperan **Secuencias**, **Destrucciones**, las rachas, los cooldowns, **Anti AFK** y **MODO DESTRUCCION**. El reloj conserva el tiempo al detenerse.
- Una chispa del color del tema sustituye al humo negro que crecía al arrastrar. Las burbujas terminan en cuatro destellos sin aro oscuro.

## 50.6.32

### Detección de píxeles

- TCT y SP vuelven a leer la pantalla visible con cualquier ventana activa. El visor funciona incluso si Brawlhalla está cerrado. Si una ventana cubre el juego, se leen los colores de esa ventana.
- Se retiraron la captura específica de la ventana del juego y las solicitudes de apertura a Steam cada cinco segundos. El inicio configurado y el reinicio puntual tras cuatro minutos de inactividad en primer plano se conservan.
- El visor muestra la coincidencia actual durante las esperas de la partida. Los tiempos de espera siguen limitando las acciones. TCT y SP solo envían clics y teclas con el juego en primer plano.
- Windows y Alt+Tab mantienen la pausa automática. Pulsa **Iniciar** para reanudar.

## 50.6.31

### Cinco diseños para la ventana principal

- En **Personalización → Apariencia → Diseño de ventana**, pulsa una miniatura para cambiar la distribución. El diseño inicial es **Clásico**. El macro guarda tu elección por separado del tema.
- **Panorámica** da más espacio a la escena y al emblema. **Reloj orbital** muestra los segundos alrededor del logo. **Barra compacta** coloca los controles en una fila y se adapta al ancho de la pantalla.
- **Historial lateral** integra las cinco entradas más recientes de la sesión. **Resumen de sesión** muestra el tiempo activo, el oro estimado y el gráfico de secuencias completadas.
- Los diseños conservan los atajos y el modo mini. Al hacer clic derecho o abrir el menú se puede acceder a los demás controles y volver al diseño clásico.
- Se corrigió el error del historial al cambiar de perfil.

## 50.6.30

### Brawlhalla en segundo plano

- Con el macro activo, TCT y SP leen los píxeles de la ventana del juego aunque otra aplicación la cubra. La lectura se adapta al tamaño del área de juego. El visor indica si el juego está minimizado, cerrado o ha dejado de enviar imágenes.
- Los clics y las teclas solo se envían con el juego en primer plano. La tecla Windows y Alt+Tab siguen activando la pausa. Pulsa **Iniciar** para reanudar.
- Tras tres minutos sin actividad se activa el modo destrucción. Si falta el proceso de Brawlhalla, el macro solicita a Steam que lo abra cada cinco segundos hasta detectarlo. La pausa y el descanso suspenden los intentos. Se conserva el reinicio al cuarto minuto si el juego sigue sin responder en primer plano.

### Historial y galería

- El historial identifica los pasos con nombres breves, sin emojis ni avisos por cada reintento. Los registros anteriores se conservan.
- La galería mantiene la versión elegida y solo muestra los temas de esa época. Al volver a una versión compatible, recupera el último tema elegido. Se puede buscar sin tildes, comparar con la versión actual y reproducir los efectos desde cada ficha.

## 50.6.29

### Menos tirones con Brawlhalla abierto

- TCT y SP comprueban todas las zonas pendientes sobre una sola imagen por barrido. La primera opción usa Direct3D 11 y copia únicamente las zonas de detección. Si falla, Windows realiza una captura conjunta mediante GDI.
- La lectura en segundo plano usa la misma mejora. El visor sigue mostrando los píxeles visibles y los controles de TCT y SP se reservan para el juego en primer plano.
- Se mantienen los colores, las tolerancias, el orden de búsqueda y los tiempos de cada paso. Después de un clic se toma una muestra nueva para verificar la pantalla siguiente.
- El macro mantiene la pantalla despierta sin mover el puntero en cada vuelta. Windows y Alt+Tab siguen poniendo el macro en pausa.
- El parámetro opcional `--pausa` permite recargar el macro en pausa. Pulsa **Iniciar** o usa tu atajo para reanudarlo.

## 50.6.28

### Cyberpunk, Retrowave y Void

Los tres temas conservan sus desbloqueos y estrenan logos, fondos, paletas y partículas. Pulsa el logo en la ventana grande o mini con **Decoraciones** activadas en **Medio** o **Ultra**. Cada escena dura 3,5 segundos.

- **Cyberpunk · Halcón de neón**  El casco dorado refleja las luces de la ciudad en el visor. La lluvia cruza los rascacielos entre carteles de neón. Un barrido enciende la visera. El halcón abre las alas placa a placa, activa los propulsores y despega.
- **Retrowave · Turbo al ocaso**  El deportivo estrena alerón, seis pilotos y dos escapes. Las palmeras enmarcan el sol a franjas y la carretera animada. El coche cambia de carril entre palmeras. Dos chorros azules encienden la pista y el coche se pierde en el horizonte.
- **Void · Singularidad**  El disco rojo se curva alrededor del agujero negro. Dos lunas iluminan las líneas del campo gravitatorio. Una luna pierde fragmentos mientras cae hacia el centro. El anillo de luz se contrae y libera una onda roja.

La [galería](Galeria-BrawlMacro.html) compara los tres diseños con la versión 50.6.27 e incluye las 19 escenas de clic, Púrpura, Cortes y Rastro.

## 50.6.27

### Detección y pausa

- **TCT y SP** siguen leyendo los píxeles visibles del escritorio cuando Brawlhalla pierde el foco. El visor del historial muestra la primera coincidencia y sus coordenadas. Las zonas tapadas por otra ventana muestran los colores de esa ventana.
- El macro solo envía clics y teclas de TCT y SP cuando el juego está en primer plano. Al volver, comprueba los píxeles de nuevo y descarta las acciones pendientes.
- **Windows** (izquierda o derecha) y **Alt+Tab** ponen en pausa los cuatro perfiles. El cambio de ventana sigue funcionando. Para reanudar, pulsa **Iniciar** o usa su atajo (F1 de fábrica).
- Parches dedica todo el espacio a las notas. La [galería](Galeria-BrawlMacro.html) sigue en **Personalización → Herramientas**.

### Ocho efectos nuevos en los logos secretos

Pulsa el logo en la ventana grande o en la mini. Las 17 animaciones de clic duran **3,5 segundos**, aparecen centradas y se desvanecen sin desplazarse desde el logo. Activa **Decoraciones** en **Optimización** con el modo **Medio** o **Ultra**.

- **Nika** rompe las cadenas con un pulso de sol entre nubes.
- **Cosmos** forma un planeta con anillos en una espiral de estrellas. Dos lunas y un cometa atraviesan la órbita.
- **Fénix** asciende desde las brasas y abre las alas de fuego.
- **Hotel Umbral** hace retroceder su reloj. Tras las puertas del ascensor aparece una llave sobre una escalera luminosa.
- **Tinta Lunar** dibuja una media luna con una pluma. Los pétalos caen sobre el reflejo del lago.
- **Retrowave** recorre una autopista de neón con una ciudad a contraluz.
- **Matrix** reúne dígitos en una mariposa de circuitos que se deshace al cerrar las alas.
- **Estrella Rota** separa sus cristales y vuelve a unirlos con hilos de oro.

La galería incluye las ocho escenas nuevas, las nueve anteriores con la nueva transición y las vistas de Púrpura, Cortes y Rastro. Cada ficha con animación tiene un acceso directo al reproductor.

## 50.6.26

### Habilidades del pack Bee

Elige una abeja y **pulsa su logo** en la ventana principal o en la mini. Activa **Decoraciones** en **Optimización** con el modo **Medio** o **Ultra**. Cada animación dura 2,8 segundos y se detiene si cambias de tema o de ventana. El desbloqueo del pack se conserva.

Las cuatro animaciones son interpretaciones visuales de las habilidades de Bee Swarm Simulator.

- **Spicy Bee** enciende seis llamas en círculo. Dos abejas de fuego recorren la órbita con estelas doradas, inspiradas en [Inferno](https://beeswarmsimulatorwiki.com/wiki/spicy-bee/index.html).
- **Precise Bee** proyecta tres blancos y dispara en cadena. Cada impacto enciende una marca turquesa, como en [Target Practice](https://beeswarmsimulatorwiki.com/wiki/precise-bee/index.html).
- **Buoyant Bee** infla cuatro globos azules y sube con uno dorado. Una onda transforma las burbujas y suelta confeti y fichas de miel. Combina [Inflate Balloons y Surprise Party](https://beeswarmsimulatorwiki.com/wiki/buoyant-bee/index.html).
- **Vector Bee** une tres vértices, ilumina la malla y recoge el polen con un barrido. El pulso final enciende las marcas laterales, inspirado en [Triangulate y Mark Surge](https://beeswarmsimulatorwiki.com/wiki/vector-bee/index.html).

La [galería](Galeria-BrawlMacro.html#efectos) reúne los doce efectos del logo. Usa **Ver habilidad** en la ficha de una abeja para reproducir su animación, pausarla o verla a cámara lenta.

## 50.6.25

### Pack Bee

En **Miel**, haz **Ctrl + clic** en el logo grande y pulsa **Empezar el reto**. Memoriza las luces y espera a que aparezca **Tu turno**. Repite el orden sin límite de tiempo.

- Hay tres rondas de **4, 6 y 8 pasos**. Las luces duran cada vez menos. A partir de la segunda ronda puede repetirse una abeja.
- Empiezas con dos vidas para todo el reto. Al primer fallo cambia la ruta de esa ronda. Si pierdes las dos vidas, vuelves al principio.
- El nuevo panel muestra las vidas, la abeja activa y el avance. El rastro del ratón deja libres las tarjetas.
- Al ganar puedes elegir Spicy Bee, Precise Bee, Buoyant Bee o Vector Bee. Si ya tenías el pack, lo conservas y puedes repetir el reto cuando quieras.

### Efectos de los logos

Activa **Decoraciones** en **Optimización** con el modo **Medio** o **Ultra**. Pulsa el logo de uno de estos cinco temas en la ventana grande o en la mini.

- **The Honored One** abre el Vacío Ilimitado con seis luces, anillos y estrellas en movimiento. El Púrpura automático une el rojo y el azul en una espiral y libera dos ondas violetas.
- **King of Curses** invoca el Santuario Malevolente. Una luna roja se eleva sobre las puertas mientras las atraviesan seis tajos. Los cuatro cortes normales aparecen por turnos. Con **Arañazo del ratón**, el filo sigue el recorrido del cursor y se apaga al detenerlo.
- **Kitsune** despliega nueve colas de fuego detrás de la máscara.
- **Leviatán** emerge de un remolino entre burbujas.
- **Sol Negro** cubre el sol y deja una corona encendida con un destello en movimiento.

En la [galería](Galeria-BrawlMacro.html) puedes reproducir las ocho animaciones, detenerlas en un fotograma y verlas a cámara lenta. En Pack Bee encontrarás las capturas del reto y del premio.

## 50.6.24

### Pack Bee

Activa **Miel** y mantén pulsada la tecla **Ctrl** al hacer clic en el logo grande. En **Ruta del néctar**, pulsa **Ver secuencia**. Espera a que se iluminen las cuatro abejas y pulsa cada una en el mismo orden. Puedes repetir la pista y volver a intentarlo sin límite de tiempo.

Al completar el reto ganas el logro **Pack Bee** y los cuatro temas. Puedes elegir uno de inmediato o seguir con Miel. Las cuatro abejas aparecen juntas al final de la lista de temas secretos. El desbloqueo se guarda en la configuración y en su copia de respaldo.

- **Spicy Bee** agita dos pares de alas de fuego. Una llama corona su máscara y pequeñas guindillas ascienden entre las brasas.
- **Precise Bee** lleva una lente roja con un anillo turquesa que gira alrededor de la retícula. Las miras del fondo pulsan a ambos lados.
- **Buoyant Bee** lleva gafas de aviador y una bufanda dorada. Tres globos la elevan sobre las nubes mientras otros dos cruzan el cielo.
- **Vector Bee** despliega alas facetadas entre dos triángulos que giran en sentidos opuestos. Los puntos de la malla se iluminan al fondo.

### Seis temas renovados

- **The Honored One**  Dos lazos de luz azul y violeta se cruzan en el centro de la pupila. Seis destellos orbitan el iris y dos anillos de luz enmarcan el fondo.
- **Barranco Índigo**  La cascada nace entre dos paredes de roca. Los hilos de agua caen a distintas velocidades y se deshacen en espuma sobre el río.
- **Nácar**  La concha se abre en abanico y recoge cinco perlas de distintos tamaños. Los reflejos acompañan el balanceo y las burbujas suben entre los corales.
- **Melocotón**  Las hojas, el fruto y dos flores se mecen juntos. Un surco claro separa las dos mitades del melocotón y caen pétalos en el huerto.
- **Vainilla**  Los pétalos marfil rodean un centro dorado con pequeñas motas. La flor se balancea sobre dos vainas atadas y el fondo se cubre de brotes.
- **Caliza**  Las cámaras del fósil encajan alrededor de una espiral. Un cristal verdoso asoma en la roca y detrás se distinguen los estratos de piedra.

La **galería** incluye los 109 temas. Puedes ver cada abeja junto a Miel y comparar los seis rediseños con la versión 50.6.23.

## 50.6.23

Renovamos los logos y los fondos de cinco temas. En **Parches** puedes abrir la **galería** y comparar cada animación con la versión 50.6.22. Arrastra la barra de tiempo para pausar las dos vistas en el mismo instante.

- **Kitsune**  Las nueve colas se abren en abanico detrás de la máscara. Dos cascabeles se mecen con ella y los fuegos fatuos iluminan el santuario bajo la luna.
- **Hotel Umbral**  Las agujas del reloj giran sobre el mismo eje. Las luces de la marquesina recorren la entrada y dos faroles enmarcan la ciudad al anochecer.
- **Vitral Ámbar**  Ocho pétalos de cristal rodean una gema roja bajo el arco dorado. El reflejo se mueve con el rosetón y dos vitrales más pequeños iluminan los laterales.
- **Siroco**  El viento cruza el sol al atardecer y las aves pasan sobre las dunas. Las crestas de arena conservan su perfil mientras las ráfagas recorren el palmeral.
- **Rosa**  Los pétalos se curvan en espiral y las gotas de rocío se balancean con la flor. Las hojas muestran sus nervaduras y dos ramas floridas enmarcan el fondo rosa claro.

## 50.6.22

Revisamos los 105 temas en movimiento. Corregimos las uniones, los ejes de giro y los reflejos de 36 logos. Las piezas articuladas ahora pueden seguir el movimiento del conjunto y conservar su giro o pulso propio.

En **Parches** encontrarás el resumen y nueve páginas con los cambios por tema. La **galería** compara cada logo con la versión 50.6.21. Puedes elegir una velocidad más lenta o arrastrar la barra de tiempo para detener ambas vistas en el mismo instante.

### Giros y balanceo

- **Luciérnaga**  Las alas baten desde el tórax aunque el cuerpo se incline. La luz del abdomen sigue al insecto y conserva su propio pulso.
- **Cobre Verde**  El remache y la aguja comparten el balanceo de la brújula. La aguja puede girar sin deslizarse por la esfera.
- **Faro de Sal**  El halo y el destello suben y bajan con la linterna. El brillo cambia de tamaño alrededor del mismo punto.
- **Atlas Hundido**  La aleta se inclina desde el pliegue del libro. La línea central y las dos páginas coinciden en la base de la aleta.

### Ramas y raíces

- **Melocotón**  El tallo se balancea desde su unión con la rama. Dos ramitas conectan las hojas con el tallo.
- **Bambú**  Cada grupo de hojas gira desde la caña de la que nace. Las hojas conservan sus distintos ritmos de balanceo.
- **Jardín de Jade**  El borde de la maceta llega a los dos apoyos dorados. El reflejo del tronco alcanza el borde superior.
- **Bosque**  Las ramificaciones de las astas nacen sobre la curva principal. Las marcas de las orejas siguen el contorno del ciervo.

### Marcos y soportes

- **Pizarra**  Las líneas de tiza y la nieve rematan en los mismos vértices. La repisa toca el borde inferior de la pizarra.
- **Vitral Ámbar**  El marco y la base se inclinan juntos. Las uniones laterales de los cristales llegan a las esquinas y la luz se mantiene centrada.
- **Invernadero**  Los montantes llegan desde la pendiente del techo hasta el zócalo. El perfil dorado sigue las dos vertientes.
- **Café**  Los dos extremos del asa tocan la cafetera. La tapa cierra sobre la boca y la base se une al cuerpo bajo la abrazadera.

### Olas y trazos

- **Sal Marina**  La espuma comparte la silueta exterior de la ola. Las gotas se mueven sin chocar con el cristal de sal.
- **Cobre Orbital**  Los dos tramos del anillo comparten la misma curva al cruzar el planeta. El punto turquesa se mantiene en el borde.
- **Grafito**  La ranura del plumín llega a la punta, justo donde empieza la línea de tinta. El trazo acompaña el movimiento de la pluma.
- **Tinta Lunar**  La pluma se inclina alrededor del punto de contacto con la tinta. El destello y su halo permanecen en la punta.

### Piezas articuladas

- **Cyber**  Los cuatro puntos de luz se deslizan por los cables del chip. El brillo interior acompaña al circuito.
- **Discord**  Las cinco barras se inclinan con los auriculares y mantienen su propio ritmo en altura. El cable del micrófono nace en el auricular derecho.
- **King of Curses**  Cada tira de papel cuelga de un punto de la cuerda y oscila a su propio ritmo sin despegarse.
- **Estrella Rota**  Las facetas comparten los vértices del contorno. Cada destello acompaña a su mitad o al fragmento inferior sin perder el parpadeo.

### Pliegues y aristas

- **Laca Turquesa**  Los bordes interior y exterior recorren las puntas de los doce pliegues. Los hilos de la borla terminan dentro del remate.
- **Escarcha**  Los seis brazos repiten la misma geometría. La luz central se desplaza y gira con el cristal mientras cambia de tamaño.
- **Esmeralda**  Las caras exteriores comparten vértices. Los cuatro lados del rombo central coinciden con los cortes que llegan desde las esquinas.
- **Mostaza**  El armazón y las cuatro rejillas se trazan desde el mismo eje. Las varillas terminan en los bordes de cada aspa a lo largo del giro.

### Luz y movimiento

- **Azul**  Los pliegues del papel coinciden en la punta y el ala inferior. El reflejo gira con el avión dentro de los aros.
- **Rojo**  El hilo sale del vértice inferior y pasa por los tres nudos. El destello acompaña a la cometa durante todo el balanceo.
- **Sangre**  Los reflejos laten junto al corazón. Los extremos del pulso coinciden con las luces y las facetas se unen en la punta.
- **Aurora**  Cada línea de luz sigue la curva y el ritmo de su propia franja de color. Las franjas siguen ondulando por separado.

### Círculos y reflejos

- **Sol Negro**  El disco oscuro y los dos arcos que giran en su interior comparten centro con la corona. Los trazos exteriores vuelven al borde solar.
- **Eclipse**  La estrella y el halo crecen desde el mismo punto del borde iluminado mientras la sombra cruza la esfera.
- **Valorant**  Las caras del cristal interior y sus líneas de luz coinciden en los vértices. Los reflejos laterales siguen el movimiento de la figura.
- **Cosmos**  Los bordes del anillo pasan por delante y por detrás del planeta sin escalones. Los destellos se mantienen sobre el tramo iluminado.

### Agua y paisaje

- **Nenúfar**  Los pétalos delanteros coinciden en la base y los brillos acompañan a la flor. Las ondas se deslizan sin cruzarse.
- **Siroco**  Las capas de arena convergen en una sola cresta. El contorno de la duna trasera sigue la curva de la delantera.
- **Alba**  Los trazos claros acompañan al reflejo del sol. Las pequeñas olas a ambos lados ya no dibujan dos líneas superpuestas.
- **Tropical**  Un tallo corto une la hoja naranja con la rama del tucán. La nervadura comienza en la base de la hoja.

## 50.6.21

- **Posición de las ventanas.** Al minimizar, el macro conserva la última posición visible y descarta las coordenadas de Windows como −32000, −32000. Si la ventana principal, el historial, el modo mini o el selector de temas quedan fuera del escritorio, el macro los devuelve a una zona visible. Las coordenadas negativas válidas en otros monitores se respetan.
- **Temas.** Renovamos los logos y fondos de 23 temas y corregimos líneas y uniones en otros 12 logos. El modo automático de Personalizado conserva tus colores y respeta el logo elegido.
- **Galería.** Puedes comparar los 35 cambios con la versión 50.6.20, filtrar por rediseños o correcciones y volver a las colecciones anteriores. Parches incluye nueve páginas de detalles.

### 23 temas con logo y fondo renovados

#### Pétalos y fruta

- **Vainilla**  La luz marca los pliegues de los pétalos y los puntos del centro dorado. Las vainas se mueven juntas entre pequeñas flores.
- **Lila**  Las nervaduras llegan al borde de cada ala y los puntos marfil rodean un rombo central. El fondo incorpora racimos de flores lilas.
- **Arcilla Rosa**  Los tallos nacen en la boca de la vasija. Una cenefa de rombos sigue la curva de la arcilla y los arcos enmarcan la luna.
- **Vino**  Un reflejo distinto en cada uva da profundidad al racimo. Al fondo aparecen hojas, zarcillos y pequeños frutos.

#### Tierra y fuego

- **Desierto**  La montura del camello luce un ribete dorado y borlas. Al fondo, dos palmeras y el sol marcan la línea de las dunas.
- **Cobre**  Cada vuelta tiene su propio reflejo de cobre. Dos terminales redondos rematan el alambre y los circuitos recorren los bordes.
- **Jungla**  Los ojos dorados destacan entre las franjas del pelaje. Los bigotes nacen en el hocico y las lianas caen entre las hojas del fondo.
- **Magma**  La lava sigue las laderas desde la boca del volcán. Las grietas del fondo se bifurcan entre pequeñas brasas.

#### Bajo el agua

- **Océano**  La cresta blanca y el agua avanzan juntas. Las gotas, las aves y el sol del horizonte completan la escena.
- **Leviatán**  Las escamas siguen la curva del cuerpo y los bigotes se unen al hocico. Las ondas y burbujas dan profundidad al agua.
- **Atlas Hundido**  Los cantos dorados se unen en el lomo. La aleta mantiene sus franjas al moverse y la aguja gira desde el centro de la brújula.

#### Viento y luz

- **Laca Turquesa**  Los arcos siguen los pliegues del abanico. El cordón sale del remache dorado y lleva la borla hasta el extremo derecho.
- **Eléctrico**  El pico y el ojo se distinguen sobre el plumaje azul. Los arcos tienen el mismo centro y el brillo sigue la punta del rayo.
- **Sky**  Cuatro cuerdas sujetan la cesta de mimbre. Un reflejo recorre el globo y unas aves cruzan el cielo junto al sol.
- **Estrella Rota**  Los destellos viajan con cada mitad de la estrella. Una grieta luminosa separa las caras y pequeños cristales flotan al fondo.

#### Ciudad digital

- **Glitch**  La nariz y la sonrisa comparten eje. Los dos ojos tienen destellos de neón y las franjas de interferencia se desplazan sin recortarse.
- **Matrix**  El puente encaja en las dos monturas. Las lentes oscuras reflejan el código verde mientras la lluvia de símbolos cae detrás.
- **Retrowave**  Los soportes unen los espejos a la carrocería. Los pilotos tienen reflejos rojos y el parachoques sigue el eje del coche sobre la carretera animada.
- **Cyberpunk**  El visor rosa encaja entre la frente y la mandíbula. El auricular tiene dos aros concéntricos y los circuitos enmarcan la ciudad.

#### Entre dos mundos

- **The Honored One**  Los dos lazos pasan por el centro de la pupila con un cruce continuo. El iris y sus rayos se expanden desde el mismo punto.
- **Hotel Umbral**  Las molduras terminan bajo la esfera del reloj. Las ventanas tienen luz cálida y los escalones siguen el ancho de la entrada.
- **Kitsune**  Los reflejos dorados siguen las puntas de las colas. Las marcas rojas de la máscara enmarcan los ojos y dos llamas iluminan el santuario.
- **Personalizado**  El logo automático tiene un pincel delineado y una paleta con gotas de pintura. La galería usa los colores de muestra. El macro conserva tus colores y tu elección de logo.

### 12 logos con trazos corregidos

#### Arquitectura y líneas

- **Bambú**  Cada nudo sigue la inclinación de su caña. Las líneas superiores quedan detrás de las hojas.
- **Malva**  La chimenea termina detrás de las tejas y el reflejo sigue las dos pendientes. El sendero acompaña a la puerta al moverse la casa.
- **Faro de Sal**  Las franjas se ajustan a la silueta de la torre. Los postes del balcón llegan a la barandilla y los marcos cierran la linterna.
- **Estación Niebla**  Las traviesas llegan a ambos raíles. El pantógrafo y las franjas del frontal se alinean con el centro del tren.

#### Detalles en movimiento

- **Profundo**  La lámpara, el halo y su destello se mueven con la punta de la antena del pez. El brillo queda centrado incluso al girar.
- **Naruto**  La costura de cada extremo sigue la curva de la tela y se mueve con ella sin sobresalir.
- **Minecraft**  El salto de agua respeta la cara del bloque. Las manchas de color de la copa siguen la perspectiva de cada lado.
- **Sakura**  Los tallos llegan a la base de cada capullo y las nervaduras nacen en la unión de las hojas con la rama.

#### Agujas y órbitas

- **Brújula Polar**  Las cuatro puntas giran alrededor del remache central. Las aristas de la base de hielo llegan a los vértices de cada cara.
- **One Piece**  La anilla encaja en el eje superior de la brújula. Los dos extremos de la aguja conservan la misma distancia al centro al girar.
- **Void**  Desaparecen las dos líneas sueltas que cruzaban la zona oscura. Los reflejos se concentran en los aros y en el disco inclinado.
- **Dorado**  El satélite recorre el borde de la esfera. Las agujas parten del mismo eje y se distinguen sobre la estrella sin líneas cruzadas.

## 50.6.20

- Renovamos los emblemas y fondos de 32 temas. Las ocho páginas que siguen al resumen de Parches explican los cambios de cada uno.
- La galería abre con las 32 comparaciones frente a la versión 50.6.19. Los filtros **50.6.19** y **50.6.18** reúnen los 28 y 22 diseños anteriores. **Todos** conserva los 105 temas.
- Los botones, los requisitos de desbloqueo y la configuración de Personalizado se mantienen.

### Papel y tinta

- **Pergamino**  Un aro dorado perfila el sello rojo. La luz marca los pliegues del papel y las esquinas llevan adornos de tinta.
- **Tinta Azul**  La pluma tiene barbas más finas y un trazo dorado al pie del tintero. Dos gotas flotan junto al cristal sobre un fondo de papel pautado.
- **Ceniza**  Una brasa ilumina el cañón de la pluma. Las chispas suben desde las grietas del terreno y los tonos grises se oscurecen hacia la base.
- **Tinta Lunar**  La luna muestra pequeños cráteres y un borde de luz. La punta de la pluma brilla sobre el agua y aparecen constelaciones a ambos lados.

### Agua y nácar

- **Nácar**  La perla central refleja tonos azules y lilas. Dos perlas pequeñas descansan a sus lados mientras suben burbujas entre los corales.
- **Agua**  La gota central recoge un reflejo blanco en la base. Dos gotas pequeñas se mueven a distinta altura y el agua forma círculos a los lados.
- **Nenúfar**  Los pétalos pasan de rosa pálido a frambuesa alrededor de los estambres dorados. Dos flores más se mecen sobre sus hojas en el estanque.
- **Porcelana**  Un tallo en espiral completa la flor azul del jarrón. Dos filetes dorados y un reflejo blanco destacan sobre el esmalte.

### Hielo y refugio

- **Escarcha**  Una estrella blanca pulsa dentro del cristal central. Seis puntas de hielo rodean el copo y una cordillera nevada recorre el fondo.
- **Polar**  Las orejas y las mejillas tienen mechones azules, con bigotes finos a ambos lados del hocico. Al fondo cae nieve sobre los abetos.
- **Malva**  La luz cálida de las ventanas contrasta con la fachada lila. Un sendero sale de la puerta y dos vallas bordean el jardín.
- **Menta**  Dos hilos de vapor suben junto a las hojas de la taza. Una gota refleja la luz y las ramas de menta enmarcan la escena.

### Huerto y café

- **Limón**  La piel del limón tiene poros diminutos y una gota de zumo flota sobre la rodaja. Dos ramas cargadas de fruta se balancean en el fondo.
- **Mandarina**  Los gajos alternan tonos de ámbar y naranja, con cuatro semillas claras. Las ramas del huerto destacan sobre las colinas oscuras.
- **Café**  Las caras de la cafetera reflejan distintas franjas de luz. Dos granos descansan en la base y un tercer hilo de vapor sale de la tapa.
- **Jardín de Jade**  La luna ilumina dos puentes sobre el estanque. El bonsái luce hojas en varios tonos de jade y la maceta lleva un rombo dorado.

### Metal y cristal

- **Cobre Verde**  La rosa de los vientos oscila dentro de un bisel de cobre con ocho remaches. Dos escalas curvas y líneas de rumbo rodean la esfera.
- **Vitral Ámbar**  El rombo central refleja la luz entre paneles de color miel y cobre. Dos arcos de vidrio repiten el dibujo en los laterales.
- **Esmeralda**  Los bordes dorados y los reflejos blancos perfilan la gema. El centro alterna verdes claros y oscuros sobre un fondo de cristales.
- **Obsidiana**  Los cristales negros reflejan la luz de la luna en los bordes. Las vetas violetas vuelven a aparecer en los riscos del fondo.

### Luces nocturnas

- **Luciérnaga**  Las alas se abren más y el abdomen emite una luz cálida. Ocho puntos giran alrededor de la luciérnaga y otras luces brillan entre la hierba.
- **Invernadero**  Los reflejos perfilan el techo de vidrio y una luz cálida destaca la flor central. Las enredaderas trepan por los paneles laterales.
- **Veneno**  Una gema verde adorna el cuello del frasco. El borde claro del líquido y las burbujas que ascienden detrás destacan sobre un fondo oscuro.
- **Profundo**  El señuelo tiene un halo turquesa y una fila de puntos de luz recorre el pez. Los rayos que llegan de la superficie iluminan las algas.

### Pulso digital

- **Neón**  Dos cables sostienen el rótulo verde. Un rayo corona las letras y las líneas de luz del fondo se prolongan en el suelo.
- **Cyber**  Cuatro puntos de luz recorren las pistas del chip. El cubo tiene tres caras de distinto color y dos nodos hexagonales aparecen en el fondo.
- **TikTok**  Dos luces de color cian y rosa giran alrededor de la nota. Las barras a ambos lados cambian de altura a ritmos distintos.
- **Premium**  El engranaje conserva su tamaño y su giro. Un aro de cuatro rombos gira en sentido contrario, mientras ocho puntos rodean el eje.

### Cielo y fuego

- **Naruto**  Las bandas de luz cruzan la placa metálica y los seis remaches tienen pequeños reflejos. El viento arrastra hojas sobre las montañas.
- **Fénix**  El arco del sol enmarca las alas. Las plumas combinan oro, naranja y granate, con pequeñas brasas que se elevan a los lados.
- **Eclipse**  Las marcas doradas y los arcos exteriores giran en sentidos opuestos alrededor del disco. Un destello pulsa en el borde de la sombra.
- **Void**  El disco rojo tiene un borde incandescente y dos destellos. Tres arcos giran alrededor del agujero negro y las estelas se curvan hacia el centro.

## 50.6.19

- Refinamos los emblemas y fondos de 28 temas. Las siete páginas siguientes al resumen de Parches detallan los cambios.
- Mejoramos el contraste del texto en la barra y los botones de Bambú, Rosa, Atardecer, Monocromo, Grafito, Melocotón y Naranja.
- En **Rojo**, el fondo del botón se oscurece al pasar el cursor para que se lea mejor el texto blanco.
- La galería compara estos 28 temas con la versión 50.6.18. El filtro **Anteriores** reúne los 22 diseños de la tanda previa. **Todos** muestra los 105 temas.

### Flor y jardín

- **Corona de Polen**  Una gema de jade entre dos rombos de oro adorna la base de la corona. Los pétalos tienen bordes dorados y el polen flota sobre las flores del fondo.
- **Plantas vs Zombis**  El centro de ámbar y los pétalos naranjas destacan junto a la lápida agrietada. La luna se alza sobre la valla y las casillas del jardín.
- **Bambú**  Las cañas son más gruesas y las hojas se mecen a distintas alturas. El texto verde oscuro se lee mejor en la barra y los botones.
- **Rosa**  Las gotas reflejan la luz en los pétalos de la rosa. Oscurecimos el tono frambuesa de la barra y los botones para que destaque el texto blanco.

### Bloques y sonido

- **Minecraft**  Sobre la isla flotan un pequeño cubo azul y nubes escalonadas. El agua baja junto al árbol desde la hierba hasta la base de tierra.
- **Spotify**  Los reflejos giran sobre los surcos del vinilo. El brazo termina en una aguja verde y las diez barras del ecualizador se mueven a ritmos distintos.
- **Discord**  La señal alterna luz blanca y verde menta. Los auriculares tienen reflejos y la voz se extiende en ondas a ambos lados.
- **Brawl**  El borde dorado separa la estrella del escudo azul. Las alas tienen reflejos celestes y dos destellos acompañan el movimiento de la insignia.

### Cielos y brasas

- **Cosmos**  La luz violeta perfila el planeta. El anillo pasa del oro al rosa y dos lunas se mueven entre constelaciones.
- **King of Curses**  El santuario se recorta contra una luna roja. Dos faroles iluminan los pilares, con talismanes bajo el travesaño y cortes de luz en diagonal.
- **Cobre Orbital**  Una franja turquesa cruza el planeta de cobre. Un satélite pequeño y dos puntos de luz marcan la trayectoria del anillo.
- **Ascua**  La llama pasa del amarillo claro al granate. Las brasas se elevan a distintas alturas sobre dos lenguas de fuego.

### Luz de costa

- **Atardecer**  Una bandera corona el mástil y los reflejos se mecen bajo el casco. La barra y los botones llevan texto ciruela sobre coral.
- **Sal Marina**  Varias líneas de espuma siguen la curva de la ola y las gotas saltan sobre la cresta. Dos aves cruzan el horizonte.
- **Faro de Sal**  El faro ilumina la barandilla y las rocas. Los haces se abren a ambos lados y la luna se refleja entre las olas.
- **One Piece**  La punta roja de la aguja gira sobre una rosa de ocho puntas. Una ruta y una cruz aparecen en la carta de navegación del fondo.

### Trazos y piedra

- **Monocromo**  Las líneas de la crin resaltan sobre un tablero en perspectiva, entre dos torres. Los botones y la barra en gris oscuro conservan las letras blancas.
- **Grafito**  El plumín termina en un trazo curvo con dos gotas de tinta. El azul de los botones y de la barra es más oscuro para facilitar la lectura.
- **Caliza**  Los bordes de la espiral tienen más profundidad. Los pequeños poros del fósil y los estratos del fondo le dan textura a la piedra.
- **Pizarra**  La montaña se distingue mejor sobre la pizarra azul oscuro. Aparecen estrellas junto a la luna y siluetas de pinos a los lados.

### Bruma y montaña

- **Nube**  El sol tiene un halo cálido y la nube refleja tonos celestes en la base. Dos ráfagas recorren el cielo del fondo.
- **Bosque**  Dos reflejos iluminan la mirada del ciervo. Un arco verde enmarca las astas sobre varias filas de abetos.
- **Estación Niebla**  Los dos faros del tren brillan sobre las vías. Las farolas se alejan en perspectiva y la niebla cruza la estación.
- **Barranco Índigo**  Los reflejos bajan por la cascada y se dispersan en gotas al llegar al río. El fondo tiene dos filas de acantilados.

### Fruta y viento

- **Melocotón**  La piel del fruto pasa del amarillo al coral y tiene pequeñas motas. La barra y los botones ahora usan letras marrones sobre melocotón.
- **Naranja**  Cada gajo recoge la luz junto a la corteza. La hoja verde contrasta con la rodaja y el texto oscuro resalta en la barra y los botones.
- **Siroco**  Dos aves pasan frente al sol. Los granos de arena siguen el viento sobre dunas de color azafrán y cobre.
- **Brújula Polar**  La aguja gira sobre una escala de 24 marcas, con un centro turquesa. Una aurora ondula detrás de las cumbres heladas.

## 50.6.18

- Parches incluye un resumen por tema y un acceso directo a la galería. Las seis páginas siguientes explican los cambios visuales de la versión 50.6.17.
- La galería abre con los 22 temas refinados. Selecciona una miniatura para comparar el emblema, el fondo y los colores de los botones con la versión 50.6.16.
- El filtro Todos mantiene los 105 temas. El selector Edición conserva las comparaciones anteriores.

## 50.6.17

- 22 emblemas refinados. Azul y Rojo estrenan aros con estelas de luz. Los otros 20 temas incorporan fondos renovados y mayor contraste en los botones claros.
- La galería permite comparar los 22 temas con la versión 50.6.16. Se conservan las ediciones anteriores y los 105 temas.

### Luz y órbitas

- **Valorant**  El cristal flota sobre una plataforma de luz roja. Los reflejos separan sus caras y las marcas turquesa se acercan y se alejan del centro.
- **Sol Negro**  Los rayos y la corona giran en sentidos opuestos. Un destello dorado ilumina el borde inferior del eclipse y deja el centro a oscuras.
- **Azul**  Las estelas se afinan detrás de dos puntos de luz. Las marcas del aro interior giran en sentido contrario, alrededor del mismo planeador.
- **Rojo**  Dos estelas rojas con puntas doradas giran alrededor de la cometa. El aro interior gira en sentido contrario y deja espacio para la cola.

### Agua y hielo

- **Submarino**  Los tres ojos de buey reflejan la luz del agua. Aparecen peces y algas en el fondo, y las burbujas sustituyen a los ecos de sonar.
- **Tundra**  La liebre mueve las orejas sobre un bloque de hielo con nuevas facetas. Detrás se ven cumbres nevadas y ráfagas de viento.
- **Hielo**  Las caras de los cristales alternan azul, violeta y blanco. Los destellos del centro también se ven en los bordes del fondo.
- **Aurora**  Las cortinas verdes y violetas ondulan a distinto ritmo. El lago recoge sus colores bajo las cumbres nevadas.

### Flores y hojas

- **Sakura**  Las ramas se extienden por las esquinas. Los bordes rosados, los centros dorados y los puntos de luz distinguen las flores de los pétalos que caen.
- **Lavanda**  El lazo dorado tiene pliegues y un broche brillante. Las espigas se mecen sobre un campo de lavanda con varias hileras.
- **Verde**  Las gotas se mueven con el helecho y reflejan la luz sobre las nervaduras de las hojas. Por el fondo caen pequeñas hojas enteras.
- **Tropical**  El tucán tiene reflejos en el pico y líneas turquesa en las alas. Al fondo aparecen flores, hojas de palmera y un sol anaranjado.

### Dulces y espigas

- **Chicle**  Cada caramelo de la máquina tiene un reflejo redondeado. La manivela oscila y las burbujas de tres colores flotan a distintas alturas.
- **Miel**  El reflejo sigue a la gota cuando se estira. Las alas de la abeja se mueven en pareja y las celdas del panal tienen más relieve.
- **Mostaza**  El molino conserva el giro continuo. La luz perfila las aspas y la ventana mientras las espigas se balancean delante de las colinas.

### Sol y luna

- **Noche**  La mirada del búho se desplaza suavemente. La luna ilumina las plumas y una estrella fugaz cruza el cielo por encima de los pinos.
- **Alba**  Las montañas se separan en planos de color rosa y cobre. La luz del sol se refleja en el agua y las aves cruzan el cielo.
- **Nika**  La sonrisa se ensancha y se relaja. Los rayos giran alrededor de un halo cálido y las nubes tienen reflejos en espiral.

### Cristal y metal

- **Sangre**  Las facetas del corazón laten junto a la línea del pulso. Dos puntos de luz marcan sus extremos y las gotas tienen un reflejo propio.
- **Abismo**  Los brazos del remolino alternan violeta y azul. Los arcos luminosos del centro giran en sentido opuesto a los brazos.
- **Dorado**  Un reflejo recorre el bisel grabado. La pequeña esfera turquesa sigue su órbita sobre la rosa de los vientos.
- **Pokémon**  La lupa tiene un reflejo en el cristal y un borde metálico. El mapa incorpora una brújula, una bandera y un sendero punteado.

## 50.6.16

- 22 emblemas y fondos revisados. Nuevos degradados para cristal, metal y luz. Los aros de Azul y Rojo y las aspas de Mostaza completan vueltas continuas.
- Alba, Tropical, Miel, Mostaza, Verde, Hielo, Lavanda, Sakura, Chicle, Tundra, Azul, Submarino, Aurora, Rojo, Sangre, Dorado, Abismo, Noche, ✦ N I K A ✦, ◓ Pokémon, ⌖ Valorant, Sol Negro.

## 50.6.15

- Nueve emblemas renovados y nuevos aros de luz en Azul y Rojo. El planeador y la cometa quedan dentro de las órbitas durante la transición.
- Alba, Tropical, Miel, Mostaza, Azul, Aurora, Rojo, Sangre, Dorado, Abismo, ✦ N I K A ✦.

## 50.6.14

- Once emblemas refinados con luces, curvas y detalles nuevos desde la miniatura hasta el modo principal. Puedes compararlos en la galería.
- Verde, Hielo, Lavanda, Sakura, Chicle, Tundra, Submarino, Noche, ◓ Pokémon, ⌖ Valorant, Sol Negro.

## 50.6.13

- 18 temas con emblemas y fondos nuevos. Gojo estrena un iris de hielo, Matrix tiene lluvia de código y Retrowave recupera el sol entre montañas con una carretera de neón en movimiento.
- También se han retocado Océano, Electrico, Glitch, Vino, Magma, Atlas Hundido, Cyberpunk, Hotel Umbral, Vainilla, Desierto, Lila, Arcilla Rosa, Jungla, Laca Turquesa y Estrella Rota.
- La galería incluye las 18 comparativas con la versión 50.6.12. Se mantienen los 105 temas y sus rutas de desbloqueo.

## 50.6.12

- El brillo recorre las barras y sus botones sin cortes. Al pasar el ratón, el icono se eleva y la luz se desvanece en el fondo. El barrido mantiene el ritmo en todos los modos de rendimiento.

## 50.6.11

- Leviatán estrena una cabeza más definida, escamas curvas, aletas de dos tonos y un movimiento suave del cuerpo y la cola.

## 50.6.10

- Historial con rueda sin barra visible y lectura estable. 36 emblemas renovados, nuevos fondos para Sky, Naruto y Premium y botones integrados en el degradado RGB del historial.

## 50.6.9

- Los 30 temas secretos se agrupan por color. Personalizado queda al final del selector, de Favoritos y de la galería.

## 50.6.8

- El actualizador reintenta la descarga desde la API de GitHub, comprueba que el archivo esté completo y distingue una versión anterior de una descarga ilegible.

## 50.6.7

- Separador de AFK Smart más corto, decoraciones recortadas al contorno de la ventana y fundido de escenas sincronizado con el logo, con o sin partículas.

## 50.6.6

- TCT: enteringroom1 y enteringroom2 detectan en (1606, 566). El panel de Webhook muestra el título, los eventos y los botones sin emojis.

## 50.6.5

- 20 logos redibujados, paletas revisadas en los 30 temas secretos y 8 públicos. Nueve logros en Rachas y días, con progreso y récords guardados.
- Las rachas cuentan secuencias completas. Parar, cambiar de perfil, quedar AFK o entrar en descanso corta la racha. El récord se conserva.
- Cada fecha local con el macro activo suma un día. Al saltar un día solo se reinicia la racha diaria. El recuento empieza con esta versión.
- La galería conserva las ediciones anteriores y permite comparar con 50.6.4.

## 50.6.4

- Fundido suave de los emblemas sincronizado con la transición cromática, también en modo mini y tema personalizado. Dos temas secretos con emblemas propios, partículas y pistas en Logros.
- Nuevos secretos: Plantas vs Zombis y TikTok. Total: 105 temas.

## 50.6.3

- DSTV: círculo 20 píxeles más arriba. Cada cuadrado de 3×3 envía Espacio al detectar cuatro blancos, sin cooldown y con rearme al desaparecer la detección.

## 50.6.2

- Refinados 19 emblemas: siluetas más reconocibles, volumen, degradados, detalles y movimientos coordinados. Incluye los tres secretos de la colección 50.6.

## 50.6.1

- El selector agrupa los giros de rueda y dibuja las miniaturas fuera del repintado de Windows. La animación al pasar el ratón vuelve al dejar de desplazar la lista. El macro corrige la ruta de los watchdog antiguos.

## 50.6.0

- La transición de color llega a Estadísticas, Logros, Personalización, sus editores, Webhook, Tutorial, Parches, Actualizador y el modo mini. El selector suaviza el cambio de la cabecera al desplazarse. Llegan 10 temas públicos y 3 secretos con pistas en Logros.

## 50.5.4

- Las tres galerías se reúnen en un único selector de edición por tema. El grafo incluye la versión del macro y las zonas de detección de píxeles de TCT y SP.

## 50.5.3

- El engranaje RGB de Premium es un 25 % más pequeño y gira alrededor del mismo centro.

## 50.5.2

- Void tiene un agujero negro con disco de acreción rojo y un fondo a juego. Premium recupera el engranaje original del macro con un degradado RGB animado.

## 50.5.1

- Luciérnaga bate las alas y enciende su abdomen. Invernadero estrena un pabellón de cristal con una orquídea que se mece. Los detalles de los emblemas recientes acompañan a su pieza y el selector permite ver el movimiento al pasar el ratón.

## 50.5.0

- Hotel Umbral estrena un portal con llave suspendida, Atlas Hundido una ballena celeste y Corona de Polen una diadema de ámbar. Kitsune y Tinta Lunar reciben nuevos degradados. Los 25 temas secretos tienen emojis en el selector.

## 50.4.3

- Reescritas las pistas de 15 logros secretos. Cada una da una referencia al panel, al gesto o a los temas implicados y deja parte del acertijo por resolver.

## 50.4.2

- Los temas públicos se agrupan de claro a oscuro, con los nuevos junto a tonos parecidos. Los secretos desbloqueados aparecen al final. La galería y el selector de logos siguen el mismo orden.

## 50.4.1

- Las pistas de 15 logros secretos indican dónde hacer clic o qué temas elegir en orden. Las tarjetas dan más espacio al texto.

## 50.4.0

- Acabado de los seis temas claros y los trece oscuros recientes. Los emblemas recuperan sus siluetas, con degradados en las superficies principales y contornos más legibles. Los fondos conservan una luz más suave.

## 50.3.1

- Pergamino, Limón, Porcelana, Escarcha, Malva y Nácar reciben emblemas con luces, sombras y más detalle en los fondos.
- Orden de claro a oscuro con transiciones entre tonos en el selector y en la galería.
- La galería incluye los 90 temas, las comparaciones animadas y este historial de cambios.
- Los favoritos y los ajustes guardados reconocen los nombres anteriores.

## 50.3.0

- Seis temas claros con sus propios emblemas, fondos animados y partículas. Disponibles en Temas desde el primer arranque.
- Colección Claros v50.3 en la galería.

## 50.2.1

- Trece emblemas rediseñados con siluetas propias para los diez temas abiertos y los tres secretos de v50.2.
- Comparación animada de los emblemas en la galería.

## 50.2.0

- Diez temas abiertos y tres secretos con emblemas, escenas y partículas propias.
- Tres logros con pistas para descubrir los temas secretos en Logros → Temas.
- Galería animada actualizada con los trece diseños.

## 50.1.2

- En TCT y SP, cambiar de ventana mantiene el macro encendido. Las acciones vuelven al regresar a Brawlhalla.
- El tutorial explica cómo funciona la reanudación.

## 50.1.1

- Restaurada la X de cierre junto al botón de minimizar de la ventana principal.

## 50.1.0

- Kitsune renovado con una máscara de marfil, nueve colas, un santuario y fuegos fatuos.
- Añadidos Jardín de Jade y Cobre Orbital, con sus propios emblemas, escenas y partículas.
- Tinta Lunar es un tema secreto. El logro Tinta de medianoche contiene la pista.
- Galería animada actualizada con los cuatro diseños.

## 50.0.0 | MacroSmart v50

- Kitsune, tema secreto con máscara de zorro, fuego fatuo y un santuario en el fondo.
- Seis logros nuevos de secretos, favoritos, personalización y progreso.
- Incluye la intro breve y los cambios de Temas, botones y bordes de las versiones 32.21.1 y 32.21.2.

## 32.21.2

- Azar y Todos integrados en la barra de Temas con menos contraste y un tamaño más discreto.
- Estrellas de favoritos más pequeñas y pegadas a la esquina para dejar más espacio al nombre y al logo.

## 32.21.1

- Intro de un segundo sin el botón Saltar.
- Temas compacto con Azar a la izquierda, Todos a la derecha y la paleta del primer tema visible.
- Borde inferior en la ventana principal y cierre por doble clic desactivado en la ventana principal y el historial.

## 32.21.0

- Quedan cuatro perfiles. Una selección antigua retirada pasa a TCT y espera a que se pulse Iniciar.
- Pistas de Logros con letra más pequeña, más espacio y mayor contraste.
- Doble clic en la barra de Temas para cerrar el panel. La barra se puede arrastrar.

## 32.20.3

- Estrellas de favoritos más pequeñas, integradas en la esquina superior de cada tarjeta de Temas.

## 32.20.2

- Botones de Estadísticas redondeados y con los colores del tema.
- Retiradas las X de cierre. Doble clic en la barra superior para cerrar las ventanas.
- En modo Mini, el doble clic vuelve a la ventana principal. El gesto del tema secreto pasa al título interior.

## 32.20.1

- Panel Temas más compacto. Retirados la X, el buscador, las flechas y el contador.
- Favoritos y Azar usan los botones del macro y siguen los colores del tema activo.
- La lista se desplaza con la rueda. Esc o el botón Temas cierran el panel.

## 32.20.0

- Retirado el selector de resolución y la aplicación de modos de pantalla.

## 32.19.0

- Selector manual de resolución para la pantalla principal en Personalización → Configurar macro.
- Si pasan 15 segundos sin confirmar, Windows vuelve al modo anterior.
- Las coordenadas de detección se recalculan tras el cambio.

## 32.18.1

- Corrección del error de Update al comparar la versión descargada con las notas del parche.
- El archivo que consulta Update vuelve a contener solo el número de versión.

## 32.18.0
- Intro de unos cuatro segundos con el tema activo y botón Saltar.
- Arranque limpio para instalaciones nuevas. Las partículas, la estela y otros efectos se activan desde Personalizar.
- La estela reaparece al volver a una ventana del macro.
- Nuevos avisos de logros, opción de envío a Discord y pistas más sutiles.
- Retiradas las descripciones redundantes del centro de personalización.

## 32.17.0
- Estadísticas: sesión y total en vivo, exportación y acceso directo a logros.
- Seis logros nuevos y mejoras de legibilidad en su ventana.
- Galería antes y después en Personalizar → Herramientas.
- Retirados el RGB global, los sonidos retro y el editor de pasos con sus tres perfiles Custom.

## 32.16.0
- Buscador de temas por nombre, con o sin tildes.
- Favoritos guardados con prioridad en la lista y filtro propio.
- Botón Azar para elegir otro tema desbloqueado al abrir.

## 32.15.0
- Logos con contornos más definidos, luces suaves y capas de profundidad.
- Fondos por tema con planos animados.
- 67 partículas vectoriales propias.
- Gojo conserva el infinito blanco original.

## 32.14.1
- Tres modos visuales: Eco, Medio y Ultra.
- Retirado el indicador de partículas de la ventana principal.
- El desplazamiento de las partículas se calcula según el tiempo entre fotogramas.

## 32.13.0
- Selector de logo con modo Automático para el tema personalizado.
- Aleatorizar conserva el logo y la decoración por defecto, con dos casillas independientes.

- Neon estrena un rótulo de neón verde con reflejos animados.

- Corregido el fallo de sintaxis en los saltos de línea del tutorial.

- Gojo vuelve a mostrar el infinito blanco original con su punto de luz.
- Editor de tema con borrador, vista previa, botón Aleatorizar y Guardar y activar.
- 14 fondos redibujados para diferenciar paisajes, texturas y movimiento.
- Tutorial con primeros pasos, pausa al cambiar de ventana, detección y personalización.

Rediseño anterior: emblemas animados, miniaturas de temas, pausa de tct/sp al cambiar de ventana y retirada del ajuste automático de resolución.
