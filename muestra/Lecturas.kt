// 1 · De dónde salen los números del tablero.
//
// Muestra escrita para explicar Dashcore Car. No es el código de la app, que es privado.

package com.dashcore.muestra

import kotlin.math.exp

/** Lo que se sabe del vehículo en este momento. Un dato vacío es un dato que nadie midió. */
data class Lectura(
    val velocidadKmh: Double? = null,
    val rpm: Double? = null,
    val motorC: Double? = null,
    val voltios: Double? = null,
    val fuente: Fuente = Fuente.NINGUNA,
)

/** El adaptador OBD2 sabe más que el GPS: si están los dos, manda él. */
enum class Fuente(val nombre: String, val midaMotor: Boolean) {
    NINGUNA("Sin conexión", false),
    GPS("GPS", false),
    OBD2("OBD2", true);

    companion object {
        fun elegir(obd: Boolean, gps: Boolean) = if (obd) OBD2 else if (gps) GPS else NINGUNA
    }
}

/**
 * Una pregunta al vehículo y cómo se entiende su respuesta. Las fórmulas son las del estándar SAE J1979:
 * el adaptador contesta texto en hexadecimal y cada sensor tiene su cuenta.
 */
enum class Pid(val codigo: String, val unidad: String, private val formula: (List<Int>) -> Double) {
    TEMPERATURA("0105", "°C", { (a) -> a - 40.0 }),
    REVOLUCIONES("010C", "rpm", { (a, b) -> (a * 256 + b) / 4.0 }),
    VELOCIDAD("010D", "km/h", { (a) -> a.toDouble() }),
    VOLTAJE("0142", "V", { (a, b) -> (a * 256 + b) / 1000.0 });

    /** «41 0D 40» → 64 km/h. Una respuesta cortada o de otra pregunta no vale nada: vuelve vacía. */
    fun leer(respuesta: String): Double? {
        val limpia = respuesta.filterNot(Char::isWhitespace).uppercase()
        val inicio = "4" + codigo.drop(1)
        if (!limpia.startsWith(inicio)) return null
        val datos = limpia.removePrefix(inicio).chunked(2).mapNotNull { it.toIntOrNull(16) }
        return runCatching { formula(datos) }.getOrNull()
    }
}

/**
 * El vehículo contesta unas pocas veces por segundo y la pantalla dibuja muchas más. La aguja recorre lo que falta
 * poco a poco, según el tiempo que pasó y no según las imágenes: así se mueve igual en un radio lento que en uno rápido.
 */
class Aguja(private val suavidadMs: Double = 75.0) {
    var valor = 0.0; private set

    fun avanzar(destino: Double, pasaronMs: Double) {
        valor += (destino - valor) * (1 - exp(-pasaronMs / suavidadMs))
    }

    /** Cuando ya llegó no hace falta otra imagen. El radio descansa. */
    fun llego(destino: Double) = kotlin.math.abs(destino - valor) < .2
}
