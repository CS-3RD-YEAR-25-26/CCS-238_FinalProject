;; code/clojure/idiomatic/p01_symdiff.clj
;; Problem 1: Symbolic Differentiator, Simplifier, and Environment Evaluator
;; Dialect: Idiomatic Clojure 1.12 on the JVM.
;; Contrasts Clojure's flat `cond`, sequential destructuring, persistent hash
;; maps, lexical `let` bindings, and `?`-suffixed predicates against LISP 1.5.

(defn make-sum
  "Simplifying sum constructor. Uses Clojure's flat test/result `cond`
   (eliminating LISP 1.5's extra clause parentheses) and `zero?`/`number?`
   predicates (Scheme-era `?` suffix convention)."
  [a b]
  (cond
    (and (number? a) (zero? a)) b
    (and (number? b) (zero? b)) a
    (and (number? a) (number? b)) (+ a b)
    :else (list 'PLUS a b)))

(defn make-prod
  "Simplifying product constructor using `:else` keyword (truthy in Clojure's
   `nil`/`false`-only falsiness model) instead of LISP 1.5's `T` constant."
  [a b]
  (cond
    (or (and (number? a) (zero? a))
        (and (number? b) (zero? b))) 0
    (and (number? a) (= a 1)) b
    (and (number? b) (= b 1)) a
    (and (number? a) (number? b)) (* a b)
    :else (list 'TIMES a b)))

(defn deriv
  "Symbolic differentiation using sequential destructuring `[op left right]`
   instead of nested `CAR`/`CADR`/`CADDR` cons-cell accessors, and `case`
   dispatch on operator symbols."
  [expr var-sym]
  (cond
    (number? expr) 0
    (symbol? expr) (if (= expr var-sym) 1 0)
    :else
    (let [[op left right] expr]
      (case op
        PLUS  (make-sum (deriv left var-sym) (deriv right var-sym))
        TIMES (make-sum (make-prod left (deriv right var-sym))
                        (make-prod (deriv left var-sym) right))
        'ERR-OP))))

(defn eval-expr
  "Evaluates an S-expression against an immutable persistent hash map `env`
   (O(log32 n) lookup via `(get env expr 0)` instead of O(n) alist `ASSOC`)."
  [expr env]
  (cond
    (number? expr) expr
    (symbol? expr) (get env expr 0)
    :else
    (let [[op left right] expr]
      (case op
        PLUS  (+ (eval-expr left env) (eval-expr right env))
        TIMES (* (eval-expr left env) (eval-expr right env))
        0))))

;; Lexical `let` bindings replace LISP 1.5's immediately invoked LAMBDA pyramid.
;; Persistent hash maps `{'X 4}` replace dotted-pair alists `((X . 4))`.
(let [e1   '(PLUS (TIMES 3 (TIMES X X)) (PLUS (TIMES 2 X) 5))
      env1 {'X 4}
      e2   '(TIMES (PLUS X Y) (PLUS X 2))
      env2 {'X 3 'Y 5}
      de1  (deriv e1 'X)
      de2x (deriv e2 'X)
      de2y (deriv e2 'Y)]
  ;; COMPARE: E1-DERIV
  (prn (list 'COMPARE 'E1-DERIV de1))
  ;; COMPARE: E1-VAL
  (prn (list 'COMPARE 'E1-VAL (eval-expr e1 env1)))
  ;; COMPARE: E1-DVAL
  (prn (list 'COMPARE 'E1-DVAL (eval-expr de1 env1)))
  ;; COMPARE: E2-VAL
  (prn (list 'COMPARE 'E2-VAL (eval-expr e2 env2)))
  ;; COMPARE: E2-DX-VAL
  (prn (list 'COMPARE 'E2-DX-VAL (eval-expr de2x env2)))
  ;; COMPARE: E2-DY-VAL
  (prn (list 'COMPARE 'E2-DY-VAL (eval-expr de2y env2))))
