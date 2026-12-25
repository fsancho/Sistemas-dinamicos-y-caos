#============================================================================

Lorenz.jl — el tiempo que hará, con tres variables

Para el capítulo «El tiempo que hará»: las ecuaciones de Lorenz, la rapidez
con que se separan dos comienzos y los máximos sucesivos.

    include("Lorenz.jl")
    p = llegar(lorenz(), (1.0, 1.0, 20.0), 50)
    exponente_flujo(lorenz(), p)                            # 0.9, más o menos

============================================================================#

include("Edo.jl")

"""
    lorenz(; σ = 10, ρ = 28, β = 8/3) -> Function

Las ecuaciones de Lorenz.
"""
lorenz(; σ = 10, ρ = 28, β = 8 / 3) =
    ((x, y, z),) -> (σ * (y - x), x * (ρ - z) - y, x * y - β * z)

"""
    lejos(p, q) -> Float64

La distancia entre dos estados.
"""
lejos(p, q) = sqrt(sum(abs2, p .- q))

"""
    exponente_flujo(campo, p; T = 1000, h = 0.01) -> Float64

El exponente de Lyapunov de una ecuación. Se siguen dos estados muy próximos;
cada media unidad de tiempo se apunta cuánto se han separado y se vuelven a
acercar, sin cambiar la dirección.
"""
function exponente_flujo(campo, p; T = 1000, h = 0.01)
    d0 = 1e-8
    q = p .+ (d0, zero.(Base.tail(p))...)
    suma, tramos = 0.0, round(Int, 2T)
    for _ in 1:tramos
        p, q = llegar(campo, p, 0.5; h), llegar(campo, q, 0.5; h)
        d = lejos(p, q)
        suma += log(d / d0)
        q = p .+ (q .- p) .* (d0 / d)
    end
    return suma / (0.5 * tramos)
end

"""
    separarse(campo, p, δ; Δ = 5, h = 0.01, hasta = 200) -> Float64

El tiempo que tardan en estar a distancia Δ dos estados que empiezan a
distancia δ.
"""
function separarse(campo, p, δ; Δ = 5, h = 0.01, hasta = 200)
    q = p .+ (δ, zero.(Base.tail(p))...)
    t = 0.0
    while lejos(p, q) < Δ && t < hasta
        p, q = paso_rk4(campo, p, h), paso_rk4(campo, q, h)
        t += h
    end
    return t
end

"""
    maximos(xs) -> Vector

Los máximos sucesivos de una cantidad, afinados con una parábola.
"""
function maximos(xs)
    picos = Float64[]
    for i in 2:(length(xs) - 1)
        a, b, c = xs[i - 1], xs[i], xs[i + 1]
        a < b >= c && push!(picos, b + (a - c)^2 / (8 * (2b - a - c)))
    end
    return picos
end
