! Start Program
program caesar_cipher
    ! Implicit None = Avoids using Implicit Naming Scheme in Assigning Data Types (I-N Integer; A-H, O-Z Real/Float)
    implicit none
    
    ! Array of 256 Characters
    character(len=256) :: text, encrypted_text, decrypted_text
    integer :: shift

    ! Sample Input
    text = "Chicken Jockey"
    shift = 13

    ! Encrypt and decrypt
    encrypted_text = apply_caesar(text, shift)
    decrypted_text = apply_caesar(encrypted_text, -shift)

    ! Display results
    print '(A, A)', "Original:  ", trim(text)
    print '(A, A)', "Encrypted: ", trim(encrypted_text)
    print '(A, A)', "Decrypted: ", trim(decrypted_text)

contains
    ! Function name(parameters) result(return parameters)
    function apply_caesar(input_str, key) result(output_str)
        ! Assign Variable to Input
        character(len=*), intent(in) :: input_str
        integer, intent(in) :: key
        ! Assign Variable to Output
        character(len=len(input_str)) :: output_str
        integer :: i, ascii_val, base

        output_str = input_str

        ! Ceasar Functiom Loop
        do i = 1, len_trim(input_str)
            ascii_val = iachar(input_str(i:i))

            if (ascii_val >= iachar('A') .and. ascii_val <= iachar('Z')) then
                base = iachar('A')
                ! modulo() handles negative shifts cleanly in Fortran
                output_str(i:i) = achar(modulo(ascii_val - base + key, 26) + base)
            else if (ascii_val >= iachar('a') .and. ascii_val <= iachar('z')) then
                base = iachar('a')
                output_str(i:i) = achar(modulo(ascii_val - base + key, 26) + base)
            end if
        end do
    end function apply_caesar
! End Program
end program caesar_cipher
