#============================================================================

Rotacion.jl — dar vueltas a un círculo, siempre con el mismo giro

Para el capítulo «Dar vueltas sin repetir»: la rotación, la primera cifra de
un número y lo bien repartidos que quedan los puntos.

    include("Rotacion.jl")
    primera_cifra(big(2)^46)                                # 7
    reparto_de_cifras([big(2)^n for n in 1:1000])           # 0.301, 0.176…

============================================================================#

include("Iterar.jl")

"""
    rotar(α) -> Function

La regla que gira `α` vueltas: x ↦ x + α, y se quita la parte entera.
"""
rotar(α) = x -> mod(x + α, 1)

"""
    primera_cifra(n) -> Int

La primera cifra de un entero positivo.
"""
function primera_cifra(n)
    while n >= 10
        n = n ÷ 10
    end
    return Int(n)
end

"""
    reparto_de_cifras(numeros) -> Vector

Qué parte de los números empieza por 1, por 2… y por 9.
"""
function reparto_de_cifras(numeros)
    veces = zeros(Int, 9)
    for n in numeros
        veces[primera_cifra(n)] += 1
    end
    return veces ./ length(numeros)
end

"""
    sector(d) -> Float64

Lo que ocupa en el círculo la primera cifra `d`: log₁₀(1 + 1/d).
"""
sector(d) = log10(1 + 1 / d)

"""
    huecos(α, n) -> Vector

Las longitudes, distintas, de los huecos que dejan los `n` primeros puntos de
una rotación.
"""
function huecos(α, n)
    puntos = sort([mod(k * α, 1) for k in 0:(n - 1)])
    largos = diff([puntos; puntos[1] + 1])
    return unique(x -> round(x; digits = 9), sort(largos))
end
