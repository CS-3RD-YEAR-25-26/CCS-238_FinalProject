# =====================================================================
# Program 2 (Crystal): Blocks
# Problem: (1) write our own each/map/inject, (2) build closures that keep
# private state, (3) return early from inside a block, (4) write a custom
# control structure.
# Run:    crystal run program2_blocks.cr
# Tested: Crystal 1.11.2
# =====================================================================

# --- Part 1: our own iteration methods ------------------------------------
# A method that contains 'yield' accepts a BLOCK: { |x| ... } or do |x| ... end.
# This block is NOT an object. The compiler INLINES it into the method at the
# call site, so there is no allocation and no call overhead. That is the key
# difference from Smalltalk, where every block is a BlockClosure object.
class Array(T)
  def my_each
    i = 0
    while i < size
      yield self[i]
      i += 1
    end
    self
  end

  # '&block : T -> U' declares the block's type: it takes a T and returns a U.
  # 'forall U' makes U a free type variable that the compiler infers from the
  # block's body. We still use 'yield', so the block remains inlined.
  def my_map(&block : T -> U) forall U
    result = [] of U
    my_each { |x| result << yield(x) }
    result
  end

  def my_inject(start : A, &block : A, T -> A) forall A
    acc = start
    my_each { |x| acc = yield(acc, x) }
    acc
  end

  # 'return' inside a yielded block returns from the method where the block
  # was WRITTEN (here my_find_first). It unwinds out of my_each, the same
  # idea as Smalltalk's ^ non-local return. Result type is 'T | Nil'.
  def my_find_first
    my_each { |x| return x if yield(x) }
    nil
  end
end

# --- Part 2: closures with private state ----------------------------------
# '-> { ... }' is a PROC LITERAL: unlike a yielded block, a Proc IS an object
# (a heap-allocated closure). Captured variables like 'count' are moved to
# the heap so they survive after make_counter returns.
# The return type '-> Int32' says "a Proc taking no args and returning Int32".
def make_counter : -> Int32
  count = 0
  -> { count += 1 }
end

# Two procs created in the same scope share the same captured variable.
def make_shared_pair : Tuple(-> Int32, -> Int32)
  n = 0
  {-> { n += 1 }, -> { n }}
end

# --- Part 3: early return -------------------------------------------------
# Block case: 'return' leaves the enclosing METHOD (like Smalltalk's ^).
def block_return : String
  [1, 2, 3].each { |x| return "returned early at #{x}" if x > 1 }
  "finished loop (never reached)"
end

# Proc case: 'return' inside a proc literal leaves only the PROC.
# This is the opposite of Smalltalk, where ^ in a block always returns from
# the home method. Crystal avoids "dead context" returns by design.
def proc_return : String
  p = -> { return 1 }
  p.call
  "reached after proc.call: return only left the proc"
end

# --- Part 4: a custom control structure -----------------------------------
# Reopen Int to add 'my_times'. Because it uses 'yield', it behaves like a
# built-in loop and costs the same as writing the while loop by hand.
struct Int
  def my_times
    i = 1
    while i <= self
      yield i
      i += 1
    end
  end
end

nums = [1, 2, 3, 4, 5]

puts "=== Part 1: own each / map / inject / find_first ==="
nums.my_each { |x| print x, " " }
puts
puts "my_map (x * x)      = #{nums.my_map { |x| x * x }}"
puts "my_inject (sum)     = #{nums.my_inject(0) { |a, x| a + x }}"
puts "my_find_first (> 3) = #{nums.my_find_first { |x| x > 3 }.inspect}"
puts "my_find_first (>99) = #{nums.my_find_first { |x| x > 99 }.inspect}"
# The compiler infers the result type of find_first as (Int32 | Nil):
puts "type of result      = #{typeof(nums.my_find_first { |x| x > 3 })}"

puts
puts "=== Part 2: closures keep private state ==="
counter_a = make_counter
counter_b = make_counter
3.times { counter_a.call }
counter_b.call
puts "counter_a (3 calls) = #{counter_a.call} on the 4th call"
puts "counter_b (1 call)  = #{counter_b.call} on the 2nd call"
inc, read = make_shared_pair
inc.call
inc.call
puts "shared pair: inc twice, read = #{read.call}"
puts "counter_a.class     = #{counter_a.class}"

puts
puts "=== Part 3: early return ==="
puts block_return
puts proc_return

puts
puts "=== Part 4: custom control structure ==="
3.my_times { |i| puts "my_times iteration #{i}" }

# A yielded block has no object identity: you cannot store it in a variable.
# To keep it you must capture it as a Proc with '&block' and call it.
puts
double_it = ->(x : Int32) { x * 2 }
puts "Proc literal class  = #{double_it.class}"
puts "Proc arity          = #{double_it.arity}"
