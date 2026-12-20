\ Log #72: c! keeps only the lowest 8 bits, with no warning.
create b  1 allot
300 b c!
b c@ . cr             \ 44 (300 - 256)
