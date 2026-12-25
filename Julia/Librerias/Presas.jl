#============================================================================

Presas.jl — dos poblaciones: una se come a la otra

Para el capítulo «Zorros y conejos»: las ecuaciones de Lotka y Volterra, lo
que conservan y cómo se comporta un equilibrio de dos variables.

    include("Presas.jl")
    vidas = seguir(presas(), (60.0, 20.0), 40)
    equilibrio_presas()                                     # (100.0, 20.0)

============================================================================#

include("Edo.jl")

"""
    presas(; a = 1, b = 0.05, c = 0.5, d = 0.005, caza = 0, sitio = Inf) -> Function

Las ecuaciones de Lotka y Volterra: los conejos crecen al ritmo `a` y caen al
encontrarse con zorros (`b`); los zorros mueren al ritmo `c` y crecen al
encontrarse con conejos (`d`). `caza` se lleva la misma parte de los dos, y
`sitio` es el número de conejos que caben.
"""
function presas(; a = 1, b = 0.05, c = 0.5, d = 0.005, caza = 0, sitio = Inf)
    return ((x, y),) -> (x * (a * (1 - x / sitio) - caza - b * y),
                         y * (-c - caza + d * x))
end

"""
    equilibrio_presas(; a, b, c, d, caza) -> Tuple

El equilibrio en el que hay de los dos (con sitio de sobra).
"""
equilibrio_presas(; a = 1, b = 0.05, c = 0.5, d = 0.005, caza = 0) =
    ((c + caza) / d, (a - caza) / b)

"""
    conservada((x, y); a, b, c, d) -> Float64

La cantidad que no cambia en toda la vuelta.
"""
conservada((x, y); a = 1, b = 0.05, c = 0.5, d = 0.005) =
    d * x - c * log(x) + b * y - a * log(y)

"""
    jacobiana(f, (x, y); h = 1e-5) -> Matrix

Las cuatro derivadas de una regla o un campo de dos variables.
"""
function jacobiana(f, (x, y); h = 1e-5)
    dx = (f((x + h, y)) .- f((x - h, y))) ./ 2h
    dy = (f((x, y + h)) .- f((x, y - h))) ./ 2h
    return [dx[1] dy[1]; dx[2] dy[2]]
end

"""
    tipo_equilibrio(A) -> String

Qué hace un equilibrio cuya matriz de derivadas es `A`, según su traza y su
determinante.
"""
function tipo_equilibrio(A)
    traza, det = A[1, 1] + A[2, 2], A[1, 1] * A[2, 2] - A[1, 2] * A[2, 1]
    det < 0 && return "silla"
    abs(traza) < 1e-6 && return "centro"
    forma = traza^2 < 4det ? "foco" : "nodo"
    return forma * (traza < 0 ? " que atrae" : " que repele")
end
