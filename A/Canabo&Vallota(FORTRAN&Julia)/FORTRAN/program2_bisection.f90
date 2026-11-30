program bisection_demo
    use iso_fortran_env, only: real64
    implicit none

    real(real64) :: root_iter, root_rec
    real(real64), parameter :: a_init = 1.0_real64, b_init = 2.0_real64
    real(real64), parameter :: tol = 1.0e-10_real64

    root_iter = bisection_iterative(a_init, b_init, tol)
    root_rec  = bisection_recursive(a_init, b_init, tol)

    print '(A, F14.10)', 'Iterative Root (F77 workaround): ', root_iter
    print '(A, F14.10)', 'Recursive Root (F90+ RECURSIVE): ', root_rec

contains

    pure real(real64) function f(x)
        real(real64), intent(in) :: x
        f = x**3 - x - 2.0_real64  ! FORTRAN uses ** for exponentiation
    end function f

    ! Historical workaround: Early FORTRAN (I-77) allocated local variables statically,
    ! making self-calls illegal. Programmers rewrote recursive math iteratively.
    real(real64) function bisection_iterative(a_in, b_in, eps)
        real(real64), intent(in) :: a_in, b_in, eps
        real(real64) :: a, b, mid

        a = a_in
        b = b_in
        do while ((b - a) / 2.0_real64 > eps)
            mid = (a + b) / 2.0_real64
            if (f(a) * f(mid) <= 0.0_real64) then
                b = mid
            else
                a = mid
            end if
        end do
        bisection_iterative = (a + b) / 2.0_real64
    end function bisection_iterative

    ! Modern Fortran (90+) requires both the explicit RECURSIVE prefix (to allocate
    ! stack frames) and a separate RESULT(var) clause to avoid ambiguity.
    recursive function bisection_recursive(a, b, eps) result(root)
        real(real64), intent(in) :: a, b, eps
        real(real64) :: mid, root

        mid = (a + b) / 2.0_real64
        if ((b - a) / 2.0_real64 <= eps) then
            root = mid
        else if (f(a) * f(mid) <= 0.0_real64) then
            root = bisection_recursive(a, mid, eps)
        else
            root = bisection_recursive(mid, b, eps)
        end if
    end function bisection_recursive

end program bisection_demo