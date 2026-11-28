"=====================================================================
 Program 3 (Smalltalk): Dynamic typing
 Problem: compute areas of different shapes polymorphically, then feed the
 program bad input and see WHEN and HOW each failure appears.
 Run:     gst program3_typing.st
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

"--- The class hierarchy --------------------------------------------------
 Nothing declares a type: instance variables, parameters and return values
 have no type annotations. 'Object subclass: Shape [ ... ]' defines a class
 with the bracket syntax. 'subclassResponsibility' is the Smalltalk idiom
 for an abstract method: it only fails at RUNTIME if someone calls it."
Object subclass: Shape [
    area [ ^self subclassResponsibility ]

    describe [
        "', ' concatenates strings; asFixed2 is our helper from above."
        ^self class name, ' area=', self area asFixed2
    ]
]

Shape subclass: Circle [
    | radius |
    "'Circle class >> radius:' defines a CLASS-side (static-like) constructor."
    Circle class >> radius: r [ ^self new setRadius: r ]
    setRadius: r [ radius := r ]
    area [ ^radius * radius * Float pi ]
]

Shape subclass: Rect [
    | width height |
    Rect class >> width: w height: h [ ^self new setWidth: w height: h ]
    setWidth: w height: h [ width := w. height := h ]
    area [ ^width * height ]
]

Shape subclass: Triangle [
    | base height |
    Triangle class >> base: b height: h [ ^self new setBase: b height: h ]
    setBase: b height: h [ base := b. height := h ]
    area [ ^base * height / 2 ]
]

"Tile is NOT a Shape but has an 'area' method. In Smalltalk that is enough:
 only the messages an object understands matter, not its class (duck typing)."
Object subclass: Tile [
    area [ ^4 ]
]

"Ghost has no 'area' method at all."
Object subclass: Ghost [
]

| shapes things safe |

Transcript showCr: '=== Part 1: polymorphic areas (all inputs valid) ==='.
shapes := Array
    with: (Circle radius: 1)
    with: (Rect width: 2 height: 3)
    with: (Triangle base: 3 height: 4).
shapes do: [:s | Transcript showCr: s describe].

"--- Part 2: bad inputs, caught at runtime -------------------------------
 'on: Error do: [...]' installs a handler. When any statement inside the
 first block raises an Error, the handler block runs. A 'doesNotUnderstand'
 failure is a MessageNotUnderstood, which is a kind of Error. The VM finds
 the problem only when the offending message is actually SENT."
Transcript showCr: ''.
Transcript showCr: '=== Part 2: odd inputs, errors found at RUNTIME ==='.
things := OrderedCollection new.
things add: (Circle radius: 1);
       add: Tile new;                "not a Shape, but understands #area"
       add: Ghost new;               "does not understand #area"
       add: nil;                     "nil is an object too"
       add: (Circle radius: 'ten');  "wrong argument type, accepted silently"
       add: Shape new.               "abstract method called"

things do: [:t |
    [Transcript showCr: t class name, ' -> area ', t area asFixed2]
        on: Error
        do: [:e |
            Transcript showCr: t class name, ' -> RUNTIME ',
                e class name, ': ', e messageText displayString]].

"--- Part 3: a manual guard ----------------------------------------------
 'respondsTo:' asks an object at runtime whether it understands a message.
 It catches Ghost and nil, but NOT Circle radius: 'ten' (the object does
 respond to #area; the failure happens deeper, inside it)."
Transcript showCr: ''.
Transcript showCr: '=== Part 3: guarding with respondsTo: ==='.
things do: [:t |
    (t respondsTo: #area)
        ifTrue: [Transcript showCr: t class name, ' responds to #area']
        ifFalse: [Transcript showCr: t class name, ' does NOT respond to #area']].

"--- Part 4: when does the bad value get noticed? -------------------------
 Constructing the Circle with a String succeeds. The error only appears
 later, at the first arithmetic on the String, far from the original mistake."
Transcript showCr: ''.
Transcript showCr: '=== Part 4: late failure ==='.
safe := Circle radius: 'ten'.
Transcript showCr: 'constructed Circle radius: ''ten''  -> no error yet'.
[safe area]
    on: MessageNotUnderstood
    do: [:e | Transcript showCr: 'first use of area  -> ', e receiver printString,
        ' does not understand #', e message selector].