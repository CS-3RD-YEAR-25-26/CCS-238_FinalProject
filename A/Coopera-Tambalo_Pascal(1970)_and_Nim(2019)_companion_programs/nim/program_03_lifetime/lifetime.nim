## Program 3 (Nim): heap lifetime in a linked job queue

var live = 0   # count of nodes still alive

type
  Node = ref NodeObj   # reference type, managed automatically
  NodeObj = object
    id: int
    next: Node

proc `=destroy`(n: NodeObj) =   # hook runs when a node is destroyed
  dec live
  echo "  destroy node ", n.id, "   (live = ", live, ")"
  `=destroy`(n.next)   # also release the next node

type Queue = object
  head, tail: Node

proc enqueue(q: var Queue; id: int) =   # add a node at the tail
  let p = Node(id: id)
  inc live
  echo "  new     node ", id, "   (live = ", live, ")"
  if q.head == nil: q.head = p else: q.tail.next = p
  q.tail = p

proc dequeue(q: var Queue) =   # remove the head node
  let p = q.head
  q.head = p.next
  if q.head == nil: q.tail = nil
  echo "  process node ", p.id

proc report(phase: char) =   # print the live count after a phase
  echo "  end of phase ", phase, ": live nodes = ", live
  echo ""

proc phaseA() =   # add 3 jobs and process all of them
  echo "Phase A: enqueue 3 jobs, process all"
  var q: Queue
  q.enqueue(1); q.enqueue(2); q.enqueue(3)
  while q.head != nil: q.dequeue()

proc phaseB() =   # drop the queue while 2 jobs remain
  echo "Phase B: enqueue 3 jobs, process 1, then drop the queue"
  var q: Queue
  q.enqueue(4); q.enqueue(5); q.enqueue(6)
  q.dequeue()

  q.head = nil
  q.tail = nil
  echo "  head = nil   (nodes 5 and 6 had no other references)"

proc phaseC() =   # build a cycle: 7 -> 8 -> 7
  echo "Phase C: two nodes that point to each other"
  var x = Node(id: 7)
  var y = Node(id: 8)
  live += 2
  x.next = y
  y.next = x
  echo "  cycle 7 -> 8 -> 7 built   (live = ", live, ")"

phaseA()   # run the three phases
report('A')
phaseB()
report('B')
phaseC()

echo "  left phase C; calling GC_fullCollect()"
GC_fullCollect()   # ask the collector to free unreachable nodes
report('C')
echo "Program end: ", live, " node(s) were never destroyed"
