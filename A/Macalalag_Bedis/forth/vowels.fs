\ vowels.fs: count vowels in a string (Gforth).
\ Run with: gforth vowels.fs -e bye

\ True if c is a vowel, either case. y is not counted.
: vowel? ( c -- flag )
  32 or                         \ fold A-Z to a-z (sets bit 5)
  dup [char] a =                \ [char] a compiles the character code (97) as a number
  over [char] e = or            \ = leaves -1 or 0; postfix: both flags exist before or runs, so no short-circuit
  over [char] i = or
  over [char] o = or
  swap [char] u = or ;

\ Count the vowels in the string at addr, len characters long.
: vowels ( addr len -- n )
  0 -rot                        \ put the counter under ( addr len ) so the string stays on top
  bounds ?do                    \ bounds: ( addr len -- addr+len addr ), the limit and start ?do needs
    i c@ vowel? if 1+ then      \ i is the current byte's address; c@ reads the character there
  loop ;                        \ ?do skips the body when start = limit, so an empty string gives 0

\ s" ..." pushes ( addr len ): a string is a memory address and a length, not an object.
s" hello world" vowels . cr             \ 3
s" HELLO WORLD" vowels . cr             \ 3
s" Programming Languages" vowels . cr   \ 7
s" AEIOU aeiou" vowels . cr             \ 10
s" rhythm" vowels . cr                  \ 0
s" " vowels . cr                        \ 0
