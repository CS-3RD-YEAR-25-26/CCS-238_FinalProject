(use-modules (ice-9 rdelim)) ; Load Guile's ice-9 rdelim module to read user's input

(define (kelvin c) (exact->inexact (+ c 273.15)))             ; Celsius -> Kelvin, exact->inexact to make fractions into decimals 
(define (fahrenheit c) (exact->inexact (+ 32 (/ (* c 9) 5)))) ; Celsius -> Fahrenheit 

(display "Enter temperature in °C: ")
(force-output) ; makes the prompt appear before the output buffrer

(define c (and (string? input) (string->number input))) ; Convert the text to a number.

(if (and c (real? c)) ; Only print a result if `c` holds a valid number and (real? c) rejects complex numbers such as "1+2i", which
    (begin
      (display c) (display " °C -> ")                  ; original value
      (display (kelvin c)) (display " K | ")           ; converted to Kelvin
      (display (fahrenheit c)) (display " °F")         ; converted to Fahrenheit
      (newline)))
