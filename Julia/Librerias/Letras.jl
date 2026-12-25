#============================================================================

Letras.jl — una órbita, escrita con dos letras

Para el capítulo «Escribirlo con dos letras»: I si el punto está en la mitad
izquierda y D si está en la derecha. La regla de la tienda, su traducción a la
logística con r = 4, y el camino de vuelta: de las letras al punto.

    include("Letras.jl")
    palabra(logistica(4), 0.3, 10)          # "IDIDIIDDII" o la que sea
    comienzo("DIDDI")                       # dónde empezar para que salga esa

============================================================================#

include("Logistica.jl")

"""
    tienda(x) -> Number

La regla de la tienda: sube con pendiente 2 hasta la mitad y baja igual.
"""
tienda(x) = x <= 1 / 2 ? 2x : 2 - 2x

"""
    a_logistica(x) -> Number

El cambio de variable que convierte la tienda en la logística con r = 4.
"""
a_logistica(x) = sin(π * x / 2)^2

"""
    a_tienda(y) -> Number

El cambio de variable contrario: de la logística con r = 4 a la tienda.
"""
a_tienda(y) = 2 / π * asin(sqrt(y))

"""
    palabra(f, x, n; corte = 1/2) -> String

Las `n` primeras letras de la órbita de `x`: I a la izquierda del corte, D a la
derecha.
"""
palabra(f, x, n; corte = 1 / 2) =
    join(y <= corte ? 'I' : 'D' for y in orbita(f, x, n - 1))

"""
    intervalo(letras) -> Tuple

Los comienzos de la tienda cuya órbita empieza con esas letras: un intervalo,
la mitad de ancho por cada letra. Se calcula de la última letra a la primera.
"""
function intervalo(letras)
    a, b = 0.0, 1.0
    for letra in reverse(letras)
        a, b = letra == 'I' ? (a / 2, b / 2) : (1 - b / 2, 1 - a / 2)
    end
    return a, b
end

"""
    comienzo(letras) -> Float64

Un comienzo de la logística con r = 4 cuya órbita empieza con esas letras.
"""
comienzo(letras) = a_logistica(sum(intervalo(letras)) / 2)

"""
    palabras_vistas(f, n; x0 = 0.37, pasos = 200_000) -> Dict

Las palabras de `n` letras que aparecen en una órbita larga, y cuántas veces.
"""
function palabras_vistas(f, n; x0 = 0.37, pasos = 200_000)
    letras = palabra(f, iterar(f, x0, 1000), pasos)
    vistas = Dict{SubString{String}, Int}()
    for k in 1:pasos-n+1
        p = SubString(letras, k, k + n - 1)
        vistas[p] = get(vistas, p, 0) + 1
    end
    return vistas
end
