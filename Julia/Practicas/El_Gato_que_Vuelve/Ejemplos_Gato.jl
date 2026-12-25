#=
Ejemplos_Gato.jl — prácticas del capítulo «El gato que vuelve»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El periodo, tamaño a tamaño
  2. Los fantasmas
  3. Cómo se reparten los tiempos de vuelta
=#

## Preparación
include("../../Librerias/Gato.jl")
using Printf, Random, Statistics

## 1. El periodo, tamaño a tamaño
tamaños = 2:300
periodos = periodo_gato.(tamaños)
display(scatter(tamaños, periodos; label = "", markersize = 2, xlabel = "N", ylabel = "pasos hasta volver"))
println("periodo máximo entre N: ", maximum(periodos ./ tamaños), ", con N = ", tamaños[periodos .== 3 .* tamaños])

## 2. Los fantasmas
# A mitad del periodo, la potencia de la matriz puede ser −1: el dibujo sale girado media vuelta.
for N in (74, 98, 100, 101, 128)
    P = mod.(big.([1 1; 1 2])^(periodo_gato(N) ÷ 2), N)
    println("N = ", N, ": periodo ", periodo_gato(N), ", y a la mitad la matriz es ", Int.(P))
end

## 3. Cómo se reparten los tiempos de vuelta
#=
La media es 1/área. Pero los tiempos no se agrupan alrededor de la media: se reparten casi como la espera de un suceso
sin memoria (una exponencial), con muchos cortos y unos pocos muy largos.
=#
Random.seed!(1)
lado = 0.1
dentro((x, y)) = 0.3 <= x < 0.3 + lado && 0.3 <= y < 0.3 + lado
vueltas = [regreso(gato, (0.3 + lado * rand(), 0.3 + lado * rand()), dentro) for _ in 1:50_000]
@printf("media %.1f, mediana %.1f (una exponencial de media 100 tendría la mediana en %.1f)\n",
        mean(vueltas), median(vueltas), 100 * log(2))
histogram(vueltas; bins = 0:20:600, normalize = :pdf, label = "medido", xlabel = "pasos hasta volver")
plot!(t -> exp(-t / 100) / 100, 0, 600; label = "exponencial", linewidth = 2, color = :firebrick)
