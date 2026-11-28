# Comparative Analysis: Smalltalk (1972) vs. Crystal (2014)

Each topic has two versions: a **side-by-side table** and a written **discussion** for the paper. File names refer to the companion programs (`smalltalk/0X_*.st`, `crystal/0X_*.cr`, `crystal/compile_errors/`).

Tested with GNU Smalltalk 3.2.5 and Crystal 1.22.3.

> The "Why" rows and the interpretive sentences are design explanations. Support each with a source in the paper (e.g., Ingalls, 1981, *Design Principles Behind Smalltalk*; Goldberg & Robson, 1983, *Smalltalk-80: The Language and Its Implementation*; the Crystal language reference; the course textbook). Also record this drafting help in your AI Use Disclosure.

---

## Topic 1: Data Types and Type Systems (Group A)

### Table

| Aspect | Smalltalk (gst) | Crystal |
|---|---|---|
| Declaring types | No declarations: `radius := r` | Types are declared: `def initialize(@radius : Float64)` |
| Wrong argument type | `Circle radius: 'ten'` is accepted with no error | `Circle.new("ten")` fails to compile (`e3_wrong_type.cr`) |
| When the error appears | Later, at the first `*`: `'ten' does not understand #*` | Before the program can run |
| Method that doesn't exist | `Ghost new area` fails at runtime with `MessageNotUnderstood #area` | `e1_ghost.cr` fails to compile: `Ghost` has no `area` |
| Missing value | `nil area` fails at runtime | `Shape?` means `Shape \| Nil`; `shape.area` will not compile until `if shape` narrows the type (`e2_nil.cr`) |
| Abstract method | `subclassResponsibility` fails only when the method is called | `abstract def area : Float64`; a subclass that omits it fails to compile (`e4_missing_abstract.cr`) |
| Number type of an area | `Tile` area prints as the integer `4` | `: Float64` forces `4.0` |
| Why | Binding happens at message-send time, which keeps the language tiny and lets a running system be changed | Inference keeps code concise, while the compiler catches errors early and generates fast native code |

### Discussion

Smalltalk and Crystal answer the question "when is a type error found?" in opposite ways. In Smalltalk, nothing is declared: instance variables, parameters and results have no types, so `Circle radius: 'ten'` is accepted without complaint and the mistake surfaces only later, when `'ten' * 'ten'` is evaluated and the String answers that it does not understand `#*` (`03_typing.st`, Part 4). The same is true of a missing method: `Ghost new area` and `nil area` both fail at runtime with `MessageNotUnderstood`, and even the abstract-method idiom `subclassResponsibility` fails only when the method is actually called. Crystal moves each of these failures to compile time. The constructor parameter `@radius : Float64` rejects a String at the call site (`e3_wrong_type.cr`), a type with no `area` method is rejected when it is put into a collection that is then asked for `area` (`e1_ghost.cr`), a `Shape?` result cannot be used until the `nil` case is handled (`e2_nil.cr`), and an `abstract def` must be implemented by every concrete subclass (`e4_missing_abstract.cr`). The design reason is a difference in priorities. Smalltalk binds meaning at message-send time, which keeps the language small and lets a running system be modified, at the cost of finding mistakes late. Crystal keeps much of the concise, Ruby-like feel through type inference, but trades some of that dynamism for compile-time checking and efficient native code. This is the clearest place where writability and reliability pull against each other: Smalltalk lets the programmer write less ceremony, while Crystal rejects more mistakes before the program ever runs.

### Compile-error evidence (Crystal 1.22.3)

These are the outputs of `crystal build --no-codegen` on the four files in `crystal/compile_errors/`. Each file is meant to fail. The Smalltalk equivalent of every one of these is a runtime error (see the table above).

**e1_ghost.cr: calling a method a type does not have**

```
In e1_ghost.cr:18:26

 18 | things.each { |t| puts t.area } # <- error: Ghost has no method 'area'
                               ^---
Error: undefined method 'area' for Ghost (compile-time type is (Circle | Ghost))
```

The message names the exact type problem: the collection's compile-time type is `(Circle | Ghost)`, and `Ghost` has no `area`. Smalltalk finds this only when `Ghost new area` runs.

**e2_nil.cr: using a possibly missing value**

```
In e2_nil.cr:20:12

 20 | puts shape.area # <- error: Nil has no method 'area'
```

**e3_wrong_type.cr: passing a String where a Float64 is required**

```
In e3_wrong_type.cr:16:18

 16 | bad = Circle.new("ten") # <- error: expected Float64, not String
```

**e4_missing_abstract.cr: a subclass that skips an abstract method**

```
In e4_missing_abstract.cr:9:1

 9 | class Hexagon < Shape
     ^
Error: abstract `def Shape#area()` must be implemented by Hexagon
```

> The e2 and e3 listings above are what was pasted, and they end before the `Error:` line. Re-run those two commands and copy the full output, including the `Error:` line, before submitting.

---

## Topic 2: Object-Oriented Programming, "everything is an object" (Group B)

### Table

| Aspect | Smalltalk | Crystal |
|---|---|---|
| Extending a built-in | `Integer extend [ double [ ^self * 2 ] ]` | `struct Int` + `def double` + `self * 2` |
| Effect of extending | One class changes at runtime | A copy is compiled for each integer type (`28_i64.perfect?` works too) |
| Class of a class | `42 class class class` gives `Metaclass` | `Int32.class.class` gives `Class` (no metaclass chain) |
| `nil` | A real object: `nil class` is `UndefinedObject`; `nil foo` is caught at runtime | Type `Nil`; `nil.foo` never compiles |
| Inline vs. heap | Hidden from the programmer | Exposed: `sizeof(Int32)` is 4 bytes, `Int32 < Value` is true, `Int32 < Reference` is false |
| What is absent | No static types | No metaclasses; integers are not heap objects |
| Why | One uniform model: a single rule for everything | Uniform interface, but value types stay inline for speed |

### Discussion

In Smalltalk, "everything is an object" is literally true and has no exceptions. Numbers, booleans, `nil`, blocks and classes all answer messages, and classes are themselves objects whose class is a metaclass: `42 class class class` prints `Metaclass`, and `Integer class` is `Metaclass` as well (`01_objects.st`, Part B). Because `Integer` is an ordinary class, `Integer extend [ double [ ^self * 2 ] ]` adds a method to every integer at runtime, and even `nil` is an instance of `UndefinedObject` that receives messages, so `nil foo` is simply a message that is not understood and can be caught. Crystal keeps the uniform surface but not the uniform implementation. A method added with `struct Int` also appears on every integer type, and the same `perfect?` method works on `Int32` and `Int64`, but the compiler generates a separate copy for each type rather than changing one runtime class. Underneath, `Int32` is a 4-byte value type with no object header (`sizeof(Int32)` is 4, `Int32 < Value` is true and `Int32 < Reference` is false), the class of a class is just `Class` with no metaclass chain, and `nil.foo` is rejected at compile time instead of being a runtime message. The design reason is that Smalltalk favors a single uniform model, in which one rule explains the whole language, while Crystal accepts a small break from that uniformity, storing simple values inline, in exchange for native-code speed and static checking.

---

## Topic 3: Expressions and Control Structures (Group B)

### Table

| Aspect | Smalltalk | Crystal |
|---|---|---|
| Conditional | `ifTrue:ifFalse:` is a message sent to a Boolean | `if` and `? :` are keywords |
| Proof | `true perform: #ifTrue:ifFalse: with: [...] with: [...]` returns the block's value | `if` cannot be sent as a message or passed around |
| Custom loop | `3 myTimes: [:i \| ...]` defined on `Integer` | `3.my_times { ... }` defined with `yield` |
| Cost | The compiler inlines `ifTrue:` when it sees literal blocks, so semantics are messages and speed is optimized | A `yield` block is inlined, so the loop costs the same as a hand-written `while` |
| Why | Almost no built-in syntax; control flow is a library | Familiar syntax; the compiler does the optimization |

### Discussion

Control flow shows the difference in philosophy most plainly. In Smalltalk there is no `if` statement: `ifTrue:ifFalse:` is an ordinary message that `True` and `False` understand and answer by evaluating one of two blocks. Part C of `01_objects.st` proves this by sending the message explicitly with `perform:` to `true` and `false` and getting the chosen block's value back. The same mechanism lets a programmer invent new control structures, such as `myTimes:`, that look exactly like the built-in ones (`02_blocks.st`, Part 4). In Crystal, `if` and `? :` are keywords handled by the compiler, so a conditional cannot be sent as a message or passed to another method. Crystal still allows user-defined control structures through `yield`, as in `my_times` (`02_blocks.cr`, Part 4), and because the block is inlined at the call site, the custom loop costs the same as writing the `while` loop by hand. In practice both languages give the programmer extensible control flow, and the design reasons differ: Smalltalk keeps the language nearly free of syntax and builds control flow from messages, while Crystal keeps familiar syntax and relies on the compiler to make blocks efficient. It is worth noting that gst also inlines `ifTrue:` when it sees literal blocks, so Smalltalk's conditional is a message in meaning and an optimized jump in practice.

---

## Topic 4: Subprograms, Blocks and Closures (Group B)

### Table

| Aspect | Smalltalk | Crystal |
|---|---|---|
| Is a block an object? | Always: `[:a :b \| a] class` is `BlockClosure`, `numArgs` is 2 | A `yield` block is not an object; only a `Proc` is: `->(x : Int32) { x * 2 }` has class `Proc(Int32, Int32)` |
| Closure with state | `makeCounter` returns `[count := count + 1]` | `-> { count += 1 }` returns a `Proc(Int32)` |
| Two closures, one scope | `makeSharedPair` shares `n` | `make_shared_pair` shares `n` (both read 2 after two increments) |
| Return inside a block | `^` returns from the method that wrote the block | `return` in a `yield` block leaves the enclosing method; in a Proc it leaves only the Proc |
| Block outlives its method | Fails: `BadReturn: return from a dead method context` | Cannot happen, by design |
| Block's type | None | Declared: `&block : T -> U` |
| Why | A block is a plain object: simple and flexible | Inlining gives zero-cost blocks; Proc covers cases that need a real object |

### Discussion

Blocks are central to both languages, but they are different kinds of thing. In Smalltalk every block is a `BlockClosure` object: it can be stored, passed around and queried (`[:a :b | a] numArgs` is 2), and closures capture variables so that `makeCounter` returns a block that keeps its own private `count`, while two blocks created in the same scope, as in `makeSharedPair`, share one variable. Inside a block, `^` is a non-local return: it returns from the method in which the block was written, unwinding past any methods that were running the block. This is why `earlyReturn` can exit from inside `do:`, and it is also why a block that outlives its home method fails with `BadReturn: return from a dead method context` (`02_blocks.st`, Part 3). Crystal splits the idea in two. A block passed to a method that uses `yield` is inlined at compile time and is not an object at all, so it has no class and no allocation cost. When an object is needed, a `Proc` is created, written `-> { ... }`, and it is a heap-allocated closure with a typed signature such as `Proc(Int32)`. The closure results match Smalltalk's (counters keep private state and the shared pair reads 2 after two increments), but the return rules differ: `return` inside a `yield` block leaves the enclosing method, like Smalltalk's `^`, whereas `return` inside a Proc leaves only the Proc, which removes the dead-context failure entirely (`02_blocks.cr`, Part 3). Smalltalk's choice gives one simple, uniform concept at the cost of a runtime failure mode, while Crystal's choice gives zero-cost blocks and no dead returns at the cost of having two related constructs to learn.

---

## Optional fifth topic: Exception Handling (Group B)

If you want one more topic, the evidence is already in your programs. Smalltalk catches failures at runtime with `on:do:` and classes such as `MessageNotUnderstood`, `ZeroDivide` and `SubclassResponsibility` (`03_typing.st`, Part 2), while Crystal prevents the same failures at compile time (`compile_errors/`). The thesis angle is that Smalltalk treats an error as something to handle while running, and Crystal treats many of the same errors as something to rule out before running.
