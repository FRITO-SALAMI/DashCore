# Datos y permisos

Los permisos se utilizan según las funciones que configures en Dashcore Car.

| Dato o acceso | Para qué se utiliza |
|---|---|
| **Ubicación** | Posición en el mapa, funciones de navegación y clima de la zona. |
| **Bluetooth y USB** | Conexión con adaptadores OBD2, receptores TPMS, módulos de suspensión y otros dispositivos compatibles. |
| **Música** | Información y controles de los reproductores a los que autorices acceso. El acceso a notificaciones es opcional: la app se fija en los avisos de reproductores y no guarda ni envía los demás. |
| **Archivos elegidos por ti** | Fotos del vehículo, logos, fondos, GIFs y recursos que importes. |
| **Aplicaciones instaladas** | Elegir qué app abre cada acceso: música, archivos o Bluetooth. |
| **Cámara** | Solo si añades una cámara conectada al radio. La imagen se muestra y no se envía. Solo se guarda si usas la Grabadora. |
| **Mostrar sobre otras apps** | Volver al tablero, ventanas y bloqueo del modo robo. |
| **Cuenta** | Inicio de sesión y guardado o recuperación de preferencias compatibles y recursos asociados. |

**No pide** SMS, llamadas, contactos, micrófono, accesibilidad ni root. [Cuándo pide cada permiso](README.md#permisos-y-avisos-al-instalar).

## Conexiones a Internet

La app puede conectarse para iniciar sesión, guardar o recuperar datos de la cuenta, comprobar actualizaciones y descargar recursos.

Al abrirla, y como mucho cada seis horas, DashCore Link consulta la página pública de versiones de **GitHub** para avisarte de una actualización. No envía datos tuyos ni de tu vehículo; GitHub recibe los habituales de una conexión.

**Peajes:** con Internet, y como mucho una vez al día, DashCore Car descarga de GitHub la lista pública de tarifas de peaje. Tu ruta no se envía: la cuenta se hace en el radio.

Al consultar el clima, **Open-Meteo** recibe las coordenadas de la zona consultada y los datos habituales de una conexión a su servicio. Al abrir el mapa de Internet, el proveedor recibe las solicitudes de las teselas de la zona visible. Al abrir la pestaña **Radio**, el directorio público de emisoras recibe tu país y una posición redondeada a unos 11 km para ordenar las cercanas; al escuchar una emisora, te conectas a su servidor como en cualquier navegador. Si abres enlaces o aplicaciones externas, se aplican también sus condiciones y políticas.

Los contadores de la moto (kilómetros, cadena y aceite) se guardan en tu equipo.

Al abrir la biblioteca, el radio descarga la lista y las fotos de los vehículos, y el que elijas.

## Mantenimiento y encendidos

El kilometraje, los recordatorios y los datos de tu taller se guardan en el radio. Si conectas tu celular, se copian a DashCore Link por tu red local, cifrados; no pasan por ningún servidor nuestro. **Encendidos** viene apagado; si lo activas, guarda solo hoy y ayer, y no sale del radio.

## DashCore Link y tu carro estacionado

Desde la versión 1.3.0, DashCore Link guarda en tu teléfono los últimos lugares donde estacionaste, con sus notas y fotos. No se envían a ningún servidor nuestro y puedes borrarlos en la app.

Al abrir ese mapa, el teléfono pide las imágenes de la zona a **OpenFreeMap**. Para calcular el camino a pie envía tu posición y la del carro al servicio de rutas de **OpenStreetMap** (routing.openstreetmap.de). Sin Internet no se envía nada: quedan la flecha y la distancia.

El control del radio desde el teléfono viaja por tu Wi-Fi o por Bluetooth, cifrado con una clave que se crea al aceptar el código. **Desvincular** la borra en los dos aparatos.

El archivo de **copia de seguridad** del radio no lleva tu contraseña ni tu sesión, pero sí tus lugares guardados, sin cifrar. No lo compartas.

## CONTROL CAR

Viene apagado. Si lo activas, tu radio y tu teléfono se dejan mensajes en nuestro servidor (Supabase): encendidos, apagados, ubicación del vehículo, intentos de contraseña y órdenes como el modo robo. Van cifrados con una clave que se crea en tu radio y pasa al teléfono por su enlace directo. Nosotros no la tenemos y no podemos leerlos.

El servidor sí guarda un número al azar que identifica la pareja, la última conexión de cada aparato y una huella de la dirección de red que cambia cada día, para evitar abusos. No guarda tu nombre, tu cuenta ni tu vehículo.

Cada mensaje se borra cuando el otro aparato confirma que lo recibió. Los que nadie recoge se borran a partir de los 30 días, y las parejas sin uso, a partir de los 180. **Desactivar CONTROL CAR** borra la tuya del servidor. El historial queda en tu teléfono.

## WhatsApp, Música Online y iPhone

Los tres vienen apagados.

- **WhatsApp:** DashCore Link lee los avisos de WhatsApp de las personas que elijas y los pasa al radio, cifrados, por tu red o por Bluetooth. El radio no los guarda y no pasan por nuestros servidores. Para contestar por voz se usa el reconocimiento de voz instalado en el radio.
- **Control desde el radio:** es opcional, viene apagado y necesita el permiso de **Accesibilidad** de Android, que DashCore Link solo pide si lo activas. Sirve para tocar la pantalla del teléfono donde tú la tocas en el radio, mientras la compartes y solo con el radio que aprobaste. No recibe ni lee lo que aparece en la pantalla, no guarda tus toques y no funciona con el teléfono bloqueado. Los toques viajan cifrados por tu red local. Se apaga en los ajustes de Android o en DashCore Link, que al apagarlo también suelta el permiso.
- **Música Online:** se usa la sesión de música que cada app comparte con Android. No pedimos tu usuario ni tu contraseña. Para mostrar el nombre y la portada de una lista que añades, se consulta open.spotify.com o youtube.com.
- **Carátulas y letras:** si la canción no trae la suya, DashCore Car envía su título y su artista, y para la letra también el álbum y la duración, a **Deezer**, **MusicBrainz** y **LRCLIB**. No envía nada tuyo ni de tu vehículo. Se guardan en el radio para no volver a pedirlas.
- **iPhone:** el radio abre una página en tu red local, protegida con la clave del código QR. Esa conexión no va cifrada: úsala en una red de confianza. Por ella no pasan mensajes ni contraseñas.

## Grabadora

Viene apagada. Si la activas, guarda en la memoria del radio, o en la memoria externa que conectes, videos de la cámara que elijas, sin sonido, con la hora y la velocidad en un archivo aparte. No se envían a ningún sitio. Los más viejos se borran solos y puedes borrarlos todos desde la app.

## DashLeague

Es opcional y necesita cuenta. Envía la distancia acumulada y la velocidad máxima; tus rutas y posiciones no se envían.

Los países descargados se dibujan localmente. La caché y los recursos instalados se conservan en el equipo hasta que los elimines o borres los datos de la app. La copia de una cuenta puede incluir imágenes personalizadas cuando utilices esa función.

## Informes de fallos

Si la app falla, el detalle técnico se guarda solo en tu radio. Se comparte únicamente si pulsas **Informar de un problema**, guardas el archivo y lo envías tú. El informe lleva la versión, el modelo del radio, su Android y los últimos fallos; no lleva tu ubicación, tu cuenta ni tu vehículo.

## Tus controles

Puedes cambiar los permisos desde los ajustes de Android y elegir el mapa local para dibujar la cartografía sin solicitar teselas de Internet. Borrar los datos o desinstalar puede eliminar los archivos y ajustes locales; guarda antes lo que quieras conservar.

Para reportes públicos, no incluyas contraseñas, tokens, matrículas, fotos personales ni ubicaciones que quieras mantener privadas. [Pide ayuda con una descripción general del problema](https://github.com/FRITO-SALAMI/DashCore/issues/new/choose).

[Volver a Dashcore Car](README.md)


## Límites de velocidad

La consulta opcional envía una zona aproximada a Overpass. No incluye tu cuenta ni el recorrido. Las zonas quedan en caché local hasta 30 días. Solo offline impide esas consultas.

## Mapas externos

Si eliges Google Maps o Waze, la vista web puede enviar al proveedor la zona del mapa y las coordenadas que se muestran. Se aplica la política de privacidad del proveedor. Para evitar estas consultas selecciona el mapa de DashCore.
