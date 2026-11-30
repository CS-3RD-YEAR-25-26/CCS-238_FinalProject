;; code/lisp/p03_ledger.lisp
;; Problem 3: Stateful Account Ledger, Snapshot Aliasing, and Defensive COPY
;; Dialect: 1962 LISP 1.5 subset executed on SBCL (checked by subset_check.py).
;; Demonstrates 1962 in-place cons-cell mutation (`RPLACD`, Manual pp. 41, 58),
;; the silent snapshot-aliasing bug caused by shared mutable cells, and O(n)
;; defensive deep cloning (`COPY-TREE`, departure for LISP 1.5 `COPY`, p. 62).
;; Single-threaded execution only: 1962 LISP 1.5 had no concurrency primitives.

;; Build a fresh mutable alist on the heap (never mutate a quoted constant).
(DEFUN MAKE-LEDGER ()
  (LIST (CONS (QUOTE ALICE) 1000)
        (CONS (QUOTE BOB) 500)
        (CONS (QUOTE CAROL) 250)))

;; Read current balance for account symbol via O(n) alist lookup.
(DEFUN GET-BAL (LEDGER ACCT)
  ((LAMBDA (CELL)
     (COND ((NULL CELL) 0)
           (T (CDR CELL))))
   (ASSOC ACCT LEDGER)))

;; Destructive in-place update using RPLACD (Manual pp. 41, 58).
;; Mutating the CDR pointer of the cons cell updates every variable aliasing
;; that cell, making historical snapshots silently corrupt unless deep-copied.
(DEFUN SET-BAL! (LEDGER ACCT NEW-VAL)
  ((LAMBDA (CELL)
     (COND ((NULL CELL) NIL)
           (T (RPLACD CELL NEW-VAL))))
   (ASSOC ACCT LEDGER)))

;; Apply one transaction: (DEPOSIT ACCT AMT), (WITHDRAW ACCT AMT), or
;; (TRANSFER FROM TO AMT) by mutating the shared ledger in place.
(DEFUN APPLY-TX! (LEDGER TX)
  (COND ((EQ (CAR TX) (QUOTE DEPOSIT))
         (SET-BAL! LEDGER (CADR TX)
                   (+ (GET-BAL LEDGER (CADR TX)) (CADDR TX))))
        ((EQ (CAR TX) (QUOTE WITHDRAW))
         (SET-BAL! LEDGER (CADR TX)
                   (- (GET-BAL LEDGER (CADR TX)) (CADDR TX))))
        ((EQ (CAR TX) (QUOTE TRANSFER))
         (SET-BAL! LEDGER (CADR TX)
                   (- (GET-BAL LEDGER (CADR TX)) (CAR (CDDDR TX))))
         (SET-BAL! LEDGER (CADDR TX)
                   (+ (GET-BAL LEDGER (CADDR TX)) (CAR (CDDDR TX)))))
        (T NIL)))

;; Imperative batch runner using PROG/GO/SETQ (Manual §V, pp. 29-30).
(DEFUN APPLY-BATCH! (LEDGER TXS)
  (PROG (CUR)
    (SETQ CUR TXS)
   NEXT-TX
    (COND ((NULL CUR) (RETURN LEDGER)))
    (APPLY-TX! LEDGER (CAR CUR))
    (SETQ CUR (CDR CUR))
    (GO NEXT-TX)))

;; Extract ordered balance tuple (ALICE BOB CAROL TOTAL) for comparison.
(DEFUN SUMMARY-TUPLE (LEDGER)
  ((LAMBDA (A B C)
     (LIST A B C (+ A (+ B C))))
   (GET-BAL LEDGER (QUOTE ALICE))
   (GET-BAL LEDGER (QUOTE BOB))
   (GET-BAL LEDGER (QUOTE CAROL))))

;; Main driver demonstrating aliasing corruption vs. defensive COPY-TREE.
(PROG (LEDGER NAIVE-SNAP SAFE-SNAP BATCH1 BATCH2)
  (SETQ LEDGER (MAKE-LEDGER))
  (SETQ BATCH1
        (QUOTE ((DEPOSIT ALICE 200)
                (TRANSFER ALICE BOB 350)
                (WITHDRAW CAROL 50))))
  (SETQ BATCH2
        (QUOTE ((TRANSFER BOB CAROL 300)
                (DEPOSIT CAROL 100)
                (WITHDRAW ALICE 150))))

  ;; Execute Batch 1 in place.
  (APPLY-BATCH! LEDGER BATCH1)
  ;; Naive snapshot copies only the top-level pointer (O(1), aliased!).
  (SETQ NAIVE-SNAP LEDGER)
  ;; Defensive snapshot deep-clones every cons cell (O(n), LISP 1.5 COPY p. 62).
  (SETQ SAFE-SNAP (COPY-TREE LEDGER))

  ;; Execute Batch 2 in place: silently mutates NAIVE-SNAP through shared cells!
  (APPLY-BATCH! LEDGER BATCH2)

  ;; COMPARE: SNAP1-SAFE
  (PRINT (LIST (QUOTE COMPARE) (QUOTE SNAP1-SAFE) (SUMMARY-TUPLE SAFE-SNAP)))
  ;; COMPARE: FINAL-LEDGER
  (PRINT (LIST (QUOTE COMPARE) (QUOTE FINAL-LEDGER) (SUMMARY-TUPLE LEDGER)))
  ;; Diagnostic (LISP-only): shows NAIVE-SNAP was corrupted to Batch 2 values!
  (PRINT (LIST (QUOTE DIAG-NAIVE-SNAP-CORRUPTED) (SUMMARY-TUPLE NAIVE-SNAP)))
  (TERPRI))
