module distance_ops
    use iso_fortran_env, only: real64
    implicit none

    ! Static polymorphism: FORTRAN requires an explicit INTERFACE block mapping
    ! one generic name to separate, manually written type-specific procedures.
    interface compute_distance
        module procedure dist_int, dist_real, dist_complex
    end interface

contains

    ! INTENT(IN) prevents accidental mutation; INTENT(OUT) specifies return slot
    subroutine dist_int(x, y, res)
        integer, intent(in) :: x, y
        real(real64), intent(out) :: res
        res = sqrt(real(x**2 + y**2, real64))
    end subroutine dist_int

    subroutine dist_real(x, y, res)
        real(real64), intent(in) :: x, y
        real(real64), intent(out) :: res
        res = sqrt(x**2 + y**2)
    end subroutine dist_real

    subroutine dist_complex(z1, z2, res)
        complex(real64), intent(in) :: z1, z2
        real(real64), intent(out) :: res
        res = abs(z1 - z2)
    end subroutine dist_complex

end module distance_ops

program dispatch_demo
    use iso_fortran_env, only: real64
    use distance_ops
    implicit none

    real(real64) :: d1, d2, d3

    call compute_distance(3, 4, d1)
    call compute_distance(3.5_real64, 4.5_real64, d2)
    call compute_distance((1.0_real64, 2.0_real64), (4.0_real64, 6.0_real64), d3)

    ! Note: Calling compute_distance(3, 4.5_real64, d2) causes a compile error
    ! unless an additional mixed-type overload is manually written.
    print '(A, F10.4)', 'Int distance (3, 4):               ', d1
    print '(A, F10.4)', 'Real(8) distance (3.5, 4.5):       ', d2
    print '(A, F10.4)', 'Complex distance (1+2i, 4+6i):     ', d3
end program dispatch_demo