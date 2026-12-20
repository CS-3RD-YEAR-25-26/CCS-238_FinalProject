{ Program 2 (Pascal): recursive quicksort and binary search }

{$mode iso}
{$R+}
program Recursion(output);

const
  MaxItems = 10;

type
  TIndex = 0..MaxItems - 1;
  TCount = 0..MaxItems;
  TList = record
    items: array[TIndex] of integer;
    count: TCount
  end;

var
  a, b, c, d, e: TList;

procedure MakeList(var L: TList; n: TCount; v0, v1, v2, v3, v4, v5: integer);   { fill a fixed-size list }
begin
  L.count := n;
  L.items[0] := v0; L.items[1] := v1; L.items[2] := v2;
  L.items[3] := v3; L.items[4] := v4; L.items[5] := v5
end;

procedure WriteList(var L: TList);   { print the used part of the list }

var i: integer;
begin
  write('[');
  for i := 0 to L.count - 1 do begin
    if i > 0 then write(', ');
    write(L.items[i]:1)
  end;
  write(']')
end;

procedure Indent(depth: integer);   { print spaces to show recursion depth }
var i: integer;
begin
  for i := 1 to depth do write('  ')
end;

function Partition(var L: TList; lo, hi: integer): integer;   { split around the pivot }
var pivot, i, j, tmp: integer;
begin
  pivot := L.items[hi];
  i := lo - 1;
  for j := lo to hi - 1 do
    if L.items[j] <= pivot then begin
      i := i + 1;
      tmp := L.items[i]; L.items[i] := L.items[j]; L.items[j] := tmp
    end;
  tmp := L.items[i + 1]; L.items[i + 1] := L.items[hi]; L.items[hi] := tmp;
  Partition := i + 1
end;

procedure QuickSort(var L: TList; lo, hi, depth: integer);   { sort both halves }
var p: integer;
begin
  Indent(depth);
  writeln('sort [', lo:1, '..', hi:1, ']');
  if lo < hi then begin
    p := Partition(L, lo, hi);
    Indent(depth);
    writeln('pivot ', L.items[p]:1, ' -> index ', p:1);
    QuickSort(L, lo, p - 1, depth + 1);
    QuickSort(L, p + 1, hi, depth + 1)
  end
end;

function Search(var L: TList; key, lo, hi: integer): integer;   { binary search }
var mid: integer;
begin
  if lo > hi then
    Search := -1
  else begin
    mid := (lo + hi) div 2;
    if L.items[mid] = key then Search := mid
    else if key < L.items[mid] then Search := Search(L, key, lo, mid - 1)
    else Search := Search(L, key, mid + 1, hi)
  end
end;

procedure Demo(name: char; var L: TList; key: integer);   { sort one list, then search it }
begin
  write('List ', name, ' ');
  WriteList(L);
  writeln;
  QuickSort(L, 0, L.count - 1, 1);
  write('  sorted ');
  WriteList(L);
  writeln;
  writeln('  search ', key:1, ' -> index ', Search(L, key, 0, L.count - 1):1);
  writeln
end;

begin
  MakeList(a, 6, 34, 7, 23, 32, 5, 62);
  MakeList(b, 3, 3, 1, 2, 0, 0, 0);
  MakeList(c, 4, 5, 5, 5, 1, 0, 0);
  MakeList(d, 1, 42, 0, 0, 0, 0, 0);
  MakeList(e, 0, 0, 0, 0, 0, 0, 0);
  Demo('A', a, 23);   { run each example list }
  Demo('B', b, 4);
  Demo('C', c, 5);
  Demo('D', d, 42);
  Demo('E', e, 1)
end.
