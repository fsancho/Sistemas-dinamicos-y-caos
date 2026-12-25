#=
Ejemplos_Latido.jl — prácticas del capítulo «Un latido que se sostiene»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. De círculo a rectángulo
  2. Cuánto tarda en olvidar un golpe
  3. El mapa de un latido empujado
=#

## Preparación
include("../../Librerias/Latido.jl")
using Printf

## 1. De círculo a rectángulo
figuras = map((0.1, 1, 5)) do μ
    p = llegar(vanderpol(μ), (2.0, 0.0), 100; h = 0.005)
    camino = seguir(vanderpol(μ), p, 30; h = 0.005)
    plot(0:0.005:30, first.(camino); label = "", title = "μ = $μ", xlabel = "tiempo", ylabel = "x")
end
display(plot(figuras...; layout = (3, 1), size = (700, 650)))

## 2. Cuánto tarda en olvidar un golpe
#=
Cada vuelta multiplica la distancia al ciclo por un número menor que 1: es un punto fijo de la regla «dónde estaré en la
próxima vuelta», la APLICACIÓN DE POINCARÉ. Su multiplicador dice cuánto se olvida.
=#
function siguiente_paso_por_el_eje(campo, x; h = 0.001)
    p = (x, 0.0)
    giros = 0
    while true
        q = paso_rk4(campo, p, h)
        if (p[2] < 0) != (q[2] < 0)        # cruza el eje horizontal
            giros += 1
            giros == 2 && return p[1] + (q[1] - p[1]) * p[2] / (p[2] - q[2])
        end
        p = q
    end
end
for μ in (0.05, 0.2, 1)
    # (se empieza con un paso ya dado para no contar el arranque)
    vuelta(x) = siguiente_paso_por_el_eje(((a, b),) -> vanderpol(μ)((a, b)), x)
    fijo = iterar(vuelta, 2.0, 60)
    m = (vuelta(fijo + 0.05) - fijo) / 0.05
    @printf("μ = %.2f: el ciclo pasa por x = %.4f; de un golpe queda, tras una vuelta, el %5.1f %%  (e^(−2πμ) = %.3f)\n",
            μ, fijo, 100m, exp(-2π * μ))
end

## 3. El mapa de un latido empujado
# Una foto cada vez que el empujón completa un ciclo: si el ritmo fuera regular, se verían unos pocos puntos.
empujado(F, ω) = ((x, y, s),) -> (y, 5 * (1 - x^2) * y - x + F * cos(s), ω)
ω = 2.466
h = 2π / ω / 1000
fotos = orbita(p -> iterar(q -> paso_rk4(empujado(5, ω), q, h), p, 1000), (1.0, 0.0, 0.0), 1500)[200:end]
scatter(first.(fotos), getindex.(fotos, 2); markersize = 1.5, label = "", xlabel = "x", ylabel = "velocidad")
