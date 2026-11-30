; Author: Luis Rafael L. Ajoc
; Lisp demo script for functional programming
; This script demonstrates concurrency using the Lisp language
; Compiler used: SBCL compiler

; Requires the Bordeaux-Threads library
; Four threads each perform 100,000 increments on one shared counter.
; The mutex prevents lost updates when threads modify that shared value.

(asdf:load-system :bordeaux-threads)

(defparameter workers 4)
(defparameter increments-per-worker 100000)
(defparameter counter 0)
(defparameter counter-lock (bordeaux-threads:make-lock "counter lock"))

(let ((threads
        (loop repeat workers
              collect
              (bordeaux-threads:make-thread
               (lambda ()
                 (loop repeat increments-per-worker do
                   (bordeaux-threads:with-lock-held (counter-lock)
                     (incf counter))))))))
  (dolist (thread threads)
    (bordeaux-threads:join-thread thread)))

(format t "Workers: ~d~%Increments per worker: ~d~%Total: ~d~%"
        workers increments-per-worker counter)
