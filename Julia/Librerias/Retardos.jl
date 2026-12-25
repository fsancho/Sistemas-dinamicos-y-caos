#============================================================================

Retardos.jl — buscar una regla en una lista de números

Para el capítulo «¿Azar o regla?»: las ventanas de valores seguidos, la
predicción con el pasado más parecido y la comparación con series barajadas.

    include("Retardos.jl")
    serie = orbita(logistica(4), 0.3, 2000)
    error_de_prediccion(serie)                              # casi 0
    error_de_prediccion(shuffle(serie))                     # alrededor de 1.4

============================================================================#

include("Logistica.jl")
using Random

"""
    ventanas(xs, m; salto = 1) -> Vector

Para cada instante, la tupla con el valor y los `m - 1` anteriores, tomados de
`salto` en `salto`. La primera empieza en el instante (m − 1)·salto + 1.
"""
ventanas(xs, m; salto = 1) =
    [ntuple(j -> xs[i - (j - 1) * salto], m)
     for i in ((m - 1) * salto + 1):length(xs)]

"""
    correlacion(xs, k) -> Float64

La correlación entre cada valor y el de `k` pasos después.
"""
function correlacion(xs, k)
    m = sum(xs) / length(xs)
    varianza = sum(abs2, xs .- m) / length(xs)
    n = length(xs) - k
    return sum((xs[i] - m) * (xs[i + k] - m) for i in 1:n) / n / varianza
end

"""
    error_de_prediccion(xs; m = 1, pasos = 1) -> Float64

Se aprende de la primera mitad y se predice la segunda: para cada ventana se
busca la más parecida del pasado y se dice que pasará lo que pasó entonces.
Devuelve el error típico dividido por la desviación de la serie: 0 es acertar
siempre, 1 es lo que se consigue diciendo siempre la media.
"""
function error_de_prediccion(xs; m = 1, pasos = 1)
    v = ventanas(xs, m)
    mitad = length(v) ÷ 2
    suma, veces = 0.0, 0
    for i in (mitad + 1):(length(v) - pasos)
        mejor, cerca = Inf, 0
        for j in 1:(mitad - pasos)
            d = sum(abs2, v[i] .- v[j])
            d < mejor && ((mejor, cerca) = (d, j))
        end
        suma += (v[i + pasos][1] - v[cerca + pasos][1])^2
        veces += 1
    end
    media = sum(xs) / length(xs)
    return sqrt(suma / veces) / sqrt(sum(abs2, xs .- media) / length(xs))
end

"""
    barajadas(xs, cuantas; m = 1) -> Vector

El error de predicción de la serie barajada, `cuantas` veces: lo que se
conseguiría si el orden no dijera nada.
"""
barajadas(xs, cuantas; m = 1) =
    [error_de_prediccion(shuffle(xs); m) for _ in 1:cuantas]
