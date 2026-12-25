#============================================================================

Edo.jl — seguir una ecuación diferencial, paso a paso

Para el capítulo «Un paso demasiado largo» y los que vienen detrás. Una
ecuación x' = f(x) es la función f: recibe el estado (un número o una tupla)
y devuelve su velocidad.

    include("Edo.jl")
    cafe(T) = -0.1 * (T - 20)
    seguir(cafe, 90.0, 30; h = 1, paso = paso_euler)[end]   # 23.0
    seguir(cafe, 90.0, 30; h = 1)[end]                      # 23.485

============================================================================#

include("Iterar.jl")

"""
    paso_euler(f, x, h)

Un paso de Euler: se avanza en línea recta con la velocidad que se lleva.
"""
paso_euler(f, x, h) = x .+ h .* f(x)

"""
    paso_rk4(f, x, h)

Un paso de Runge–Kutta de orden 4: la media de cuatro velocidades, tomadas al
principio, a la mitad (dos veces) y al final.
"""
function paso_rk4(f, x, h)
    v1 = f(x)
    v2 = f(x .+ h / 2 .* v1)
    v3 = f(x .+ h / 2 .* v2)
    v4 = f(x .+ h .* v3)
    return x .+ h / 6 .* (v1 .+ 2 .* v2 .+ 2 .* v3 .+ v4)
end

"""
    seguir(f, x0, T; h = 0.01, paso = paso_rk4) -> Vector

Los estados en los tiempos 0, h, 2h… hasta T.
"""
seguir(f, x0, T; h = 0.01, paso = paso_rk4) =
    orbita(x -> paso(f, x, h), x0, round(Int, T / h))

"""
    llegar(f, x0, T; h = 0.01, paso = paso_rk4)

El estado en el tiempo T, sin guardar el camino.
"""
llegar(f, x0, T; h = 0.01, paso = paso_rk4) =
    iterar(x -> paso(f, x, h), x0, round(Int, T / h))

"""
    subidas(xs, h, nivel) -> Vector

Los tiempos en que una cantidad, medida cada `h`, pasa por `nivel` subiendo.
"""
subidas(xs, h, nivel) =
    [h * (i - 1 + (nivel - xs[i]) / (xs[i + 1] - xs[i]))
     for i in 1:(length(xs) - 1) if xs[i] < nivel <= xs[i + 1]]
