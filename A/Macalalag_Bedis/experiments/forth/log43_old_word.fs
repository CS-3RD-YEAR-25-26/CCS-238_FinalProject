\ Log #43: if an older word has the same name, the "self-call" calls the old word.
: fact ( n -- n! )  drop 999 ;                 \ an older, unrelated fact
: fact ( n -- n! )
  dup 2 < if drop 1 else dup 1- fact * then ;  \ this fact calls the OLD one
5 fact . cr                                    \ 4995 (5 * 999), not 120
