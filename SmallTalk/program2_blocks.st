"=====================================================================
 Program 2 (Smalltalk): Blocks
 Problem: (1) write our own each/map/inject, (2) build closures that keep
 private state, (3) return early from inside a block, (4) write a custom
 control structure.
 Run:     gst program2_blocks.st
 Tested:  GNU Smalltalk 3.2.92
====================================================================="

"--- Part 1: our own iteration methods ------------------------------------
 A BLOCK is written [:param | statements]. It is a real object (class
 BlockClosure). 'value:' is the message that runs it with one argument.
 We add methods to SequenceableCollection (the superclass of Array and
 OrderedCollection), so every such collection gains them."
SequenceableCollection extend [
    myEach: aBlock [
        1 to: self size do: [:i | aBlock value: (self at: i)]
    ]

    myMap: aBlock [
        | result |
        result := OrderedCollection new.
        "This block CLOSES OVER 'result': it still sees the variable after
         myMap: has handed it to myEach:."
        self myEach: [:x | result add: (aBlock value: x)].
        ^result
    ]

    myInject: start into: aBlock [
        | acc |
        acc := start.
        self myEach: [:x | acc := aBlock value: acc value: x].
        ^acc
    ]

    myFindFirst: aBlock [
        self myEach: [:x | (aBlock value: x) ifTrue: [^x]].
        ^nil
    ]
]

"--- Part 2: closures with private state ----------------------------------
 The block remembers 'count' after makeCounter has returned. Each call of
 makeCounter creates a fresh 'count', so two counters never interfere."
Object subclass: Closures [
    Closures class >> makeCounter [
        | count |
        count := 0.
        ^[count := count + 1]
    ]

    "Two blocks created in the SAME scope share the SAME variable."
    Closures class >> makeSharedPair [
        | n |
        n := 0.
        ^Array with: [n := n + 1] with: [n]
    ]

    "'^' inside a block returns from the METHOD in which the block was
     written (its 'home method'), not just from the block. This is a
     NON-LOCAL RETURN. do: is a normal method that receives the block, yet
     the caret unwinds past do: and out of earlyReturn."
    earlyReturn [
        #(1 2 3) do: [:x | x > 1 ifTrue: [^'returned early at ', x printString]].
        ^'finished loop (never reached)'
    ]

    "A block that outlives its home method cannot return to it any more."
    makeEscapingBlock [
        ^[:x | ^x]
    ]
]

"--- Part 4: a custom control structure --------------------------------
 Control flow is not built into the syntax; it is built from messages that
 take blocks. Here we invent 'myTimes:' on Integer."
Integer extend [
    myTimes: aBlock [
        1 to: self do: [:i | aBlock value: i]
    ]
]

| nums counterA counterB pair |
nums := #(1 2 3 4 5).

Transcript showCr: '=== Part 1: own each / map / inject / findFirst ==='.
nums myEach: [:x | Transcript show: x printString; show: ' '].
Transcript showCr: ''.
Transcript showCr: 'myMap (x * x)         = ', (nums myMap: [:x | x * x]) printString.
Transcript showCr: 'myInject (sum)        = ', (nums myInject: 0 into: [:a :x | a + x]) printString.
Transcript showCr: 'myFindFirst (> 3)     = ', (nums myFindFirst: [:x | x > 3]) printString.
Transcript showCr: 'myFindFirst (> 99)    = ', (nums myFindFirst: [:x | x > 99]) printString.

Transcript showCr: ''.
Transcript showCr: '=== Part 2: closures keep private state ==='.
counterA := Closures makeCounter.
counterB := Closures makeCounter.
counterA value. counterA value. counterA value.
counterB value.
Transcript showCr: 'counterA (3 calls)     = ', counterA value printString, ' on the 4th call'.
Transcript showCr: 'counterB (1 call)      = ', counterB value printString, ' on the 2nd call'.
pair := Closures makeSharedPair.
(pair at: 1) value. (pair at: 1) value.
Transcript showCr: 'shared pair: inc twice, read = ', (pair at: 2) value printString.

Transcript showCr: ''.
Transcript showCr: '=== Part 3: non-local return with ^ ==='.
Transcript showCr: Closures new earlyReturn.
"Using the escaping block after its home method is gone is an error."
[(Closures new makeEscapingBlock) value: 5]
    on: Error
    do: [:e | Transcript showCr: 'escaped block -> ', e class name, ': ', e messageText displayString].

Transcript showCr: ''.
Transcript showCr: '=== Part 4: custom control structure ==='.
3 myTimes: [:i | Transcript showCr: 'myTimes: iteration ', i printString].

"Blocks are objects, so we can ask them questions."
Transcript showCr: ''.
Transcript showCr: '[:a :b | a] numArgs      = ', [:a :b | a] numArgs printString.
Transcript showCr: '[:a :b | a] class        = ', [:a :b | a] class printString.