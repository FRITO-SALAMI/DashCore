# Rediseño de estilos de mapas — revisión local

## Referencias anteriores revisadas

Se comparó Neon World de DashCore 0.0.2 (`44f3e5c`, archivo de 1,084 líneas) y Orbit World de la primera base 2.0 (`4689a73`, archivo de 1,545 líneas) con los estilos actuales. Su composición característica era mapa protagonista, contornos luminosos, globo de gran tamaño, iluminación por capas y lecturas flotantes. Las capturas del propietario también se usaron como referencia visual. Se recupera esa composición con nuevas superficies e instrumentos; no se restauran los marcos de música, el menú hamburguesa, logos, textos USB/OBD ni el marcador geográfico antiguo.

## Resultado

- Neon World: continentes luminosos, relieve de contorno, puntos de luz, instrumentos de marco angular, velocímetro de doble aro metálico y barra de RPM. La cartografía se conserva como lista vectorial `ui.Picture` propiedad de la vista activa y se libera al cerrarla o cambiar de color. La capa ambiental repinta a 12 Hz como máximo; no utiliza un temporizador periódico independiente ni filtros de desenfoque por fotograma.
- Orbit World: se conserva la proyección geográfica correcta, rotación independiente de la telemetría y marcador TÚ. Se amplía la presencia visual con terreno de tonos naturales, costa, iluminación esférica, aros exteriores, superficies flotantes y velocímetro trabajado. Se mantienen las posiciones y tipografía guardadas en los gadgets v4. Las miniaturas son estáticas y no solicitan ubicación. Se ajusta también el límite de fotogramas si el dispositivo pasa a modo de pocos recursos después de crear la vista.
- Road Atlas: consola de vehículo y velocímetro a un costado, navegación al centro y lecturas al otro; en radios estrechos las lecturas pasan debajo del mapa. Conserva el botón de luces del vehículo, la unidad global, música de DashMix y orientación al rumbo. Las calles tienen un contorno adicional para separar niveles; no se inventan edificios ni carreteras.
- Vistas previas coherentes con los diseños activos. La miniatura de Road Atlas usa una muestra pequeña derivada de las calles OSM de Santo Domingo, sin abrir una sesión GPS ni cargar el grafo completo de navegación. La atribución OSM se conserva.
- Colores editables, lecturas ampliadas, herencia de las alertas globales y del comportamiento de DashMix de la revisión anterior. Purple Maps sigue retirado del catálogo, junto con los otros estilos eliminados previamente.

## Alcance conservado

Sin cambios al transporte Bluetooth/OBD, datos de diagnóstico, permisos, cuentas o backend. Sin APK nueva y sin publicación en Vercel. La cobertura offline continúa siendo Santo Domingo.

## Verificación

Capturas reales del renderizador de Flutter, con datos de demostración, no fotografías de un dispositivo físico. Pruebas de composición en 640×360, 1280×720 y 1920×1200 con texto al 125%; cambio de color y pausa de animación al ocultar o salir de la app. Se vuelven a ejecutar las regresiones de proyección geográfica y rutas locales.

Resultado: 109 pruebas automatizadas aprobadas. Comprobación estática de los archivos de mapas sin errores ni advertencias; permanecen sugerencias de estilo anteriores del código. No se midió RAM/FPS en un radio físico.
