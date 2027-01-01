// 2 · Lo que ves: piezas que se pueden mover, y un lienzo que no repite trabajo.

package com.dashcore.muestra

import kotlin.math.roundToInt

enum class Tipo(val nombre: String) {
    BARRA("Hora, fecha y clima"), ACCESOS("Accesos con nombre"), MAPA("Mapa"), VELOCIDAD("Velocidad"), MUSICA("Música"),
    CONEXION("Conexión"), TEMPERATURA("Temperatura"), VOLTAJE("Voltaje"), VEHICULO("Vehículo"),
}

/** El sitio de una pieza va en partes de la pantalla, de 0 a 1. El mismo estilo cabe en un radio de 7 o de 13 pulgadas. */
data class Pieza(val tipo: Tipo, val x: Double, val y: Double, val ancho: Double, val alto: Double) {
    val derecha get() = x + ancho
    val abajo get() = y + alto

    /** Ni el dedo ni los ajustes pueden sacarla de la pantalla. */
    fun dentro(): Pieza {
        val w = ancho.coerceIn(.03, 1.0); val h = alto.coerceIn(.03, 1.0)
        return copy(x = x.coerceIn(0.0, 1 - w), y = y.coerceIn(0.0, 1 - h), ancho = w, alto = h)
    }

    fun pisa(otra: Pieza) = x < otra.derecha && otra.x < derecha && y < otra.abajo && otra.y < abajo
}

/** Zafiro, de la sección RADIOS. En la app hay más de 30 estilos y la mayoría se describe así: una lista de piezas. */
object Zafiro {
    val piezas = listOf(
        Pieza(Tipo.BARRA, .015, .02, .970, .105),
        Pieza(Tipo.ACCESOS, .015, .14, .098, .84),
        Pieza(Tipo.MAPA, .124, .14, .558, .50),
        Pieza(Tipo.MUSICA, .124, .66, .558, .32),
        Pieza(Tipo.CONEXION, .693, .14, .292, .12),
        Pieza(Tipo.TEMPERATURA, .693, .28, .141, .17),
        Pieza(Tipo.VOLTAJE, .844, .28, .141, .17),
        Pieza(Tipo.VEHICULO, .693, .47, .292, .51),
    )

    /** Sin adaptador no hay temperatura del motor. En vez de una raya, su vecina ocupa el hueco. */
    fun para(lectura: Lectura): List<Pieza> {
        if (lectura.fuente.midaMotor) return piezas
        val hueco = piezas.first { it.tipo == Tipo.TEMPERATURA }
        return piezas.filter { it !== hueco }.map {
            if (it.tipo == Tipo.VOLTAJE) it.copy(x = hueco.x, ancho = it.derecha - hueco.x) else it
        }
    }
}

/** Una raya es más honesta que un número inventado. */
fun texto(tipo: Tipo, l: Lectura): String = when (tipo) {
    Tipo.VELOCIDAD -> l.velocidadKmh?.let { "${it.roundToInt()} km/h" } ?: "—"
    Tipo.TEMPERATURA -> l.motorC?.let { "${it.roundToInt()} °C" } ?: "—"
    Tipo.VOLTAJE -> l.voltios?.let { "%.1f V".format(java.util.Locale.US, it) } ?: "—"
    else -> tipo.nombre
}

/**
 * Un panel de cristal son varias capas de degradado, y casi nunca cambia. Se pinta una vez y después se pega.
 * Es lo que más ayuda en un radio de 1 GB: la aguja y el mapa no esperan por los adornos.
 */
class Planchas<Imagen : Any>(private val cabenKb: Int, private val pesaKb: (Imagen) -> Int) {
    private val guardadas = LinkedHashMap<Any, Imagen>(16, .75f, true)
    var pintadas = 0; private set

    fun pegar(clave: Any, pintar: () -> Imagen): Imagen {
        guardadas[clave]?.let { return it }
        pintadas++
        return pintar().also { guardadas[clave] = it; soltar() }
    }

    /** Si no caben, sale la que lleva más tiempo sin usarse. La memoria del radio manda. */
    private fun soltar() {
        val viejas = guardadas.entries.iterator()
        while (guardadas.values.sumOf(pesaKb) > cabenKb && viejas.hasNext()) { viejas.next(); viejas.remove() }
    }
}
