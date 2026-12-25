#============================================================================

Periodos.jl — qué ciclos tiene una regla

Para el capítulo «Si hay un ciclo de tres»: reglas hechas de trozos rectos a
partir de un ciclo, qué tramo tapa a cuál, los ciclos de cada longitud y el
orden de Sharkovski.

    include("Periodos.jl")
    f = a_trozos([2, 3, 1])                 # 1 → 2 → 3 → 1, y recta entre medias
    ciclos(f, 5, 1, 3)                      # sus ciclos de longitud 5
    obliga(3, 5)                            # true

============================================================================#

include("Iterar.jl")

"""
    a_trozos(v) -> Function

La regla que lleva 1 a `v[1]`, 2 a `v[2]`… y va en línea recta entre medias.
"""
function a_trozos(v)
    n = length(v)
    return function (x)
        k = clamp(floor(Int, x), 1, n - 1)
        return v[k] + (x - k) * (v[k+1] - v[k])
    end
end

"""
    tapa(v) -> Matrix

Qué tramos tapa cada tramo un paso después: un 1 en (i, j) si la regla de
`a_trozos(v)` lleva el tramo de i a i + 1 encima de todo el de j a j + 1.
"""
tapa(v) = [min(v[i], v[i+1]) <= j < max(v[i], v[i+1]) ? 1 : 0
           for i in 1:length(v)-1, j in 1:length(v)-1]

"""
    vuelven(f, m, a, b; trozos = 60_000) -> Vector

Los puntos entre `a` y `b` a los que se vuelve tras `m` pasos (también los de
los ciclos más cortos que caben en `m`). Los busca donde cambia de signo lo que
se ha movido un punto.
"""
function vuelven(f, m, a, b; trozos = 60_000)
    movido(x) = iterar(f, x, m) - x
    puntos = Float64[]
    malla = range(a - 1e-7, b + 1.3e-7; length = trozos)
    signos = [sign(movido(clamp(x, a, b))) for x in malla]
    for k in 1:trozos-1
        signos[k] * signos[k+1] < 0 || continue
        u, v = clamp(malla[k], a, b), clamp(malla[k+1], a, b)
        for _ in 1:50
            c = (u + v) / 2
            sign(movido(c)) == signos[k] ? (u = c) : (v = c)
        end
        push!(puntos, u)
    end
    return puntos
end

"""
    ciclos(f, m, a, b; trozos = 60_000) -> Vector

Los ciclos de longitud `m` justa que tiene la regla entre `a` y `b`, cada uno
como la lista de sus puntos.
"""
function ciclos(f, m, a, b; trozos = 60_000)
    hallados = Vector{Float64}[]
    for x in vuelven(f, m, a, b; trozos)
        c = orbita(f, x, m - 1)
        any(k -> abs(c[k] - x) < 1e-6, 2:m) && continue          # es más corto
        any(d -> any(y -> abs(y - x) < 1e-6, d), hallados) && continue
        push!(hallados, c)
    end
    return hallados
end

"""
    obliga(p, q) -> Bool

¿Va `p` antes que `q` en el orden de Sharkovski (o es el mismo)? Entonces una
regla continua con un ciclo de longitud `p` tiene también uno de longitud `q`.
"""
function obliga(p, q)
    doses(n) = trailing_zeros(n)
    impar(n) = n >> doses(n)
    p == q && return true
    if impar(p) == 1                        # las potencias de dos, al final y al revés
        return impar(q) == 1 && p > q
    end
    impar(q) == 1 && return true
    return (doses(p), impar(p)) < (doses(q), impar(q))
end
