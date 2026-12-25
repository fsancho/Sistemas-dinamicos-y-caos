#=
Ejemplos_Densidad.jl — prácticas del capítulo «Dónde pasa el tiempo»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Cómo se borra el reparto inicial
  2. Con qué rapidez se acerca la media
  3. Los picos de la densidad
=#

## Preparación
include("../../Librerias/Densidad.jl")
using Printf, Random, Statistics

## 1. Cómo se borra el reparto inicial
# Todos los puntos empiezan apretados junto a 0.3. En pocos pasos ocupan todo con la forma de cuna.
Random.seed!(1)
puntos = 0.3 .+ 0.001 .* rand(200_000)
figuras = map((0, 4, 8, 12)) do n
    ahora = [iterar(logistica(4), x, n) for x in puntos]
    histogram(ahora; bins = range(0, 1; length = 80), normalize = :pdf, label = "", title = "paso $n", ylims = (0, 6))
end
display(plot(figuras...; layout = (2, 2)))

## 2. Con qué rapidez se acerca la media
# El error de la media en el tiempo baja como 1/√n, igual que al tirar dados.
for n in (100, 1000, 10_000, 100_000)
    errores = [media_temporal(identity, logistica(4), rand(), n) - 0.5 for _ in 1:300]
    @printf("n = %6d   error típico %.5f   error × √n = %.3f\n", n, std(errores), std(errores) * sqrt(n))
end
# (un dado con la misma varianza, 1/8, daría 0.354: ¡el error es el mismo que si cada paso fuera independiente!)

## 3. Los picos de la densidad
#=
Con r = 3.9, los picos están en las imágenes de la cima: f(1/2), f(f(1/2))… Allí la regla aplasta los puntos.
=#
g = logistica(3.9)
cajas = 400
plot(((1:cajas) .- 0.5) ./ cajas, reparto_invariante(g, cajas); label = "densidad", xlabel = "x")
vline!(orbita(g, g(0.5), 5); label = "la órbita de la cima", color = :firebrick, linestyle = :dash)
