# run with: elixir grades.exs

defmodule Grades do
  # |> passes each step's result into the next step, top to bottom:
  # clean up the line, split it at the spaces, turn each piece into a number
  def parse(line) do
    line
    |> String.trim()
    |> String.split()
    |> Enum.map(&Integer.parse/1)
  end

  # ok only if there is at least one grade and every grade is
  # a whole number from 0 to 100 with nothing extra after it
  def valid?(parsed) do
    parsed != [] and Enum.all?(parsed, &match?({n, ""} when n in 0..100, &1))
  end

  # add up the grades and divide by how many there are (always gives a decimal)
  def average(grades), do: Enum.sum(grades) / length(grades)

  # the passing grade has to be handed in, elixir can't swap it out like lisp can
  def remark(avg, passing), do: if(avg >= passing, do: "Passed", else: "Failed")

  # rounds a number to 2 decimals
  defp fmt(x), do: Float.round(x, 2)

  def main do
    # if the input is closed without typing anything, treat it as blank
    line =
      case IO.gets("Enter grades separated by spaces (e.g. 85 90 78): ") do
        :eof -> ""
        text -> text
      end

    parsed = parse(line)

    if valid?(parsed) do
      # keep just the numbers
      grades = Enum.map(parsed, fn {n, ""} -> n end)
      avg = average(grades)
      passing = 75
      IO.puts("\nGrades:  #{Enum.join(grades, " ")}")
      IO.puts("Average: #{fmt(avg)}")
      IO.puts("Regular (passing #{passing}):     #{remark(avg, passing)}")
      IO.puts("Scholarship (passing 85): #{remark(avg, 85)}")

      # wrong way: adding 5 here only lasts inside this if block,
      # so the extra points are lost after it (the compiler warns about this)
      if avg < passing do
        avg = avg + 5
      end

      IO.puts("Curve changed inside if (lost): #{fmt(avg)}")

      # right way: the if gives back an answer, and we save that answer
      curved_avg = if avg < passing, do: avg + 5, else: avg
      IO.puts("Curve saved from if (kept):     #{fmt(curved_avg)}")

      # ^ means "must equal this value". the program stops with an error
      # if the curved average isn't what we expect
      expected = avg + if(avg < passing, do: 5, else: 0)
      ^expected = curved_avg
      IO.puts("Pin match ^expected = curved_avg: OK")
      IO.puts("Final remark: #{remark(curved_avg, passing)}")

      # quote means "don't calculate this, just show it",
      # so elixir prints how it stores the formula internally
      IO.puts("Formula used:")
      IO.inspect(quote(do: Enum.sum(grades) / length(grades)))
    else
      IO.puts("\nInvalid input: enter at least one grade, numbers 0 to 100 only.")
    end
  end
end

Grades.main()
