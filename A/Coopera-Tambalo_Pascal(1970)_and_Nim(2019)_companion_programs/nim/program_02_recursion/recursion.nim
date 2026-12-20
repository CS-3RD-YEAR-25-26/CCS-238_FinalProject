## Program 2 (Nim): recursive quicksort and binary search

import std/strutils

proc partition(a: var openArray[int]; lo, hi: int): int =   # split around the pivot
  let pivot = a[hi]
  var i = lo - 1
  for j in lo ..< hi:
    if a[j] <= pivot:
      inc i
      swap(a[i], a[j])
  swap(a[i + 1], a[hi])
  result = i + 1

proc quickSort(a: var openArray[int]; lo, hi: int; depth = 1) =   # sort both halves
  echo "  ".repeat(depth), "sort [", lo, "..", hi, "]"
  if lo < hi:
    let p = partition(a, lo, hi)
    echo "  ".repeat(depth), "pivot ", a[p], " -> index ", p
    quickSort(a, lo, p - 1, depth + 1)
    quickSort(a, p + 1, hi, depth + 1)

proc search(a: openArray[int]; key, lo, hi: int): int =   # binary search
  if lo > hi:
    return -1
  let mid = (lo + hi) div 2
  if a[mid] == key: mid
  elif key < a[mid]: search(a, key, lo, mid - 1)
  else: search(a, key, mid + 1, hi)

proc show(a: openArray[int]): string =   # format the list for printing
  "[" & a.join(", ") & "]"

proc demo(name: char; a: var openArray[int]; key: int) =   # sort one list, then search it
  echo "List ", name, " ", show(a)
  quickSort(a, 0, a.high)
  echo "  sorted ", show(a)
  echo "  search ", key, " -> index ", search(a, key, 0, a.high)
  echo ""

var
  a = [34, 7, 23, 32, 5, 62]
  b = [3, 1, 2]
  c = [5, 5, 5, 1]
  d = [42]
  e: seq[int] = @[]

demo('A', a, 23)   # run each example list
demo('B', b, 4)
demo('C', c, 5)
demo('D', d, 42)
demo('E', e, 1)
