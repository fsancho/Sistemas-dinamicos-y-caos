#=
Ejemplos_Kuramoto.jl — prácticas del capítulo «Relojes que se ponen de acuerdo»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El árbol del acuerdo: quién se une y cuándo
  2. Cuántos relojes hacen falta para que el cambio sea brusco
  3. Un corro con algunos teléfonos
=#

## Preparación
include("../../Librerias/Kuramoto.jl")
using Printf, Random

## 1. El árbol del acuerdo: quién se une y cuándo
# El ritmo que lleva de verdad cada reloj, según K. Los del centro se juntan primero.
ω = ritmos_repartidos(40)
centrales = findall(<(1.5) ∘ abs, ω)
Ks = 0:0.05:3
lineas = zeros(length(Ks), length(ω))
for (i, K) in enumerate(Ks)
    θ = llegar(kuramoto(ω, K), collect(range(0, 2π; length = 41))[1:40], 100; h = 0.05)
    lineas[i, :] = (llegar(kuramoto(ω, K), θ, 200; h = 0.05) .- θ) ./ 200
end
display(plot(Ks, lineas[:, centrales]; label = "", color = :steelblue, xlabel = "K", ylabel = "ritmo de verdad"))

## 2. Cuántos relojes hacen falta para que el cambio sea brusco
for N in (10, 100, 1000)
    print(rpad("N = $N", 10))
    for K in (0.4, 0.8, 1.0, 1.2, 1.6)
        @printf("  K = %.1f: %.2f", K, acuerdo_final(ritmos_repartidos(N), K; antes = 160, T = 40))
    end
    println()
end
# por debajo de K = 1, lo que queda baja al aumentar N: es el ruido de una media

## 3. Un corro con algunos teléfonos
#=
En el corro nadie se pone de acuerdo. ¿Y si unos cuantos hablan además con alguien de la otra punta? Es la idea de los
«mundos pequeños»: unos pocos atajos hacen que una red se comporte casi como si todos se conocieran.
=#
Random.seed!(1)
N = 200
ritmos = 0.2 .* randn(N)
function red(atajos)
    vecinos = [[mod1(i - 1, N), mod1(i + 1, N)] for i in 1:N]
    for _ in 1:atajos
        i, j = rand(1:N, 2)
        i == j || (push!(vecinos[i], j); push!(vecinos[j], i))
    end
    return vecinos
end
function campo_red(vecinos, K)
    return θ -> [ritmos[i] + K * sum(sin(θ[j] - θ[i]) for j in vecinos[i]) for i in 1:N]
end
for atajos in (0, 20, 50, 100, 200)
    θ = llegar(campo_red(red(atajos), 0.5), 2π .* rand(N), 200; h = 0.05)
    @printf("%3d atajos: acuerdo %.2f\n", atajos, acuerdo(θ))
end
