# =====================================================================
# Program 1 (Crystal): "Everything is an object"
# Problem: inspect the class of many kinds of values, extend a built-in
# type with new methods, and look at what is (and isn't) an object.
# Run:    crystal run program1_object_model.cr
# Tested: Crystal 1.11.2
# =====================================================================

# --- Part A: extending a built-in type ----------------------------------
# Crystal lets you REOPEN existing types. Int is the abstract struct that
# Int8..Int64 and UInt8..UInt64 inherit from, so methods added here appear
# on every integer type. 'struct' (not 'class') because integers are VALUE
# types stored inline with no object header.
struct Int
  # Without a type annotation, the compiler infers the return type per
  # concrete receiver type (Int32 -> Int32, Int64 -> Int64).
  def double
    self * 2
  end

  # A trailing '?' in a method name is a Crystal convention for predicates.
  def perfect? : Bool
    return false if self < 2
    sum = 0
    # '(1...self)' is a Range; '{ |d| ... }' is a block, inlined at compile time.
    (1...self).each { |d| sum += d if self % d == 0 }
    sum == self
  end
end

puts "=== Part A: new methods on the built-in Int type ==="
puts "21.double       = #{21.double}"
puts "6.perfect?      = #{6.perfect?}"
puts "28.perfect?     = #{28.perfect?}"
puts "12.perfect?     = #{12.perfect?}"
puts "28_i64.perfect? = #{28_i64.perfect?}   (Int64 works too: same method, new instance)"

# --- Part B: the class of everything ------------------------------------
# An array literal with mixed element types gets a UNION type. The compiler
# knows the exact set of possible types; '.class' is resolved at RUNTIME by
# looking at which member of the union is actually stored.
samples = [42, 3.14, true, nil, "text", :sym, 'a', Int32, 1..3, ->(x : Int32) { x }]

puts
puts "=== Part B: value -> runtime class -> class of that class ==="
samples.each do |item|
  text = item.inspect
  text = text[0, 12] if text.size > 12
  puts "#{text} -> #{item.class} -> #{item.class.class}"
end

# 'typeof' is answered at COMPILE time (no code runs). Smalltalk has no
# equivalent because variables there have no static type at all.
puts
puts "compile-time type of one element:"
puts "  #{typeof(samples.first)}"

# --- Part C: value types vs reference types -----------------------------
# 'sizeof' and the type comparisons below are evaluated at COMPILE time.
# 'Int32 < Value' asks "is Int32 a subtype of Value?". Value types (structs)
# are copied and stored inline: an Int32 is 4 bytes, no header, no pointer.
# Reference types (classes) live on the heap. Smalltalk hides this difference;
# Crystal exposes it, which is a design trade for speed.
puts
puts "=== Part C: value types vs reference types ==="
puts "sizeof(Int32)             = #{sizeof(Int32)} bytes (no object header)"
puts "Int32 < Value (inline)?   #{Int32 < Value}"
puts "Int32 < Reference (heap)? #{Int32 < Reference}"
puts "String < Reference?       #{String < Reference}"

# 'if' is a KEYWORD handled by the compiler, not a message sent to a Bool.
# 'ifTrue:ifFalse:' in Smalltalk is a message; here the choice is syntax.
puts
puts "=== Part D: 'if' is syntax, nil is a real but restricted object ==="
puts(3 > 2 ? "then-branch" : "else-branch")
puts "nil.nil?   = #{nil.nil?}"
puts "nil.class  = #{nil.class}"
# 'nil.foo' would NOT compile: Crystal rejects the unknown method before the
# program runs (see 03_typing.cr and compile_errors/ for this contrast).
puts "nil.foo    -> compile-time error, never reaches runtime"