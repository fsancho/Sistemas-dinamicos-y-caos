#============================================================================

Logistica.jl — la aplicación logística y sus parientes

La regla más famosa de los sistemas dinámicos, x → r·x·(1 − x), y lo que hace
falta para estudiar cómo cambia al mover r: el diagrama de bifurcación, el
multiplicador de un ciclo y los parámetros en que se dobla el periodo.

    include("Logistica.jl")
    ciclo(logistica(3.5), 0.3)              # cuatro números
    diagrama(logistica, 2.8, 4)             # la figura

============================================================================#

include("Iterar.jl")

"""
    logistica(r) -> Function

La regla x → r·x·(1 − x): una población entre 0 y 1 (la parte del sitio que
ocupa) que se multiplica por `r` cuando hay mucho sitio.
"""
logistica(r) = x -> r * x * (1 - x)

"""
    finales(familia, r; x0 = 0.37, antes = 1000, puntos = 200) -> Vector

Los valores en los que acaba la órbita con el parámetro `r`: la deja correr
`antes` pasos y guarda los siguientes.
"""
finales(familia, r; x0 = 0.37, antes = 1000, puntos = 200) =
    orbita(familia(r), iterar(familia(r), x0, antes), puntos)

"""
    diagrama(familia, desde, hasta; columnas = 900, puntos = 150) -> Plot

El diagrama de bifurcación: encima de cada parámetro, los valores en los que
acaba la órbita.
"""
function diagrama(familia, desde, hasta; columnas = 900, puntos = 150, opciones...)
    xs, ys = Float64[], Float64[]
    for r in range(desde, hasta; length = columnas)
        valores = finales(familia, r; puntos)
        append!(xs, fill(r, length(valores)))
        append!(ys, valores)
    end
    return histogram2d(xs, ys; bins = (columnas ÷ 2, 300), color = cgrad([:white, :navy]),
                       clims = (0, 12), colorbar = false, xlabel = "r",
                       ylabel = "valores al final", opciones...)
end

"""
    multiplicador(f, puntos) -> Number

El multiplicador de un ciclo: el producto de las pendientes de `f` en sus
puntos. Hace el papel que hacía la pendiente en un punto fijo.
"""
multiplicador(f, puntos) = prod(x -> derivada(f, x), puntos)

"""
    superestables(familia, cima, s0, s1, cuantos) -> Vector

Los parámetros en los que la cima de la curva está en un ciclo de longitud 1, 2,
4, 8… `s0` y `s1` son los dos primeros. Cada uno se busca a partir del anterior,
a pasos cortos, y se afina partiendo por la mitad.
"""
function superestables(familia, cima, s0, s1, cuantos)
    s = [s0, s1]
    razon = 4.7
    for n in 2:cuantos-1
        vuelve(r) = iterar(familia(r), cima, 2^n) - cima
        paso = (s[end] - s[end-1]) / razon / 40
        a = s[end] + 10paso                  # (en s[end] también vuelve)
        while vuelve(a) * vuelve(a + paso) > 0
            a += paso
        end
        b = a + paso
        for _ in 1:60
            m = (a + b) / 2
            vuelve(a) * vuelve(m) > 0 ? (a = m) : (b = m)
        end
        push!(s, a)
        razon = (s[end-1] - s[end-2]) / (s[end] - s[end-1])
    end
    return s
end
