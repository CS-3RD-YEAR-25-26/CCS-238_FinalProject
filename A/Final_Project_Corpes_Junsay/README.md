# One Object, Two Jobs: Fused State and Control in Simula 67 and Their Separation in Kotlin

**Course:** CCS 238 — Programming Languages\
**Author(s):** Vincent Corpes Jr. & Myrrhea Belle B. Junsay (BSCS4A-AI)

This repository contains the companion programs supporting the comparative term paper *"One Object, Two Jobs: Fused State and Control in Simula 67 and Their Separation in Kotlin."* The codebase comprises **14 source files** organized into four paired programs (**P1–P4**) exercising names and lifetimes, data types and nullability, object-oriented programming, and concurrency with exception/cancellation semantics.

## Repository Structure

| Program | Directory | Simula 67 Files | Kotlin Files | Concepts Exercised | 
| ----- | ----- | ----- | ----- | ----- | 
| **P1** | `01-shapes/` | `simula/shapes.sim`  `simula/leak.sim` | `kotlin/Shapes.kt`  `kotlin/Leak.kt`  `kotlin/FinalErr.kt`  `kotlin/SealedErr.kt` | Prefix inheritance, opt-in `virtual`, silent hiding, `inner` vs. `final`-by-default, `sealed`/`when`, `by` delegation, init-order hazards | 
| **P2** | `02-generator/` | `simula/fib.sim` | `kotlin/Fib.kt` | Stackful coroutines (`detach`/`call`), exposed state (`f.cur`), reachability lifetime vs. stackless `sequence`/`yield` | 
| **P3** | `03-queue-sim/` | `simula/queue.sim` | `kotlin/Queue.kt`  `kotlin/QueueReal.kt` | Built-in `Simulation`/`Process`/`hold`/`passivate` vs. structured `Channel` + virtual-time `runTest` & real-time `runBlocking` | 
| **P4** | `04-null-refs/` | `simula/nullref.sim` | `kotlin/NullRef.kt`  `kotlin/NullRefBad.kt`\* | Unchecked `none` runtime termination vs. first-class nullability (`T` vs. `T?`) and flow-sensitive smart casts | 

*\*Intentional compile-error files demonstrating static rejection by the Kotlin compiler.*

## Verified Toolchain & Environment

All 14 source files were compiled and verified locally on Ubuntu under WSL2:

| Component | Verified Version / Configuration | 
| ----- | ----- | 
| **Simula 67 Compiler** | GNU Cim 5.1 (`cim-5.1-x86_64-unknown-linux-gnu`), native 64-bit build (implements Standard Simula, SS 636114, 1986) | 
| **Backend C Compiler** | `gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0` (invoked automatically by `cim` with `-std=gnu89`) | 
| **Kotlin JVM Plugin** | `org.jetbrains.kotlin.jvm` version `2.2.20` (configured in `build.gradle.kts`) | 
| **Build Tool** | Gradle `9.9.3` (embedded Gradle Kotlin DSL runtime: `2.4.21`) | 
| **Java Runtime (JDK)** | OpenJDK `21.0.13.1` (`/usr/lib/jvm/java-21-openjdk-amd64`) | 
| **Coroutines Libraries** | `kotlinx-coroutines-core:1.11.0`, `kotlinx-coroutines-test:1.11.0` | 
| **OS / Kernel** | Ubuntu Linux on WSL2 (`Linux 6.18.58.1-microsoft-standard-WSL2 x86_64`) | 

## Quick Start: Running All Programs

### 1. Simula 67 Programs (GNU Cim 5.1)

Run each Simula program from the repository root:

```
# P1: Shape hierarchy, virtual dispatch, inner, and initialization-order hazard
(cd 01-shapes/simula && cim shapes.sim && ./shapes && cim leak.sim && ./leak)

# P2: Asymmetric stackful Fibonacci coroutine
(cd 02-generator/simula && cim fib.sim && ./fib)

# P3: Discrete-event single-server queue simulation
(cd 03-queue-sim/simula && cim queue.sim && ./queue)

# P4: Unchecked none dereference (expected runtime termination at line 13)
(cd 04-null-refs/simula && cim nullref.sim && ./nullref)

```

*(Note: `cim` emits an informational GCC warning regarding implicit declaration of `exit` on GCC 13+; this is standard GNU Cim C-codegen behavior and does not affect execution.)*

### 2. Kotlin Programs (Gradle 9.9.3 / Kotlin 2.2.20)

All Kotlin programs and intentional compile-error checks are wired as Gradle tasks in the root `build.gradle.kts`. Run from the repository root:

```
# P1: Sealed hierarchy, interface delegation, and initialization-order hazard
./gradlew runP1 runP1Leak

# P1: Intentional compile-time error checks (expected to FAIL compilation)
./gradlew compileCheckP1FinalErrKotlin compileCheckP1SealedErrKotlin --continue

# P2: Stackless Fibonacci sequence generator
./gradlew runP2

# P3: Virtual-time queue simulation (runTest / StandardTestDispatcher)
./gradlew runP3

# P3: Wall-clock queue simulation (runBlocking — takes ~23 seconds of real time)
./gradlew runP3Real

# P4: Null-safe linked list sum (smart cast)
./gradlew runP4

# P4: Intentional compile-time nullable dereference check (expected to FAIL compilation)
./gradlew compileCheckP4NullRefBadKotlin

```

> **WSL2 Memory Note:** The root `gradle.properties` caps JVM heap usage (`-Xmx1024m`) and disables persistent daemons (`org.gradle.daemon=false`) to keep Gradle lightweight inside WSL2 environments.

## Per-Program Documentation

See each subdirectory's `README.md` for construct-level explanations and exact verified outputs:

* [`01-shapes/README.md`](01-shapes/README.md)

* [`02-generator/README.md`](02-generator/README.md)

* [`03-queue-sim/README.md`](03-queue-sim/README.md)

* [`04-null-refs/README.md`](04-null-refs/README.md)