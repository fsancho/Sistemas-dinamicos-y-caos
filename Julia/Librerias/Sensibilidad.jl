#============================================================================

Sensibilidad.jl — cuánto se separan dos órbitas casi iguales

Lo que hace falta en el capítulo «Un decimal de menos» para medir cómo crece un
error pequeño: la separación paso a paso, el exponente de Lyapunov y el
horizonte, que es el número de pasos que se pueden predecir.

    include("Sensibilidad.jl")
    exponente(logistica(4), 0.3, 100_000)           # 0.693, el logaritmo de 2
    horizonte(logistica(4), 0.3, 1e-6)              # pasos hasta diferir en 0.1

============================================================================#

include("Logistica.jl")

"""
    doblar(x) -> Number

El doble de `x`, quitando la parte entera: la regla que separa siempre.
"""
doblar(x) = mod(2x, 1)

"""
    separacion(f, x, δ, n) -> Vector

La distancia, en cada uno de los `n` pasos, entre la órbita de `x` y la de `x + δ`.
"""
separacion(f, x, δ, n) = abs.(orbita(f, x, n) .- orbita(f, x + δ, n))

"""
    exponente(f, x0, n; pendiente = x -> derivada(f, x), antes = 100) -> Number

El exponente de Lyapunov de la órbita de `x0`: la media, en `n` pasos, del
logaritmo de lo que la regla separa a los puntos cercanos.
"""
function exponente(f, x0, n; pendiente = x -> derivada(f, x), antes = 100)
    x, suma = iterar(f, x0, antes), 0.0
    for _ in 1:n
        suma += log(abs(pendiente(x)))
        x = f(x)
    end
    return suma / n
end

"""
    horizonte(f, x, δ; tope = 0.1, limite = 10_000) -> Int

Cuántos pasos pasan hasta que la órbita de `x` y la de `x + δ` se diferencian en
más de `tope` (o -1, si no ocurre en `limite` pasos).
"""
function horizonte(f, x, δ; tope = 0.1, limite = 10_000)
    y = x + δ
    for n in 0:limite
        abs(x - y) > tope && return n
        x, y = f(x), f(y)
    end
    return -1
end
