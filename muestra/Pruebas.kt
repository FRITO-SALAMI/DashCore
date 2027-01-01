// 6 · Cómo se prueba. Cada regla de la app tiene su prueba, y nada se publica si falla una.

package com.dashcore.muestra

object Pruebas {
    private var hechas = 0
    private fun que(regla: String, cumple: Boolean) { hechas++; check(cumple) { "No se cumple: $regla" } }

    fun pasar(): Int {
        hechas = 0
        que("una respuesta cortada no es un número", Pid.VOLTAJE.leer("41 42 36") == null && Pid.VELOCIDAD.leer("NO DATA") == null)
        que("lo que no se mide no se inventa", texto(Tipo.TEMPERATURA, Lectura()) == "—")

        fun aguja(pasoMs: Double) = Aguja().apply { repeat((300 / pasoMs).toInt()) { avanzar(80.0, pasoMs) } }.valor
        que("la aguja va igual a 20 que a 60 imágenes", kotlin.math.abs(aguja(50.0) - aguja(1_000 / 60.0)) < .5)

        for (lectura in listOf(Lectura(fuente = Fuente.OBD2), Lectura(fuente = Fuente.GPS))) {
            val piezas = Zafiro.para(lectura)
            que("ninguna pieza tapa a otra", piezas.none { a -> piezas.any { b -> a !== b && a.pisa(b) } })
            que("ninguna se sale de la pantalla", piezas.all { it == it.dentro() })
        }

        val planchas = Planchas<String>(cabenKb = 100) { 40 }
        repeat(50) { planchas.pegar("panel") { "cristal" } }
        que("un panel quieto se pinta una sola vez", planchas.pintadas == 1)

        val lento = Ritmo(Radio(4_096)); repeat(400) { lento.imagen(90.0) }
        que("si el radio no llega, baja el ritmo", lento.fps == lento.opciones.first())
        val ligero = Ritmo(Radio(4_096), ultra = true); repeat(4_000) { ligero.imagen(1.0) }
        que("Ultra rendimiento no pasa de 20", ligero.fps == 20)
        val calidad = Calidad(elegidoDetalle = 2); calidad.ultra = true; val durante = calidad.detalle; calidad.ultra = false
        que("y devuelve lo que habías elegido", durante == 0 && calidad.detalle == 2)

        val c = Caratulas(); val primera = c.suena(); val segunda = c.suena()
        c.llega(segunda, Origen.INTERNET, "portada B"); c.llega(primera, Origen.ARCHIVO, "portada A"); que("una portada que llega tarde no se cuela", c.portada == "portada B")
        c.llega(segunda, Origen.APP, "portada B de la app"); que("la que trae la música va primero", c.portada == "portada B de la app")
        que("dos escrituras del mismo título son la misma canción", limpiar("Volvéré (Official Video) [HD]") == limpiar("volvere"))

        val letra = Letra("[00:01.0]uno\n[00:04.0]dos"); que("la letra va con el reloj", letra.en(500) == null && letra.en(3_999) == "uno" && letra.siguiente(1_000) == 3_000L)
        letra.ajusteMs = 500; que("y se puede adelantar", letra.en(3_500) == "dos")

        val t = Telefono(1_080, 2_400); t.permitir(Permiso.PANTALLA, true); t.permitir(Permiso.TOCAR, true)
        que("un radio sin aprobar no toca nada", t.tocar("otro", .5, .5, 432, 960) == null)
        t.enlazar("mío", "111111", "111111"); que("el toque cae donde se ve", t.tocar("mío", .5, .5, 432, 960) == 540 to 1_200)
        t.bloqueado = true; que("con el teléfono bloqueado, tampoco", t.tocar("mío", .5, .5, 432, 960) == null)
        return hechas
    }
}
