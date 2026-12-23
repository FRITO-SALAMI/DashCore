# Guía de uso de DashCore

> Esta guía describe la versión publicada, 1.0.9. Los cambios de la 1.10.0, en pruebas, están en [Novedades](CHANGELOG.md).

## Empieza por tu vehículo

El asistente sigue este orden: **bienvenida → idioma → vehículo → complementos → conexión**. Puedes volver a la biblioteca desde **Mi Garaje / Mi Taller** para cambiar de modelo o añadir tus imágenes.

Descarga los complementos del vehículo seleccionado cuando quieras sus vistas y opciones adicionales. No necesitas instalar la biblioteca completa. Las opciones disponibles pueden variar según el modelo.

## GPS y OBD2

El **GPS** aporta posición y velocidad cuando hay señal. La temperatura exterior del modo GPS procede del clima de la zona, consultado en **Open-Meteo**; no es la temperatura del motor.

**OBD2** permite consultar las señales que ofrezcan el vehículo y el adaptador. Una lectura ausente no significa cero. Algunas vistas GPS utilizan un indicador de batería visual; para conocer el voltaje del vehículo necesitas una lectura OBD2 compatible.

Si el GPS tarda en fijar la posición, comprueba los permisos, la antena y la recepción a cielo abierto. El filtrado de movimiento reduce el ruido del receptor, pero no sustituye una buena señal.

## Configura el mapa

Abre **Ajustes → Mapas y navegación → Mapas**.

| Ajuste | Qué cambia |
|---|---|
| **2D / 3D** | Vista plana o inclinada. Elige 2D si la radio necesita reducir trabajo. |
| **Orientación** | Norte arriba o dirección del vehículo arriba. |
| **Posición del vehículo** | Centro de la pantalla o parte inferior para ver más hacia delante. |
| **Zoom automático** | Adapta la escala a la velocidad. También puedes elegir el modo manual. |
| **Suavizar zoom** | Hace gradual la transición de escala. |
| **Automático** | Prefiere el mapa local disponible y ofrece Internet como alternativa. |
| **Internet + caché** | Conserva aproximadamente 60 MB de teselas que hayas visualizado. |
| **Archivo local** | Utiliza el país descargado desde el almacenamiento del equipo. |

### Descarga un país

1. Entra en **Tienda → MAPAS** y busca el país.
2. Descarga el **país completo** si necesitas su cobertura general. La pantalla muestra el espacio aproximado.
3. Cuando esté instalado, las ciudades cubiertas aparecen incluidas y no necesitan otra descarga.
4. Selecciona el mapa instalado y utiliza **Archivo local** o **Automático**.

Las ciudades son una alternativa de menor tamaño cuando aún no tienes el país completo. No hace falta instalar tres archivos para visualizar el mapa.

El GPS sigue siendo necesario para ubicarte. La caché de Internet solo cubre lo descargado durante la visualización: no contiene las zonas que nunca has abierto y su contenido puede desaparecer al borrar los datos de la app.

### Navegación opcional

Puedes ver el mapa y tu posición sin activar una ruta. Las rutas y la búsqueda ampliada dependen de los datos compatibles instalados; un mapa de dibujo no garantiza por sí solo todas las funciones de navegación. Si una función solicita un paquete adicional, la app te lo indicará.

## Música y accesos

Selecciona la fuente de reproducción que uses y concede los accesos que la app solicite para leer los metadatos. Los controles y la información disponible dependen del reproductor y del sistema de la radio.

Si faltan título, artista o carátula con Bluetooth, revisa la fuente y los permisos antes de volver a instalar. Algunos equipos no entregan todos esos datos.

## Estilos, widgets y GIFs

- Elige **Cyan Cockpit** desde **Tienda → GRATIS** o explora los otros diseños.
- En el inicio editable, mantén pulsado el widget para abrir sus opciones. La personalización disponible depende del estilo.
- En la sección de GIFs, pulsa **Descargar biblioteca**. Los siete GIFs se descargan, verifican y extraen dentro de la app.
- Elige un GIF, abre su vista previa y pulsa **Usar este GIF**.
- Activa **Repetir GIF sin parar** para reproducción continua. Si lo desactivas, la reproducción se detiene al terminar.

La biblioteca es opcional y ocupa espacio adicional al de la APK. También puedes importar archivos locales compatibles.

## Bienvenida y voces

En **Ajustes → Inicio y bienvenida → Saludo**, activa el saludo, elige el nombre y escucha una muestra. En español, la selección automática dispone de una voz neural latina incluida. Puedes elegir otra voz disponible; la pronunciación de nombres personalizados utiliza una voz local instalada en Android.

Las animaciones de arranque y sus recursos se eligen por separado. Las voces descargadas se utilizan desde el almacenamiento del equipo.

## Cuenta y actualizaciones

Si utilizas una cuenta, guarda y recupera las preferencias compatibles desde las opciones de la cuenta. Administra tus permisos desde Android.

Consulta **Actualizaciones** para ver nuevas versiones y recursos. Los instaladores oficiales están en [GitHub Releases](https://github.com/FRITO-SALAMI/DashCore/releases/latest).

[Instalación](INSTALLATION.md) · [Preguntas frecuentes](FAQ.md) · [Volver a DashCore](README.md)
