#============================================================================

Latido.jl — ritmos que se sostienen solos

Para el capítulo «Un latido que se sostiene»: el oscilador de van der Pol, el
nacimiento de un ciclo y la medida de su altura y su periodo.

    include("Latido.jl")
    ritmo(vanderpol(1), (0.1, 0.0))                         # (2.01, 6.66)

============================================================================#

include("Edo.jl")

"""
    vanderpol(μ) -> Function

El oscilador de van der Pol: x' = y, y' = μ(1 − x²)y − x.
"""
vanderpol(μ) = ((x, y),) -> (y, μ * (1 - x^2) * y - x)

"""
    nacimiento(μ) -> Function

El ejemplo más sencillo de un ciclo que nace: gira a velocidad 1 y su radio
cumple r' = r(μ − r²).
"""
nacimiento(μ) = ((x, y),) -> (x * (μ - x^2 - y^2) - y,
                              y * (μ - x^2 - y^2) + x)

"""
    ritmo(campo, p0; antes = 200, T = 200, h = 0.005) -> Tuple

La altura (el mayor valor de x) y el periodo de lo que se ve después de
esperar un tiempo `antes`. Si no hay oscilación, el periodo es `NaN`.
"""
function ritmo(campo, p0; antes = 200, T = 200, h = 0.005)
    p = llegar(campo, p0, antes; h)
    xs = first.(seguir(campo, p, T; h))
    tiempos = subidas(xs, h, 0)
    altura = maximum(xs)
    length(tiempos) < 2 && return (altura, NaN)
    return (altura, (tiempos[end] - tiempos[1]) / (length(tiempos) - 1))
end
