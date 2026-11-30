; Author: Luis Rafael L. Ajoc
; Lisp demo script for functional programming
; This script demonstrate several functional programming concepts using the Lisp language
; Compiler used: SBCL compiler

; Example of a pure function
(defun add (a b)
  (let ((result 0))
    (setf result (+ a b))))

(print (add 1 2)); always evaluates to 3
(print (add 1 2)) ; always evaluates to 3

(format t"~%~%----------------------------------------~%"); divider line for output

; Recursion
(defun power (n p)
  (if (zerop p)
      1
      (* n (power n (- p 1)))))

(print (power 5 5)); prints 3125

(format t"~%~%----------------------------------------~%"); divider line for output

; Passing a pure function to map function

(defparameter numbers '(1 2 3 4 5 6)) ; list of numbers to be passed as input, will not change

(defun square (x)
  (* x x))

(print (mapcar #'square numbers)) ; evaluates to (1 4 9 16 25 36)

(format t"~%~%----------------------------------------~%"); divider line for output

; Filter
(print (reduce #'+
               (remove-if-not #'evenp numbers))) ; evaluates to 12

; Unchanged list of numbers
(format t"~%~%Unchanged list of numbers:~%")
(print numbers)