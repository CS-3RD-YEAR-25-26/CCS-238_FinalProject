## Program 4 (Nim): moving work into compilation

import std/macros

proc sieve(limit: int): seq[int] =   # sieve of Eratosthenes; can run at compile time
  var composite = newSeq[bool](limit + 1)
  for i in 2 .. limit:
    if not composite[i]:
      result.add i
      var j = i * i
      while j <= limit:
        composite[j] = true
        j += i

const Limit = 50
const primes = sieve(Limit)   # the compiler computes the table

static:
  doAssert primes.len == 15 and primes[0] == 2   # checked during compilation

stdout.write("primes <= ", Limit, ":")
for p in primes: stdout.write(" ", p)
echo ""
echo "count = ", primes.len, "   (computed at compile time)"
echo ""

macro show(e: untyped): untyped =   # prints an expression beside its value
  let label = e.repr
  result = quote do:
    echo `label`, " = ", `e`

var x = 3
var y = 4
show(x * y + 1)   # macro fills in the label and result
show((x + y) div 2)
show(x * x + y * y)

var calls = 0
proc next(): int =   # counts how many times it is called
  inc calls
  calls

macro showIfPositive(e: untyped): untyped =   # flawed: evaluates e twice
  let label = e.repr
  result = quote do:
    if `e` > 0:
      echo `label`, " = ", `e`

macro showIfPositiveFixed(e: untyped): untyped =   # fixed: stores e once in tmp
  let label = e.repr
  let tmp = genSym(nskLet, "tmp")
  result = quote do:
    let `tmp` = `e`
    if `tmp` > 0:
      echo `label`, " = ", `tmp`

echo ""
calls = 0
showIfPositive(next())
echo "  flawed macro: next() was called ", calls, " times"
calls = 0
showIfPositiveFixed(next())
echo "  fixed macro:  next() was called ", calls, " time"
