#=
Ejemplos_Pesca.jl — prácticas del capítulo «Pescar un poco más»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El diagrama de bifurcación de la pesca
  2. Una cuota que se revisa cada año
  3. El mapa del riesgo: cuota y población de partida
=#

## Preparación
include("../../Librerias/Pesca.jl")
using Printf, Random

## 1. El diagrama de bifurcación de la pesca
# Los puntos fijos para cada cuota: la rama de arriba atrae y la de abajo repele. Se juntan en 125.
cuotas = 0:0.5:125
plot(cuotas, [equilibrios(h)[2] for h in cuotas]; label = "atrae", linewidth = 2, xlabel = "cuota", ylabel = "población")
display(plot!(cuotas, [equilibrios(h)[1] for h in cuotas]; label = "repele", linestyle = :dash, linewidth = 2))

## 2. Una cuota que se revisa cada año
#=
Si la población se puede medir, aunque sea con error, la cuota se puede ajustar. Esta regla pesca 125 cuando hay más de
500, y menos en proporción cuando hay menos. ¿Cuánto error en la medida aguanta?
=#
function con_revision(error; anos = 200)
    x, pescado = 700.0, 0.0
    for _ in 1:anos
        visto = x * (1 + error * randn())
        h = clamp(125 * visto / 500, 0, 125)
        x = max(0.0, x + crecimiento(x) - h)
        pescado += min(h, x)
    end
    return x, pescado / anos
end
Random.seed!(2)
for error in (0.0, 0.1, 0.3, 0.6)
    x, media = con_revision(error)
    @printf("error del %2.0f %%: quedan %4.0f y se han pescado %5.1f al año\n", 100error, x, media)
end

## 3. El mapa del riesgo: cuota y población de partida
# Cuántos años dura la pesca (hasta 100) para cada cuota y cada población de partida.
hs, xs = 80:2:160, 50:25:1000
dura(h, x) = (n = anos_hasta(con_cuota(h), float(x), ==(0); limite = 100); n < 0 ? 100 : n)
heatmap(hs, xs, [dura(h, x) for x in xs, h in hs]; xlabel = "cuota", ylabel = "población de partida",
        colorbar_title = "años")
