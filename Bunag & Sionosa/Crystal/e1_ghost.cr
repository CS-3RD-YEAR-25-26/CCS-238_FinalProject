# EXPECTED TO FAIL TO COMPILE (this is the point).
# Smalltalk equivalent: Ghost new area -> runtime MessageNotUnderstood.
# Crystal: the compiler sees that Ghost has no 'area' method.
# Run: crystal build --no-codegen e1_ghost.cr
class Circle
  def initialize(@radius : Float64)
  end

  def area : Float64
    Math::PI * @radius * @radius
  end
end

class Ghost
end

things = [Circle.new(1.0), Ghost.new]
things.each { |t| puts t.area } # <- error: Ghost has no method 'area'
