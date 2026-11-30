# First-class function: can be passed directly into other functions as a value
f(x) = x^3 - x - 2.0  # Julia uses ^ for exponentiation

# Native recursion: no RECURSIVE keyword or separate result variable required
function bisection_recursive(func, a, b, tol)
    mid = (a + b) / 2.0
    if (b - a) / 2.0 <= tol
        return mid
    elseif func(a) * func(mid) <= 0.0
        return bisection_recursive(func, a, mid, tol)
    else
        return bisection_recursive(func, mid, b, tol)
    end
end

root = bisection_recursive(f, 1.0, 2.0, 1e-10)
println("Recursive Root (Julia): ", round(root, digits=10))