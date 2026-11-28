# =====================================================================
# Program 3 (Crystal): Static typing
# Problem: compute areas of different shapes polymorphically, then handle
# odd inputs. In Crystal most bad inputs are rejected by the COMPILER, so
# they are demonstrated in compile_errors/ instead of here.
# Run:    crystal run program3_typing.cr
# Tested: Crystal 1.11.2
# =====================================================================

# 'abstract class' + 'abstract def' declare a contract. Unlike Smalltalk's
# subclassResponsibility (which fails when called), a subclass that forgets
# to implement 'area' is rejected AT COMPILE TIME (compile_errors/e4_*).
# ': Float64' is a return type annotation, checked by the compiler.
abstract class Shape
  abstract def area : Float64

  def describe : String
    # "#{...}" is string interpolation; 'round(2)' keeps two decimals.
    "#{self.class.name} area=#{area.round(2)}"
  end
end

class Circle < Shape
  # '@radius : Float64' in the parameter list declares AND assigns an
  # instance variable with a fixed type in one step.
  def initialize(@radius : Float64)
  end

  def area : Float64
    Math::PI * @radius * @radius
  end
end

class Rect < Shape
  def initialize(@width : Float64, @height : Float64)
  end

  def area : Float64
    @width * @height
  end
end

class Triangle < Shape
  def initialize(@base : Float64, @height : Float64)
  end

  def area : Float64
    @base * @height / 2
  end
end

# Tile is NOT a Shape but has an 'area' method. Crystal also accepts this
# ("structural" duck typing), but it checks at compile time that every
# type in the collection really has the method.
class Tile
  def area : Float64
    4.0
  end
end

# 'Shape?' is shorthand for the UNION type 'Shape | Nil'. The signature tells
# every caller that the result might be missing. Smalltalk cannot express this.
def find_shape(name : String) : Shape?
  case name
  when "circle" then Circle.new(1.0)
  when "rect"   then Rect.new(2.0, 3.0)
  end # no match -> the case expression evaluates to nil
end

puts "=== Part 1: polymorphic areas (all inputs valid) ==="
# '[...] of Shape' fixes the array's element type to Shape.
shapes = [Circle.new(1.0), Rect.new(2.0, 3.0), Triangle.new(3.0, 4.0)] of Shape
shapes.each { |s| puts s.describe }

puts
puts "=== Part 2: duck typing, checked at compile time ==="
# The array's type is inferred as Array(Circle | Tile). The call 't.area'
# compiles only because BOTH members of the union have an 'area' method.
things = [Circle.new(1.0), Tile.new]
things.each { |t| puts "#{t.class} -> area #{t.area.round(2)}" }
puts "inferred type: #{typeof(things)}"

puts
puts "=== Part 3: a value that may be absent (Shape | Nil) ==="
["circle", "hexagon", "rect"].each do |name|
  shape = find_shape(name)
  # Here 'shape' has type (Shape | Nil). Calling 'shape.area' directly would
  # not compile (see compile_errors/e2_nil.cr). The 'if' NARROWS the type:
  # inside the branch the compiler knows 'shape' is a Shape.
  if shape
    puts "#{name}: #{shape.describe}"
  else
    puts "#{name}: no such shape (handled, not crashed)"
  end
end

# '.try' runs the block only when the receiver is not nil. '&.' is shorthand.
puts
hexagon_area = find_shape("hexagon").try &.area
puts "find_shape(\"hexagon\").try &.area = #{hexagon_area.inspect}"
puts "type of that expression         = #{typeof(hexagon_area)}"

# 'case ... in' on a union forces the compiler to check every member is
# handled. Add a new type to the union and this stops compiling until you
# update it (exhaustiveness checking).
puts
puts "=== Part 4: union types and 'case ... in' ==="
values = [42, "forty-two", 4.2]
values.each do |v|
  label = case v
          in Int32   then "an Int32"
          in String  then "a String"
          in Float64 then "a Float64"
          end
  puts "#{v.inspect} is #{label}"
end