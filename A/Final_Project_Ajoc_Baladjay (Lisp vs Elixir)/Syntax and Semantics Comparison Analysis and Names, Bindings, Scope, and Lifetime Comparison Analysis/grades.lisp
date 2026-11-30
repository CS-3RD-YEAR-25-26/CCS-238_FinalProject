;;; run with: sbcl --script grades.lisp

;; the passing grade. it can be swapped out temporarily for one section of code.
(defvar *passing* 75)

;; put ( ) around the typed line so lisp reads "85 90 78" as a list of numbers
(defun read-grades ()
  (format t "Enter grades separated by spaces (e.g. 85 90 78): ")
  (finish-output)
  (read-from-string (concatenate 'string "(" (read-line *standard-input* nil "") ")")))

;; ok only if there is at least one grade and every grade is a number from 0 to 100
(defun valid-grades-p (grades)
  (and (not (null grades))
       (every (lambda (g) (and (realp g) (<= 0 g 100))) grades)))

;; add up the grades and divide by how many there are.
;; lisp keeps division as an exact fraction, so float turns it into a decimal
(defun average (grades)
  (float (/ (reduce #'+ grades) (length grades))))

;; uses whatever the passing grade is at the moment this runs
(defun remark (avg)
  (if (>= avg *passing*) "Passed" "Failed"))

;; printing codes: ~a shows a value, ~,2f shows a number with 2 decimals,
;; ~% goes to a new line, ~& goes to a new line only if needed
(defun main ()
  (let ((grades (read-grades)))
    (if (not (valid-grades-p grades))
        (format t "~&Invalid input: enter at least one grade, numbers 0 to 100 only.~%")
        (let ((avg (average grades)))
          (format t "~&Grades:  ~a~%" grades)
          (format t "Average: ~,2f~%" avg)
          (format t "Regular (passing ~a):     ~a~%" *passing* (remark avg))

          ;; for this part only, the passing grade becomes 85.
          ;; remark picks that up on its own, then it goes back to 75
          (let ((*passing* 85))
            (format t "Scholarship (passing ~a): ~a~%" *passing* (remark avg)))

          ;; if the average is below passing, add 5 points.
          ;; setq changes the real average, so the extra points stay
          (when (< avg *passing*)
            (setq avg (+ avg 5))
            (format t "Below ~a, so a 5-point curve was applied.~%" *passing*))
          (format t "Final average: ~,2f~%" avg)
          (format t "Final remark:  ~a~%" (remark avg))

          ;; the ' means "don't calculate this, just show it",
          ;; so the formula itself is printed instead of its answer
          (format t "Formula used: ~s~%"
                  '(/ (reduce #'+ grades) (length grades)))))))

(main)
