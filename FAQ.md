# Preguntas frecuentes

<details><summary><b>¿Por qué Android dice que puede ser peligrosa?</b></summary>

Porque se descarga fuera de Play Store y puede pedir acceso a notificaciones, que usa para controlar la música de otras apps. Google trata esa combinación como riesgo en algunos países. **No pide** SMS, llamadas, contactos, micrófono, accesibilidad ni root. [Todos los permisos y qué hacer](README.md#permisos-y-avisos-al-instalar).

</details>

<details><summary><b>¿El modo robo apaga el carro?</b></summary>

No. Bloquea el radio con tu contraseña y te avisa; no toca el motor. Necesita Internet en el radio. [Cómo se activa](DASHCORE_LINK.md#control-car).

</details>

<details><summary><b>¿Necesito OBD2?</b></summary>

No para usar el tablero, la música y la ubicación GPS. Los datos del motor y el diagnóstico requieren señales del vehículo y un adaptador compatible.

</details>

<details><summary><b>¿Qué APK debo descargar?</b></summary>

Para radios Android chinos, **la de [32 bits](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.15/DashCore-1.12.15-arm32.apk)**. Casi todos traen un Android de 32 bits aunque el procesador sea de 64. Si Android dice que no es compatible, usa la de [64 bits](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.15/DashCore-1.12.15-arm64.apk).

</details>

<details><summary><b>¿Por qué la APK pesa poco y después hay descargas?</b></summary>

El instalador de la 1.12.15 pesa 1.76 MB. Las portadas de la tienda, las fotos de la biblioteca, tu vehículo, los mapas y los GIFs se descargan cuando los eliges y ocupan espacio adicional. Una vez descargados funcionan sin Internet.

</details>

<details><summary><b>¿Qué mapa debo descargar?</b></summary>

La región por donde conduces. Cada país está dividido en regiones con calles, búsqueda y rutas; puedes instalar varias y se unen en el mapa y en las rutas. Si eliges un destino y falta alguna, la app te ofrece **Descargar y guiarme**.

</details>

<details><summary><b>¿El mapa funciona sin Internet?</b></summary>

Sí, con tus regiones descargadas: también la búsqueda y las rutas de una a otra. La caché del mapa de Internet también puede mostrar las teselas almacenadas, pero no cubre zonas que nunca descargaste. La posición necesita señal GPS.

</details>

<details><summary><b>¿Tengo que iniciar navegación para ver el mapa?</b></summary>

No. Puedes utilizar el visor y seguir tu posición sin una ruta activa. Las indicaciones y el cálculo de rutas requieren los datos compatibles correspondientes.

</details>

<details><summary><b>¿La temperatura en modo GPS es la del motor?</b></summary>

No: es la temperatura exterior de la zona obtenida mediante Open-Meteo. La temperatura del motor requiere una lectura OBD2 compatible. El clima necesita conexión para actualizarse.

</details>

<details><summary><b>¿Cómo dejo un GIF reproduciéndose continuamente?</b></summary>

Abre la sección de GIFs, descarga la biblioteca o importa uno compatible, selecciónalo y activa «Repetir GIF sin parar».

</details>

<details><summary><b>¿Por qué falta la carátula o el título de la música?</b></summary>

Depende de lo que facilite el reproductor y la radio. Dashcore Car sigue solo al reproductor que suena. Revisa los accesos de música. Algunos sistemas Bluetooth entregan información limitada.

</details>

<details><summary><b>¿Los estilos Premium se pagan?</b></summary>

No. Hoy toda la app es gratis, incluidos los estilos Premium. Solo piden iniciar sesión para instalarlos.

</details>

<details><summary><b>¿Cómo activo los recordatorios de mantenimiento?</b></summary>

Abre **Cuidado vehicular**, escribe el kilometraje y responde las preguntas, o pulsa **Activar los avisos con datos promedio** y ajusta después cada uno. Manda siempre el manual de tu vehículo.

</details>

<details><summary><b>¿Puedo editar el mantenimiento desde el celular?</b></summary>

Sí, con [DashCore Link](DASHCORE_LINK.md). En el radio abre **Cuidado vehicular → Editar desde el celular** y en el teléfono la pestaña **Mi vehículo**. Los dos deben estar en la misma red. Lo que edites lejos del radio se envía cuando vuelvan a encontrarse.

</details>

<details><summary><b>No veo fotos en la biblioteca de vehículos</b></summary>

Las fotos y los vehículos se cargan por Internet. Conecta el radio una vez, elige el tuyo y descárgalo: queda guardado.

</details>

<details><summary><b>¿Tengo que donar para descargar la APK?</b></summary>

Los enlaces de los instaladores oficiales están en Releases. Los botones de Ko-fi y PayPal permiten apoyar voluntariamente el proyecto y no son un paso del proceso de descarga.

</details>

<details><summary><b>¿Dashcore Car es de código abierto?</b></summary>

Este repositorio público distribuye la presentación, las guías y los instaladores. La licencia pública de Dashcore Car declara derechos reservados; los componentes de terceros conservan sus propias condiciones. Consulta LICENSE y los créditos.

</details>

<details><summary><b>¿Funciona en una pantalla vertical?</b></summary>

Sí. Entra en **Ajustes → Pantalla y diseño → Posición de la pantalla** y elige **Vertical**. Si tu radio ya gira solo, usa **Como el radio**.

</details>

<details><summary><b>¿Sirve para una moto?</b></summary>

Sí. En **Tienda → MOTOS** hay cinco tableros editables. Con el GPS tienes velocidad, mapa, viajes y brújula. Las RPM y la marcha necesitan un adaptador OBD2 compatible, y pocas motos lo traen.

</details>

<details><summary><b>¿Dónde pido ayuda?</b></summary>

Abre un issue con el modelo de radio, Android, versión de Dashcore Car y pasos para reproducir el problema. No publiques contraseñas, datos del vehículo ni ubicaciones personales.

</details>

<details><summary><b>¿Tiene CarPlay o Android Auto?</b></summary>

A través del receptor de tu radio o de un adaptador (ZLink, AutoKit y parecidos). Dashcore Car lo abre al conectar el teléfono y sigue la música. CarPlay necesita un receptor autorizado por Apple: ninguna app normal puede sustituirlo.

</details>

<details><summary><b>¿Cómo encuentro mi carro estacionado?</b></summary>

Con [DashCore Link](DASHCORE_LINK.md#encontrar-tu-carro). Enlaza una vez el radio desde **Mi vehículo**. Al apagar el carro, el teléfono guarda el lugar. Abre **Estacionado** y toca **Llévame a mi carro**: sigue la flecha y la voz. En un sótano guarda el último punto con señal; anota el piso y toma una foto.

</details>

<details><summary><b>¿Qué es DashCore Link y la necesito?</b></summary>

Es una app aparte y gratuita para tu teléfono Android. Dashcore Car funciona sin ella. Con ella encuentras tu carro, controlas el radio, llevas el mantenimiento y ves el teléfono en el radio. [Guía paso a paso](DASHCORE_LINK.md)

</details>

<details><summary><b>¿DashCore Link funciona en iPhone?</b></summary>

No. Por ahora es solo para Android 7 o posterior.

</details>

<details><summary><b>¿DashCore Link necesita Internet?</b></summary>

No para enlazar, controlar el radio ni seguir la flecha hasta tu carro. Sí para el mapa, el camino por las calles y descargar una voz.

</details>

[Guía de uso](USER_GUIDE.md) · [DashCore Link](DASHCORE_LINK.md) · [Instalación](INSTALLATION.md) · [Volver a Dashcore Car](README.md)
