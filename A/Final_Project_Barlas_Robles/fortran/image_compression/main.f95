! Start Program
program ppm_compress
    ! Implicit None = Avoids using Implicit Naming Scheme in Assigning Data Types (I-N Integer; A-H, O-Z Real/Float)
    implicit none

    ! Parameter = Const
    integer, parameter :: orig_w = 100, orig_h = 100
    integer, parameter :: new_w = 50, new_h = 50
    integer :: r(orig_h, orig_w), g(orig_h, orig_w), b(orig_h, orig_w)
    integer :: new_r, new_g, new_b
    integer :: i, j, w, h, max_val, ios
    ! Character Array Length of 2
    character(len=2) :: magic

    ! Open ppm file
    open(unit=10, file='input.ppm', status='old', action='read', iostat=ios)
    ! File I/O Error Handling
    ! Checks ios status
    if (ios /= 0) then
        print *, 'Error: Could not open input.ppm.'
        stop
    end if
    
    ! Check PPM Format Type
    ! If P6 on Line 1 of PPM File, Program Ends
    read(10, *) magic
    if (magic /= 'P3') then
        print *, 'Error: Only ASCII PPM (P3) format is supported.'
        stop
    end if
    
    ! Check File Pixel Size
    ! If Not 100x100, Program Stops
    read(10, *) w, h
    if (w /= orig_w .or. h /= orig_h) then
        print *, 'Error: Expected 100x100 image, found ', w, 'x', h
        stop
    end if
    
    read(10, *) max_val

    ! Single read statement handles any number of pixels per line
    read(10, *, iostat=ios) ((r(i, j), g(i, j), b(i, j), j = 1, orig_w), i = 1, orig_h)
    if (ios /= 0) then
        print *, 'Error: Unexpected end of pixel data or invalid characters.'
        stop
    end if
    close(10)

    ! status='replace' Overwrites Any Existing File Without Error; action='write' Restricts Unit 20 to Output
    open(unit=20, file='output.ppm', status='replace', action='write')
    write(20, '(A)') 'P3'
    write(20, '(I0, 1X, I0)') new_w, new_h
    write(20, '(I0)') max_val

    do i = 1, orig_h, 2
        do j = 1, orig_w, 2
            ! Merges RGB Value from 4 Adjacent Pixels
            new_r = (r(i, j) + r(i+1, j) + r(i, j+1) + r(i+1, j+1)) / 4
            new_g = (g(i, j) + g(i+1, j) + g(i, j+1) + g(i+1, j+1)) / 4
            new_b = (b(i, j) + b(i+1, j) + b(i, j+1) + b(i+1, j+1)) / 4
            
            ! Explicit Format String Writes Three Compact Integers Separated by Single Spaces per Record
            write(20, '(I0, 1X, I0, 1X, I0)') new_r, new_g, new_b
        end do
    end do
    close(20)

    print *, 'Compressed 100x100 image to 50x50 in output.ppm'

! End Program
end program ppm_compress
