;; code/clojure/literal/p02_records.clj
;; Stage B minimally repaired literal transliteration of code/lisp/p02_records.lisp
;; Derived from data/translation/stage_a/p02_records.clj with ONLY minimal repairs
;; logged in data/translation/repairs.csv (R07-R13). Preserves LISP 1.5 structure
;; (alist records, MAPLIST tail-sublist iteration, immediately invoked `fn`).

;; [Repair R09: DATA_MODEL] Minimal alist lookup helper replacing LISP 1.5 ASSOC
;; (clojure.core/assoc is a false cognate) on 2-element list pairs (no dotted pairs).
(defn ASSOC-LIST [KEY ALIST]
  (cond (empty? ALIST) nil
        (= (first (first ALIST)) KEY) (first ALIST)
        true (ASSOC-LIST KEY (rest ALIST))))

;; [Repair R10: STDLIB_API] Minimal MAPLIST helper (absent in clojure.core),
;; applying F to successive tail sublists just like LISP 1.5 / CL MAPLIST.
(defn MAPLIST [F XS]
  (cond (empty? XS) nil
        true (cons (F XS) (MAPLIST F (rest XS)))))

;; [Repair R07: SYNTAX] Vector param brackets [ID GRP SCORE].
;; [Repair R09: DATA_MODEL] 2-element lists replace dotted pairs `(cons k v)`.
(defn MAKE-REC [ID GRP SCORE]
  (list (list (quote ID) ID)
        (list (quote GRP) GRP)
        (list (quote SCORE) SCORE)))

(defn REC-FIELD [KEY REC]
  (second (ASSOC-LIST KEY REC)))

;; [Repair R11: SCOPING_BINDING] Removed Lisp-2 `(FUNCTION ...)` wrapper;
;; Clojure is Lisp-1 so `(fn ...)` evaluates directly to a function value.
(defn CURVE-ALL [RECS BONUS]
  (MAPLIST
   (fn [TAIL]
     ((fn [R]
        (MAKE-REC (REC-FIELD (quote ID) R)
                  (REC-FIELD (quote GRP) R)
                  (min 100 (+ (REC-FIELD (quote SCORE) R) BONUS))))
      (first TAIL)))
   RECS))

;; [Repair R08: SYNTAX] Flat `cond` pairs.
;; [Repair R12: SCOPING_BINDING] Removed Lisp-2 `FUNCALL`: invoke `(PRED ...)` directly.
(defn FILTER-RECS [PRED RECS]
  (cond (empty? RECS) nil
        (PRED (first RECS))
        (cons (first RECS) (FILTER-RECS PRED (rest RECS)))
        true (FILTER-RECS PRED (rest RECS))))

;; [Repair R13: CONTROL_FLOW] Clojure removed PROG/GO/SETQ/RETURN (unstructured
;; jumps and mutable locals). Minimally repaired 1-to-1 into immutable `loop`/`recur`
;; over the exact same state variables (CUR, CNT, TOTAL, LOW, HIGH, TOP-ID).
(defn SUMMARIZE-PROG [RECS]
  (loop [CUR RECS
         CNT 0
         TOTAL 0
         LOW 999
         HIGH -1
         TOP-ID (quote NONE)]
    (cond (empty? CUR)
          ((fn [MEAN]
             (list CNT TOTAL MEAN LOW HIGH TOP-ID))
           (cond (zero? CNT) 0
                 true (quot TOTAL CNT)))
          ;; [Repair R14: SCOPING_BINDING] Unlike 1962 LISP 1.5/Scheme where `let`
          ;; is pure sugar for `((fn [x] ...) val)`, in Clojure `fn` captures
          ;; `recur` as a new target, so `let` is required inside `loop`/`recur`.
          true
          (let [R  (first CUR)
                SC (REC-FIELD (quote SCORE) R)]
            (recur (rest CUR)
                   (inc CNT)
                   (+ TOTAL SC)
                   (cond (< SC LOW) SC true LOW)
                   (cond (> SC HIGH) SC true HIGH)
                   (cond (> SC HIGH) (REC-FIELD (quote ID) R) true TOP-ID))))))

(defn GROUP-SUM [GRP-TAG RECS]
  (cond (empty? RECS) 0
        (= (REC-FIELD (quote GRP) (first RECS)) GRP-TAG)
        (+ (REC-FIELD (quote SCORE) (first RECS))
           (GROUP-SUM GRP-TAG (rest RECS)))
        true (GROUP-SUM GRP-TAG (rest RECS))))

;; Preserves LISP 1.5's nested immediately invoked `fn` driver (no `let` rewrite).
((fn [RAW]
   ((fn [CURVED]
      ((fn [PASSING]
         ;; COMPARE: PASS-COUNT-SUMMARY
         (prn (list (quote COMPARE)
                    (quote SUMMARY)
                    (SUMMARIZE-PROG PASSING)))
         ;; COMPARE: GROUP-A-SUM
         (prn (list (quote COMPARE)
                    (quote GROUP-A-SUM)
                    (GROUP-SUM (quote A) PASSING)))
         ;; COMPARE: GROUP-B-SUM
         (prn (list (quote COMPARE)
                    (quote GROUP-B-SUM)
                    (GROUP-SUM (quote B) PASSING)))
         (newline))
       (FILTER-RECS
        (fn [R] (not (< (REC-FIELD (quote SCORE) R) 70)))
        CURVED)))
    (CURVE-ALL RAW 5)))
 (list (MAKE-REC (quote S1) (quote A) 72)
       (MAKE-REC (quote S2) (quote B) 91)
       (MAKE-REC (quote S3) (quote A) 58)
       (MAKE-REC (quote S4) (quote B) 84)
       (MAKE-REC (quote S5) (quote A) 95)
       (MAKE-REC (quote S6) (quote B) 67)))
