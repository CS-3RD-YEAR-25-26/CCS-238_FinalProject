;; code/clojure/idiomatic/p02_records.clj
;; Problem 2: Record Processing Pipeline (`->>` Lazy Seqs + `loop`/`recur`)
;; Dialect: Idiomatic Clojure 1.12 on the JVM.
;; Contrasts Clojure's persistent keyword maps, lazy sequence threading `->>`,
;; Lisp-1 first-class functions (no `funcall`), and stack-safe `loop`/`recur`
;; against LISP 1.5's alists, `MAPLIST`, and imperative `PROG`/`GO`/`SETQ`.

(defn curve-score
  "Pure record transform using `update` on an immutable hash map: returns a
   structurally shared map with `:score` increased by `bonus` (capped at 100)."
  [bonus rec]
  (update rec :score #(min 100 (+ % bonus))))

(defn summarize-loop
  "Computes (CNT TOTAL MEAN LOW HIGH TOP-ID) using Clojure's `loop`/`recur`
   instead of LISP 1.5's mutable `PROG`/`GO`/`SETQ`. Because the JVM lacks
   general tail-call optimization, `recur` makes constant-space looping explicit
   and compiler-verified while keeping all loop bindings immutable."
  [recs]
  (loop [cur    (seq recs)
         cnt    0
         total  0
         low    999
         high   -1
         top-id 'NONE]
    (if-not cur
      (let [mean (if (zero? cnt) 0 (quot total cnt))]
        (list cnt total mean low high top-id))
      (let [{:keys [id score]} (first cur)
            better? (> score high)]
        (recur (next cur)
               (inc cnt)
               (+ total score)
               (min score low)
               (if better? score high)
               (if better? id top-id))))))

(defn group-sum
  "Higher-order pipeline using thread-last `->>` and keyword-as-function
   `(:grp %)` / `:score` lookup (merged into Clojure's `IFn` protocol)."
  [grp-tag recs]
  (->> recs
       (filter #(= (:grp %) grp-tag))
       (map :score)
       (reduce + 0)))

;; Vector of persistent keyword maps replaces LISP 1.5's list of dotted alists.
(let [raw [{:id 'S1 :grp 'A :score 72}
           {:id 'S2 :grp 'B :score 91}
           {:id 'S3 :grp 'A :score 58}
           {:id 'S4 :grp 'B :score 84}
           {:id 'S5 :grp 'A :score 95}
           {:id 'S6 :grp 'B :score 67}]
      ;; Lazy sequence pipeline: `partial` + `map` + `filter` replace LISP 1.5's
      ;; `MAPLIST` and explicit Lisp-2 `FUNCALL` recursion.
      passing (->> raw
                   (map (partial curve-score 5))
                   (filter #(>= (:score %) 70)))]
  ;; COMPARE: PASS-COUNT-SUMMARY
  (prn (list 'COMPARE 'SUMMARY (summarize-loop passing)))
  ;; COMPARE: GROUP-A-SUM
  (prn (list 'COMPARE 'GROUP-A-SUM (group-sum 'A passing)))
  ;; COMPARE: GROUP-B-SUM
  (prn (list 'COMPARE 'GROUP-B-SUM (group-sum 'B passing))))
