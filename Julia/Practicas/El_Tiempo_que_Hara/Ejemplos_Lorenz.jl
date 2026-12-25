#=
Ejemplos_Lorenz.jl — prácticas del capítulo «El tiempo que hará»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Una gota de tinta
  2. Días fáciles y días difíciles
  3. La pendiente de la tienda
=#

## Preparación
include("../../Librerias/Lorenz.jl")
using Printf, Random, Statistics

## 1. Una gota de tinta
# Diez mil tiempos casi iguales se estiran hasta ocupar todo el atractor.
Random.seed!(1)
p = llegar(lorenz(), (1.0, 1.0, 20.0), 50)
gota = [p .+ 0.01 .* (randn(), randn(), randn()) for _ in 1:10_000]
figuras = map((0, 4, 8, 14)) do t
    ahora = [llegar(lorenz(), q, t) for q in gota]
    scatter(first.(ahora), last.(ahora); markersize = 1, markerstrokewidth = 0, label = "", title = "t = $t",
            xlims = (-22, 22), ylims = (0, 50))
end
display(plot(figuras...; layout = (2, 2), size = (760, 640)))

## 2. Días fáciles y días difíciles
# El exponente es una media: en cada sitio del atractor, los errores crecen a su propio ritmo.
sitios = seguir(lorenz(), p, 400; h = 0.01)[1:20:end]
crecen = [lejos(llegar(lorenz(), q, 1), llegar(lorenz(), q .+ (1e-6, 0, 0), 1)) / 1e-6 for q in sitios]
@printf("en una unidad de tiempo, el error se multiplica por entre %.4f y %.0f\n", extrema(crecen)...)
display(scatter(first.(sitios), last.(sitios); zcolor = log10.(crecen), markersize = 3, markerstrokewidth = 0, label = "",
                color = :coolwarm, xlabel = "x", ylabel = "z", title = "cuánto crece un error (log₁₀)"))

## 3. La pendiente de la tienda
m = maximos(last.(seguir(lorenz(), p, 3000; h = 0.005)))
pares = sort(collect(zip(m[1:end-1], m[2:end])))
# (la pendiente, con una recta por grupos de puntos vecinos)
pendientes = Float64[]
for i in 1:40:(length(pares) - 40)
    grupo = pares[i:i+40]
    x, y = first.(grupo), last.(grupo)
    push!(pendientes, cov(x, y) / var(x))
end
@printf("pendiente más pequeña, en valor absoluto, de la regla de los máximos: %.2f\n", minimum(abs, pendientes))
println("pendientes: ", round.(pendientes; digits = 1))
