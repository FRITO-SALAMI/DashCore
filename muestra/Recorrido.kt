// Empieza aquí: un viaje corto por la app. Ejecuta con
//   kotlinc muestra/*.kt -include-runtime -d muestra.jar && java -jar muestra.jar

package com.dashcore.muestra

fun main() {
    val radio = Radio(memoriaMb = 1_024)

    println("1 · El vehículo contesta y el tablero lo entiende")
    val lectura = Lectura(
        velocidadKmh = Pid.VELOCIDAD.leer("41 0D 40"), rpm = Pid.REVOLUCIONES.leer("41 0C 20 D0"),
        motorC = Pid.TEMPERATURA.leer("41 05 81"), voltios = Pid.VOLTAJE.leer("41 42 36 4C"), fuente = Fuente.elegir(obd = true, gps = true),
    )
    println("   ${texto(Tipo.VELOCIDAD, lectura)} · ${texto(Tipo.TEMPERATURA, lectura)} · ${texto(Tipo.VOLTAJE, lectura)} · ${lectura.fuente.nombre}")

    println("2 · Zafiro se acomoda a lo que hay")
    println("   con OBD2: ${Zafiro.para(lectura).size} piezas; solo con GPS: ${Zafiro.para(Lectura(fuente = Fuente.GPS)).size}")

    println("3 · El ritmo que este radio sostiene")
    println("   puede elegir ${Ritmo(radio).opciones} y empieza en ${Ritmo(radio).fps} FPS")

    println("4 · La letra, a tiempo")
    val letra = Letra("[00:01.0]Sale el sol por la bahía\n[00:04.5]y la ruta empieza aquí")
    println("   a los 5 s: «${letra.en(5_000)}»")

    println("5 · El radio toca el teléfono, si su dueño quiso")
    val telefono = Telefono(1_080, 2_400).apply { enlazar("mi radio", "482913", "482913") }
    println("   sin permiso: ${telefono.tocar("mi radio", .5, .5, 432, 960)}")
    telefono.permitir(Permiso.PANTALLA, true); telefono.permitir(Permiso.TOCAR, true)
    println("   con permiso: ${telefono.tocar("mi radio", .5, .5, 432, 960)}")

    println("\n${Pruebas.pasar()} comprobaciones, todas correctas")
}
