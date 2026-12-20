## Demo 2a (Nim): a non-var parameter is read-only

proc search(a: openArray[int]; key: int): int =   # `a` cannot be changed
  a[0] = key   # error: trying to modify a read-only parameter
  result = -1
var data = [1, 2, 3]
echo search(data, 2)
