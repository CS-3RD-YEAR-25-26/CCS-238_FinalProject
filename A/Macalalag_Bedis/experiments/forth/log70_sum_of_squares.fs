\ Log #70: a stray value on the stack is silently used as an argument.
: square ( n -- n*n )  dup * ;
: sum-of-squares ( a b -- a*a+b*b )  square swap square + ;
10                    \ unrelated value left on the stack
3 sum-of-squares . cr \ 109 (10*10 + 3*3), no error
