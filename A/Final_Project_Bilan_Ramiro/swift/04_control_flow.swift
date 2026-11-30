// Conditional branching
let x = 7

print("Conditional:")

if x > 0 {
    print("positive")
} else {
    print("not positive")
}

// While loop
print("While loop:")

var i = 1

while i <= 3 {
    print(i)
    i += 1
}

// For loop
print("For loop:")

for k in 1...3 {
    print(k)
}

// Guard statement
print("Guard:")

func showLabel(_ label: String?) {
    guard let text = label else {
        print("no label")
        return
    }

    print(text)
}

showLabel(nil)
showLabel("hello")

// Higher-order function
print("Mapping:")

let doubled = [1, 2, 3].map { $0 * 2 }

print(doubled)


enum Light { case red, yellow, green }
func act(_ l: Light) -> String {
    switch l {
    case .red: return "stop"
    case .yellow: return "slow"
    // case .green: return "go"
    }
}