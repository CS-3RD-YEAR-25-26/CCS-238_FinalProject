# EXPECTED TO FAIL TO COMPILE (this is the point).
# Smalltalk equivalent: Shape new area -> runtime SubclassResponsibility.
# Crystal: a concrete subclass must implement every abstract method.
# Run: crystal build --no-codegen e4_missing_abstract.cr
abstract class Shape
  abstract def area : Float64
end

class Hexagon < Shape
  # forgot to define 'area'
end

puts Hexagon.new.class
