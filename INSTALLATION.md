# Instalar y actualizar Dashcore Car

## Elige tu instalador

**Para radios Android chinos, descarga la de 32 bits.** Es la que usan casi todos, aunque el procesador o la publicidad digan 64 bits: lo que cuenta es el Android que trae instalado.

| Instalador | Para qué equipo |
|---|---|
| ⭐ [**Dashcore Car 1.12.18 · 32 bits (ARM32)**](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.18/DashCore-1.12.18-arm32.apk) | **Recomendada.** Casi todos los radios Android. 1,88 MB. |
| [Dashcore Car 1.12.18 · 64 bits (ARM64)](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.18/DashCore-1.12.18-arm64.apk) | Solo si la de 32 bits no se instala. 1,88 MB. |

Requiere **Android 6.0 o posterior**. Si Android muestra «aplicación no compatible» con una, prueba con la otra. Las notas y archivos oficiales están en [Releases](https://github.com/FRITO-SALAMI/DashCore/releases/latest).

## Primera instalación

1. Descarga la APK de 32 bits y cópiala a la memoria interna de la radio.
2. Abre el archivo y concede a ese gestor el permiso para instalar aplicaciones cuando Android lo solicite.
3. Abre Dashcore Car. Verás el logo y la bienvenida; pulsa **Siguiente**.
4. Elige el idioma. **Español** ya está disponible; los demás tienen su botón de descarga.
5. Con Internet, selecciona tu vehículo en la biblioteca. En el aviso de mejoras puedes descargar sus complementos o continuar y hacerlo después desde Mi Taller.
6. Elige GPS u OBD2. Para GPS, activa la ubicación y permite el acceso; para OBD2, empareja y selecciona tu adaptador compatible.
7. Practica los gestos en la **guía rápida** y descarga el mapa de tu región.

Realiza estos pasos con el vehículo estacionado. [Continúa con la guía de uso](USER_GUIDE.md).

## Si Android o Play Protect avisa

1. Comprueba que la bajaste de [este repositorio](https://github.com/FRITO-SALAMI/DashCore/releases/latest) o de [dashapk.vercel.app](https://dashapk.vercel.app/). Si te llegó por otro lado, bórrala.
2. Si Android pide permitir la instalación desde ese origen, acéptalo y vuelve a abrir la APK. Al terminar puedes quitar ese permiso.
3. Si Play Protect ofrece **Analizar la app**, acepta y espera el resultado.
4. Si la bloquea sin dejarte seguir, no apagues Play Protect. [Escríbenos](https://github.com/FRITO-SALAMI/DashCore/issues/new/choose) con una foto del aviso, el modelo y la versión de Android, para reclamarlo ante Google.

[Qué permisos pide y por qué aparece el aviso](README.md#permisos-y-avisos-al-instalar).

## Usarlo como pantalla de inicio

Toca **Ajustes → Inicio y bienvenida → Pantalla de inicio del radio**, elige Dashcore Car y, si Android lo pregunta, «Siempre». Después concede los dos permisos que pide una sola vez: así se abre al encender. Si tu radio no muestra esa pantalla, busca «Launcher» o «Inicio» en sus ajustes de fábrica. Si el menú de fábrica vuelve al encender, mira [estas soluciones](SOLUCIONES.md#al-encender-el-radio). Puedes volver a elegir el inicio anterior desde el mismo ajuste.

## Actualizar sin empezar de cero

Descarga el instalador correspondiente a tu arquitectura y ábrelo sobre la versión oficial compatible que ya tienes. La actualización de una instalación compatible conserva sus datos.

Si Android indica que la actualización no es compatible, **no desinstales antes de guardar tu configuración y tus archivos personales**. Algunas ediciones anteriores pueden utilizar otro paquete o firma; consulta las notas de esa publicación y [solicita ayuda](https://github.com/FRITO-SALAMI/DashCore/issues/new/choose) indicando la versión de origen.

Si vienes de la 1.0.9 o anterior, descarga tu región de nuevo: desde la 1.10.0 los mapas son por regiones. Desde la 1.10.0 en adelante, los conservas.

Los mapas, GIFs y complementos se administran dentro de la app y se descargan por separado del instalador.

## DashCore Link, en tu teléfono

**[Descargar DashCore Link 1.5.3](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.18/DashCore-Link-1.5.3.apk)** · Android 7 o posterior · 7,73 MB

1. Descárgala en el teléfono, ábrela y permite instalar desde ese origen. Si tienes la 1.2.0 o la 1.3.0, instálala encima.
2. Usa Dashcore Car 1.12.11 o posterior en el radio. CONTROL CAR, WhatsApp y Spotify necesitan la 1.12.14.
3. Pon los dos en la misma red. Sirve el punto Wi-Fi del teléfono.
4. En el teléfono abre **Mi vehículo**. En el radio, **Cuidado vehicular → Editar desde el celular → Conectar**. Acepta el código.

[Guía completa de DashCore Link](DASHCORE_LINK.md)

Si tienes DashLink 1.1.0 y Android no deja instalar encima, desinstálala y vuelve a aceptar el código de seis dígitos.

[Volver a Dashcore Car](README.md)
