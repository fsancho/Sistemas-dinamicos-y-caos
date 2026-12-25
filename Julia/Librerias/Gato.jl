#============================================================================

Gato.jl — remover sin perder nada

Para el capítulo «El gato que vuelve»: la regla del gato en el cuadrado y en
una cuadrícula, su periodo y el tiempo que se tarda en volver a un sitio.

    include("Gato.jl")
    periodo_gato(124)                                       # 15
    heatmap(remover(cara(100), 150); yflip = true)          # la cara, otra vez

============================================================================#

include("Iterar.jl")

"""
    gato((x, y)) -> Tuple

La regla del gato en el cuadrado de lado 1 con los bordes pegados.
"""
gato((x, y)) = (mod(x + y, 1), mod(x + 2y, 1))

"""
    remover(M, n = 1) -> Matrix

La cuadrícula `M`, después de `n` pasos de la regla del gato.
"""
function remover(M, n = 1)
    N = size(M, 1)
    for _ in 1:n
        nueva = similar(M)
        for x in 0:(N - 1), y in 0:(N - 1)
            nueva[mod(x + 2y, N) + 1, mod(x + y, N) + 1] = M[y + 1, x + 1]
        end
        M = nueva
    end
    return M
end

"""
    periodo_gato(N) -> Int

Cuántos pasos tarda en volver una cuadrícula de N × N.
"""
function periodo_gato(N)
    A = mod.([1 1; 1 2], N)
    potencia, n = A, 1
    while potencia != mod.([1 0; 0 1], N)
        potencia = mod.(potencia * A, N)
        n += 1
    end
    return n
end

"""
    cara(N) -> Matrix

Una cara de gato muy sencilla, en N × N cuadros.
"""
function cara(N)
    M = zeros(N, N)
    for i in 1:N, j in 1:N
        x, y = (j - 0.5) / N, (i - 0.5) / N
        (x - 0.5)^2 + (y - 0.56)^2 < 0.32^2 && (M[i, j] = 1)
        any(c -> abs(x - c) < 0.13 * (y - 0.08) / 0.3 && 0.08 < y < 0.38, (0.27, 0.73)) && (M[i, j] = 1)
        any(c -> (x - c)^2 + (y - 0.5)^2 < 0.06^2, (0.37, 0.63)) && (M[i, j] = 0)
        abs(x - 0.5) < 0.12 && abs(y - 0.72) < 0.015 && (M[i, j] = 0)
    end
    return M
end

"""
    regreso(f, x, dentro; hasta = 1_000_000) -> Int

Cuántos pasos tarda la órbita de `x` en estar otra vez en la zona `dentro`
(una función que dice sí o no); 0 si no vuelve en los pasos que se miran.
"""
function regreso(f, x, dentro; hasta = 1_000_000)
    for n in 1:hasta
        x = f(x)
        dentro(x) && return n
    end
    return 0
end
