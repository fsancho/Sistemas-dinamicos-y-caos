#============================================================================

Henon.jl — estirar y doblar

Para el capítulo «Estirar y doblar»: el hojaldre, la aplicación de Hénon, sus
exponentes y el recuento de cajas.

    include("Henon.jl")
    nube = orbita(henon(), (0.1, 0.1), 100_000)
    exponentes_plano(henon(), (0.1, 0.1))                   # (0.42, -1.62)

============================================================================#

include("Iterar.jl")

"""
    henon(; a = 1.4, b = 0.3) -> Function

La aplicación de Hénon: dobla, encoge y gira.
"""
henon(; a = 1.4, b = 0.3) = ((x, y),) -> (1 - a * x^2 + y, b * x)

"""
    hojaldre(; grosor = 1/2) -> Function

Estira la masa al doble de largo, la corta por la mitad y pone una mitad
encima de otra. Cada mitad queda con el `grosor` que se diga: con 1/2 no se
pierde nada; con menos, queda aire entre las capas.
"""
hojaldre(; grosor = 1 / 2) =
    ((x, y),) -> x < 1 / 2 ? (2x, grosor * y) :
                             (2x - 1, grosor * y + 1 - grosor)

"""
    exponentes_plano(f, p; n = 100_000, antes = 1000, h = 1e-7) -> Tuple

Los dos exponentes de Lyapunov de una regla del plano: cuánto crece un
segmento pequeño y, con el área de un paralelogramo pequeño, el otro.
"""
function exponentes_plano(f, p; n = 100_000, antes = 1000, h = 1e-7)
    p = iterar(f, p, antes)
    u = (1.0, 0.0)
    largo, area = 0.0, 0.0
    for _ in 1:n
        dx = (f(p .+ (h, 0)) .- f(p .- (h, 0))) ./ 2h
        dy = (f(p .+ (0, h)) .- f(p .- (0, h))) ./ 2h
        w = u[1] .* dx .+ u[2] .* dy
        largo += log(hypot(w...))
        area += log(abs(dx[1] * dy[2] - dx[2] * dy[1]))
        u = w ./ hypot(w...)
        p = f(p)
    end
    return (largo / n, (area - largo) / n)
end

"""
    cajas(puntos, ε) -> Int

Cuántos cuadrados de lado `ε` hacen falta para cubrir los puntos.
"""
cajas(puntos, ε) = length(Set(floor.(Int, p ./ ε) for p in puntos))

"""
    dimension_cajas(puntos, lados) -> Float64

La pendiente de ln(número de cajas) frente a ln(1/ε).
"""
function dimension_cajas(puntos, lados)
    x = [-log(ε) for ε in lados]
    y = [log(cajas(puntos, ε)) for ε in lados]
    mx, my = sum(x) / length(x), sum(y) / length(y)
    return sum((x .- mx) .* (y .- my)) / sum((x .- mx) .^ 2)
end
