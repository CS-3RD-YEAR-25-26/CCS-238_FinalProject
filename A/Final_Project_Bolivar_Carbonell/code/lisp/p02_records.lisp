;; code/lisp/p02_records.lisp
;; Problem 2: Record Processing Pipeline (MAPLIST + PROG/GO/SETQ Imperative Loop)
;; Dialect: 1962 LISP 1.5 subset executed on SBCL (checked by subset_check.py).
;; Documented SBCL departures: DEFUN (D2), FUNCALL/MAPLIST arg order (D4),
;; symbolic +, <, 1+, TRUNCATE (D5), and ; comments (D6).

;; Construct a single symbolic record as a dotted-pair association list:
;; ((ID . S1) (GRP . A) (SCORE . 72)). LISP 1.5 had no structs, hash maps,
;; or strings, so records were built from CONS pairs and symbol atoms.
(DEFUN MAKE-REC (ID GRP SCORE)
  (LIST (CONS (QUOTE ID) ID)
        (CONS (QUOTE GRP) GRP)
        (CONS (QUOTE SCORE) SCORE)))

;; Field accessor via O(n) linear alist scan (Manual p. 12).
(DEFUN REC-FIELD (KEY REC)
  (CDR (ASSOC KEY REC)))

;; Curve every record's score by +5 capped at 100 using MAPLIST + FUNCTION.
;; Historical note (departure D4): 1962 LISP 1.5 MAPLIST[list; fn] took the
;; list FIRST (Manual pp. 20, 63), whereas Common Lisp (MAPLIST fn list) flipped
;; the argument order; both pass successive tail sublists, so (CAR TAIL)
;; extracts each record.
(DEFUN CURVE-ALL (RECS BONUS)
  (MAPLIST
   (FUNCTION
    (LAMBDA (TAIL)
      ((LAMBDA (R)
         (MAKE-REC (REC-FIELD (QUOTE ID) R)
                   (REC-FIELD (QUOTE GRP) R)
                   (MIN 100 (+ (REC-FIELD (QUOTE SCORE) R) BONUS))))
       (CAR TAIL))))
   RECS))

;; Recursive filter keeping records with SCORE >= MIN-SCORE.
;; LISP 1.5 had only LESSP/GREATERP (no >=), so >= is expressed as (NOT (< ...)).
;; Also demonstrates higher-order predicate passing via FUNCALL (departure D4:
;; CL's Lisp-2 split requires FUNCALL where 1962 LISP 1.5 wrote (PRED X)).
(DEFUN FILTER-RECS (PRED RECS)
  (COND ((NULL RECS) NIL)
        ((FUNCALL PRED (CAR RECS))
         (CONS (CAR RECS) (FILTER-RECS PRED (CDR RECS))))
        (T (FILTER-RECS PRED (CDR RECS)))))

;; Compute summary statistics (COUNT SUM MEAN MIN MAX TOP-ID) using LISP 1.5's
;; PROG feature (Manual §V, pp. 29-30): Algol-like local program variables
;; initialized to NIL, mutated with SETQ, looped via atomic tag LOOP-TOP and
;; unstructured GO, and exited via RETURN.
(DEFUN SUMMARIZE-PROG (RECS)
  (PROG (CUR R SC CNT TOTAL LOW HIGH TOP-ID MEAN)
    (SETQ CUR RECS)
    (SETQ CNT 0)
    (SETQ TOTAL 0)
    (SETQ LOW 999)
    (SETQ HIGH -1)
    (SETQ TOP-ID (QUOTE NONE))
   LOOP-TOP
    (COND ((NULL CUR)
           (SETQ MEAN (COND ((ZEROP CNT) 0)
                            ;; TRUNCATE matches LISP 1.5 fixed-point QUOTIENT
                            ;; integer division (Manual p. 26; departure D5).
                            (T (TRUNCATE TOTAL CNT))))
           (RETURN (LIST CNT TOTAL MEAN LOW HIGH TOP-ID))))
    (SETQ R (CAR CUR))
    (SETQ SC (REC-FIELD (QUOTE SCORE) R))
    (SETQ CNT (1+ CNT))
    (SETQ TOTAL (+ TOTAL SC))
    (COND ((< SC LOW) (SETQ LOW SC)))
    (COND ((> SC HIGH)
           (SETQ HIGH SC)
           (SETQ TOP-ID (REC-FIELD (QUOTE ID) R))))
    (SETQ CUR (CDR CUR))
    (GO LOOP-TOP)))

;; Sum scores for a specific group tag using structural recursion.
(DEFUN GROUP-SUM (GRP-TAG RECS)
  (COND ((NULL RECS) 0)
        ((EQ (REC-FIELD (QUOTE GRP) (CAR RECS)) GRP-TAG)
         (+ (REC-FIELD (QUOTE SCORE) (CAR RECS))
            (GROUP-SUM GRP-TAG (CDR RECS))))
        (T (GROUP-SUM GRP-TAG (CDR RECS)))))

;; Main driver using nested LAMBDA for local bindings (no LET in 1962 LISP 1.5).
((LAMBDA (RAW)
   ((LAMBDA (CURVED)
      ((LAMBDA (PASSING)
         ;; COMPARE: PASS-COUNT-SUMMARY
         (PRINT (LIST (QUOTE COMPARE)
                      (QUOTE SUMMARY)
                      (SUMMARIZE-PROG PASSING)))
         ;; COMPARE: GROUP-A-SUM
         (PRINT (LIST (QUOTE COMPARE)
                      (QUOTE GROUP-A-SUM)
                      (GROUP-SUM (QUOTE A) PASSING)))
         ;; COMPARE: GROUP-B-SUM
         (PRINT (LIST (QUOTE COMPARE)
                      (QUOTE GROUP-B-SUM)
                      (GROUP-SUM (QUOTE B) PASSING)))
         (TERPRI))
       (FILTER-RECS
        (FUNCTION (LAMBDA (R) (NOT (< (REC-FIELD (QUOTE SCORE) R) 70))))
        CURVED)))
    (CURVE-ALL RAW 5)))
 (LIST (MAKE-REC (QUOTE S1) (QUOTE A) 72)
       (MAKE-REC (QUOTE S2) (QUOTE B) 91)
       (MAKE-REC (QUOTE S3) (QUOTE A) 58)
       (MAKE-REC (QUOTE S4) (QUOTE B) 84)
       (MAKE-REC (QUOTE S5) (QUOTE A) 95)
       (MAKE-REC (QUOTE S6) (QUOTE B) 67)))
