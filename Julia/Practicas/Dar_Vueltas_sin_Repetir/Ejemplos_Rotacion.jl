#=
Ejemplos_Rotacion.jl — prácticas del capítulo «Dar vueltas sin repetir»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Los tres huecos
  2. Un girasol
  3. La ley de Benford en datos que crecen
=#

## Preparación
include("../../Librerias/Rotacion.jl")
using Printf, Random

## 1. Los tres huecos
for (nombre, α) in (("√2", sqrt(2)), ("log 2", log10(2)), ("π", π), ("áurea", (sqrt(5) - 1) / 2))
    println(rpad(nombre, 7), [length(huecos(α, n)) for n in 2:40])
end
# nunca más de tres longitudes distintas

## 2. Un girasol
# Cada pipa, a √n del centro y girada α vueltas respecto a la anterior.
function girasol(α, n)
    ángulos = 2π .* α .* (1:n)
    return scatter(sqrt.(1:n) .* cos.(ángulos), sqrt.(1:n) .* sin.(ángulos); label = "", markersize = 2,
                   aspect_ratio = 1, axis = false, grid = false, title = "α = $(round(α; digits = 4))", titlefontsize = 9)
end
áurea = (sqrt(5) - 1) / 2
display(plot(girasol(áurea, 600), girasol(áurea + 0.002, 600), girasol(1 / π, 600), girasol(3 / 8, 600); layout = (2, 2), size = (700, 700)))
# basta cambiar el giro en dos milésimas para que aparezcan radios y huecos

## 3. La ley de Benford en datos que crecen
# Mil empresas que empiezan con 100 y cada año ganan o pierden un porcentaje al azar.
Random.seed!(1)
valores = [round(Int, 100 * prod(1 .+ 0.6 .* (rand(60) .- 0.45))) for _ in 1:20_000]
for (d, parte) in enumerate(reparto_de_cifras(filter(>(0), valores)))
    @printf("%d: %.3f   (Benford: %.3f)\n", d, parte, sector(d))
end
