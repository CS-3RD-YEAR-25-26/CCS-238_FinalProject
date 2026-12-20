protocol Drawable {
    func draw() -> String
}

struct Circle: Drawable {
    func draw() -> String {
        return "drawing circle"
    }
}

struct Square: Drawable {
    func draw() -> String {
        return "drawing square"
    }
}

// Shared behavior through a protocol extension
extension Drawable {
    func drawTwice() -> String {
        return draw() + " " + draw()
    }
}

let shapes: [any Drawable] = [
    Circle(),
    Square()
]

for shape in shapes {
    print(shape.draw())
}

// Demonstrate protocol extension
print(shapes[0].drawTwice())

// Uncomment this below for error
struct Rock {}
let bad: [any Drawable] = [Circle(), Rock()]