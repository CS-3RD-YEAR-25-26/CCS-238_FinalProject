module GoldenSection

# --- Configuration ---
const r = (sqrt(5) - 1) / 2
const tol = 0.0001
const maxIter = 100
const interval = [0.0, 5.0]

# --- Objective Function ---
F(x) = (x - 2) * (x - 2)

# --- Golden Section Search Algorithm ---
function GoldenSearch(bounds)

    a = bounds[1]
    b = bounds[2]

    for i in 1:maxIter

        if (b - a) < tol
            return (a + b) / 2
        end

        w = b - a
        c = b - r * w
        d = a + r * w

        fc = F(c)
        fd = F(d)

        if fc < fd
            b = d
        else
            a = c
        end

    end

    return (a + b) / 2

end

# --- Compute & Output ---
res = GoldenSearch(interval)

println("GOLDEN SECTION SEARCH METHOD")
println("-----------------------------")
println("Initial Interval:    ", interval)
println("Golden Ratio:        ", r)
println("Tolerance:           ", tol)
println("Max Iterations:      ", maxIter)
println("-----------------------------")
println("Approximate Minimum: ", res)
println("Minimum F:           ", F(res))

end # module