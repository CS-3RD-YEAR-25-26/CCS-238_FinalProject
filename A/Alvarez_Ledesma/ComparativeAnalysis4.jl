module ComparativeAnalysis4

function safe_divide(x::T, y::T) where T <: Number
    y == 0 && throw(DomainError(y, "Denominator cannot be zero"))
    return x / y
end

println(safe_divide(10, 2))

try
    println(safe_divide(10, 0))
catch e
    println("Error: ", e)
end

end # module