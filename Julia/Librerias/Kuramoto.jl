#============================================================================

Kuramoto.jl — relojes que se escuchan

Para el capítulo «Relojes que se ponen de acuerdo»: dos relojes con ritmos
distintos y muchos relojes con el modelo de Kuramoto.

    include("Kuramoto.jl")
    deriva(1.0, 0.5)                                        # 0.866
    acuerdo_final(ritmos_repartidos(500), 2.0)              # 0.707, casi

============================================================================#

include("Edo.jl")

"""
    diferencia(Δ, K) -> Function

La ecuación de la diferencia de fase entre dos relojes: φ' = Δ − K sen φ.
"""
diferencia(Δ, K) = φ -> Δ - K * sin(φ)

"""
    deriva(Δ, K; T = 2000) -> Float64

La diferencia de ritmo que queda, de media, entre dos relojes que se escuchan.
"""
function deriva(Δ, K; T = 2000)
    φ = llegar(diferencia(Δ, K), 0.0, 200; h = 0.02)
    return (llegar(diferencia(Δ, K), φ, T; h = 0.02) - φ) / T
end

"""
    ritmos_repartidos(N; ancho = 0.5) -> Vector

N ritmos propios repartidos como una curva de Lorentz de ese ancho, sin azar.
"""
ritmos_repartidos(N; ancho = 0.5) =
    [ancho * tan(π * ((i - 0.5) / N - 0.5)) for i in 1:N]

"""
    acuerdo(θ) -> Float64

Cuánto van juntas las fases: 1 si son iguales, casi 0 si están repartidas.
"""
acuerdo(θ) = abs(sum(cis, θ)) / length(θ)

"""
    kuramoto(ω, K) -> Function

El modelo de Kuramoto: cada reloj tira hacia la media de todos.
"""
function kuramoto(ω, K)
    return function (θ)
        z = sum(cis, θ) / length(θ)
        return ω .+ K .* imag.(z .* cis.(-θ))
    end
end

"""
    en_corro(ω, K) -> Function

Lo mismo, pero cada reloj solo escucha a sus dos vecinos.
"""
en_corro(ω, K) = θ -> ω .+ K / 2 .* (sin.(circshift(θ, 1) .- θ) .+
                                     sin.(circshift(θ, -1) .- θ))

"""
    acuerdo_final(ω, K; antes = 100, T = 50, h = 0.05, modelo = kuramoto) -> Float64

El acuerdo medio, después de esperar un tiempo `antes`. Las fases empiezan
repartidas con el ángulo áureo, para no usar azar.
"""
function acuerdo_final(ω, K; antes = 100, T = 50, h = 0.05, modelo = kuramoto)
    θ = [2π * mod(i * (sqrt(5) - 1) / 2, 1) for i in 1:length(ω)]
    θ = llegar(modelo(ω, K), θ, antes; h)
    pasos = round(Int, T / h)
    suma = 0.0
    for _ in 1:pasos
        θ = paso_rk4(modelo(ω, K), θ, h)
        suma += acuerdo(θ)
    end
    return suma / pasos
end
