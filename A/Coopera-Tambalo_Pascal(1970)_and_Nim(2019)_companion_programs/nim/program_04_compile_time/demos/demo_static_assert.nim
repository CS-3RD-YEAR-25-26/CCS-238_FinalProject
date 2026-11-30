## Demo 4a (Nim): a failed compile-time assertion

proc sieve(limit: int): seq[int] =   # build the prime table
  var composite = newSeq[bool](limit + 1)
  for i in 2 .. limit:
    if not composite[i]:
      result.add i
      var j = i * i
      while j <= limit:
        composite[j] = true
        j += i
const primes = sieve(50)   # computed while compiling
static:
  doAssert primes.len == 16, "expected 16 primes"   # wrong on purpose: 15 primes
echo primes
