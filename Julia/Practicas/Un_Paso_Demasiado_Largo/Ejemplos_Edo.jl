#=
Ejemplos_Edo.jl — prácticas del capítulo «Un paso demasiado largo»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El método de Picard: una solución que se va construyendo
  2. El paso máximo de Runge–Kutta
  3. Cuando un paso más corto es peor
=#

## Preparación
include("../../Librerias/Edo.jl")
using Printf

## 1. El método de Picard: una solución que se va construyendo
# x' = x con x(0) = 1. Cada vuelta de la regla añade un término de la serie de la exponencial.
tiempos = range(0, 2; length = 401)
paso_t = step(tiempos)
picard(x) = 1 .+ [0; cumsum((x[1:end-1] .+ x[2:end]) ./ 2) .* paso_t]
aproximaciones = orbita(picard, ones(401), 6)
plot(tiempos, exp.(tiempos); label = "exacta", linewidth = 3, legend = :topleft)
for (k, x) in enumerate(aproximaciones)
    plot!(tiempos, x; label = "vuelta $(k - 1)", linestyle = :dash)
end
display(current())

## 2. El paso máximo de Runge–Kutta
# Para x' = −x, el multiplicador es 1 − h + h²/2 − h³/6 + h⁴/24. ¿Hasta dónde está entre −1 y 1?
multiplicador_rk4(h) = 1 - h + h^2 / 2 - h^3 / 6 + h^4 / 24
frontera = findlast(h -> abs(multiplicador_rk4(h)) < 1, 0:0.001:5)
@printf("Runge–Kutta aguanta hasta h = %.3f/k; Euler, hasta 2/k\n", (0:0.001:5)[frontera])

## 3. Cuando un paso más corto es peor
#=
El error del método baja con h, pero el del redondeo SUBE: hay más operaciones. Con Float32 se ve enseguida.
=#
for potencia in 2:2:18
    h = 2f0^-potencia
    calculado = llegar(x -> -x, 1f0, 1; h, paso = paso_euler)
    @printf("h = 2^-%-2d   error de Euler con Float32: %.2e\n", potencia, abs(calculado - exp(-1)))
end
