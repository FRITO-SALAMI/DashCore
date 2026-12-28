# Instalar y actualizar Dashcore Car

## Elige tu instalador

**Para radios Android chinos, descarga la de 32 bits.** Es la que usan casi todos, aunque el procesador o la publicidad digan 64 bits: lo que cuenta es el Android que trae instalado.

| Instalador | Para qué equipo |
|---|---|
| ⭐ [**Dashcore Car 1.12.10 · 32 bits (ARM32)**](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.10-r2/DashCore-1.12.10-arm32.apk) | **Recomendada.** Casi todos los radios Android. 1,97 MB. |
| [Dashcore Car 1.12.10 · 64 bits (ARM64)](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.10-r2/DashCore-1.12.10-arm64.apk) | Solo si la de 32 bits no se instala. 1,97 MB. |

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

Selecciona Dashcore Car como aplicación de inicio en los ajustes de Android. El nombre y la ubicación de esa opción dependen del fabricante de la radio. Si el menú de fábrica vuelve al encender, mira [estas soluciones](SOLUCIONES.md#al-encender-el-radio). Puedes volver a elegir el inicio anterior desde el mismo ajuste.

## Actualizar sin empezar de cero

Descarga el instalador correspondiente a tu arquitectura y ábrelo sobre la versión oficial compatible que ya tienes. La actualización de una instalación compatible conserva sus datos.

Si Android indica que la actualización no es compatible, **no desinstales antes de guardar tu configuración y tus archivos personales**. Algunas ediciones anteriores pueden utilizar otro paquete o firma; consulta las notas de esa publicación y [solicita ayuda](https://github.com/FRITO-SALAMI/DashCore/issues/new/choose) indicando la versión de origen.

Si vienes de la 1.0.9 o anterior, descarga tu región de nuevo: desde la 1.10.0 los mapas son por regiones. Desde la 1.10.0 en adelante, los conservas.

Los mapas, GIFs y complementos se administran dentro de la app y se descargan por separado del instalador.

## DashCore Link

[DashCore Link 1.2.0](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.10-r2/DashCore-Link-1.2.0.apk) se instala en el teléfono (Android 7 o posterior). Instálala si vas a mostrar la pantalla del teléfono o a editar el mantenimiento desde él. Para el mantenimiento necesitas Dashcore Car 1.12.10 en el radio.

Si tienes DashLink 1.1.0, instala la nueva encima. Si Android no la deja, desinstala la anterior y vuelve a aceptar el código de seis dígitos.

[Volver a Dashcore Car](README.md)
