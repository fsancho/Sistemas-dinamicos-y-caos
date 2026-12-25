#=
Ejemplos_Henon.jl — prácticas del capítulo «Estirar y doblar»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Cuánto se estira un hilo
  2. De un ciclo al caos, también en el plano
  3. Quién cae y quién se escapa
=#

## Preparación
include("../../Librerias/Henon.jl")
using Printf

## 1. Cuánto se estira un hilo
# La longitud de una curva crece en cada paso; su ritmo es la ENTROPÍA de la regla (para Hénon, unos 0.465).
hilo = [(x, 0.0) for x in range(-0.5, 0.5; length = 2_000_000)]
largo(c) = sum(hypot((c[i+1] .- c[i])...) for i in 1:length(c)-1)
global previo = largo(hilo)
for n in 1:14
    global hilo = henon().(hilo)
    ahora = largo(hilo)
    @printf("paso %2d: longitud %9.2f   (ln del cociente: %.3f)\n", n, ahora, log(ahora / previo))
    global previo = ahora
end

## 2. De un ciclo al caos, también en el plano
puntos = Tuple{Float64, Float64}[]
for a in range(0, 1.4; length = 700)
    p = iterar(henon(; a), (0.0, 0.0), 500)
    append!(puntos, [(a, q[1]) for q in orbita(henon(; a), p, 100)])
end
display(scatter(first.(puntos), last.(puntos); markersize = 0.6, markerstrokewidth = 0, label = "", xlabel = "a", ylabel = "x",
                title = "b = 0.3"))

## 3. Quién cae y quién se escapa
# La cuenca del atractor: los comienzos que no se van al infinito.
xs, ys = range(-2.5, 2.5; length = 300), range(-6, 6; length = 300)
function pasos_hasta_escapar(p; hasta = 60)
    for n in 0:hasta
        abs(p[1]) > 100 && return n
        p = henon()(p)
    end
    return hasta
end
heatmap(xs, ys, [pasos_hasta_escapar((x, y)) for y in ys, x in xs]; color = :dense, xlabel = "x", ylabel = "y",
        title = "pasos hasta escapar (oscuro: no escapa)")
