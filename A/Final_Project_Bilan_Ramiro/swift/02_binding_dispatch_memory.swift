let n = 3
print(n)

// Uncomment for errorr
// n.fly()

class Ghost {
    func fly() {
        print("Ghost is flying")
    }
}

let g = Ghost()
g.fly()

// uncomment for error
// g.swim(10)

// Automatic Reference Counting
class Node {
    var next: Node?

    deinit {
        print("Node freed")
    }
}

var a: Node? = Node()

print("Before release")
a = nil
print("After release")