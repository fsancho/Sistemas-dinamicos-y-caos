#=
Ejemplos_Presas.jl — prácticas del capítulo «Zorros y conejos»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El cuenco y las flechas
  2. Un Euler que no se escapa
  3. Uno a uno: cuando los animales son enteros
=#

## Preparación
include("../../Librerias/Presas.jl")
using Printf, Random, Statistics

## 1. El cuenco y las flechas
contour(5:2:300, 2:0.5:60, (x, y) -> conservada((x, y)); levels = 25, xlabel = "conejos", ylabel = "zorros",
        colorbar = false, color = :grays)
campo = presas()
for x in 20:30:290, y in 6:8:58
    u, v = campo((x, y))
    largo = hypot(u / 300, v / 60)
    quiver!([x], [y]; quiver = ([12 * u / 300 / largo], [2.4 * v / 60 / largo]), color = :steelblue)
end
display(current())

## 2. Un Euler que no se escapa
# Basta usar los conejos NUEVOS para mover a los zorros. El error sigue siendo de orden 1, pero la vuelta se cierra.
function paso_alterno(f, (x, y), h)
    x += h * f((x, y))[1]
    y += h * f((x, y))[2]
    return (x, y)
end
for (nombre, paso) in (("Euler", paso_euler), ("alterno", paso_alterno))
    vidas = seguir(presas(), (60.0, 20.0), 100; h = 0.05, paso)
    @printf("%-8s conejos entre %.1f y %.1f en los últimos 20 años\n", nombre, extrema(first.(vidas[end-400:end]))...)
end

## 3. Uno a uno: cuando los animales son enteros
#=
Cada nacimiento y cada muerte es un suceso al azar, con las mismas velocidades medias que las ecuaciones. Con el azar no
hay curva cerrada que valga: se pasa de una a otra, hasta que una de las dos especies se extingue.
=#
function vida_al_azar(x, y; hasta = 500.0)
    t = 0.0
    while x > 0 && y > 0 && t < hasta
        ritmos = (1.0x, 0.05x * y, 0.5y, 0.005x * y)
        total = sum(ritmos)
        t += randexp() / total
        u = rand() * total
        if u < ritmos[1]
            x += 1
        elseif u < ritmos[1] + ritmos[2]
            x -= 1
        elseif u < ritmos[1] + ritmos[2] + ritmos[3]
            y -= 1
        else
            y += 1
        end
    end
    return t, x, y
end
Random.seed!(1)
finales = [vida_al_azar(100, 20) for _ in 1:200]
@printf("mediana del tiempo hasta la extinción: %.0f años; se acaban antes los zorros %d veces de 200\n",
        median(first.(finales)), count(f -> f[3] == 0, finales))
