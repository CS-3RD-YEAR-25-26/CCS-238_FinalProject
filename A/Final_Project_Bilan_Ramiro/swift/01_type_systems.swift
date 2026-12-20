var count: Int = 42
print(count)
print(type(of: count))

// need to uncomment either hello or nil (hello first)
// count = "hello"
// count = nil

var name: String? = "hello"

if let n = name {
    print(n.count)
} else {
    print("no name")
}

name = nil

if let n = name {
    print(n.count)
} else {
    print("no name")
}
