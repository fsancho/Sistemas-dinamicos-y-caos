#============================================================================

Iterar.jl — repetir una regla y mirar qué pasa

Un sistema dinámico es una regla que dice cuál es el estado siguiente. Aquí la
regla es siempre un ARGUMENTO, una función de Julia, y estas funciones la
repiten, dibujan lo que sale y lo miden.

    include("Iterar.jl")
    orbita(cos, 1.0, 5)                     # 1, cos 1, cos cos 1…
    telarana(cos, 1.0, 30; desde = 0, hasta = 1.2)      # la figura en escalera
    ciclo(x -> 3.2x * (1 - x), 0.3)         # en qué números acaba dando vueltas

============================================================================#

using Plots

"""
    orbita(f, x0, n) -> Vector

La órbita de `x0`: él mismo y los `n` estados siguientes, al repetir `f`.
"""
function orbita(f, x0, n)
    x = x0
    estados = [x]
    for _ in 1:n
        x = f(x)
        push!(estados, x)
    end
    return estados
end

"""
    iterar(f, x, n)

El estado al que se llega desde `x` al repetir `n` veces la regla `f`.
"""
function iterar(f, x, n)
    for _ in 1:n
        x = f(x)
    end
    return x
end

"""
    derivada(f, x; h = 1e-6) -> Number

La derivada de `f` en `x`, medida con dos puntos muy cercanos.
"""
derivada(f, x; h = 1e-6) = (f(x + h) - f(x - h)) / 2h

"""
    ciclo(f, x0; antes = 10_000, hasta = 64, tol = 1e-6) -> Vector

El ciclo en el que acaba la órbita de `x0`: la deja correr `antes` pasos y mira
cuándo vuelve al mismo sitio. Si en `hasta` pasos no ha vuelto, da una lista
vacía.
"""
function ciclo(f, x0; antes = 10_000, hasta = 64, tol = 1e-6)
    x = iterar(f, x0, antes)
    vuelta = orbita(f, x, hasta)
    for p in 1:hasta
        abs(vuelta[p+1] - x) < tol && return vuelta[1:p]
    end
    return empty(vuelta)
end

"""
    telarana(f, x0, n; desde = 0, hasta = 1) -> Plot

La órbita de `x0` dibujada en escalera entre la curva `y = f(x)` y la diagonal:
en vertical hasta la curva (aplicar la regla), en horizontal hasta la diagonal
(el resultado pasa a ser el dato).
"""
function telarana(f, x0, n; desde = 0, hasta = 1)
    figura = plot(f, desde, hasta; label = "la regla", linewidth = 2,
                  xlims = (desde, hasta), aspect_ratio = :equal,
                  xlabel = "ahora", ylabel = "después", legend = :topleft)
    plot!(figura, identity, desde, hasta; label = "quedarse igual", color = :gray)
    xs, ys = [x0], [float(desde)]
    for x in orbita(f, x0, n - 1)
        append!(xs, (x, f(x)))
        append!(ys, (f(x), f(x)))
    end
    return plot!(figura, xs, ys; label = "la órbita", color = :firebrick)
end
