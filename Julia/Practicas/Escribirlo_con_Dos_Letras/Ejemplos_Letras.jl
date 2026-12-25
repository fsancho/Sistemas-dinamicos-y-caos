#=
Ejemplos_Letras.jl — prácticas del capítulo «Escribirlo con dos letras»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Un mensaje dentro de un número
  2. La órbita que lo visita todo
  3. La entropía, contando palabras
=#

## Preparación
include("../../Librerias/Letras.jl")
using Printf

## 1. Un mensaje dentro de un número
#=
Con cinco letras I/D se escribe una letra del alfabeto. El mensaje entero cabe en el comienzo de una órbita, y la regla
4x(1 − x) lo va leyendo. Hacen falta más cifras de las que tiene un número normal: BigFloat.
=#
abc = [collect('a':'z'); ' '; 'ñ']
codigo(c) = replace(lpad(string(findfirst(==(c), abc) - 1; base = 2), 5, '0'), '0' => 'I', '1' => 'D')
function escribir(mensaje)
    y = big"0.4"
    for letra in reverse(join(codigo.(collect(mensaje))))
        y = letra == 'I' ? y / 2 : 1 - y / 2
    end
    return sin(big(π) * y / 2)^2
end
function leer(x, n)
    letras = palabra(logistica(big(4)), x, 5n)
    return join(abc[parse(Int, replace(letras[5k-4:5k], 'I' => '0', 'D' => '1'); base = 2)+1] for k in 1:n)
end
mensaje = "todo estaba en el comienzo"
setprecision(BigFloat, 400) do
    x = escribir(mensaje)
    println("comienzo: ", string(x)[1:50], "…")
    println("la regla lee: ", leer(x, length(mensaje)))
end

## 2. La órbita que lo visita todo
# La lista con todas las palabras de una letra, de dos, de tres… La órbita de su punto pasa cerca de cualquier sitio.
todas(n) = [replace(lpad(string(k; base = 2), n, '0'), '0' => 'I', '1' => 'D') for k in 0:2^n-1]
lista = join(join(todas(n)) for n in 1:7)
visitas = [comienzo(lista[k:min(k + 45, end)]) for k in 1:length(lista)-10]
@printf("%d pasos; el mayor hueco sin visitar mide %.4f\n", length(visitas), maximum(diff(sort(visitas))))
display(histogram(visitas; bins = 50, label = "", xlabel = "dónde ha estado"))

## 3. La entropía, contando palabras
# El número de palabras de n letras crece como e^(h·n). Con r = 4, h = ln 2 = 0.693.
for r in (3.6, 3.7, 3.8, 3.9, 4.0)
    c8, c12 = (length(palabras_vistas(logistica(r), n; pasos = 400_000)) for n in (8, 12))
    @printf("r = %.1f   palabras de 8 letras: %3d   de 12: %4d   h ≈ %.3f\n", r, c8, c12, log(c12 / c8) / 4)
end
