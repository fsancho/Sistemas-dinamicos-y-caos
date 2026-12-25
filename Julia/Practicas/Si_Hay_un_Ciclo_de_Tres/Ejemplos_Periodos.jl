#=
Ejemplos_Periodos.jl — prácticas del capítulo «Si hay un ciclo de tres»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Ver nacer un ciclo de tres
  2. En qué orden aparecen las longitudes al subir r
  3. La entropía de una regla, contando
=#

## Preparación
include("../../Librerias/Logistica.jl")
include("../../Librerias/Periodos.jl")
using Printf, LinearAlgebra

## 1. Ver nacer un ciclo de tres
# La curva de f³ se acerca a la diagonal, la toca en tres sitios a la vez y la cruza: un pliegue en cada uno.
figuras = map((3.81, 1 + sqrt(8), 3.85)) do r
    plot(x -> iterar(logistica(r), x, 3), 0, 1; label = "", title = "r = $(round(r; digits = 4))", titlefontsize = 9)
    plot!(identity, 0, 1; label = "", color = :gray)
end
display(plot(figuras...; layout = (1, 3), size = (900, 300)))

## 2. En qué orden aparecen las longitudes al subir r
# El menor r (en una rejilla) en el que hay un ciclo de cada longitud. Compara el orden con la fila de Sharkovski.
function primera_r(m)
    for r in 3.0:0.01:4.0
        isempty(ciclos(logistica(r), m, 0.01, 0.9999; trozos = 4000)) || return r
    end
    return NaN
end
nacen = sort([(primera_r(m), m) for m in 2:8])
for (r, m) in nacen
    @printf("longitud %d: desde r ≈ %.2f\n", m, r)
end

## 3. La entropía de una regla, contando
#=
El mayor autovalor de la tabla de flechas dice cómo crecen los puntos que vuelven. Su logaritmo es la entropía.
=#
for v in ([2, 3, 1], [3, 4, 2, 1], [2, 3, 4, 1], [3, 5, 4, 2, 1])
    ρ = maximum(abs, eigvals(tapa(v)))
    @printf("%-16s crece como %.4f^m   entropía %.4f\n", string(v), ρ, log(ρ))
end
