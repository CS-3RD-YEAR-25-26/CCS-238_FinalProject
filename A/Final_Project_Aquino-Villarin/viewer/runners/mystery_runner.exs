# ==============================================================================
# Dynamic Viewer Runner — Elixir Mystery Solver Bridge
# Loads the live Mystery module from elixir/mystery/mystery.exs without
# invoking top-level Mystery.main/1 (so output/elixir/mystery.txt is untouched)
# and emits structured JSON with genuine solver timings to stdout.
# ==============================================================================

mystery_path = Path.expand("../../elixir/mystery/mystery.exs", __DIR__)
source = File.read!(mystery_path)
lib_source = Regex.replace(~r/^\s*Mystery\.main\(System\.argv\(\)\)\s*$/m, source, "")

viewer_helper = """
  def __viewer_eval_file__(file) do
    name = file |> Path.basename() |> Path.rootname()
    t0 = System.monotonic_time(:microsecond)

    outcome =
      try do
        case read_case(file) do
          {:ok, c} -> {:parsed, c, solve(c)}
          {:error, message} -> {:case_error, message}
        end
      rescue
        _ -> {:case_error, "unexpected error while reading or solving the case"}
      end

    elapsed_ms = (System.monotonic_time(:microsecond) - t0) / 1000.0
    __viewer_format__(name, outcome, elapsed_ms)
  end

  def __viewer_eval_text__(name, raw_content) do
    t0 = System.monotonic_time(:microsecond)

    outcome =
      try do
        content = String.replace_prefix(raw_content, <<0xFEFF::utf8>>, "")

        case parse_lines(content) do
          {:ok, entries} ->
            case build_case(entries) do
              {:ok, c} -> {:parsed, c, solve(c)}
              {:error, message} -> {:case_error, message}
            end

          {:error, message} ->
            {:case_error, message}
        end
      rescue
        _ -> {:case_error, "unexpected error while reading or solving the case"}
      end

    elapsed_ms = (System.monotonic_time(:microsecond) - t0) / 1000.0
    __viewer_format__(name, outcome, elapsed_ms)
  end

  defp __viewer_format__(name, {:parsed, c, result}, elapsed_ms) do
    {status, culprit_field, details} = describe(result)
    line = "\#{status} | \#{name} | \#{culprit_field} | \#{details}"

    culprit =
      case result do
        {:solved, {_people, who}} -> who
        {:partial, who} -> who
        _ -> nil
      end

    assignments =
      case result do
        {:solved, {people, _who}} ->
          Enum.map(people, fn {s, w, r} -> %{suspect: s, weapon: w, room: r} end)

        _ ->
          []
      end

    clues = Enum.map(c.clues, fn {type, a, b} -> %{type: type, a: a, b: b} end)

    %{
      ok: true,
      caseName: name,
      status: status,
      culprit: culprit,
      culpritField: culprit_field,
      details: details,
      line: line,
      assignments: assignments,
      parsed: %{
        suspects: c.suspects,
        weapons: c.weapons,
        rooms: c.rooms,
        clues: clues,
        targetItem: c.culprit
      },
      timeMs: elapsed_ms,
      error: nil
    }
  end

  defp __viewer_format__(name, {:case_error, message}, elapsed_ms) do
    %{
      ok: true,
      caseName: name,
      status: "ERROR",
      culprit: nil,
      culpritField: "-",
      details: message,
      line: "ERROR | \#{name} | - | \#{message}",
      assignments: [],
      parsed: nil,
      timeMs: elapsed_ms,
      error: message
    }
  end
"""

eval_source = Regex.replace(~r/\bend(?:\s|#[^\n]*)*\z/, lib_source, "\n#{viewer_helper}\nend\n")
Code.eval_string(eval_source, [], file: mystery_path)

defmodule ViewerMysteryRunner do
  def run do
    mode = System.get_env("VIEWER_MODE") || "file"

    payload =
      case mode do
        "custom" ->
          raw = IO.read(:stdio, :eof) |> to_string()
          Mystery.__viewer_eval_text__("custom", raw)

        _ ->
          file_path = System.fetch_env!("VIEWER_FILE_PATH")
          Mystery.__viewer_eval_file__(file_path)
      end

    IO.puts(JSON.encode!(payload))
  end
end

ViewerMysteryRunner.run()
