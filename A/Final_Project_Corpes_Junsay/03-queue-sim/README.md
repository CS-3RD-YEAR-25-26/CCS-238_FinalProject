# P3: Discrete-Event Queueing Simulation (Simula `Simulation` vs. Kotlin Virtual & Real Time)

**Comparative Analysis Topics:** Names, Scope, and Lifetime (Group A — Section 3.1) & Concurrency and Exceptions (Group B — Section 3.4)

This pair models a single-server queueing system with five customers arriving every **3 time units** and requiring **4 time units** of service (producing customer wait times of `0, 1, 2, 3, 4` units). It compares Simula 67's built-in `Simulation` class (`Process`, `hold`, `passivate`, `activate`, and runtime `qua` downcasts) against Kotlin's structured `CoroutineScope`, `Channel<Int>`, virtual-time `runTest` (`StandardTestDispatcher`), and wall-clock `runBlocking`.

---

## Files in This Directory

| File | Language | Purpose |
| :--- | :--- | :--- |
| `simula/queue.sim` | Simula 67 | Discrete-event simulation using `Simulation`, `Process` subclasses (`Customer`, `Server`, `Arrivals`), `Simset` (`Head`), and `qua` |
| `kotlin/Queue.kt` | Kotlin | Virtual-time simulation using `kotlinx.coroutines.test.runTest`, `currentTime`, and `Channel<Int>` (skips 23 simulated seconds instantaneously) |
| `kotlin/QueueReal.kt` | Kotlin | Wall-clock comparison variant using `runBlocking<Unit>` and real millisecond delays (~23 seconds of wall-clock wait) |

---

## How to Run

### Simula 67 (GNU Cim 5.1)
```bash
cd 03-queue-sim/simula
cim queue.sim && ./queue
```

### Kotlin (Gradle 9.9.3 / Kotlin 2.2.20 — from Repository Root)
```bash
# Virtual-time simulation (runTest / StandardTestDispatcher)
./gradlew runP3

# Wall-clock simulation (runBlocking — takes ~23 seconds of real time)
./gradlew runP3Real
```

---

## Verified Output (15-Line Trace)

All three executions (`queue.sim`, `Queue.kt` via `runTest`, and the local WSL2 run of `QueueReal.kt` via `runBlocking`) produced the exact 15-line trace below:

```text
t= 3 arrive 1
t= 3 start 1
t= 6 arrive 2
t= 7 done 1
t= 7 start 2
t= 9 arrive 3
t=11 done 2
t=11 start 3
t=12 arrive 4
t=15 done 3
t=15 start 4
t=15 arrive 5
t=19 done 4
t=19 start 5
t=23 done 5
```

---

## Compiler & Scheduling Notes

- **Simultaneous events at `t = 15`:** Both Simula's sequencing set (`queue.sim`) and Kotlin's `StandardTestDispatcher` (`Queue.kt`) deterministically resolve the tie at `t = 15` as `done 3` -> `start 4` -> `arrive 5` because `Server` scheduled its `t = 15` completion at `t = 11` (`hold(4)` / `delay(4_000)`), ahead of `Arrivals` scheduling Customer 5 at `t = 12` (`hold(3)` / `delay(3_000)`). By contrast, wall-clock `runBlocking` relies on OS timers and cannot guarantee tie-breaking order across varying system loads.
- **Simula identifier collision:** The server-availability flag is named `srvfree` instead of `idle`, because `Process` already defines a built-in boolean procedure named `idle`.
- **Kotlin entry-point inference & opt-in warning:** `QueueReal.kt` explicitly specifies `runBlocking<Unit>` because omitting `<Unit>` infers a `Job` return type from the final `launch`, which is not a valid JVM `main` signature. In `Queue.kt`, reading `currentTime` in `kotlinx-coroutines-test 1.11.0` emits an `@ExperimentalCoroutinesApi` opt-in compiler warning without affecting execution.