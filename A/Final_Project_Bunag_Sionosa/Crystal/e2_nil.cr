# EXPECTED TO FAIL TO COMPILE (this is the point).
# Smalltalk equivalent: nil area -> runtime MessageNotUnderstood.
# Crystal: find_shape returns (Circle | Nil); calling .area on it is rejected
# until you handle the nil case (with 'if', '.try', or 'case').
# Run: crystal build --no-codegen e2_nil.cr
class Circle
  def initialize(@radius : Float64)
  end

  def area : Float64
    Math::PI * @radius * @radius
  end
end

def find_shape(name : String) : Circle?
  Circle.new(1.0) if name == "circle"
end

shape = find_shape("hexagon")
puts shape.area # <- error: Nil has no method 'area'
