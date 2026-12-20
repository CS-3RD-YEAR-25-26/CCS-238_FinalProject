# Specialized methods selected based on the runtime types of ALL arguments
compute_distance(x::Int64, y::Int64) = sqrt(Float64(x^2 + y^2))
compute_distance(x::Float64, y::Float64) = sqrt(x^2 + y^2)
compute_distance(z1::ComplexF64, z2::ComplexF64) = abs(z1 - z2)

# Abstract-type fallback: handles mixed numeric pairs (e.g., Int64 and Float64)
# automatically without writing separate boilerplate overloads
compute_distance(x::Real, y::Real) = sqrt(float(x)^2 + float(y)^2)

println("Int distance (3, 4):           ", round(compute_distance(3, 4), digits=4))
println("Float64 distance (3.5, 4.5):   ", round(compute_distance(3.5, 4.5), digits=4))
println("Complex distance (1+2i, 4+6i): ", round(compute_distance(1.0 + 2.0im, 4.0 + 6.0im), digits=4))
println("Mixed (Int, Float64) (3, 4.5): ", round(compute_distance(3, 4.5), digits=4))