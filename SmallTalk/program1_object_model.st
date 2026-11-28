"=====================================================================
 Program 1 (Smalltalk): 'Everything is an object'
 Problem: inspect the class of many kinds of values, extend a built-in
 class with new methods, and show that control flow is message passing.
 Run:     gst program1_object_model.st
 Tested:  GNU Smalltalk 3.2.92
====================================================================="

"--- Helper: print a number with 2 decimals WITHOUT Float>>printString -----
 Some gst 3.2.x builds fail with ZeroDivide inside Float>>printOn: (the
 float-printing routine), so we never ask a Float to print itself. We round
 to whole cents (an Integer) and assemble the text ourselves.
 '//' is integer division, '\\' is remainder, ',' concatenates strings."
Number extend [
    asFixed2 [
        | cents |
        cents := (self * 100) rounded.
        ^(cents < 0 ifTrue: ['-'] ifFalse: ['']),
            (cents abs // 100) printString, '.',
            (cents abs \\ 100 < 10 ifTrue: ['0'] ifFalse: ['']),
            (cents abs \\ 100) printString
    ]
]

"--- Part A: extending a built-in class --------------------------------
 'Integer extend [ ... ]' is gst's bracket syntax for REOPENING an existing
 class. Integer comes from the kernel, but it is an ordinary object, so we
 can add methods to it. A method returns self unless it uses ^ (caret),
 which means 'return this value'."
Integer extend [
    double [
        "A UNARY method (no arguments). It is called as: 5 double"
        ^self * 2
    ]

    isPerfect [
        "A number is perfect if it equals the sum of its proper divisors.
         The double backslash is the modulo (remainder) message. 'to:do:' is
         a message sent to a number, taking a block as its argument."
        | sum |
        sum := 0.
        1 to: self - 1 do: [:d | (self \\ d = 0) ifTrue: [sum := sum + d]].
        "'and:' is a message sent to a Boolean; the block delays evaluation."
        ^self > 1 and: [sum = self]
    ]
]

Transcript showCr: '=== Part A: new methods on the built-in Integer class ==='.
Transcript showCr: '21 double      = ', 21 double printString.
Transcript showCr: '6 isPerfect    = ', 6 isPerfect printString.
Transcript showCr: '28 isPerfect   = ', 28 isPerfect printString.
Transcript showCr: '12 isPerfect   = ', 12 isPerfect printString.

"--- Part B: the class of everything ------------------------------------
 Each line shows: value -> its class -> the class of that class
 -> the class of the metaclass. Classes are objects, so they have a class
 too (a 'metaclass'), and the chain ends at Metaclass."
| samples short |
samples := OrderedCollection new.
"A semicolon starts a CASCADE: every message goes to the same receiver."
samples add: 42; add: 3.14; add: (3/4);
        add: true; add: nil; add: 'text'; add: #sym; add: $a;
        add: Integer; add: [:x | x]; add: (1 to: 3).

"A block with its own temp: [:param | | temp | ...]"
short := [:obj | | s |
    s := obj isFloat
        ifTrue: [obj asFixed2]
        ifFalse: [obj printString].
    s size > 12 ifTrue: [s copyFrom: 1 to: 12] ifFalse: [s]].

Transcript showCr: ''.
Transcript showCr: '=== Part B: value -> class -> class class -> class class class ==='.
samples do: [:each |
    Transcript showCr: (short value: each), ' -> ',
        each class printString, ' -> ',
        each class class printString, ' -> ',
        each class class class printString].

"--- Part C: control flow is message passing -----------------------------
 'ifTrue:ifFalse:' is a normal message understood by True and False. The
 gst compiler inlines it for speed when it sees literal blocks, but the
 semantics are the same. Here we send it explicitly with 'perform:' to prove
 it is a real message and not syntax. The True/False object evaluates the
 chosen block itself and returns its value."
Transcript showCr: ''.
Transcript showCr: '=== Part C: ifTrue:ifFalse: is just a message ==='.
Transcript showCr: ((3 > 2) ifTrue: ['then-branch'] ifFalse: ['else-branch']).
Transcript showCr: (true perform: #ifTrue:ifFalse: with: ['sent to true'] with: ['x']).
Transcript showCr: (false perform: #ifTrue:ifFalse: with: ['x'] with: ['sent to false']).

"--- Part D: even nil is an object --------------------------------------
 nil is the sole instance of UndefinedObject. Sending it an unknown message
 does not crash the VM: it triggers doesNotUnderstand:, which we catch with
 'on:do:' (a message sent to a block)."
Transcript showCr: ''.
Transcript showCr: '=== Part D: nil is an object ==='.
Transcript showCr: 'nil isNil      = ', nil isNil printString.
Transcript showCr: 'nil class      = ', nil class printString.
[nil foo] on: MessageNotUnderstood do: [:e |
    Transcript showCr: 'nil foo       -> caught: nil does not understand #',
        e message selector].