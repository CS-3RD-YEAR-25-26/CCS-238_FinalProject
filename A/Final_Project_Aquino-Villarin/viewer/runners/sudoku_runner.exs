# ==============================================================================
# Dynamic Viewer Runner — Elixir Sudoku Bridge
# Invokes elixir/sudoku/sudoku.exs directly and emits structured JSON to stdout.
# ==============================================================================

System.put_env("SUDOKU_NO_AUTO_RUN", "1")
Code.require_file("../../elixir/sudoku/sudoku.exs", __DIR__)

defmodule ViewerSudokuRunner do
  alias Sudoku.{Board, Loader, Solver}

  def run do
    mode = System.get_env("VIEWER_MODE") || "file"

    payload =
      case mode do
        "grid" -> run_grid_mode()
        _ -> run_file_mode()
      end

    IO.puts(JSON.encode!(payload))
  end

  defp run_file_mode do
    filename = System.fetch_env!("VIEWER_FILE")

    case Loader.load_file(filename) do
      {:ok, board} -> solve_and_build(board)
      {:error, _} = err -> build_error(err, nil)
    end
  end

  defp run_grid_mode do
    raw = IO.read(:stdio, :eof)

    case JSON.decode(raw) do
      {:ok, board} ->
        solve_and_build(board)

      {:error, reason} ->
        msg = "JSON decode error: #{inspect(reason)}"

        %{
          ok: false,
          timeMs: nil,
          verified: false,
          unique: false,
          hasMore: false,
          solutionCount: 0,
          solutions: [],
          status: "Error",
          output: msg,
          rawTerm: msg,
          errorKind: "parse_error",
          errorDetail: nil
        }
    end
  end

  defp solve_and_build(board) do
    t0 = System.monotonic_time(:microsecond)
    result = Solver.find_solutions(board, 4)
    elapsed_ms = (System.monotonic_time(:microsecond) - t0) / 1000.0

    case result do
      {:ok, solutions} -> build_ok(solutions, elapsed_ms)
      {:error, _} = err -> build_error(err, elapsed_ms)
    end
  end

  defp build_ok([first | _] = all_solutions, elapsed_ms) do
    verified = Board.verify_solution(first)
    ver_label = if verified, do: "PASS", else: "FAIL"
    found_count = length(all_solutions)
    has_more = found_count > 3
    solutions = Enum.take(all_solutions, 3)
    count = length(solutions)
    unique = found_count == 1

    {status, output, raw_term} =
      cond do
        unique ->
          {ver_label, "{:ok, solution} · Unique", "{:ok, solution}"}

        has_more ->
          {"3+ Sols", "{:ok, [s1, s2, s3, ...]} · MRV", "{:ok, [s1, s2, s3, ...]}"}

        count == 3 ->
          {"3 Sols", "{:ok, [s1, s2, s3]} · MRV", "{:ok, [s1, s2, s3]}"}

        true ->
          {"#{count} Sols", "{:ok, [s1, s2]} · MRV", "{:ok, [s1, s2]}"}
      end

    %{
      ok: true,
      timeMs: elapsed_ms,
      verified: verified,
      unique: unique,
      hasMore: has_more,
      solutionCount: count,
      solutions: solutions,
      status: status,
      output: output,
      rawTerm: raw_term,
      errorKind: nil,
      errorDetail: nil
    }
  end

  defp build_error(err, elapsed_ms) do
    raw_str = inspect(err)
    {status, kind, detail} = classify_error(err)

    %{
      ok: false,
      timeMs: elapsed_ms,
      verified: false,
      unique: false,
      hasMore: false,
      solutionCount: 0,
      solutions: [],
      status: status,
      output: raw_str,
      rawTerm: raw_str,
      errorKind: kind,
      errorDetail: detail
    }
  end

  defp classify_error({:error, :unsolvable}), do: {"Unsolvable", "unsolvable", nil}

  defp classify_error({:error, {:invalid_board, {:duplicate_clue, unit, idx, val}}}) do
    {"Caught", "duplicate_clue", %{unit: Atom.to_string(unit), index: idx, value: val}}
  end

  defp classify_error({:error, {:invalid_board, {:wrong_row_count, n}}}) do
    {"Caught", "wrong_row_count", %{count: n}}
  end

  defp classify_error({:error, {:invalid_board, {:wrong_column_count, row, n}}}) do
    {"Caught", "wrong_column_count", %{row: row, count: n}}
  end

  defp classify_error({:error, {:invalid_board, {:invalid_cell_value, row, col, val}}}) do
    {"Caught", "invalid_cell_value", %{row: row, col: col, value: inspect(val)}}
  end

  defp classify_error({:error, {:invalid_board, {:file_not_found, file}}}) do
    {"Caught", "file_not_found", %{file: to_string(file)}}
  end

  defp classify_error(_), do: {"Caught", "invalid_board", nil}
end

ViewerSudokuRunner.run()
