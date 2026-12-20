{ Program 3 (Pascal): heap lifetime in a linked job queue }

{$mode iso}
{$R+}
program Lifetime(output);

type
  PNode = ^TNode;   { pointer to a node on the heap }
  TNode = record
    id: integer;
    next: PNode
  end;

var
  head, tail: PNode;
  live: integer;
  x, y: PNode;

procedure Enqueue(id: integer);   { add a node at the tail }
var p: PNode;
begin
  new(p);
  live := live + 1;
  p^.id := id;
  p^.next := nil;
  if head = nil then head := p else tail^.next := p;
  tail := p;
  writeln('  new     node ', id:1, '   (live = ', live:1, ')')
end;

procedure Dequeue;   { remove the head node and free it }
var p: PNode;
begin
  p := head;
  head := head^.next;
  if head = nil then tail := nil;
  writeln('  process node ', p^.id:1);
  dispose(p);
  live := live - 1;
  writeln('  dispose node   (live = ', live:1, ')')
end;

procedure Report(phase: char);   { print the live count after a phase }
begin
  writeln('  end of phase ', phase, ': live nodes = ', live:1);
  writeln
end;

begin
  live := 0;
  head := nil; tail := nil;

  writeln('Phase A: enqueue 3 jobs, process all');
  Enqueue(1); Enqueue(2); Enqueue(3);
  while head <> nil do Dequeue;   { every new is matched by a dispose }
  Report('A');

  writeln('Phase B: enqueue 3 jobs, process 1, then drop the queue');
  Enqueue(4); Enqueue(5); Enqueue(6);
  Dequeue;

  head := nil; tail := nil;   { nodes 5 and 6 are now leaked }
  writeln('  head := nil   (nodes 5 and 6 are now unreachable)');
  Report('B');

  writeln('Phase C: two nodes that point to each other');
  new(x); new(y); live := live + 2;
  x^.id := 7; y^.id := 8;
  x^.next := y; y^.next := x;   { cycle: 7 -> 8 -> 7 }
  writeln('  cycle 7 -> 8 -> 7 built   (live = ', live:1, ')');

  dispose(x); dispose(y); live := live - 2;   { programmer must break the cycle }
  writeln('  dispose both nodes   (live = ', live:1, ')');
  Report('C');

  writeln('Program end: ', live:1, ' node(s) were never disposed')
end.
