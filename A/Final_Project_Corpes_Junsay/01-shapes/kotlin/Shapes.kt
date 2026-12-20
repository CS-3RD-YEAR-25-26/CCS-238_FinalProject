// Closed-world algebraic hierarchy: subtypes are restricted to this compilation unit/package
sealed interface Shape
data class Circle(val r: Double) : Shape
data class Square(val s: Double) : Shape

// Exhaustive pattern matching enforced by the compiler without an else branch
fun area(sh: Shape): Double = when (sh) {
    is Circle -> Math.PI * sh.r * sh.r
    is Square -> sh.s * sh.s
}

// Composition via first-class interface delegation (by)
interface Greeter { fun greet(): String }
class Plain : Greeter { override fun greet() = "hi" }
class Loud(private val g: Greeter) : Greeter by g {
    override fun greet() = g.greet().uppercase()
}

fun main() {
    println(area(Circle(1.0)))
    println(Loud(Plain()).greet())
}
