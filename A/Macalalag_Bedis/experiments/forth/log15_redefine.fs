\ Log #15: redefining a word does not change words already compiled.
: greet ( -- )  ." hello" ;
: say-hi ( -- )  greet ;
: greet ( -- )  ." HOWDY" ;   \ Gforth warns: redefined greet
say-hi cr                     \ hello  (old binding kept)
greet cr                      \ HOWDY  (newest definition)
