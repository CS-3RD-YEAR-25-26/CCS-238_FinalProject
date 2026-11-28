"1. Custom control structure added to SequenceableCollection (or standalone helper)"
Object subclass: #BlockDemo
    instanceVariableNames: ''
    classVariableNames: ''
    package: 'CCS238-Programs'.

BlockDemo >> findFirstIn: aCollection matching: conditionBlock
    aCollection do: [ :item |
        (conditionBlock value: item) ifTrue: [
            "Caret '^' performs a NON-LOCAL RETURN, immediately exiting #findFirstIn:matching:"
            ^ item
        ].
    ].
    ^ nil.

BlockDemo >> makeCounter
    | count |
    count := 0.
    "Returns a first-class BlockClosure capturing 'count' on the heap"
    ^ [ count := count + 1. count ].

"--- Execution Driver ---"
| demo found counter |
demo := BlockDemo new.
found := demo findFirstIn: #(3 7 12 19 24) matching: [ :n | n even ].
Transcript show: 'First even match: ', found printString; cr.

counter := demo makeCounter.
Transcript show: 'Counter call 1: ', counter value printString; cr.
Transcript show: 'Counter call 2: ', counter value printString; cr.