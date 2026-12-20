function matmul_colmajor!(C, A, B)
    # No type annotations required: Julia's JIT specializes native machine code
    # for the exact concrete array types (Matrix{Float64}) passed at runtime.
    N = size(A, 1)
    fill!(C, 0.0)

    # @inbounds disables runtime array bounds checking (FORTRAN omits bounds checks
    # by default unless compiled with -fcheck=bounds).
    @inbounds for j in 1:N
        for k in 1:N
            b_kj = B[k, j]
            # Innermost loop iterates over row index i to match column-major memory
            for i in 1:N
                C[i, j] += A[i, k] * b_kj
            end
        end
    end
    return C
end

function main()
    N = 500
    # Dynamic allocation managed by Julia's garbage collector
    A = Matrix{Float64}(undef, N, N)
    B = Matrix{Float64}(undef, N, N)
    C = zeros(Float64, N, N)

    for j in 1:N, i in 1:N
        A[i, j] = mod(i + j, 10) * 0.1
        B[i, j] = mod(i * j, 10) * 0.1
    end

    # First call triggers LLVM JIT compilation (TTFX overhead) + execution
    t_first = @elapsed matmul_colmajor!(C, A, B)

    # Second call reuses the already-compiled native machine code (steady-state)
    t_second = @elapsed matmul_colmajor!(C, A, B)

    println("Matrix size: $(N) x $(N)")
    println("Checksum sum(C): ", round(sum(C), digits=4))
    println("Call 1 (JIT Compile + Run): ", round(t_first, digits=6), " seconds")
    println("Call 2 (Steady-State Run):  ", round(t_second, digits=6), " seconds")
end

main()