module NewtonRaphson

# --- Configuration ---
const tol = 0.000001
const maxIter = 100
const x0 = 1.5

# --- Objective Function ---
F(x) = x^3 - x - 2

# --- Derivative Function ---
DF(x) = 3 * x^2 - 1

# --- Newton-Raphson Algorithm ---
function NewtonSearch(initial)

    x = initial

    for i in 1:maxIter

        fx = F(x)
        dfx = DF(x)

        # Check for zero derivative
        if dfx == 0
            return x
        end

        # Newton-Raphson Formula
        xNext = x - fx / dfx

        # Check convergence
        if abs(xNext - x) < tol
            return xNext
        end

        x = xNext

    end

    return x

end

# --- Compute & Output ---
result = NewtonSearch(x0)

println("NEWTON-RAPHSON METHOD")
println("-----------------------------")
println("Initial Guess:    ", x0)
println("Tolerance:        ", tol)
println("Max Iterations:   ", maxIter)
println("-----------------------------")
println("Approximate Root: ", result)
println("Function Value:   ", F(result))

end # module