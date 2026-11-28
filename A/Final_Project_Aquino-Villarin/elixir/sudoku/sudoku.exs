# ==============================================================================
# CCS 238 Final Project (Aquino-Villarin) — Companion Program 1 (Elixir)
# Problem: 9x9 Sudoku Solver, Validator, and Uniqueness Checker
# ==============================================================================
#
# Language      : Elixir (Modern Language, 2012 — José Valim; runs on Erlang BEAM)
# Implementation: Elixir 1.20.5 (compiled with Erlang/OTP 29, ERTS 17.1.2)
# Shared Inputs : ../../inputs/sudoku/{easy,hard,multiple,invalid_duplicate,
#                 unsolvable,malformed}.txt
# Run (CLI)     : elixir elixir/sudoku/sudoku.exs
# Run (IEx REPL): $env:SUDOKU_NO_AUTO_RUN="1"; iex -r elixir/sudoku/sudoku.exs
#                 iex> Sudoku.Demo.run()
#
# CCS 238 Comparative Analysis Topics Exercised:
#   [Group A] Syntax and Semantics            : Modules (defmodule), pipe operator
#                                               (|>), compile-time attributes (@),
#                                               special form `__DIR__`.
#   [Group A] Names, Bindings, Scope, Lifetime: Immutable data structures,
#                                               lexical scope, match operator (=).
#   [Group A] Data Types and Type Systems     : Dynamic strong typing, atoms,
#                                               structs (defstruct), maps, tuples,
#                                               tagged result tuples ({:ok, _} |
#                                               {:error, _}), @type/@spec.
#   [Group B] Expressions & Control Structures: Multi-clause functions with guards
#                                               (when), case, with pipelines,
#                                               tail recursion, Enum.reduce_while.
#   [Group B] Subprograms & Parameter Passing : Unidirectional functions, pattern-
#                                               matched heads, arity overloading,
#                                               closures (& / fn -> end).
#   [Group B] Abstraction & Modularity        : Encapsulated modules, structs with
#                                               @enforce_keys, higher-order Enum.
#   [Group B] Exception Handling              : Tagged tuples ({:ok, _}/{:error, _})
#                                               + `with` happy-path pipelines vs.
#                                               custom `defexception` & `try/rescue`.
#   [Group B] Functional Programming          : Pure immutable state threading
#                                               (explicit constraint propagation &
#                                               MRV backtracking — contrasting
#                                               Prolog's implicit backtracking).
#   [Group B] Concurrency                     : Lightweight BEAM processes via
#                                               Task.async_stream/3 for parallel
#                                               multi-puzzle solving.
# ==============================================================================

# LANGUAGE CONSTRUCT: Custom Exception Definition (`defexception`)
defmodule Sudoku.InvalidBoardError do
  defexception [:reason, :message]

  @impl true
  def exception(reason) do
    %__MODULE__{
      reason: reason,
      message: "Invalid Sudoku board: #{inspect(reason)}"
    }
  end
end

# LANGUAGE CONSTRUCT: Shared File Input Parser using `__DIR__` & Pipes (`|>`)
defmodule Sudoku.Loader do
  @moduledoc """
  Loads shared Sudoku `.txt` puzzles from `inputs/sudoku/` relative to this
  script using Elixir's compile-time `__DIR__` special form.
  """

  @inputs_dir Path.expand("../../inputs/sudoku", __DIR__)

  @spec load_file(String.t()) :: {:ok, [[any()]]} | {:error, {:invalid_board, {:file_not_found, String.t()}}}
  def load_file(filename) do
    path = Path.join(@inputs_dir, filename)

    case File.read(path) do
      {:ok, content} ->
        grid =
          content
          |> String.split(~r/\r?\n/)
          |> Enum.map(&String.trim/1)
          |> Enum.reject(&(&1 == "" or String.starts_with?(&1, "#")))
          |> Enum.map(&parse_row/1)

        {:ok, grid}

      {:error, _posix} ->
        {:error, {:invalid_board, {:file_not_found, filename}}}
    end
  end

  defp parse_row(line) do
    line
    |> String.split(~r/\s+/, trim: true)
    |> Enum.map(fn
      "." ->
        0

      tok ->
        case Integer.parse(tok) do
          {n, ""} -> n
          _ -> tok
        end
    end)
  end
end

# LANGUAGE CONSTRUCT: Structs (`defstruct`) & Compile-Time Enforcement (`@enforce_keys`)
defmodule Sudoku.Board do
  @moduledoc """
  Immutable representation, validation, and pretty-printing of a 9x9 Sudoku grid.
  """

  @enforce_keys [:grid]
  defstruct [:grid]

  @type grid :: [[0..9]]
  @type t :: %__MODULE__{grid: grid()}

  @doc "Validates raw input into an immutable `%Sudoku.Board{}` struct."
  @spec new(any()) :: {:ok, t()} | {:error, any()}
  def new(raw_grid) do
    # LANGUAGE CONSTRUCT: `with` Expression (Monadic Happy-Path Chaining)
    with :ok <- check_is_list(raw_grid),
         :ok <- check_row_count(raw_grid),
         :ok <- check_rows_and_cells(raw_grid),
         :ok <- check_no_initial_conflicts(raw_grid) do
      {:ok, %__MODULE__{grid: raw_grid}}
    end
  end

  # LANGUAGE CONSTRUCT: Multi-Clause Function Heads with Guard Clauses (`when`)
  defp check_is_list(grid) when is_list(grid), do: :ok
  defp check_is_list(_), do: {:error, :not_a_list}

  defp check_row_count(grid) when length(grid) == 9, do: :ok
  defp check_row_count(grid), do: {:error, {:wrong_row_count, length(grid)}}

  defp check_rows_and_cells(grid) do
    grid
    |> Enum.with_index(1)
    |> Enum.reduce_while(:ok, fn {row, r_idx}, :ok ->
      case validate_single_row(row, r_idx) do
        :ok -> {:cont, :ok}
        {:error, _} = err -> {:halt, err}
      end
    end)
  end

  defp validate_single_row(row, r_idx) when not is_list(row),
    do: {:error, {:row_not_a_list, r_idx}}

  defp validate_single_row(row, r_idx) when length(row) != 9,
    do: {:error, {:wrong_column_count, r_idx, length(row)}}

  defp validate_single_row(row, r_idx) do
    row
    |> Enum.with_index(1)
    |> Enum.reduce_while(:ok, fn {cell, c_idx}, :ok ->
      if is_integer(cell) and cell in 0..9 do
        {:cont, :ok}
      else
        {:halt, {:error, {:invalid_cell_value, r_idx, c_idx, cell}}}
      end
    end)
  end

  defp check_no_initial_conflicts(grid) do
    with :ok <- check_groups_unique(grid, :row),
         :ok <- check_groups_unique(transpose(grid), :column),
         :ok <- check_groups_unique(extract_blocks(grid), :box) do
      :ok
    end
  end

  defp check_groups_unique(groups, kind) do
    groups
    |> Enum.with_index(1)
    |> Enum.reduce_while(:ok, fn {group, idx}, :ok ->
      clues = Enum.filter(group, &(&1 != 0))

      case find_duplicate(clues, MapSet.new()) do
        :none -> {:cont, :ok}
        {:dup, val} -> {:halt, {:error, {:duplicate_clue, kind, idx, val}}}
      end
    end)
  end

  # LANGUAGE CONSTRUCT: Tail-Recursive Function with `[head | tail]` Matching
  defp find_duplicate([], _seen), do: :none

  defp find_duplicate([h | t], seen) do
    if MapSet.member?(seen, h),
      do: {:dup, h},
      else: find_duplicate(t, MapSet.put(seen, h))
  end

  def transpose(grid), do: Enum.zip_with(grid, &Function.identity/1)

  def extract_blocks(grid) do
    for br <- 0..2, bc <- 0..2 do
      for r <- (br * 3)..(br * 3 + 2), c <- (bc * 3)..(bc * 3 + 2) do
        grid |> Enum.at(r) |> Enum.at(c)
      end
    end
  end

  def verify_solution(grid) when is_list(grid) and length(grid) == 9 do
    expected = [1, 2, 3, 4, 5, 6, 7, 8, 9]
    valid_group? = fn group -> length(group) == 9 and Enum.sort(group) == expected end

    Enum.all?(grid, valid_group?) and
      Enum.all?(transpose(grid), valid_group?) and
      Enum.all?(extract_blocks(grid), valid_group?)
  end

  def verify_solution(_), do: false

  def format(grid) do
    divider = "+-------+-------+-------+"

    rows =
      grid
      |> Enum.with_index(1)
      |> Enum.flat_map(fn {row, idx} ->
        formatted = format_row(row)
        if rem(idx, 3) == 0, do: [formatted, divider], else: [formatted]
      end)

    Enum.join([divider | rows], "\n")
  end

  defp format_row([a, b, c, d, e, f, g, h, i]) do
    [ca, cb, cc, cd, ce, cf, cg, ch, ci] = Enum.map([a, b, c, d, e, f, g, h, i], &cell_char/1)
    "| #{ca} #{cb} #{cc} | #{cd} #{ce} #{cf} | #{cg} #{ch} #{ci} |"
  end

  defp cell_char(0), do: "."
  defp cell_char(n), do: Integer.to_string(n)
end

defmodule Sudoku.Solver do
  @moduledoc """
  Pure functional Sudoku solver using Constraint Propagation (Naked Singles)
  and Minimum Remaining Values (MRV) recursive backtracking.
  """

  alias Sudoku.{Board, InvalidBoardError}

  # LANGUAGE CONSTRUCT: Compile-Time Module Attributes (`@all_coords`, `@peers`)
  @digits [1, 2, 3, 4, 5, 6, 7, 8, 9]
  @all_coords for r <- 0..8, c <- 0..8, do: {r, c}

  @peers Map.new(@all_coords, fn {r, c} = pos ->
           box_r = div(r, 3) * 3
           box_c = div(c, 3) * 3

           peers =
             for r2 <- 0..8,
                 c2 <- 0..8,
                 {r2, c2} != pos and
                   (r2 == r or c2 == c or
                      (div(r2, 3) * 3 == box_r and div(c2, 3) * 3 == box_c)) do
               {r2, c2}
             end

           {pos, peers}
         end)

  def solve(raw_grid) do
    case find_solutions(raw_grid, 1) do
      {:ok, [solution | _]} -> {:ok, solution}
      {:error, _} = err -> err
    end
  end

  def solve!(raw_grid) do
    case solve(raw_grid) do
      {:ok, solution} -> solution
      {:error, reason} -> raise InvalidBoardError, reason
    end
  end

  def find_solutions(raw_grid, max_solutions \\ 2) do
    with {:ok, %Board{grid: grid}} <- Board.new(raw_grid),
         {:ok, domains} <- initialize_domains(grid) do
      solutions =
        domains
        |> search([], max_solutions)
        |> Enum.reverse()
        |> Enum.map(&domains_to_grid/1)

      case solutions do
        [] -> {:error, :unsolvable}
        sols -> {:ok, sols}
      end
    else
      {:error, :contradiction} -> {:error, :unsolvable}
      {:error, reason} -> {:error, {:invalid_board, reason}}
    end
  end

  # LANGUAGE CONSTRUCT: `Task.async_stream/3` (BEAM Actor-Model Concurrency)
  def solve_batch_concurrent(named_puzzles) do
    named_puzzles
    |> Task.async_stream(
      fn {name, grid} ->
        t0 = System.monotonic_time(:microsecond)
        result = find_solutions(grid, 2)
        elapsed_ms = (System.monotonic_time(:microsecond) - t0) / 1000.0
        {name, result, elapsed_ms}
      end,
      ordered: true,
      max_concurrency: System.schedulers_online()
    )
    |> Enum.map(fn {:ok, item} -> item end)
  end

  defp initialize_domains(grid) do
    base_domains = Map.new(@all_coords, fn pos -> {pos, @digits} end)

    clues =
      for {row, r} <- Enum.with_index(grid),
          {val, c} <- Enum.with_index(row),
          val != 0 do
        {{r, c}, val}
      end

    Enum.reduce_while(clues, {:ok, base_domains}, fn {pos, digit}, {:ok, doms} ->
      case assign(doms, pos, digit) do
        {:ok, updated} -> {:cont, {:ok, updated}}
        :contradiction -> {:halt, {:error, :contradiction}}
      end
    end)
  end

  defp assign(domains, pos, digit) do
    other_digits = List.delete(Map.fetch!(domains, pos), digit)

    Enum.reduce_while(other_digits, {:ok, domains}, fn d, {:ok, doms} ->
      case eliminate(doms, pos, d) do
        {:ok, updated} -> {:cont, {:ok, updated}}
        :contradiction -> {:halt, :contradiction}
      end
    end)
  end

  defp eliminate(domains, pos, digit) do
    current = Map.fetch!(domains, pos)

    if digit not in current do
      {:ok, domains}
    else
      case List.delete(current, digit) do
        [] ->
          :contradiction

        [sole] ->
          domains = Map.put(domains, pos, [sole])
          eliminate_from_peers(domains, Map.fetch!(@peers, pos), sole)

        remaining ->
          {:ok, Map.put(domains, pos, remaining)}
      end
    end
  end

  defp eliminate_from_peers(domains, peers, digit) do
    Enum.reduce_while(peers, {:ok, domains}, fn peer, {:ok, doms} ->
      case eliminate(doms, peer, digit) do
        {:ok, updated} -> {:cont, {:ok, updated}}
        :contradiction -> {:halt, :contradiction}
      end
    end)
  end

  defp search(_domains, acc, limit) when length(acc) >= limit, do: acc

  defp search(domains, acc, limit) do
    unsolved = Enum.filter(domains, fn {_pos, candidates} -> length(candidates) > 1 end)

    case unsolved do
      [] ->
        [domains | acc]

      candidates ->
        {best_pos, best_digits} =
          Enum.min_by(candidates, fn {_pos, digits} -> length(digits) end)

        Enum.reduce_while(best_digits, acc, fn digit, current_acc ->
          next_acc =
            case assign(domains, best_pos, digit) do
              {:ok, pruned} -> search(pruned, current_acc, limit)
              :contradiction -> current_acc
            end

          if length(next_acc) >= limit, do: {:halt, next_acc}, else: {:cont, next_acc}
        end)
    end
  end

  defp domains_to_grid(domains) do
    for r <- 0..8 do
      for c <- 0..8 do
        [digit] = Map.fetch!(domains, {r, c})
        digit
      end
    end
  end
end

defmodule Sudoku.Demo do
  alias Sudoku.{Board, InvalidBoardError, Loader, Solver}

  def run do
    IO.puts("==================================================================")
    IO.puts("  ELIXIR (Constraint Propagation + MRV) — 9x9 SUDOKU SOLVER")
    IO.puts("==================================================================")

    run_solve_file("easy.txt", "Test 1: Classic Medium/Easy Puzzle (inputs/sudoku/easy.txt)")
    run_solve_file("hard.txt", "Test 2: Arto Inkala Hard Puzzle (inputs/sudoku/hard.txt)")
    run_uniqueness_file("multiple.txt", "Test 3: Multiple-Solution Detection (inputs/sudoku/multiple.txt)")
    run_error_file("invalid_duplicate.txt", "Test 4: Error Handling — Duplicate Clue (inputs/sudoku/invalid_duplicate.txt)")
    run_error_file("unsolvable.txt", "Test 5: Error Handling — Unsolvable Board (inputs/sudoku/unsolvable.txt)")
    run_error_file("malformed.txt", "Test 6: Error Handling — Malformed Dimensions (inputs/sudoku/malformed.txt)")
    run_error_file("nonexistent.txt", "Test 7: Error Handling — Missing Input File (inputs/sudoku/nonexistent.txt)")
    run_exception_demo()
    run_concurrency_demo()

    IO.puts("==================================================================")
    IO.puts("  All Elixir Sudoku test cases completed.")
    IO.puts("==================================================================")
  end

  defp run_solve_file(filename, title) do
    IO.puts("\n--- #{title} ---")
    {:ok, board} = Loader.load_file(filename)
    IO.puts("Input Puzzle:")
    IO.puts(Board.format(board))

    t0 = System.monotonic_time(:microsecond)
    result = Solver.find_solutions(board, 2)
    elapsed_ms = (System.monotonic_time(:microsecond) - t0) / 1000.0

    case result do
      {:ok, [solution | more]} ->
        verified = if Board.verify_solution(solution), do: "PASS", else: "FAIL"
        uniqueness = if more == [], do: "Unique solution confirmed", else: "Multiple solutions exist"
        IO.puts("Solved Board:")
        IO.puts(Board.format(solution))

        IO.puts(
          "Status   : OK | Verification: #{verified} | #{uniqueness} | Time: #{Float.round(elapsed_ms, 2)} ms"
        )

      other ->
        IO.puts("Unexpected failure: #{inspect(other)}")
    end
  end

  defp run_uniqueness_file(filename, title) do
    IO.puts("\n--- #{title} ---")
    {:ok, board} = Loader.load_file(filename)

    t0 = System.monotonic_time(:microsecond)
    result = Solver.find_solutions(board, 3)
    elapsed_ms = (System.monotonic_time(:microsecond) - t0) / 1000.0

    case result do
      {:ok, [first, second | _] = solutions} ->
        IO.puts(
          "Found #{length(solutions)} distinct solution(s) (capped at 3) in #{Float.round(elapsed_ms, 2)} ms."
        )

        IO.puts("First Solution:")
        IO.puts(Board.format(first))
        IO.puts("Second Solution (differs via explicit backtracking):")
        IO.puts(Board.format(second))

      other ->
        IO.puts("Result: #{inspect(other)}")
    end
  end

  defp run_error_file(filename, title) do
    IO.puts("\n--- #{title} ---")

    result =
      with {:ok, board} <- Loader.load_file(filename) do
        Solver.solve(board)
      end

    IO.puts("Handled Result: #{inspect(result)}")
  end

  defp run_exception_demo do
    IO.puts("\n--- Bonus (Elixir Exception Handling): `try/rescue` with Custom Exception ---")
    {:ok, invalid_board} = Loader.load_file("invalid_duplicate.txt")

    try do
      Solver.solve!(invalid_board)
    rescue
      e in InvalidBoardError ->
        IO.puts("Rescued %Sudoku.InvalidBoardError{}: #{Exception.message(e)}")
    end
  end

  defp run_concurrency_demo do
    IO.puts("\n--- Bonus (Elixir Concurrency): Parallel Batch Solve via Task.async_stream/3 ---")

    {:ok, easy} = Loader.load_file("easy.txt")
    {:ok, hard} = Loader.load_file("hard.txt")
    {:ok, unsolvable} = Loader.load_file("unsolvable.txt")

    batch = [{:easy, easy}, {:hard, hard}, {:unsolvable, unsolvable}]

    t0 = System.monotonic_time(:microsecond)
    results = Solver.solve_batch_concurrent(batch)
    total_ms = (System.monotonic_time(:microsecond) - t0) / 1000.0

    Enum.each(results, fn {name, res, ms} ->
      summary =
        case res do
          {:ok, sols} -> "OK (#{length(sols)} sol)"
          {:error, reason} -> "ERROR (#{inspect(reason)})"
        end

      IO.puts("  [BEAM Task] #{name}: #{summary} in #{Float.round(ms, 2)} ms")
    end)

    IO.puts("  Total parallel wall time: #{Float.round(total_ms, 2)} ms")
  end
end

if System.get_env("SUDOKU_NO_AUTO_RUN") != "1" do
  Sudoku.Demo.run()
end
