program matmul_benchmark
    use iso_fortran_env, only: real64  ! Standard 64-bit IEEE floating-point kind
    implicit none                      ! Disables legacy I-N implicit typing for reliability

    integer, parameter :: N = 500      ! Compile-time constant
    integer :: i, j, k
    real(real64), allocatable :: A(:,:), B(:,:), C(:,:)  ! 1-based, column-major arrays
    real(real64) :: b_kj, t_start, t_end, checksum

    ! Explicit heap allocation (early FORTRAN only allowed static fixed-size arrays)
    allocate(A(N, N), B(N, N), C(N, N))

    ! Deterministic initialization so FORTRAN and Julia produce identical checksums
    do j = 1, N
        do i = 1, N
            A(i, j) = real(mod(i + j, 10), real64) * 0.1_real64
            B(i, j) = real(mod(i * j, 10), real64) * 0.1_real64
        end do
    end do

    C = 0.0_real64  ! Whole-array assignment (Fortran 90+ array syntax)

    call cpu_time(t_start)

    ! Column-major loop order (j, k, i): innermost loop iterates over rows (i),
    ! matching contiguous memory layout in FORTRAN for CPU cache efficiency.
    do j = 1, N
        do k = 1, N
            b_kj = B(k, j)
            do i = 1, N
                C(i, j) = C(i, j) + A(i, k) * b_kj
            end do
        end do
    end do

    call cpu_time(t_end)

    checksum = sum(C)  ! Built-in array reduction intrinsic
    print '(A, I0, A, I0)', 'Matrix size: ', N, ' x ', N
    print '(A, F16.4)', 'Checksum sum(C): ', checksum
    print '(A, F10.6, A)', 'AOT Execution Time: ', (t_end - t_start), ' seconds'

    deallocate(A, B, C)  ! Manual deallocation (no garbage collector)
end program matmul_benchmark