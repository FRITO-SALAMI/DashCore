// 3 · Que vaya fluida en cualquier radio.

package com.dashcore.muestra

import kotlin.math.roundToInt

data class Radio(val memoriaMb: Int, val pantallaHz: Double = 60.0) {
    val justa get() = memoriaMb <= 1_100
}

/**
 * Veinte imágenes que llegan a tiempo se ven mejor que treinta donde algunas llegan tarde.
 * Solo sirven los ritmos que caben parejos en la pantalla: en una de 60 Hz, 45 tiembla y 75 no existe.
 */
class Ritmo(radio: Radio, private val ultra: Boolean = false) {
    val opciones = (10 downTo 1).map { (radio.pantallaHz / it).roundToInt() }
        .filter { it in 15..(if (radio.justa) 31 else 240) }
        .fold(emptyList<Int>()) { lista, fps -> if (lista.isEmpty() || fps >= lista.last() * 1.2) lista + fps else lista }
    private val techo = opciones.indexOfLast { it <= if (ultra) 21 else 61 }
    private var puesto = opciones.indexOfLast { it <= if (radio.justa || ultra) 21 else 31 }
    private var tarde = 0; private var seguidas = 0
    val fps get() = opciones[puesto]

    /** No decide con una sola imagen: mira cuarenta. Baja pronto y sube despacio, para no estar cambiando. */
    fun imagen(tardoMs: Double) {
        seguidas++
        if (tardoMs > 1_000.0 / fps * 1.6) tarde++
        if (seguidas < 40) return
        if (tarde >= 10 && puesto > 0) puesto-- else if (tarde == 0 && puesto < techo) puesto++
        tarde = 0; seguidas = 0
    }
}

/**
 * Ultra rendimiento no borra lo que el conductor eligió: se pone por encima mientras está activo.
 * Al apagarlo no hay nada que restaurar, porque nada se tocó.
 */
class Calidad(private val elegidoDetalle: Int = 1, private val elegidasAnimaciones: Boolean = true) {
    var ultra = false
    val detalle get() = if (ultra) 0 else elegidoDetalle
    val animaciones get() = !ultra && elegidasAnimaciones
}
