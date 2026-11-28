# Unannotated parameter 'input' acts as a duck-typed generic template specialized at compile time
def describe_size(input) : String
  return "Missing value (nil)" if input.nil?
  "Size is: #{input.size}"
end

# --- Execution Driver ---
puts describe_size("Crystal")
puts describe_size([10, 20, 30])
puts describe_size(nil)

# Deliberately wrong call: Int32 has no #size method
# Prevents compilation completely (none of the lines above execute):
puts describe_size(42)