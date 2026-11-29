// Deliberate compile-time error: members in Kotlin are final unless declared open
open class Base {
    fun greet() = "base" // Implicitly final
}

class D : Base() {
    override fun greet() = "d" // Error: 'greet' in 'Base' is final and cannot be overridden
}
