# Author: Luis Rafael L. Ajoc
# Elixir demo script for functional programming
# This script demonstrate several functional programming concepts using the Elixir language
# Compiler used: elixirc

defmodule FuncProg do
  # Pure function
  def add(a, b), do: a + b

  # Recursion
  def power(_n, 0), do: 1
  def power(n, p) when p > 0, do: n * power(n, p - 1)

  # Functions for mapping and filtering
  def square(x), do: x * x
  def even?(x), do: rem(x, 2) == 0

  def run do
    IO.puts("Total: #{add(1, 2)}")
    IO.puts("Total: #{add(1, 2)}")

    IO.puts("\n----------------------------------------\n")

    IO.inspect(power(5, 5), label: "Always evaluates to 3125 (5^5)")

    IO.puts("\n----------------------------------------\n")

    numbers = [1, 2, 3, 4, 5, 6] # List used for input in map and filter functions, will not change

    IO.inspect(Enum.map(numbers, &square/1), label: "Squared")
    IO.inspect(Enum.filter(numbers, &even?/1), label: "Even numbers")
    IO.inspect(numbers, label: "Unchanged list")
  end
end

FuncProg.run()
