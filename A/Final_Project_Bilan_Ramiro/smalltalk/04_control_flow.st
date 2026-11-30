| x i |

"Conditional branching"
x := 7.

'Conditional:' displayNl.

x > 0
    ifTrue: [ 'positive' displayNl ]
    ifFalse: [ 'not positive' displayNl ].

"While loop"
'While loop:' displayNl.

i := 1.

[ i <= 3 ] whileTrue: [
    i displayNl.
    i := i + 1
].

"For loop equivalent"
'For loop:' displayNl.

1 to: 3 do: [:k |
    k displayNl
].

"Higher-order collection operation"
'Mapping:' displayNl.

(#(1 2 3) collect: [:n | n * 2]) printNl.