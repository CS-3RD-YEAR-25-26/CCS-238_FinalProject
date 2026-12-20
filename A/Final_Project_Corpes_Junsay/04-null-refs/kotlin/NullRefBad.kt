// Deliberate compile-time error: dereferencing nullable receiver without ?. or !!
class Node(var value: Int, var next: Node?)

fun bad(first: Node?) {
    first.value = 1 // Error: only safe (?.) or non-null asserted (!!.) calls are allowed
}
