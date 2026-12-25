#=
Ejemplos_Sensibilidad.jl — prácticas del capítulo «Un decimal de menos»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El error, paso a paso
  2. No todos los comienzos duran lo mismo
  3. Predecir con un grupo de comienzos
=#

## Preparación
include("../../Librerias/Sensibilidad.jl")
using Printf, Random, Statistics

## 1. El error, paso a paso
# En escala logarítmica, una recta cuya pendiente es λ, hasta que el error no puede crecer más.
f = logistica(4)
Random.seed!(1)
medias = exp.(mean(log.(separacion(f, 0.1 + 0.8rand(), 1e-12, 60) .+ 1e-300) for _ in 1:2000))
plot(0:60, medias; yscale = :log10, marker = :circle, label = "medido", xlabel = "pasos", ylabel = "error")
display(plot!(0:40, 1e-12 .* 2.0 .^ (0:40); label = "se dobla cada vez"))

## 2. No todos los comienzos duran lo mismo
#=
El horizonte es una media. Hay comienzos desde los que se predice mucho más: los que pasan pronto cerca de x = 1/2,
donde la pendiente es casi cero y el error se reduce.
=#
comienzos = range(0.01, 0.99; length = 981)
duran = [horizonte(f, x, 1e-6) for x in comienzos]
orden = sortperm(duran; rev = true)
println("los que más duran:  ", [(x = round(comienzos[i]; digits = 3), pasos = duran[i]) for i in orden[1:5]])
println("los que menos:      ", [(x = round(comienzos[i]; digits = 3), pasos = duran[i]) for i in orden[end-4:end]])
println("de media, ", round(mean(duran); digits = 1))

## 3. Predecir con un grupo de comienzos
#=
Es lo que hacen los servicios meteorológicos: en vez de una predicción, muchas, con comienzos un poco distintos. Mientras
van juntas, uno se fía. Cuando se separan, se dice con qué probabilidad pasará cada cosa.
=#
grupo = 0.506127 .+ 1e-5 .* randn(1000)
for n in 0:3:24
    ahora = [iterar(f, x, n) for x in grupo]
    @printf("paso %2d: entre %.3f y %.3f   por encima de 1/2, el %3.0f %%\n", n, quantile(ahora, 0.05),
            quantile(ahora, 0.95), 100mean(ahora .> 0.5))
end
