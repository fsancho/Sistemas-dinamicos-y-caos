#============================================================================

Densidad.jl — cuánto tiempo pasa una órbita en cada sitio

Para el capítulo «Dónde pasa el tiempo»: la fracción de tiempo en un trozo, la
media de una cantidad a lo largo de una órbita y el reparto que no cambia al
aplicar la regla, calculado con una matriz.

    include("Densidad.jl")
    fraccion(logistica(4), 0.3, 100_000, 0, 0.1)            # 0.2, más o menos
    arcoseno(0.5)                                           # 0.637

============================================================================#

include("Logistica.jl")

"""
    fraccion(f, x0, n, a, b) -> Float64

Qué parte de los `n` primeros pasos pasa la órbita de `x0` entre `a` y `b`.
"""
function fraccion(f, x0, n, a, b)
    x, dentro = x0, 0
    for _ in 1:n
        dentro += a <= x <= b
        x = f(x)
    end
    return dentro / n
end

"""
    media_temporal(g, f, x0, n) -> Number

La media de `g` en los `n` primeros pasos de la órbita de `x0`.
"""
function media_temporal(g, f, x0, n)
    x, suma = x0, 0.0
    for _ in 1:n
        suma += g(x)
        x = f(x)
    end
    return suma / n
end

"""
    arcoseno(x) -> Number

La densidad del reparto que no cambia con la logística y r = 4.
"""
arcoseno(x) = 1 / (π * sqrt(x * (1 - x)))

"""
    parte_en(a, b) -> Number

La parte del tiempo que, según ese reparto, se pasa entre `a` y `b`.
"""
parte_en(a, b) = 2 / π * (asin(sqrt(b)) - asin(sqrt(a)))

"""
    transiciones(f, cajas; puntos = 200) -> Matrix

Se parte [0, 1] en cajas iguales. En la fila i y la columna j, qué parte de la
caja i va a parar a la j en un paso (el método de Ulam).
"""
function transiciones(f, cajas; puntos = 200)
    P = zeros(cajas, cajas)
    for i in 1:cajas, k in 1:puntos
        y = f((i - 1 + (k - 0.5) / puntos) / cajas)
        P[i, clamp(ceil(Int, y * cajas), 1, cajas)] += 1 / puntos
    end
    return P
end

"""
    reparto_invariante(f, cajas; pasos = 500) -> Vector

La densidad que no cambia, en cada caja: se empieza con todo repartido por
igual y se aplican las transiciones hasta que se para (con la media de los
últimos pasos, por si oscila).
"""
function reparto_invariante(f, cajas; pasos = 500)
    P = transiciones(f, cajas)
    reparto = fill(1 / cajas, 1, cajas)
    suma = zeros(1, cajas)
    for k in 1:pasos
        reparto = reparto * P
        k > pasos ÷ 2 && (suma += reparto)
    end
    return vec(suma) / sum(suma) * cajas
end
