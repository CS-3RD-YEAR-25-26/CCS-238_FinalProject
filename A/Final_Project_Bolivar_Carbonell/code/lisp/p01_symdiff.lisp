;; code/lisp/p01_symdiff.lisp
;; Problem 1: Symbolic Differentiator, Simplifier, and Environment Evaluator
;; Dialect: 1962 LISP 1.5 subset executed on SBCL (checked by subset_check.py).
;; Documented SBCL host departures used here: DEFUN (D2, replaces DEFINE/LABEL),
;; symbolic arithmetic +, *, = (D5, replaces PLUS/TIMES/EQUAL), and ; comments
;; (D6, IBM 7090 BCD had no inline comments). No strings, no 'x shorthand, no
;; LET, and no IF are used.

;; DEFUN replaces LISP 1.5's top-level DEFINE doublet (Manual pp. 18, 58).
;; Nested COND clauses ((test result) ...) are the sole conditional construct
;; in 1962 LISP 1.5 (Manual p. 18); T acts as the default catch-all branch.
(DEFUN MAKE-SUM (A B)
  (COND ((AND (NUMBERP A) (ZEROP A)) B)
        ((AND (NUMBERP B) (ZEROP B)) A)
        ((AND (NUMBERP A) (NUMBERP B)) (+ A B))
        ;; Explicit (QUOTE PLUS) is required because 1962 LISP 1.5 lacked
        ;; the 'x reader macro (Manual p. 22, verified on i7094).
        (T (LIST (QUOTE PLUS) A B))))

;; Algebraic simplification constructor for products.
;; In 1962 LISP 1.5, symbolic expressions are uniform cons-cell lists rather
;; than typed AST structs; LIST constructs a proper NIL-terminated chain.
(DEFUN MAKE-PROD (A B)
  (COND ((OR (AND (NUMBERP A) (ZEROP A))
             (AND (NUMBERP B) (ZEROP B)))
         0)
        ((AND (NUMBERP A) (= A 1)) B)
        ((AND (NUMBERP B) (= B 1)) A)
        ((AND (NUMBERP A) (NUMBERP B)) (* A B))
        (T (LIST (QUOTE TIMES) A B))))

;; Structural recursion over homoiconic prefix S-expressions.
;; CAR/CADR/CADDR navigate raw cons cells by position (Manual pp. 2-3, 13);
;; EQ tests atomic symbol identity in O(1) pointer comparison (Manual p. 3).
(DEFUN DERIV (EXPR VAR)
  (COND ((NUMBERP EXPR) 0)
        ((ATOM EXPR)
         (COND ((EQ EXPR VAR) 1)
               (T 0)))
        ((EQ (CAR EXPR) (QUOTE PLUS))
         (MAKE-SUM (DERIV (CADR EXPR) VAR)
                   (DERIV (CADDR EXPR) VAR)))
        ((EQ (CAR EXPR) (QUOTE TIMES))
         (MAKE-SUM (MAKE-PROD (CADR EXPR) (DERIV (CADDR EXPR) VAR))
                   (MAKE-PROD (DERIV (CADR EXPR) VAR) (CADDR EXPR))))
        (T (QUOTE ERR-OP))))

;; Environment lookup via association list (alist) of dotted pairs ((X . 4)).
;; LISP 1.5 lacked hash maps; ASSOC performs O(n) linear scan (Manual p. 12).
;; Because LISP 1.5 lacked LET, local bindings use an immediately invoked
;; ((LAMBDA (ENTRY) ...) ...) application (Church lambda, Manual p. 17).
(DEFUN LOOKUP (VAR ENV)
  ((LAMBDA (ENTRY)
     (COND ((NULL ENTRY) 0)
           (T (CDR ENTRY))))
   (ASSOC VAR ENV)))

;; Recursive S-expression evaluator against an association-list environment.
(DEFUN EVAL-EXPR (EXPR ENV)
  (COND ((NUMBERP EXPR) EXPR)
        ((ATOM EXPR) (LOOKUP EXPR ENV))
        ((EQ (CAR EXPR) (QUOTE PLUS))
         (+ (EVAL-EXPR (CADR EXPR) ENV)
            (EVAL-EXPR (CADDR EXPR) ENV)))
        ((EQ (CAR EXPR) (QUOTE TIMES))
         (* (EVAL-EXPR (CADR EXPR) ENV)
            (EVAL-EXPR (CADDR EXPR) ENV)))
        (T 0)))

;; Main driver bound via immediately invoked LAMBDA (no LET in 1962 LISP 1.5).
;; Output uses PRINT/TERPRI on pure S-expressions because 1962 BCD has no
;; string literals (Manual pp. 65, 84; departure D6).
((LAMBDA (E1 ENV1 E2 ENV2)
   ((LAMBDA (DE1 DE2X DE2Y)
      ;; COMPARE: E1-DERIV
      (PRINT (LIST (QUOTE COMPARE) (QUOTE E1-DERIV) DE1))
      ;; COMPARE: E1-VAL
      (PRINT (LIST (QUOTE COMPARE) (QUOTE E1-VAL) (EVAL-EXPR E1 ENV1)))
      ;; COMPARE: E1-DVAL
      (PRINT (LIST (QUOTE COMPARE) (QUOTE E1-DVAL) (EVAL-EXPR DE1 ENV1)))
      ;; COMPARE: E2-VAL
      (PRINT (LIST (QUOTE COMPARE) (QUOTE E2-VAL) (EVAL-EXPR E2 ENV2)))
      ;; COMPARE: E2-DX-VAL
      (PRINT (LIST (QUOTE COMPARE) (QUOTE E2-DX-VAL) (EVAL-EXPR DE2X ENV2)))
      ;; COMPARE: E2-DY-VAL
      (PRINT (LIST (QUOTE COMPARE) (QUOTE E2-DY-VAL) (EVAL-EXPR DE2Y ENV2)))
      (TERPRI))
    (DERIV E1 (QUOTE X))
    (DERIV E2 (QUOTE X))
    (DERIV E2 (QUOTE Y))))
 (QUOTE (PLUS (TIMES 3 (TIMES X X)) (PLUS (TIMES 2 X) 5)))
 (LIST (CONS (QUOTE X) 4))
 (QUOTE (TIMES (PLUS X Y) (PLUS X 2)))
 (LIST (CONS (QUOTE X) 3) (CONS (QUOTE Y) 5)))
