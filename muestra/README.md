# Dashcore Car, en código

**El código de Dashcore Car es privado.** Esta carpeta es una muestra escrita para entender cómo está hecha por dentro: las mismas ideas, en pequeño. No es el código de la app ni sirve para compilarla, pero es Kotlin de verdad y se ejecuta.

```
kotlinc muestra/*.kt -include-runtime -d muestra.jar && java -jar muestra.jar
```

## Cómo se conecta todo

```mermaid
flowchart LR
  V[Vehículo] -->|OBD2| L[Lecturas]
  G[GPS] --> L
  L --> T[Tablero]
  M[Música] --> T
  R[Ritmo] --> T
  T --> P[Pantalla del radio]
  C[DashCore Link, en el teléfono] <-->|cifrado| T
```

## Por dónde empezar

| Archivo | Qué enseña | En la app de verdad |
|---|---|---|
| [`Recorrido.kt`](Recorrido.kt) | Un viaje corto por las demás. **Empieza aquí** | La pantalla principal, que une las piezas |
| [`Lecturas.kt`](Lecturas.kt) | Cómo una respuesta del carro se vuelve un número y cómo se mueve la aguja | Adaptadores Bluetooth, Wi-Fi y USB, GPS y diagnóstico |
| [`Tablero.kt`](Tablero.kt) | Un estilo es una lista de piezas, y los paneles se pintan una sola vez | Los estilos, el editor y el mapa propio |
| [`Ritmo.kt`](Ritmo.kt) | Cómo busca las imágenes por segundo que tu radio sostiene, y Ultra rendimiento | Lo que la mantiene fluida con 1 GB |
| [`Musica.kt`](Musica.kt) | Por qué una carátula ya no se mezcla con otra y cómo la letra va a tiempo | El reproductor, las letras y Música Online |
| [`Enlace.kt`](Enlace.kt) | Permisos y toques entre el teléfono y el radio | DashCore Link |
| [`Pruebas.kt`](Pruebas.kt) | Las reglas, escritas como comprobaciones | Las pruebas que se pasan antes de publicar |

Tres reglas que se repiten en todas: **lo que no se mide no se inventa**, **lo que no cambia no se vuelve a pintar** y **nada sale del teléfono sin permiso**.

## Con qué está hecha

| Lenguaje | Parte del código | Para qué se usa |
|---|---:|---|
| Kotlin | 98 % | La app del radio y DashCore Link, la del teléfono |
| PLpgSQL | 1,6 % | La base de datos: cuentas, consumo y CONTROL CAR |
| TypeScript | 0,4 % | El servidor: iniciar sesión y borrar la cuenta |

Cuenta solo lo que forma parte de Dashcore Car el 1 de enero de 2027: las dos apps y su servidor, sin pruebas ni herramientas de trabajo. Los archivos de aquí tienen un tamaño proporcional, y por eso la barra de lenguajes de este repositorio se parece a la original.
