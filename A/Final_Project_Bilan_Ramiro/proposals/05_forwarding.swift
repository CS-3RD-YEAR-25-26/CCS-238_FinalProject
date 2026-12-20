@dynamicMemberLookup
struct MockService {
    subscript(dynamicMember name: String) -> ([Any]) -> Void {
        return { args in
            print("called \(name) with \(args)")
        }
    }
}

let service = MockService()

service.fly([])
service.swim([10])