# EXPECTED TO FAIL TO COMPILE (this is the point).
# Smalltalk equivalent: Circle radius: 'ten' is ACCEPTED; the error appears
# later, when 'ten' * 'ten' is evaluated.
# Crystal: the constructor parameter is typed Float64, so a String is
# rejected at the call site, before the program can ever run.
# Run: crystal build --no-codegen e3_wrong_type.cr
class Circle
  def initialize(@radius : Float64)
  end

  def area : Float64
    Math::PI * @radius * @radius
  end
end

bad = Circle.new("ten") # <- error: expected Float64, not String
puts bad.area
