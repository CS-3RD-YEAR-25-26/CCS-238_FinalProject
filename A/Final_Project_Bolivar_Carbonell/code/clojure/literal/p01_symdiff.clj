;; code/clojure/literal/p01_symdiff.clj
;; Stage B minimally repaired literal transliteration of code/lisp/p01_symdiff.lisp
;; Derived from data/translation/stage_a/p01_symdiff.clj with ONLY minimal repairs
;; logged in data/translation/repairs.csv (R01-R06). Preserves LISP 1.5 structure
;; (alists, immediately invoked `fn` instead of `let`, uppercase names, explicit
;; `(quote ...)`) so AST distance to both LISP 1.5 and idiomatic Clojure is valid.

;; [Repair R06: STDLIB_API] Clojure's `clojure.core/assoc` is a false cognate
;; (map/vector update, not LISP 1.5 alist lookup). Minimal alist scan helper:
(defn ASSOC-LIST [KEY ALIST]
  (cond (empty? ALIST) nil
        (= (first (first ALIST)) KEY) (first ALIST)
        true (ASSOC-LIST KEY (rest ALIST))))

;; [Repair R01: SYNTAX] Vector param brackets [A B] instead of (A B).
;; [Repair R02: SYNTAX] Flat `cond` test/expr pairs without wrapping parens.
(defn MAKE-SUM [A B]
  (cond (and (number? A) (zero? A)) B
        (and (number? B) (zero? B)) A
        (and (number? A) (number? B)) (+ A B)
        true (list (quote PLUS) A B)))

(defn MAKE-PROD [A B]
  (cond (or (and (number? A) (zero? A))
            (and (number? B) (zero? B)))
        0
        (and (number? A) (= A 1)) B
        (and (number? B) (= B 1)) A
        (and (number? A) (number? B)) (* A B)
        true (list (quote TIMES) A B)))

;; [Repair R03: DATA_MODEL] False cognate `atom` (mutable ref constructor in
;; Clojure, NOT atomicity predicate) repaired to `(not (seq? EXPR))`.
;; [Repair R04: STDLIB_API] Removed `third` (`CADDR`) repaired to `(nth EXPR 2)`.
(defn DERIV [EXPR VAR]
  (cond (number? EXPR) 0
        (not (seq? EXPR))
        (cond (= EXPR VAR) 1
              true 0)
        (= (first EXPR) (quote PLUS))
        (MAKE-SUM (DERIV (second EXPR) VAR)
                  (DERIV (nth EXPR 2) VAR))
        (= (first EXPR) (quote TIMES))
        (MAKE-SUM (MAKE-PROD (second EXPR) (DERIV (nth EXPR 2) VAR))
                  (MAKE-PROD (DERIV (second EXPR) VAR) (nth EXPR 2)))
        true (quote ERR-OP)))

;; [Repair R05: DATA_MODEL] No dotted pairs in Clojure: alist entries are 2-elem
;; lists `(list k v)`, so `(second ENTRY)` replaces `(rest ENTRY)`.
(defn LOOKUP [VAR ENV]
  ((fn [ENTRY]
     (cond (empty? ENTRY) 0
           true (second ENTRY)))
   (ASSOC-LIST VAR ENV)))

(defn EVAL-EXPR [EXPR ENV]
  (cond (number? EXPR) EXPR
        (not (seq? EXPR)) (LOOKUP EXPR ENV)
        (= (first EXPR) (quote PLUS))
        (+ (EVAL-EXPR (second EXPR) ENV)
           (EVAL-EXPR (nth EXPR 2) ENV))
        (= (first EXPR) (quote TIMES))
        (* (EVAL-EXPR (second EXPR) ENV)
           (EVAL-EXPR (nth EXPR 2) ENV))
        true 0))

;; Preserves LISP 1.5's immediately invoked `fn` structure (no `let` rewrite).
((fn [E1 ENV1 E2 ENV2]
   ((fn [DE1 DE2X DE2Y]
      ;; COMPARE: E1-DERIV
      (prn (list (quote COMPARE) (quote E1-DERIV) DE1))
      ;; COMPARE: E1-VAL
      (prn (list (quote COMPARE) (quote E1-VAL) (EVAL-EXPR E1 ENV1)))
      ;; COMPARE: E1-DVAL
      (prn (list (quote COMPARE) (quote E1-DVAL) (EVAL-EXPR DE1 ENV1)))
      ;; COMPARE: E2-VAL
      (prn (list (quote COMPARE) (quote E2-VAL) (EVAL-EXPR E2 ENV2)))
      ;; COMPARE: E2-DX-VAL
      (prn (list (quote COMPARE) (quote E2-DX-VAL) (EVAL-EXPR DE2X ENV2)))
      ;; COMPARE: E2-DY-VAL
      (prn (list (quote COMPARE) (quote E2-DY-VAL) (EVAL-EXPR DE2Y ENV2)))
      (newline))
    (DERIV E1 (quote X))
    (DERIV E2 (quote X))
    (DERIV E2 (quote Y))))
 (quote (PLUS (TIMES 3 (TIMES X X)) (PLUS (TIMES 2 X) 5)))
 ;; [Repair R05: DATA_MODEL] `(list (quote X) 4)` replaces dotted `(cons 'X 4)`.
 (list (list (quote X) 4))
 (quote (TIMES (PLUS X Y) (PLUS X 2)))
 (list (list (quote X) 3) (list (quote Y) 5)))
