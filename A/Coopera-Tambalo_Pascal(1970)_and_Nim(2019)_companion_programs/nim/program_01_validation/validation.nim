## Program 1 (Nim): score validation with subrange and enum types

import std/strutils

type
  Score = range[0..100]   # only 0..100 can be stored

  Band = enum             # four named bands
    Failing, Passing, Merit, Distinction

proc bandOf(s: Score): Band =   # choose a band for the score
  case s
  of 0..74: Failing
  of 75..84: Passing
  of 85..94: Merit
  of 95..100: Distinction

var lineNo = 0
var line: string

while stdin.readLine(line):   # read one line until end of file
  inc lineNo
  stdout.write(align($lineNo, 2), "  \"", line, "\"")

  try:
    let raw = parseInt(line.strip())   # text -> integer

    if raw in Score.low .. Score.high:   # check before converting
      let score = Score(raw)
      echo "  score ", align($score, 3), " -> ", $bandOf(score)
    else:
      echo "  rejected: outside 0..100"
  except ValueError:   # bad text such as "7x"
    echo "  rejected: not an integer"
