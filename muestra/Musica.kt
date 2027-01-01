// 4 · La carátula correcta y la letra a tiempo.

package com.dashcore.muestra

import java.text.Normalizer

data class Cancion(val titulo: String, val artista: String, val duracionMs: Long)

/** Las apps escriben «Volver (Official Video) [HD]». Para buscar y comparar hace falta solo «volver». */
fun limpiar(titulo: String): String = Normalizer.normalize(titulo, Normalizer.Form.NFD)
    .replace(Regex("\\p{M}+"), "")
    .replace(Regex("""[(\[][^)\]]*(official|oficial|video|audio|lyrics?|letra|hd|4k)[^)\]]*[)\]]""", RegexOption.IGNORE_CASE), " ")
    .replace(Regex("[^\\p{L}\\p{N}]+"), " ").trim().lowercase()

/** De dónde puede salir una portada, de la más fiable a la menos. */
enum class Origen { ARCHIVO, APP, AVISO, INTERNET, PAISAJE }

/**
 * Cada búsqueda lleva el número de la canción que la pidió. Una portada que llega cuando ya suena otra se descarta:
 * ese era el motivo de que se mezclaran.
 */
class Caratulas {
    private var turno = 0
    private var puesta: Origen? = null
    var portada: String? = null; private set

    fun suena(): Int { turno++; puesta = null; portada = null; return turno }

    fun llega(deTurno: Int, origen: Origen, imagen: String) {
        if (deTurno != turno) return
        val actual = puesta
        if (actual != null && actual <= origen) return
        puesta = origen; portada = imagen
    }
}

/** Una letra en formato LRC: cada línea dice en qué momento empieza. */
class Letra(lrc: String) {
    private class Linea(val ms: Long, val texto: String)
    private val lineas = lrc.lineSequence().flatMap { fila ->
        val marcas = MARCA.findAll(fila).toList(); val texto = fila.replace(MARCA, "").trim()
        marcas.asSequence().map { m -> Linea(m.groupValues[1].toLong() * 60_000 + (m.groupValues[2].toDouble() * 1_000).toLong(), texto) }
    }.sortedBy { it.ms }.toList()

    /** Lo que el conductor la adelantó o la atrasó. */
    var ajusteMs = 0L

    fun en(ms: Long): String? = lineas.lastOrNull { it.ms <= ms + ajusteMs }?.texto

    /** Cuándo cambia: hasta entonces no se vuelve a dibujar. */
    fun siguiente(ms: Long): Long? = lineas.firstOrNull { it.ms > ms + ajusteMs }?.let { it.ms - ajusteMs - ms }

    private companion object { val MARCA = Regex("""\[(\d+):(\d+(?:\.\d+)?)]""") }
}
