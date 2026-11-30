// Stackless generator compiled into a Continuation state machine behind Iterator<Int>
fun fib(): Sequence<Int> = sequence {
    var a = 0
    var b = 1
    while (true) {
        // Suspends execution until the consumer pulls the next element
        yield(a)
        val t = a + b
        a = b
        b = t
    }
}

fun main() = println(fib().take(10).toList())
