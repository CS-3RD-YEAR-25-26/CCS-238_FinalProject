# P2: Asymmetric Stackful Coroutine vs. Stackless Sequence Generator

**Comparative Analysis Topics:** Names, Scope, and Lifetime (Group A — Section 3.1) & Concurrency (Group B — Section 3.4)

This pair implements an infinite Fibonacci generator in both languages to contrast Simula 67's fused class-as-coroutine architecture (`detach`/`call`, public attribute `f.cur`, heap-reachability lifetime) against Kotlin's decoupled, compiler-rewritten stackless `sequence` builder (`yield`, encapsulated `Iterator<Int>` state).

---

## Files in This Directory

| File | Language | Purpose |
| :--- | :--- | :--- |
| `simula/fib.sim` | Simula 67 | Heap-allocated `class Fib` acting simultaneously as persistent data record (`cur`) and stackful asymmetric coroutine (`detach`/`call`) |
| `kotlin/Fib.kt` | Kotlin | Stackless `sequence { yield(a) }` builder compiled into a `Continuation` state machine under `@RestrictsSuspension` |

---

## How to Run

### Simula 67 (GNU Cim 5.1)
```bash
cd 02-generator/simula
cim fib.sim && ./fib
```

### Kotlin (Gradle 9.9.3 / Kotlin 2.2.20 — from Repository Root)
```bash
./gradlew runP2
```

---

## Verified Outputs

### Simula 67 (`fib.sim`)
```text
   0   1   1   2   3   5   8  13  21  34
```

### Kotlin (`Fib.kt`)
```text
> Task :runP2
[0, 1, 1, 2, 3, 5, 8, 13, 21, 34]
```

---

## Key Construct Highlights

- **Simula 67 (`f :- new Fib;`):** Instantiating `Fib` immediately executes its class body up to the first `detach`, leaving `f.cur = 0` and preserving the activation frame on the garbage-collected heap. Each `call(f)` resumes execution immediately after `detach`, and dropping the last reference to `f` silently abandons the suspended coroutine without running cleanup code.
- **Kotlin (`sequence` / `yield`):** The producer's local variables (`a`, `b`, `t`) are hidden inside a compiler-generated state machine implementing `Iterator<Int>`. Consumers pull values lazily via `.take(10).toList()` without direct access to internal state.