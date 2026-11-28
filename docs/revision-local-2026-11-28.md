# Revisión local de DashCore — 28 de noviembre de 2026

Publicación detenida por instrucción del propietario. No generar una nueva descarga ni desplegar Vercel como parte de esta revisión. La versión pública y sus enlaces quedan pendientes de la siguiente autorización de publicación.

## Cambios

- Catálogo depurado: Carbon Pulse, Apex GT, Drive Core, Racing Pro, Vista Cenital, Purple Maps, Hellish Red, Racing HUD, Race Cluster, DashCore Pro y las variantes duplicadas de Tesla dejan de ofrecerse. Se conservan las posiciones del enum para no reinterpretar preferencias de versiones anteriores. Las selecciones antiguas se migran a diseños conservados.
- Sin insignia DashCore ni etiquetas de transporte OBD/USB/GPS en el tablero. Las explicaciones técnicas quedan en conexión y diagnóstico.
- Lecturas principales más grandes, color elegido por el usuario y alerta global coordinada con las alertas existentes. Un único pulso, solo durante la advertencia y mientras el tablero es visible; valores de velocidad y temperatura señalan el exceso en rojo. Los límites se comparan con datos originales en km/h y Celsius.
- Retro de instrumentos horizontales de los años 60–70, EV con segmentos deportivos y transiciones de RPM, Tesla con composición limpia, carriles, vehículo cenital y datos reales. Ningún acceso a teléfono ni aplicaciones externas en la nueva vista Tesla. Vistas previas nativas coherentes con los tableros.
- Vehículo decodificado según espacio físico, hasta los 887 píxeles de ancho originales. Conserva el límite global de caché. Nuevos colores de luz delantera y trasera, guardados localmente; haz delantero continuo en abanico. Road Atlas usa su icono de vehículo para encender/apagar. Garaje sin diagnóstico duplicado.
- Mapa orientado por rumbo, flecha al 68% de altura, giro manual y norte, zoom con dos dedos, kilómetros restantes independientes de la instrucción. Solo GPS del equipo; sin selección de USB. Índice espacial de carreteras e índice de búsqueda normalizado para evitar recorrer o normalizar todos los datos en cada dibujo/tecla.
- DashMix: disco en silencio; título, pausa y siguiente cuando reproduce. Un canal nativo compartido usa el contrato local existente de DashMix y su MediaSession. Sin permisos nuevos. Solo se suscribe mientras el gadget es visible; no se inicia reproducción al consultar el estado. Si DashMix falta, está deshabilitado o su versión no expone el contrato, se mantiene el icono.
- Diagnóstico con glosario opcional de PID, DTC, monitores y captura; distingue sin lectura de ausencia de fallas. Transporte y órdenes OBD intactos.
- Arranques con motivos más diferenciados: túnel de velocidad, paneles de titanio, barrido violeta; selección persistente de emblema Kia moderno o clásico.

## Mapa completo de República Dominicana: revisión separada

Medición del paquete actual: 2,735,517 bytes comprimidos y 10,080,578 bytes de JSON descomprimido; 219,835 nodos, 45,300 carreteras y 31,879 lugares. La RAM de las estructuras Dart, índices y cálculo de ruta es mayor que el tamaño del JSON, y no se debe confundir con el peso de descarga.

El extracto Geofabrik consultado para **Haití y República Dominicana juntos** anuncia 84.8 MB (archivo local ya disponible: 88,870,777 bytes). No es un mapa listo para la app ni equivale al tamaño de un paquete exclusivo de RD. Fuente: https://download.geofabrik.de/central-america/haiti-and-domrep/

Decisión para esta revisión: no ampliar silenciosamente el mapa ni cargar el país completo en una estructura Dart. La cobertura offline de búsqueda y rutas sigue siendo Santo Domingo. Para la fase nacional: generar un paquete OSM solo de RD con carreteras, numeración y restricciones; medir ese resultado; descargarlo aparte de la APK; guardar geometría e índices por celdas en disco; mantener solo celdas próximas en memoria y un grafo compacto de ruta. No anunciar cobertura nacional hasta construir y verificar rutas entre provincias. La cartografía OSM puede carecer de numeración o restricciones locales.

## Verificación

105 pruebas automatizadas aprobadas; después del ajuste final de miniaturas y del envío reducido del grafo de rutas, 56 pruebas dirigidas también aprobadas. Compilación nativa `:app:compileDebugKotlin` completada correctamente, sin crear APK. Incluyen dimensiones de radio y tablet, migración de estilos, persistencia de luces y logo Kia, cámara orientada al rumbo, controles de música, detención de la animación de alertas, rutas y regresiones del cliente ELM. Análisis Dart sin errores; advertencias previas del repositorio pendientes.

Pendiente prueba física de nitidez/FPS/RAM y enlace con una instalación compatible de DashMix en un radio real; el teléfono fue desconectado por el propietario. No sustituir estas comprobaciones por afirmaciones de rendimiento medido.
