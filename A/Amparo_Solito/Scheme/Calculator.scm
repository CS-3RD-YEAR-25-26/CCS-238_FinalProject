(use-modules (ice-9 rdelim)) ; Load the ice-9 rdelim module, which provides `read-line`

(define (calculate op a b) ; Takes an operator string (op) and two numbers (a, b)
  (cond ((string=? op "+") (+ a b))      ; addition
        ((string=? op "-") (- a b))      ; subtraction
        ((string=? op "*") (* a b))      ; multiplication
        ((string=? op "/")
         (if (= b 0)
             "Cannot divide by zero"
             (exact->inexact (/ a b))))
        (else "Unknown operator")))

;; that line as a string. 		; Displays a prompt, waits for the user to type a line, and returns
(define (ask prompt)
  (display prompt)
  (force-output) 			; flush so the prompt appears before waiting for input
  (let ((line (read-line)))
    (if (string? line) line "")))

(define (read-number prompt) ; Prompts the user and tries to convert their input into a number.
  (let ((n (string->number (ask prompt))))
    (and n (real? n) n)))
(define a (read-number "First number: "))	; The first number
(define op (ask "Operator (+ - * /): "))	; The operator
(define b (read-number "Second number: "))	; The second number

(if (and a b) ; If both numbers were valid, calculate and print the result.
    (begin
      (display "Result: ")
      (display (calculate op a b))
      (newline))
    (begin
      (display "Please enter two numbers") ; Ask the user to enter two numbers.
      (newline)))
