;; code/clojure/idiomatic/p03_ledger.clj
;; Problem 3: Stateful Account Ledger, O(1) Persistent Snapshots, & Concurrency
;; Dialect: Idiomatic Clojure 1.12 on the JVM.
;; Contrasts Clojure's value/identity separation (immutable persistent HAMT map
;; inside an `atom` updated via CAS `swap!`) against LISP 1.5's in-place
;; `RPLACD` cons-cell mutation and O(n) defensive `COPY`.

(defn apply-tx
  "Pure value-to-value transition function: takes an immutable ledger map and a
   transaction vector/list, returning a new structurally shared map without
   mutating any existing snapshot."
  [ledger tx]
  (let [[op a1 a2 a3] tx]
    (case op
      DEPOSIT  (update ledger a1 + a2)
      WITHDRAW (update ledger a1 - a2)
      TRANSFER (-> ledger
                   (update a1 - a3)
                   (update a2 + a3))
      ledger)))

(defn apply-batch
  "Pure batch reducer folding `apply-tx` over a sequence of transactions."
  [ledger txs]
  (reduce apply-tx ledger txs))

(defn summary-tuple
  "Extracts ordered balance list (ALICE BOB CAROL TOTAL) matching LISP output."
  [ledger]
  (let [a (get ledger 'ALICE 0)
        b (get ledger 'BOB 0)
        c (get ledger 'CAROL 0)]
    (list a b c (+ a b c))))

;; Identity (`atom`) wraps an immutable value (persistent hash map).
;; Compare-and-swap `swap!` updates the reference atomically; dereferencing
;; `@ledger` captures an O(1) immutable snapshot immune to aliasing corruption.
(let [ledger (atom {'ALICE 1000 'BOB 500 'CAROL 250})
      batch1 '((DEPOSIT ALICE 200)
               (TRANSFER ALICE BOB 350)
               (WITHDRAW CAROL 50))
      batch2 '((TRANSFER BOB CAROL 300)
               (DEPOSIT CAROL 100)
               (WITHDRAW ALICE 150))]
  ;; Apply Batch 1 atomically and capture an O(1) uncorrupted snapshot.
  (swap! ledger apply-batch batch1)
  (let [snap1 @ledger]
    ;; Apply Batch 2 atomically: `snap1` remains completely unchanged!
    (swap! ledger apply-batch batch2)

    ;; COMPARE: SNAP1-SAFE
    (prn (list 'COMPARE 'SNAP1-SAFE (summary-tuple snap1)))
    ;; COMPARE: FINAL-LEDGER
    (prn (list 'COMPARE 'FINAL-LEDGER (summary-tuple @ledger)))

    ;; Clojure-only concurrency demonstration (absent in 1962 LISP 1.5):
    ;; 4 JVM threads concurrently apply 100 atomic transfers each via `swap!`.
    ;; Because maps are immutable and `swap!` retries on contention, the total
    ;; invariant (1850) holds with zero explicit locks and zero lost updates.
    (let [workers (doall
                   (for [_ (range 4)]
                     (future
                       (dotimes [_ 100]
                         (swap! ledger apply-tx '(TRANSFER ALICE BOB 1))))))]
      (doseq [w workers] @w)
      (prn (list 'DIAG-AFTER-400-CONCURRENT-TXS (summary-tuple @ledger)))
      (shutdown-agents))))
