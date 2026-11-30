// Deliberate compile-time error: adding a subtype breaks exhaustive when expressions
sealed interface Shape
data class Circle(val r: Double) : Shape
data class Square(val s: Double) : Shape
data class Triangle(val b: Double, val h: Double) : Shape

fun area(sh: Shape): Double = when (sh) {
    is Circle -> 1.0
    is Square -> 2.0
    // Error: 'when' expression must be exhaustive. Add the 'is Triangle' branch or an 'else' branch.
}
