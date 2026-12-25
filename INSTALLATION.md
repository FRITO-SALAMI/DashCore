# Instalar y actualizar Dashcore Car

## Elige tu instalador

**Para radios Android chinos, descarga la de 32 bits.** Es la que usan casi todos, aunque el procesador o la publicidad digan 64 bits: lo que cuenta es el Android que trae instalado.

| Instalador | Para qué equipo |
|---|---|
| ⭐ [**Dashcore Car 1.12.6 · 32 bits (ARM32)**](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.6/DashCore-1.12.6-arm32.apk) | **Recomendada.** Casi todos los radios Android. 2,5 MB. |
| [Dashcore Car 1.12.6 · 64 bits (ARM64)](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.6/DashCore-1.12.6-arm64.apk) | Solo si la de 32 bits no se instala. 2,5 MB. |

Requiere **Android 6.0 o posterior**. Si Android muestra «aplicación no compatible» con una, prueba con la otra. Las notas y archivos oficiales están en [Releases](https://github.com/FRITO-SALAMI/DashCore/releases/latest).

## Primera instalación

1. Descarga la APK de 32 bits y cópiala a la memoria interna de la radio.
2. Abre el archivo y concede a ese gestor el permiso para instalar aplicaciones cuando Android lo solicite.
3. Abre Dashcore Car. Verás el logo y la bienvenida; pulsa **Siguiente**.
4. Elige el idioma. **Español** ya está disponible; los demás tienen su botón de descarga.
5. Selecciona tu vehículo. En el aviso de mejoras puedes descargar sus complementos o continuar y hacerlo después desde Mi Taller.
6. Elige GPS u OBD2. Para GPS, activa la ubicación y permite el acceso; para OBD2, empareja y selecciona tu adaptador compatible.
7. Practica los gestos en la **guía rápida** y descarga el mapa de tu región.

Realiza estos pasos con el vehículo estacionado. [Continúa con la guía de uso](USER_GUIDE.md).

## Usarlo como pantalla de inicio

Selecciona Dashcore Car como aplicación de inicio en los ajustes de Android. El nombre y la ubicación de esa opción dependen del fabricante de la radio. Si el menú de fábrica vuelve al encender, mira [estas soluciones](SOLUCIONES.md#al-encender-el-radio). Puedes volver a elegir el inicio anterior desde el mismo ajuste.

## Actualizar sin empezar de cero

Descarga el instalador correspondiente a tu arquitectura y ábrelo sobre la versión oficial compatible que ya tienes. La actualización de una instalación compatible conserva sus datos.

Si Android indica que la actualización no es compatible, **no desinstales antes de guardar tu configuración y tus archivos personales**. Algunas ediciones anteriores pueden utilizar otro paquete o firma; consulta las notas de esa publicación y [solicita ayuda](https://github.com/FRITO-SALAMI/DashCore/issues/new/choose) indicando la versión de origen.

Si vienes de la 1.0.9 o anterior, descarga tu región de nuevo: desde la 1.10.0 los mapas son por regiones. Desde la 1.10.0 en adelante, los conservas.

Los mapas, GIFs y complementos se administran dentro de la app y se descargan por separado del instalador.

## DashLink

[DashLink 1.1.0](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.6/DashLink-1.1.0.apk) se instala en el teléfono (Android 7 o posterior) y es necesaria desde Dashcore Car 1.10.0. Instálala solo si vas a compartir la pantalla.

Si tienes DashLink 1.0.1, **desinstálala primero**: la firma cambió y Android no la actualiza encima. Tendrás que volver a emparejar con el código de seis dígitos.

[Volver a Dashcore Car](README.md)
