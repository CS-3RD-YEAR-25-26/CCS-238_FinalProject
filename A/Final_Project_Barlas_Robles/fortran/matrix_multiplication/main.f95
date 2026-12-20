! Start Program
program matrix_mult
    ! Implicit None = Avoids using Implicit Naming Scheme in Assigning Data Types (I-N Integer; A-H, O-Z Real/Float)
    implicit none
    
    ! Variables
    ! parameter = const
    integer, parameter :: x = 3, y = 3, z = 2
    integer :: A(x, y), B(y, z), C(x, z)
    integer :: i, j, k

    ! Matrix A (3x3)
    ! : = All Elements
    A(1, :) = [1, 2, 3]
    A(2, :) = [4, 1, 2]
    A(3, :) = [5, 5, 4]

    ! Matrix B (3x2)
    B(1, :) = [1, 2]
    B(2, :) = [3, 2]
    B(3, :) = [3, 6]

    ! Matrix C (3x2)
    C = 0

    ! Matrix Multiplication Loop
    do i = 1, x
        do j = 1, z
            do k = 1, y
                C(i, j) = C(i, j) + A(i, k) * B(k, j)
            end do
        end do
    end do

    ! Print Result
    print *, "--- Calculated Matrix C ---"
    do i = 1, x
        print *, C(i, :)
    end do

! End Program
end program matrix_mult
