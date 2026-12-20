# P4: Unchecked `none` Dereferencing vs. Static Null Safety and Smart Casts

**Comparative Analysis Topic:** Data Types and Type Systems (Group A — Section 3.2)

This pair demonstrates the practical consequence of treating null (`none`) as an inhabitant of every reference type in Simula 67 versus partitioning non-null (`Node`) and nullable (`Node?`) types in Kotlin with flow-sensitive smart casts.

## Files in This Directory

| File | Language | Purpose | 
| ----- | ----- | ----- | 
| `simula/nullref.sim` | Simula 67 | Allocates an uninitialized `ref(Node)` (defaulting to `none`) and dereferences `n.v := 1;`, compiling cleanly but terminating at runtime | 
| `kotlin/NullRef.kt` | Kotlin | Traverses a nullable linked list (`Node?`), narrowing `cur` to non-null `Node` via flow-sensitive smart cast (`while (cur != null)`) | 
| `kotlin/NullRefBad.kt` | Kotlin | *Intentional compile error:* attempts direct dereference `first.value = 1` on a `Node?` receiver without `?.` or `!!` | 

## How to Run

### Simula 67 (GNU Cim 5.1)

```
cd 04-null-refs/simula
cim nullref.sim && ./nullref

```

### Kotlin (Gradle 9.9.3 / Kotlin 2.2.20 — from Repository Root)

```
# Valid null-safe linked list sum (NullRef.kt)
./gradlew runP4

# Intentional compile-error verification task (expected to fail)
./gradlew compileCheckP4NullRefBadKotlin

```

## Verified Outputs

### Simula 67 (`nullref.sim` — Runtime Termination)

```
before

"nullref.sim", line 13: ./nullref: Inline: None object

```

### Kotlin (`NullRef.kt` and `NullRefBad.kt`)

```
> Task :runP4
6

> Task :compileCheckP4NullRefBadKotlin FAILED
e: .../04-null-refs/kotlin/NullRefBad.kt:5:10 Only safe (?.) or non-null asserted (!!.) calls are allowed on a nullable receiver of type 'Node?'.

```

## Compiler & Language Notes

* **Reserved identifier collision:** In `nullref.sim`, the integer attribute of `Node` is named `v` rather than `value`, because `value` is a Simula reserved keyword specifying call-by-value parameter passing.

* **Absence of exception handling:** Simula 67 has no `try`/`catch` mechanism; dereferencing `none` terminates the process immediately so the trailing `outtext("after")` never executes.