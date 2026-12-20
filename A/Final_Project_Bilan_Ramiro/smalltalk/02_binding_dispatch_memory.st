Object subclass: Ghost [
    doesNotUnderstand: aMessage [
        ('Ghost received: ', aMessage selector asString) displayNl.
        ^nil
    ]
]

"Intercept unknown messages"
Ghost new fly.
Ghost new swim: 10.

"Intentional runtime error"
3 fly.