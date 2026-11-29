// Demonstrates constructor initialization-order hazard shared with Simula 67
open class Base {
    init {
        // Compiler emits a warning: calling non-final function in constructor
        show()
    }
    open fun show() {}
}

class Derived : Base() {
    val x: String = "hi"
    // Observes x before Derived's property initializer runs -> prints null
    override fun show() = println(x)
}

class Derived2 : Base() {
    val x: String = "hi"
    // Dereferencing uninitialized non-null property triggers NullPointerException
    override fun show() = println(x.length)
}

fun main() {
    Derived()
    try {
        Derived2()
    } catch (e: Throwable) {
        println("caught " + e::class.simpleName)
    }
}
