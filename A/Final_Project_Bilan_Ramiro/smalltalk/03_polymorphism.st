Object subclass: Circle [
    draw [
        ^'drawing circle'
    ]
]

Object subclass: Square [
    draw [
        ^'drawing square'
    ]
]

{ Circle new. Square new. 'a string' } do: [:shape |
    shape draw displayNl
].