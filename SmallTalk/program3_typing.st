Object subclass: #TypeDemo
    instanceVariableNames: ''
    classVariableNames: ''
    package: 'CCS238-Programs'.

TypeDemo >> describeSize: anInput
    anInput ifNil: [ ^ 'Missing value (nil)' ].
    "Sends #size dynamically; works for any object implementing #size"
    ^ 'Size is: ', anInput size printString.

"--- Execution Driver ---"
| demo |
demo := TypeDemo new.
Transcript show: (demo describeSize: 'Smalltalk'); cr.
Transcript show: (demo describeSize: #(10 20 30)); cr.
Transcript show: (demo describeSize: nil); cr.

"Deliberately wrong call: SmallInteger (42) does not understand #size"
"Runs previous 3 lines FIRST, then crashes at runtime here:"
Transcript show: (demo describeSize: 42); cr.