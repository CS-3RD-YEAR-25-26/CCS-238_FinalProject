# P1: Shape Hierarchies, Dispatch, and Initialization-Order Hazards

**Comparative Analysis Topic:** Object-Oriented Programming (Group B — Section 3.3)

This pair contrasts Simula 67's prefix-based inheritance, opt-in `virtual:` dispatch, silent non-virtual hiding, and `inner` outside-in control flow against Kotlin's `final`-by-default classes/members, `sealed` algebraic hierarchies with exhaustive `when` matching, and interface delegation (`by`). Both languages are also tested on the shared constructor initialization-order hazard.

---

## Files in This Directory

| File | Language | Purpose |
| :--- | :--- | :--- |
| `simula/shapes.sim` | Simula 67 | Prefix inheritance (`Shape class Circle`), `virtual` dispatch (`area`), silent non-virtual hiding (`who`), and `inner` prefix wrapping (`Logged`/`Job`) |
| `simula/leak.sim` | Simula 67 | Premature `virtual` dispatch before `inner`, exposing uninitialized subclass state (`x = 0` before `x = 7`) |
| `kotlin/Shapes.kt` | Kotlin | `sealed interface Shape` with exhaustive `when`, plus interface delegation (`Loud : Greeter by g`) |
| `kotlin/Leak.kt` | Kotlin | Premature `open` method call from `Base.init`, printing `null` and triggering `NullPointerException` on a non-null `String` |
| `kotlin/FinalErr.kt` | Kotlin | *Intentional compile error:* overriding a `final`-by-default member (`greet`) |
| `kotlin/SealedErr.kt` | Kotlin | *Intentional compile error:* omitting a `Triangle` branch in an exhaustive `when` over a `sealed` hierarchy |

---

## How to Run

### Simula 67 (GNU Cim 5.1)
```bash
cd 01-shapes/simula
cim shapes.sim && ./shapes
cim leak.sim && ./leak
```

### Kotlin (Gradle 9.9.3 / Kotlin 2.2.20 — from Repository Root)
```bash
# Valid programs (Shapes.kt and Leak.kt)
./gradlew runP1 runP1Leak

# Intentional compile-error verification tasks (expected to fail)
./gradlew compileCheckP1FinalErrKotlin compileCheckP1SealedErrKotlin --continue
```

---

## Verified Outputs

### Simula 67 (`shapes.sim` and `leak.sim`)
```text
c: area =    3.14
Shape.who
enter working exit
```
```text
x = 0
x = 7
```

### Kotlin (`Shapes.kt` and `Leak.kt`)
```text
> Task :runP1
3.141592653589793
HI

> Task :runP1Leak
null
caught NullPointerException
```

### Kotlin Intentional Compile Errors (`FinalErr.kt` and `SealedErr.kt`)
```text
> Task :compileCheckP1FinalErrKotlin FAILED
e: .../01-shapes/kotlin/FinalErr.kt:7:5 'greet' in 'Base' is final and cannot be overridden.

> Task :compileCheckP1SealedErrKotlin FAILED
e: .../01-shapes/kotlin/SealedErr.kt:7:31 'when' expression must be exhaustive.Add the 'is Triangle' branch or an 'else' branch.
```

---

## Compiler & Language Notes

- **GNU Cim 5.1 `virtual:` syntax:** Standard Simula (SS 636114, 1986) as enforced by GNU Cim requires the full specification form (`virtual: procedure area is real procedure area; begin end;`) rather than the shorthand `virtual: real procedure area;`.
- **Reserved identifier collision:** `Shape` names its text parameter `nm` rather than `name`, because `name` is a reserved Simula parameter-passing keyword (call-by-name).
- **Semicolon-terminated comments:** Simula `!` comments terminate at the next `;`, not at newline.