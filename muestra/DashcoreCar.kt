// Dashcore Car, contado en código.
//
// Esto es una muestra hecha para este repositorio: explica qué es la app y cómo piensa.
// No es el código de la app, que es privado.

package com.dashcore.muestra

import kotlin.math.abs
import kotlin.math.roundToInt

/** Una app Android nativa para la radio del carro. */
fun main() {
    val radio = Radio(memoriaMb = 1_024, pantallaHz = 60f)
    val dashcore = DashcoreCar(radio)

    dashcore.conectar(Fuente.Obd2("ELM327 por Bluetooth"))
    dashcore.usar(Estilo.CONSOLA)
    println(dashcore.dibujar(Lectura(velocidadKmh = 64.0, rpm = 2_100.0, motorC = 89.0, voltios = 13.9)))
}

// ---------------------------------------------------------------- De dónde salen los datos

/** El tablero muestra lo que mide el vehículo. Si algo no se puede medir, no se inventa. */
sealed interface Fuente {
    val nombre: String

    data class Obd2(override val nombre: String) : Fuente
    data class Gps(override val nombre: String = "GPS del radio") : Fuente
    data object Ninguna : Fuente { override val nombre = "Sin conexión" }
}

data class Lectura(
    val velocidadKmh: Double? = null,
    val rpm: Double? = null,
    val motorC: Double? = null,
    val voltios: Double? = null,
)

/** Una respuesta del estándar OBD-II (SAE J1979) convertida en un número. */
enum class Pid(val codigo: String, val unidad: String, private val formula: (List<Int>) -> Double) {
    TEMPERATURA("0105", "°C", { (a) -> a - 40.0 }),
    REVOLUCIONES("010C", "rpm", { (a, b) -> (a * 256 + b) / 4.0 }),
    VELOCIDAD("010D", "km/h", { (a) -> a.toDouble() }),
    VOLTAJE("0142", "V", { (a, b) -> (a * 256 + b) / 1000.0 });

    fun leer(respuesta: String): Double? {
        val limpia = respuesta.filterNot(Char::isWhitespace).uppercase()
        val inicio = "4" + codigo.drop(1)
        if (!limpia.startsWith(inicio)) return null
        val datos = limpia.removePrefix(inicio).chunked(2).mapNotNull { it.toIntOrNull(16) }
        return runCatching { formula(datos) }.getOrNull()
    }
}

// ---------------------------------------------------------------- Lo que ves

enum class Familia { RADIOS, COLECCIONES, MOTOS, BICICLETAS }

/** Más de 30 estilos gratis. Aquí van unos pocos. */
enum class Estilo(val titulo: String, val familia: Familia, val piezas: List<Pieza>) {
    CONSOLA("Consola", Familia.RADIOS, listOf(Pieza.MUSICA, Pieza.CLIMA, Pieza.VELOCIDAD, Pieza.MAPA)),
    NOCTURNA("Nocturna", Familia.COLECCIONES, listOf(Pieza.VELOCIDAD, Pieza.MUSICA, Pieza.ACCESOS)),
    CLASICA("Clásica", Familia.MOTOS, listOf(Pieza.VELOCIDAD, Pieza.REVOLUCIONES)),
}

/** Cada pieza se mueve, cambia de tamaño o se quita manteniéndola pulsada. */
enum class Pieza { VELOCIDAD, REVOLUCIONES, MUSICA, MAPA, CLIMA, ACCESOS, VEHICULO }

/** 224 vehículos en 3D: solo se descarga el que eliges. */
data class Vehiculo(val marca: String, val modelo: String, val angulos: Int = 36) {
    fun angulo(grados: Float) = ((grados % 360 + 360) % 360 / 360 * angulos).roundToInt() % angulos
}

// ---------------------------------------------------------------- Que vaya fluida en cualquier radio

data class Radio(val memoriaMb: Int, val pantallaHz: Float) {
    val justa get() = memoriaMb <= 1_100
}

/**
 * Veinte imágenes que llegan a tiempo se ven mejor que treinta donde algunas llegan tarde.
 * Por eso el ritmo se elige entre los que caben en la pantalla y baja si el radio no lo sostiene.
 */
class Ritmo(radio: Radio) {
    private val opciones = listOf(15, 20, 30, 60).filter { fps ->
        val vueltas = radio.pantallaHz / fps
        abs(vueltas - vueltas.roundToInt()) < .35f && (!radio.justa || fps <= 30)
    }
    private var puesto = opciones.indexOf(if (radio.justa) 20 else 30).coerceAtLeast(0)
    val fps get() = opciones[puesto]

    fun imagen(tardoMs: Double) {
        if (tardoMs > 1_000.0 / fps * 1.6 && puesto > 0) puesto--
    }
}

// ---------------------------------------------------------------- La app

class DashcoreCar(radio: Radio) {
    private val ritmo = Ritmo(radio)
    private var fuente: Fuente = Fuente.Ninguna
    private var estilo = Estilo.CONSOLA

    fun conectar(nueva: Fuente) { fuente = nueva }
    fun usar(nuevo: Estilo) { estilo = nuevo }

    fun dibujar(lectura: Lectura): String = buildString {
        appendLine("${estilo.titulo} · ${fuente.nombre} · ${ritmo.fps} FPS")
        for (pieza in estilo.piezas) appendLine("  ${pieza.name.lowercase()}: ${valor(pieza, lectura)}")
    }

    /** Una raya es más honesta que un número inventado. */
    private fun valor(pieza: Pieza, lectura: Lectura): String = when (pieza) {
        Pieza.VELOCIDAD -> lectura.velocidadKmh?.let { "${it.roundToInt()} km/h" } ?: "—"
        Pieza.REVOLUCIONES -> lectura.rpm?.let { "${it.roundToInt()} rpm" } ?: "—"
        else -> "lista"
    }
}

// ---------------------------------------------------------------- Y en el teléfono, DashCore Link

/** El radio y el teléfono se enlazan una vez. Lo que se dicen va cifrado. */
interface DashcoreLink {
    fun vigilar(activa: Boolean)
    fun modoRobo(activo: Boolean)
    fun dondeEstacione(): Pair<Double, Double>?
    fun compartirPantalla()
}
