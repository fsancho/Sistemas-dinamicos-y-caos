#=
Ejemplos_Retardos.jl — prácticas del capítulo «¿Azar o regla?»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Lorenz, por una rendija
  2. Medir el exponente sin conocer la regla
  3. Los planos de RANDU
=#

## Preparación
include("../../Librerias/Retardos.jl")
include("../../Librerias/Lorenz.jl")
using Printf, Statistics

## 1. Lorenz, por una rendija
p = llegar(lorenz(), (1.0, 1.0, 20.0), 50)
x = first.(seguir(lorenz(), p, 100))
display(plot(x[11:end], x[1:end-10]; label = "", linewidth = 0.5, xlabel = "x(t)", ylabel = "x(t − 0.1)",
             title = "el atractor, reconstruido con una sola variable"))
serie = first.(seguir(lorenz(), p, 300))[1:10:end]
for m in 1:4
    @printf("mirando %d valores, error a 0.1: %.3f\n", m, error_de_prediccion(serie; m))
end

## 2. Medir el exponente sin conocer la regla
#=
Se buscan parejas de instantes con valores casi iguales y se mira cuánto se separan después. La pendiente del logaritmo
de la distancia es el exponente. Solo se usa la serie.
=#
xs = orbita(logistica(4), 0.31, 5000)
separaciones = zeros(9)
parejas = 0
orden = sortperm(xs[1:end-10])
for i in 1:length(orden)-1
    a, b = orden[i], orden[i+1]
    0 < abs(xs[a] - xs[b]) < 1e-4 || continue
    global parejas += 1
    separaciones .+= [log(abs(xs[a+k] - xs[b+k]) + 1e-16) for k in 0:8]
end
separaciones ./= parejas
for k in 1:8
    @printf("de %d a %d pasos: crece %.3f   (ln 2 = %.3f)\n", k - 1, k, separaciones[k+1] - separaciones[k], log(2))
end

## 3. Los planos de RANDU
# x[n+2] − 6x[n+1] + 9x[n] es siempre un múltiplo de 2^31: contamos cuáles salen.
randu = orbita(s -> mod(65539 * s, 2^31), 1, 100_000)
planos = Set((randu[i+2] - 6randu[i+1] + 9randu[i]) ÷ 2^31 for i in 1:length(randu)-2)
println("los tríos están en ", length(planos), " planos: ", sort(collect(planos)))
