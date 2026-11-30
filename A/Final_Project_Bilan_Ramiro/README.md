# Final Project — Bilan Ramiro

This folder contains small Swift and Smalltalk programs comparing core programming-language concepts. The examples are organized by topic and, where applicable, present the same idea in both languages.

## Contents

### `swift/`

- `01_type_systems.swift` — Swift's static typing, optionals, type inspection, optional binding, and handling of `nil`.
- `02_binding_dispatch_memory.swift` — method calls, class-based dispatch, invalid-message examples, and Automatic Reference Counting (ARC) using a `Node` class and `deinit`.
- `03_polymorphism.swift` — protocol-based polymorphism with `Drawable`, concrete `Circle` and `Square` types, protocol extensions, and heterogeneous collections.
- `04_control_flow.swift` — conditional branching, `while` and `for` loops, `guard`, higher-order functions with `map`, and an enum-based `switch`.

### `smalltalk/`

- `01_type_systems.st` — dynamic typing, reassignment between integers, strings, and `nil`, runtime class inspection, and an invalid message example.
- `02_binding_dispatch_memory.st` — message dispatch, interception of unknown messages through `doesNotUnderstand:`, and an invalid message sent to an integer.
- `03_polymorphism.st` — polymorphism through a shared `draw` message implemented by `Circle` and `Square`.
- `04_control_flow.st` — conditionals, `whileTrue:`, numeric iteration with `to:do:`, and collection mapping with `collect:`.

### `proposals/`

- `05_forwarding.swift` — a proposal/example of dynamic member lookup. `MockService` forwards unknown-looking member calls such as `fly` and `swim` to a closure that prints the invoked name and arguments.

## How the examples are intended to be used

These are teaching and comparison examples rather than one combined application. Run each source file independently in the appropriate Swift or Smalltalk environment. Some snippets are deliberately written to demonstrate compiler or runtime errors; enable the commented lines only when testing those behaviors.

## Notes

- In `swift/01_type_systems.swift`, the assignments of a `String` or `nil` to the `Int` variable are commented out because they would not compile.
- In `swift/02_binding_dispatch_memory.swift` and `smalltalk/02_binding_dispatch_memory.st`, invalid message examples are included for dispatch/error demonstrations.
- In `swift/03_polymorphism.swift`, adding `Rock()` to the `[any Drawable]` array is intentionally invalid because `Rock` does not conform to `Drawable`.
- In `swift/04_control_flow.swift`, the `.green` case in `act(_:)` is commented out. Uncomment or add that case if compiling the file as a complete Swift program, since `switch` statements over this enum must be exhaustive.
- The Smalltalk files use `.st` syntax and may require adjustments depending on the dialect or interpreter being used.
