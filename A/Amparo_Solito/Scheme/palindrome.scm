(use-modules (ice-9 rdelim)) ; Loads the module for read-line

(define (check input)                                                                   ; check: takes a string and returns a message 
  (let ((chars (map char-downcase                                                       ; `let` creates a local variable, `chars`, used by the tests below.
                    (filter (lambda (c) (or (char-alphabetic? c) (char-numeric? c)))    ; filter keeps only the letters and numbers
                            (string->list input)))))                                    ; string-?>list input turns the input into a list of characters
    (cond ((string-null? input) "No input")                                             ; `cond` checks each case in order and uses the first one that is true. empty string = no input
          ((null? chars) "No letters or digits found")                                  ; only symbols/spaces
          ((equal? chars (reverse chars)) "A palindrome")                               ; same forwards and backwards
          (else "Not a palindrome"))))                                                  ; anything else

(display "Enter text: ")
(force-output)  ; Shows the prompt before the input buffer

(let ((input (read-line))) ;read the user's input
  (display (check (if (eof-object? input) "" input)))
  (newline))
