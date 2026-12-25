#============================================================================

Pesca.jl — una población que crece y a la que se le quita algo

El modelo del capítulo «Pescar un poco más»: cada año nacen tantos peces como
permite el sitio que queda, y se pescan otros. Las cantidades, en miles de
toneladas.

    include("Pesca.jl")
    regla = con_cuota(120)                  # el año siguiente, si se pescan 120
    iterar(regla, 900.0, 60)
    equilibrios(120)                        # el punto sin retorno y el estable

============================================================================#

include("Iterar.jl")

"""
    crecimiento(x; r = 0.5, K = 1000) -> Number

Lo que aumenta en un año una población de `x`, si nadie pesca: una fracción `r`
de los que hay, menos cuanto más cerca se está del máximo que cabe, `K`.
"""
crecimiento(x; r = 0.5, K = 1000) = r * x * (1 - x / K)

"""
    con_cuota(h; r = 0.5, K = 1000) -> Function

La regla que lleva de un año al siguiente si se pesca siempre la cantidad `h`.
"""
con_cuota(h; r = 0.5, K = 1000) =
    x -> x <= 0 ? 0.0 : max(0.0, x + crecimiento(x; r, K) - h)

"""
    con_esfuerzo(e; r = 0.5, K = 1000) -> Function

La regla si lo que se pesca es siempre la misma PARTE `e` de lo que hay.
"""
con_esfuerzo(e; r = 0.5, K = 1000) = x -> x + crecimiento(x; r, K) - e * x

"""
    equilibrios(h; r = 0.5, K = 1000) -> Tuple

Las dos poblaciones que no cambian con la cuota `h`: la que repele y la que
atrae. Si no las hay, una tupla vacía.
"""
function equilibrios(h; r = 0.5, K = 1000)
    d = 1 - 4h / (r * K)
    d < 0 && return ()
    return (K / 2 * (1 - sqrt(d)), K / 2 * (1 + sqrt(d)))
end

"""
    anos_hasta(regla, x0, condicion; limite = 100_000) -> Int

Cuántos años pasan hasta que la población cumple la condición (o -1).
"""
function anos_hasta(regla, x0, condicion; limite = 100_000)
    x = x0
    for n in 0:limite
        condicion(x) && return n
        x = regla(x)
    end
    return -1
end
