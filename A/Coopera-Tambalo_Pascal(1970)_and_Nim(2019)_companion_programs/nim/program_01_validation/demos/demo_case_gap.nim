## Demo 1c (Nim): case statement with a missing enum value

type Band = enum Failing, Passing, Merit, Distinction
for b in Band:   # visit every enum value
  case b
  of Failing: echo "Failing"
  of Passing: echo "Passing"
  of Merit: echo "Merit"
  # Distinction is missing: compiler rejects the incomplete case

echo "loop finished"
