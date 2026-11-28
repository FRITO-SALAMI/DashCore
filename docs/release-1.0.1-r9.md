# DashCore 1.0.1 — revisión 9

Publicación autorizada por el propietario el 28 de noviembre de 2026. Esta revisión sucede a la prueba local de 64 bits (compilación 8) y a la descarga pública revisión 3. Conserva la versión visible 1.0.1; los códigos Android son 1009 (ARM32) y 2009 (ARM64).

## Aplicación

- GPS: actualizaciones solicitadas cada segundo, prioridad a velocidad nativa Doppler, rechazo de coordenadas antiguas, precisión deficiente y saltos; distancia sin acumular deriva detenido. Tras perder una señal fiable se oculta la velocidad. No se inventan RPM, temperatura ni voltaje a partir del movimiento.
- Modo GPS sin monitores RPM en los tableros conservados; sensores del motor sin lectura. El diagnóstico avisa al entrar que necesita un adaptador OBD2.
- Road Atlas recupera su distribución anterior (vehículo, mapa, instrumentos); conserva luces configurables y cámara hacia adelante, norte/rumbo/giro manual y distancia restante.
- Neon World y Orbit World recuperan su composición anterior. Neon guarda las capas fijas como comandos vectoriales; Orbit mantiene proyección geográfica común para país y marcador TÚ y rotación limitada a 12/20 FPS según recursos. Las miniaturas no giran.
- EV Cluster con jerarquía deportiva, velocidad central dominante, escala segmentada y lecturas grandes. Color editable y alertas globales existentes. Referencias visuales consultadas en la galería y foro oficial de RealDash; gráficos implementados con Flutter, sin copiar sus recursos.
- Fondo seleccionado persistente al cambiar de estilo, compartido por los tableros conservados. Estrellas estáticas cacheadas, polvo tenue y meteoros ocasionales sobre una capa separada; pausas con el ciclo de vida y movimiento reducido.
- Resolución del vehículo calculada a partir de su tamaño físico tras FittedBox/zoom; shader de mayor precisión y muestreo de textura filtrado (antes utilizaba vecino más cercano); filtrado del respaldo mejorado. La imagen original tiene 887 píxeles de ancho: no se afirma resolución ilimitada.
- Video local en bucle sin barra inferior de posición. Se conservan pausa, repetición y pantalla completa.

## Mapas

Santo Domingo sigue dentro de la APK. Tienda → Mapas ofrece República Dominicana, Santiago, Punta Cana/Bávaro, Puerto Plata, La Romana y San Cristóbal como descargas separadas. El catálogo público está en `public.offline_map_packs` del proyecto DashCore y los archivos en el bucket `maps`. RLS y privilegios permiten lectura pública y rechazan escritura de clientes. El mecanismo temporal de carga se cerró con HTTP 410 tras verificar las 14 partes/archivos remotos.

Datos OSM del 27 de noviembre de 2026. RD: 69,866,298 bytes comprimidos (66.6 MiB), 250,683,392 bytes instalado (239.1 MiB). Se descarga en partes con hash SHA-256 conjunto, límite de contenido y escritura temporal seguida de cambio atómico. Las colas de escritura se vacían cada 256 KiB para no acumular el país en RAM. El catálogo incluye tamaños por ciudad.

SQLite nativo de solo lectura: geometría por celdas próximas, caché acotada, búsquedas y rutas fuera del hilo de UI. Grafo de cruces y restricciones de giro por nodo y secuencia de vías; Weighted A* prioriza tiempos razonables en viajes largos y no garantiza el camino más corto. La numeración, calles y restricciones dependen de OSM; no incluye tráfico ni cierres en vivo.

Verificación de integridad SQLite para seis paquetes y consultas de ruta desde Santo Domingo hacia Santiago (155.4 km), Punta Cana (207.8 km), Puerto Plata (215.7 km), La Romana (111.6 km) y San Cristóbal (25.4 km), sin servidor de rutas. Estas distancias corresponden al grafo generado y no constituyen mediciones de conducción. Catálogo y hashes: `docs/offline-map-catalog.json`.

Regeneración: instalar PyOsmium 4.3.2 y Shapely 2.1.2 en un entorno de herramientas; ejecutar `tool/build_regional_map_packs.py` con el PBF Geofabrik de Haití/República Dominicana, `tool/data/dominican_republic_boundary.geojson` y la carpeta de salida. La frontera evita incluir carreteras de Haití. Fuente: https://download.geofabrik.de/central-america/haiti-and-domrep/ . Datos y frontera © OpenStreetMap contributors, ODbL; conservar atribución y obligaciones de distribución.

## Comprobación

Pruebas automatizadas de GPS, rutas, ciclo de vida, dimensiones, descarga íntegra y fallida, persistencia de fondo y sensores ocultos. Compilación Kotlin verificada. Sin cambios funcionales en el transporte Bluetooth/ELM ni en su reconexión. No se ha realizado una nueva prueba de RAM/FPS, GPS en carretera o conexión OBD física: el teléfono está desconectado. Estas comprobaciones pendientes no se sustituyen por las pruebas automatizadas.

Fuentes de referencia visual: https://forum.realdash.net/t/connectivity-issues-haltech-can/6261 y https://www.realdash.net/ .
