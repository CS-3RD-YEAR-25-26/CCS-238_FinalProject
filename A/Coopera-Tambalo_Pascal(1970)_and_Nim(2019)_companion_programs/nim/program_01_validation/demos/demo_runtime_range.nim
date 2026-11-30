## Demo 1a (Nim): out-of-range value without a manual check

import std/strutils

type Score = range[0..100]

let raw = parseInt(stdin.readLine().strip())   # number known at run time
let score = Score(raw)   # checked conversion: RangeDefect if out of range
echo "stored score = ", score
