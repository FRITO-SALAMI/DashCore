// 5 · El teléfono y el radio, con DashCore Link.

package com.dashcore.muestra

/** Nada pasa de un aparato al otro sin que el dueño lo permita en el teléfono. Todo viene apagado. */
enum class Permiso { ESTACIONADO, MENSAJES, MUSICA, PANTALLA, TOCAR }

class Telefono(private val ancho: Int, private val alto: Int) {
    private val aprobados = mutableSetOf<String>()
    private val permisos = mutableSetOf<Permiso>()
    var bloqueado = false

    /** Los dos muestran el mismo código y el dueño los compara: así sabe que habla con su radio y no con otro. */
    fun enlazar(radio: String, codigoDelRadio: String, codigoDelTelefono: String) {
        if (codigoDelRadio == codigoDelTelefono) aprobados += radio
    }
    fun permitir(permiso: Permiso, si: Boolean) { if (si) permisos += permiso else permisos -= permiso }
    fun puede(radio: String, permiso: Permiso) = radio in aprobados && permiso in permisos

    /**
     * El radio muestra la pantalla más pequeña y a veces con franjas negras a los lados. El toque viaja como una parte
     * de la imagen, de 0 a 1, y aquí se convierte en un punto de la pantalla de verdad.
     */
    fun tocar(radio: String, x: Double, y: Double, imagenAncho: Int, imagenAlto: Int): Pair<Int, Int>? {
        if (bloqueado || !puede(radio, Permiso.PANTALLA) || !puede(radio, Permiso.TOCAR)) return null
        val escala = minOf(imagenAncho.toDouble() / ancho, imagenAlto.toDouble() / alto)
        val franjaX = (imagenAncho - ancho * escala) / 2; val franjaY = (imagenAlto - alto * escala) / 2
        val px = ((x * imagenAncho - franjaX) / escala).toInt(); val py = ((y * imagenAlto - franjaY) / escala).toInt()
        return px.coerceIn(0, ancho - 1) to py.coerceIn(0, alto - 1)
    }
}
