\ factorial.fs: recursive and iterative factorial (Gforth).
\ Run with: gforth factorial.fs -e bye

\ Recursive factorial.
: fact ( n -- n! )           \ ( n -- n! ) is the stack effect: takes n, leaves n!
  dup 1 <= if                \ copy n and test n <= 1; the test uses up the copy
    drop 1                   \ base case: 0! = 1! = 1
  else
    dup 1-                   \ ( n n-1 )
    recurse                  \ call fact on n-1; the name fact isn't visible until ;
    *                        \ ( n*(n-1)! )
  then ;

\ Iterative factorial.
: fact-loop ( n -- n! )
  dup 2 < if drop 1 exit then   \ guard: for n = 0 (or negative), ?do would get start > limit and run almost forever
  1 swap 1+ 2                   \ ( 1 n+1 2 ): accumulator, limit, start
  ?do i * loop ;                \ i runs from 2 to n; the limit is exclusive

5 fact . cr                  \ 120
5 fact-loop . cr             \ 120

\ 21! doesn't fit in a 64-bit cell. Gforth doesn't check: * wraps mod 2^64 and . prints it signed.
21 fact . cr                 \ measured: -4249290049419214848 (true value is 51090942171709440000)
21 fact-loop . cr            \ measured: -4249290049419214848, the same wrong value
