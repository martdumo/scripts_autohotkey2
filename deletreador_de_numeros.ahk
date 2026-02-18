#Requires AutoHotkey v2.0
#SingleInstance force
^Esc:: ExitApp()    ;ctrl + Esc = cierra script
!r:: Reload()       ;alt + r = refresca script
/*
Deletreador de numeros con formato legal
========================================

Conversor de números a texto en español con formato de moneda
 Ejemplo: 1234,56 se convierte en:
"PESOS MIL DOSCIENTOS TREINTA Y CUATRO con CINCUENTA Y SEIS centavos ($1.234,56.-)". 


*/

deletreador_de_numeros() {
;-Solicita número al usuario el que debe ser con coma como separador decimal, por ejemplo: 1234,56
    IB := InputBox("Ingresar Número con comas como serparador decimal Ej: 13.234,34", "Deletreador de números")
    if (IB.Result != "OK") ; Si cancela o no ingresa un número, la función se detiene.
        return
;-Guarda el número original para su posterior uso en formato numérico
    numeroOriginal := IB.Value
    numeroOriginal := RegExReplace(numeroOriginal, "[^\d\.,]") 
;-Elimina cualquier caracter que no sea un dígito, punto o coma para evitar errores en el procesamiento, por ejemplo: "dfdf $13.234,34 fasdfa" se convierte en "13.234,34"
;-Si el numero es entero agrega comas y ceros para que el formato sea correcto, por ejemplo: 1234 se convierte en 1234,00
    coma := ","
    agregarcoma := ",00"
;-Si el número no contiene una coma, se asume que es un número entero y se le agrega ",00" para que el formato sea correcto
    if (RegExMatch(numeroOriginal, coma) = 0) {
        numeroOriginal := (numeroOriginal agregarcoma)
    }
    ;-Elimina los puntos ejemplo: '13.234,34' a '13234,34'
    numeroInput := StrReplace(numeroOriginal, ".")
    ; Divide el número en parte entera y parte decimal utilizando la coma como separador, por ejemplo: 1234,34 se divide en 1234 y 34
    numeroParts := StrSplit(numeroInput, ",")
    ; Guarda la parte entera y la parte decimal: n = 13234 y centavos = 34
    n := numeroParts[1]
    centavos := numeroParts[2]
    ; Envía el texto "PESOS " seguido del número en palabras utilizando la función Spell para la parte entera y Spell_c para la parte decimal, por ejemplo: PESOS MIL DOSCIENTOS TREINTA Y CUATRO con TREINTA Y CUATRO centavos ($13.234,34.-)
    Send("PESOS ")
    resultado1 := Spell(n) " con " Spell_c(centavos) " centavos ($" PrettyNumber(n) "," numeroParts[2] ".-)"
    resultado1 := StrUpper(resultado1) ; Convierte el resultado a mayusculas
;-Correcciones literales básicas para que el resultado sea correcto en español, evitando errores comunes de género y número.
    resultado1 := StrReplace(resultado1, "UNO MILLONES", "UN MILLÓN", , , 1)
    resultado1 := StrReplace(resultado1, "UNO MIL", "UN MIL", , , 1)
    resultado1 := StrReplace(resultado1, "Y UN MILLON", "Y UN MILLONES", , , 1)
    resultado1 := StrReplace(resultado1, "Y MIL", "MIL", , , 1)
    resultado1 := StrReplace(resultado1, "UNO TRILLONES", "UN TRILLÓN", , , 1)
    resultado1 := StrReplace(resultado1, "UNO BILLONES", "UN BILLÓN", , , 1)
    resultado1 := StrReplace(resultado1, "CIENTO MIL", "CIEN MIL", , , 1)
    resultado1 := StrReplace(resultado1, "CIENTO BILLONES", "CIEN BILLONES", , , 1)
    resultado1 := StrReplace(resultado1, "CIENTO MILLONES", "CIEN MILLONES", , , 1)
    resultado1 := StrReplace(resultado1, "CIENTO CON", "CIEN CON", , , 1) 
    Send(resultado1)
}
; Ejemplo de redacción: 100.100.billones 100.100.millones 100.100,10 se lee utilizando la escala larga como: (Cien mil cien) billones, (cien mil cien) millones, (cien mil cien) con diez centavos. 
Spell(n) { ;Variables Estaticas para convertir números a texto en español, por ejemplo: 1234 se convierte en "mil doscientos treinta y cuatro.  (no habia estudiado maps asi que lo hice con variables estaticas, pero funciona perfectamente)
    static p1 := " mil", p2 := " millones", p3 := " mil", p4 := " billones",
           p5 := " mil", p6 := " trillones", p7 := " mil ", p8 := " cuatrillones ",
           p9 := " mil ", p10 := " quintillones ", p11 := " mil ",
           t2 := "veinte", t3 := "treinta", t4 := "cuarenta", t5 := "cincuenta",
           t6 := "sesenta", t7 := "setenta", t8 := "ochenta", t9 := "noventa",
           o0 := "cero", o1 := "uno", o2 := "dos", o3 := "tres", o4 := "cuatro",
           o5 := "cinco", o6 := "seis", o7 := "siete", o8 := "ocho", o9 := "nueve",
           o10 := "diez", o11 := "once", o12 := "doce", o13 := "trece",
           o14 := "catorce", o15 := "quince", o16 := "dieciséis", o17 := "diecisiete",
           o18 := "dieciocho", o19 := "diecinueve", o20 := "veinte",
           o21 := "veintiuno", o22 := "veintidos", o23 := "veintitres",
           o24 := "veinticuatro", o25 := "veinticinco", o26 := "veintiseis",
           o27 := "veintisiete", o28 := "veintiocho", o29 := "veintinueve",
           c1 := "ciento", c2 := "doscientos", c3 := "trescientos",
           c4 := "cuatrocientos", c5 := "quinientos", c6 := "seiscientos",
           c7 := "setecientos", c8 := "ochocientos", c9 := "novecientos"
;-Elimina los ceros a la izquierda: 0001234 se convierte en 1234
    n := RegExReplace(n, "^0+(\d)", "$1")
;-Si el número es demasiado grande (más de 33 dígitos), devuelve un mensaje de error para evitar problemas de rendimiento o resultados incorrectos, por ejemplo: 1234567890123456789012345678901234 devuelve "NÚMERO MUY GRANDE"
    if (11 < d := (StrLen(n) - 1) // 3) {
        return "NÚMERO MUY GRANDE"
    }
;-Si el número tiene más de 3 dígitos, se divide en grupos de tres dígitos para su procesamiento, por ejemplo: 1234567 se divide en 1 y 234567, luego 234567 se divide en 234 y 567, y así sucesivamente. Cada grupo de tres dígitos se procesa por separado utilizando la función Spell para convertirlo a palabras, y luego se agrega el sufijo correspondiente (mil, millones, billones, etc.) según la posición del grupo en el número original.
    if (d) {
        return Spell(SubStr(n, 1, -3 * d)) p%d%
             . ((s := SubStr(n, (1 - 3 * d) < 1 ? (1 - 3 * d) - 1 : (1 - 3 * d)))
                ? " " Spell(s) : "")
    }
;-Obtiene el primer dígito del número para determinar la palabra correspondiente a las centenas, decenas y unidades, por ejemplo: si n = 1234, entonces i = 1, lo que corresponde a "ciento" en el caso de las centenas.
    i := SubStr(n, 1, 1)
;-Si el número es mayor a 99, se procesa la parte de las centenas utilizando la variable i para obtener la palabra correspondiente (c1, c2, c3, etc.) y luego se procesa el resto del número (decenas y unidades) utilizando la función Spell de manera recursiva. Si hay un resto después de procesar las centenas, se agrega un espacio antes de la parte de las decenas y unidades.
    if (n > 99) {
        return c%i% ((s := SubStr(n, 2)) ? " " Spell(s) : "")
    }
;-Si el número es mayor a 29, se procesa la parte de las decenas utilizando la variable i para obtener la palabra correspondiente (t2, t3, t4, etc.) y luego se procesa el resto del número (unidades) utilizando la función Spell de manera recursiva. Si hay un resto después de procesar las decenas, se agrega " y " antes de la parte de las unidades.
    if (n > 29) {
        return t%i% ((o := SubStr(n, 2)) ? " y " o%o% : "")
    }
;-Si el número es menor o igual a 29, se obtiene la palabra correspondiente utilizando la variable n para acceder a las variables o0, o1, o2, etc., que contienen las palabras para los números del 0 al 29. Por ejemplo: si n = 15, entonces se devuelve "quince" utilizando o15.
    return o%n% ; Devuelve la palabra correspondiente al número si es menor o igual a 29, o el resultado de procesar las centenas y decenas si es mayor a 29.
}
; Función para formatear números con puntos como separadores de miles, por ejemplo: 1234567 se convierte en $1.234.567
PrettyNumber(n) {
    return RegExReplace(RegExReplace(n, "^0+(\d)", "$1"), "\G\d+?(?=(\d{3})+(?:\D|$))", "$0.") 
    ;-Primero chequea y elimina nuevamente los ceros a la izquierda del número para evitar errores en el formato, por ejemplo: 0001234 se convierte en 1234. Luego, utiliza una expresión regular para agregar puntos como separadores de miles cada tres dígitos, por ejemplo: 1234567 se convierte en 1.234.567.
}
; Mismo proceso que la función Spell pero para los centavos, con la diferencia de que se agrega la palabra "centavos" al final del resultado, por ejemplo: 34 se convierte en "treinta y cuatro centavos". Me dio fiaca hacer las variables así que lo dejé igual, pero funciona perfectamente. Mala practica que ya no hago pero bueno, no es un código que vaya a usar en producción ni nada, es solo para mi uso personal y me gusta tenerlo todo en un mismo script para no andar buscando funciones por ahí.
Spell_c(centavos) {
    static p1 := " mil", p2 := " millones", p3 := " mil", p4 := " billones",
           p5 := " mil", p6 := " trillones", p7 := " mil ", p8 := " cuatrillones ",
           p9 := " mil ", p10 := " quintillones ", p11 := " mil ",
           t2 := "veinte", t3 := "treinta", t4 := "cuarenta", t5 := "cincuenta",
           t6 := "sesenta", t7 := "setenta", t8 := "ochenta", t9 := "noventa",
           o0 := "cero", o1 := "uno", o2 := "dos", o3 := "tres", o4 := "cuatro",
           o5 := "cinco", o6 := "seis", o7 := "siete", o8 := "ocho", o9 := "nueve",
           o10 := "diez", o11 := "once", o12 := "doce", o13 := "trece",
           o14 := "catorce", o15 := "quince", o16 := "dieciséis", o17 := "diecisiete",
           o18 := "dieciocho", o19 := "diecinueve", o20 := "veinte",
           o21 := "veintiuno", o22 := "veintidos", o23 := "veintitres",
           o24 := "veinticuatro", o25 := "veinticinco", o26 := "veintiseis",
           o27 := "veintisiete", o28 := "veintiocho", o29 := "veintinueve",
           c1 := "ciento", c2 := "doscientos", c3 := "trescientos",
           c4 := "cuatrocientos", c5 := "quinientos", c6 := "seiscientos",
           c7 := "setecientos", c8 := "ochocientos", c9 := "novecientos"
; -El proceso es el mismo que en la función Spell, pero al final se agrega la palabra "centavos" para indicar que se trata de la parte decimal del número. Por ejemplo: si centavos = 34, entonces se devuelve "treinta y cuatro centavos".
    centavos := RegExReplace(centavos, "^0+(\d)", "$1")

    if (11 < d := (StrLen(centavos) - 1) // 3) {
        return "NÚMERO MUY GRANDE"
    }

    if (d) {
        return Spell(SubStr(centavos, 1, -3 * d)) p%d%
             . ((s := SubStr(centavos, (1 - 3 * d) < 1 ? (1 - 3 * d) - 1 : (1 - 3 * d)))
                ? " " Spell(s) : "")
    }

    i := SubStr(centavos, 1, 1)

    if (centavos > 99) {
        return c%i% ((s := SubStr(centavos, 2)) ? " " Spell(s) : "")
    }

    if (centavos > 29) {
        return t%i% ((o := SubStr(centavos, 2)) ? " y " o%o% : "")
    }

    return o%centavos%
}



;llamar a la función para ejecutar el programa con alt + l
!l::deletreador_de_numeros() ; deletreador de números