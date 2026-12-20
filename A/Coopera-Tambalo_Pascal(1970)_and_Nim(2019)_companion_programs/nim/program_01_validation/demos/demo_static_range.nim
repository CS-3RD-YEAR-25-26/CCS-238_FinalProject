## Demo 1b (Nim): out-of-range constant rejected at compile time

type Score = range[0..100]
var score: Score = 101   # compiler sees 101 and rejects it
echo score
