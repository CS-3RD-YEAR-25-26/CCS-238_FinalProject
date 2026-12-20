// Explicit separation between non-null Node and nullable Node?
class Node(var value: Int, var next: Node?)

fun sum(first: Node?): Int {
    var total = 0
    var cur = first
    while (cur != null) {
        // Flow-sensitive smart cast narrows cur from Node? to Node
        total += cur.value
        cur = cur.next
    }
    return total
}

fun main() {
    println(sum(Node(1, Node(2, Node(3, null)))))
}
