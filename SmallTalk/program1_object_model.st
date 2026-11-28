"1. Define class with strictly private instance variable 'points'"
Object subclass: #Score
    instanceVariableNames: 'points'
    classVariableNames: ''
    package: 'CCS238-Programs'.

"2. Constructor/setter and getter methods (only way to access private state)"
Score >> initialize: anInteger
    points := anInteger.

Score >> value
    ^ points.

"3. Custom '+' binary message operator"
Score >> + otherScore
    "If otherScore is nil, handle polymorphically or fail at runtime"
    otherScore ifNil: [ ^ self ].
    ^ Score new initialize: (points + otherScore value).

"--- Execution Driver ---"
| s1 s2 s3 missing |
s1 := Score new initialize: 10.
s2 := Score new initialize: 25.
s3 := s1 + s2.
Transcript show: 'Normal addition: ', s3 value printString; cr.

"Test 2: Missing value (nil) passed to custom '+' and sent a message directly"
missing := nil.
Transcript show: 'Adding nil safely: ', (s1 + missing) value printString; cr.
Transcript show: 'Sending message directly to nil: ', missing isNil printString; cr.

"Test 3: Attempting direct access to private variable (uncomment to observe error)"
"Transcript show: s1 points printString; cr."