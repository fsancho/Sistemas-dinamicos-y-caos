#=
Ejemplos_Iterar.jl — prácticas del capítulo «La tecla del coseno»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Telarañas de cualquier regla
  2. De quién es cada comienzo: las cuencas de Newton
  3. Resolver una ecuación despejando, bien y mal
  4. Acelerar una órbita lenta
=#

## Preparación
include("../../Librerias/Iterar.jl")
using Printf

## 1. Telarañas de cualquier regla
# Cambia la regla, el comienzo y el trozo que se ve.
display(telarana(cos, 0.1, 20; desde = 0, hasta = 1.2))
display(telarana(x -> 2.9x * (1 - x), 0.1, 60))
display(telarana(x -> x^3, 0.98, 20; desde = -1.1, hasta = 1.1))

## 2. De quién es cada comienzo: las cuencas de Newton
#=
La ecuación x³ − x = 0 tiene tres soluciones: −1, 0 y 1. El método de Newton lleva a una de las tres, según dónde se
empiece. Entre medias hay zonas en las que un cambio diminuto en el comienzo cambia la respuesta.
=#
newton(g, dg) = x -> x - g(x) / dg(x)
regla = newton(x -> x^3 - x, x -> 3x^2 - 1)
comienzos = range(0.44, 0.48; length = 41)
for x0 in comienzos
    @printf("desde %.3f se llega a %3d\n", x0, round(Int, iterar(regla, x0, 200)))
end

## 3. Resolver una ecuación despejando, bien y mal
#=
La ecuación x² = x + 1 se puede despejar de varias maneras: x = 1 + 1/x, x = x² − 1, x = √(x + 1). Las tres tienen los
mismos puntos fijos, y no todas sirven para encontrarlos.
=#
aureo = (1 + sqrt(5)) / 2
for (nombre, f) in ("1 + 1/x" => (x -> 1 + 1 / x), "x² - 1" => (x -> x^2 - 1), "√(x + 1)" => (x -> sqrt(x + 1)))
    @printf("%-9s pendiente %7.3f   tras 40 pasos desde 1.5: %.6f\n", nombre, derivada(f, aureo), iterar(f, 1.5, 40))
end

## 4. Acelerar una órbita lenta
#=
Si el error se multiplica siempre por lo mismo, con tres términos seguidos se puede adivinar el final (el método de
Aitken): p ≈ z − (z − y)² / ((z − y) − (y − x)).
=#
aitken(x, y, z) = z - (z - y)^2 / ((z - y) - (y - x))
p = iterar(cos, 1.0, 500)
xs = orbita(cos, 1.0, 12)
for n in 1:10
    @printf("paso %2d   sin acelerar: %.1e   acelerado: %.1e\n", n + 1, abs(xs[n+2] - p), abs(aitken(xs[n:n+2]...) - p))
end
