#=
Ejemplos_Logistica.jl — prácticas del capítulo «Una población que salta»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El multiplicador, de 1 a -1
  2. Cascadas en otras reglas
  3. Un poco de ruido borra la cascada
=#

## Preparación
include("../../Librerias/Logistica.jl")
using Printf, Random

## 1. El multiplicador, de 1 a -1
# En cada tramo entre dos cortes, el multiplicador del ciclo que atrae baja de 1 a -1.
for r in (3.01, 3.1, 1 + sqrt(5), 3.4, 3.4495, 3.46, 3.4986, 3.54)
    c = ciclo(logistica(r), 0.37; antes = 100_000)
    @printf("r = %.4f   periodo %d   multiplicador %7.3f\n", r, length(c), multiplicador(logistica(r), c))
end

## 2. Cascadas en otras reglas
# La regla de Ricker y una cúbica. La forma del diagrama es la misma.
ricker(r) = x -> x * exp(r * (1 - x))
display(diagrama(ricker, 1.8, 3.2; title = "Ricker"))
cubica(r) = x -> r * x * (1 - x^2)
display(diagrama(cubica, 1.5, 2.59; title = "cúbica"))

## 3. Un poco de ruido borra la cascada
#=
Si cada año se suma un número al azar muy pequeño, los ciclos largos dejan de distinguirse. ¿Cuántos valores se
distinguen con cada cantidad de ruido? Contamos los grupos separados por un hueco.
=#
function grupos(r, ruido; n = 5000)
    x, visto = 0.37, Float64[]
    for k in 1:n
        x = clamp(r * x * (1 - x) + ruido * randn(), 0, 1)
        k > 500 && push!(visto, x)
    end
    sort!(visto)
    return 1 + count(>(0.004), diff(visto))
end
Random.seed!(1)
for ruido in (0.0, 1e-5, 1e-4, 1e-3), r in (3.2, 3.5, 3.55, 3.566)
    @printf("ruido %.0e   r = %.3f:  %2d grupos\n", ruido, r, grupos(r, ruido))
end
