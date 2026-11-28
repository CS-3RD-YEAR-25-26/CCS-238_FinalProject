# Define a class (heap-allocated reference type) with private instance variable @points
class Score
  # Getter method; @points cannot be read directly from outside without this
  getter points : Int32

  def initialize(@points : Int32)
  end

  # Custom '+' operator (syntactic sugar for method call a.+(b))
  # Explicitly accepts Score or Nil via union type (Score | Nil)
  def +(other : Score?) : Score
    return self if other.nil?
    Score.new(@points + other.points)
  end
end

# --- Execution Driver ---
s1 = Score.new(10)
s2 = Score.new(25)
s3 = s1 + s2
puts "Normal addition: #{s3.points}"

# Test 2: Missing value (nil) handled via compile-time union type Score?
missing : Score? = nil
puts "Adding nil safely: #{(s1 + missing).points}"
puts "Sending method directly to nil: #{missing.nil?}"

# Test 3: Attempting direct access to @points from outside (uncomment to observe compile error)
# puts s1.@points