# ==============================================================================
# Dynamic Viewer Runner — Elixir Grammar Checker Bridge
# Loads the live Grammar module from elixir/grammar/grammar.exs without
# invoking top-level Grammar.main/1 (so output/elixir/grammar.txt is untouched)
# and emits structured JSON with genuine parser timings to stdout.
# ==============================================================================

grammar_path = Path.expand("../../elixir/grammar/grammar.exs", __DIR__)
source = File.read!(grammar_path)
lib_source = Regex.replace(~r/^\s*Grammar\.main\(System\.argv\(\)\)\s*$/m, source, "")

lexicon_helper = """
  def __viewer_lexicon__ do
    %{
      determiners: @determiners |> Map.keys() |> Enum.sort(),
      nouns: @nouns |> Map.keys() |> Enum.sort(),
      adjectives: Enum.sort(@adjectives),
      verbs: @verbs |> Map.keys() |> Enum.sort(),
      prepositions: Enum.sort(@prepositions)
    }
  end
"""

has_lexicon_attrs =
  Enum.all?(
    ["@determiners", "@nouns", "@adjectives", "@verbs", "@prepositions"],
    &String.contains?(lib_source, &1)
  )

eval_source =
  if has_lexicon_attrs do
    Regex.replace(~r/\bend(?:\s|#[^\n]*)*\z/, lib_source, "\n#{lexicon_helper}\nend\n")
  else
    lib_source
  end

Code.eval_string(eval_source, [], file: grammar_path)

defmodule ViewerGrammarRunner do
  def run do
    mode = System.get_env("VIEWER_MODE") || "file"

    payload =
      case mode do
        "sentence" -> run_sentence_mode()
        "lexicon" -> run_lexicon_mode()
        _ -> run_file_mode()
      end

    IO.puts(JSON.encode!(payload))
  end

  defp extract_lexicon do
    if function_exported?(Grammar, :__viewer_lexicon__, 0) do
      apply(Grammar, :__viewer_lexicon__, [])
    else
      nil
    end
  end

  defp run_lexicon_mode do
    %{
      ok: true,
      lexicon: extract_lexicon()
    }
  end

  defp run_sentence_mode do
    line =
      IO.read(:stdio, :eof)
      |> to_string()
      |> String.trim()

    item = eval_sentence(1, line)
    valid_count = if item.valid, do: 1, else: 0

    %{
      ok: true,
      timeMs: item.timeMs,
      total: 1,
      validCount: valid_count,
      invalidCount: 1 - valid_count,
      results: [item],
      lexicon: extract_lexicon()
    }
  end

  defp run_file_mode do
    file_path = System.fetch_env!("VIEWER_FILE_PATH")

    case File.read(file_path) do
      {:ok, content} ->
        lines =
          content
          |> String.replace_prefix(<<0xFEFF::utf8>>, "")
          |> String.split(~r/\r?\n/)
          |> Enum.map(&String.trim/1)
          |> Enum.reject(&(&1 == ""))

        t0 = System.monotonic_time(:microsecond)

        items =
          lines
          |> Enum.with_index(1)
          |> Enum.map(fn {line, idx} -> eval_sentence(idx, line) end)

        total_ms = (System.monotonic_time(:microsecond) - t0) / 1000.0
        total = length(items)
        valid_count = Enum.count(items, & &1.valid)

        %{
          ok: true,
          timeMs: total_ms,
          total: total,
          validCount: valid_count,
          invalidCount: total - valid_count,
          results: items,
          lexicon: extract_lexicon()
        }

      {:error, _} ->
        %{
          ok: false,
          timeMs: nil,
          total: 0,
          validCount: 0,
          invalidCount: 0,
          results: [],
          lexicon: extract_lexicon(),
          error: "file_not_found(#{file_path})"
        }
    end
  end

  defp eval_sentence(idx, line) do
    t0 = System.monotonic_time(:microsecond)
    result = line |> Grammar.tokenize() |> Grammar.classify()
    elapsed_ms = (System.monotonic_time(:microsecond) - t0) / 1000.0

    case result do
      {:valid, tree} ->
        tree_str = render_tree(tree)

        %{
          index: idx,
          sentence: line,
          valid: true,
          tree: tree_str,
          reason: nil,
          line: "VALID | #{line} | #{tree_str}",
          timeMs: elapsed_ms
        }

      {:invalid, reason} ->
        %{
          index: idx,
          sentence: line,
          valid: false,
          tree: nil,
          reason: reason,
          line: "INVALID | #{line} | #{reason}",
          timeMs: elapsed_ms
        }
    end
  end

  defp render_tree({name, children}),
    do: "#{name}(#{Enum.map_join(children, ",", &render_tree/1)})"

  defp render_tree(word) when is_binary(word), do: word
end

ViewerGrammarRunner.run()
