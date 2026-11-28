# Mystery Solver (Elixir version)
#
# Every suspect has exactly one weapon and is in exactly one room. The
# solver finds the assignments that fit the clues and names the
# culprit. See elixir/README.md for how to run it, and prolog/README.md
# for the case file format and the meaning of each result.

defmodule Mystery do
  @headings ["suspects", "weapons", "rooms", "culprit"]
  @max_suspects 6

  # ---------------------------------------------------------------------
  # Solving
  #
  # A case is a map with the keys :suspects, :weapons, :rooms, :clues
  # and :culprit.
  #
  # The search is "generate and test", like the Prolog version, but
  # Elixir has no backtracking, so the orderings are produced by a
  # Stream. A Stream is lazy: it describes a sequence without building
  # it, and only computes the next item when something asks for it.
  # Enum.take(stream, 2) therefore stops the whole search after two
  # solutions, which is what limit(2, ...) does in Prolog.
  #
  # Weapon orderings are checked against the clues before any room
  # ordering is tried for them, so a bad weapon ordering is thrown away
  # early. The number of orderings grows as (n!)^2, so cases are
  # limited to 6 suspects.
  # ---------------------------------------------------------------------

  # Every ordering of a list, produced lazily. For each item x, it puts
  # x in front of every ordering of the remaining items. list -- [x]
  # returns the list without x.
  defp permutations([]), do: [[]]

  defp permutations(list) do
    Stream.flat_map(list, fn x ->
      Stream.map(permutations(list -- [x]), fn rest -> [x | rest] end)
    end)
  end

  # Stream.flat_map/2 turns each weapon ordering into zero or more
  # solutions. Returning [] drops the ordering, which plays the role of
  # a failed goal in Prolog.
  #
  # excluded is a list of suspects who may not be the culprit. It is
  # empty for a normal search; result/3 uses it to look for a solution
  # with a different culprit.
  defp solutions(c, excluded) do
    Stream.flat_map(permutations(c.weapons), fn ws ->
      weapon_owners = owners([c.suspects, ws], c.suspects)

      if consistent?(c.clues, weapon_owners) and
           allowed_culprit?(c.culprit, weapon_owners, excluded) do
        Stream.flat_map(permutations(c.rooms), fn rs ->
          all_owners = owners([c.suspects, ws, rs], c.suspects)

          if consistent?(c.clues, all_owners) and
               allowed_culprit?(c.culprit, all_owners, excluded) do
            people = Enum.zip([c.suspects, ws, rs])
            [{people, all_owners[c.culprit]}]
          else
            []
          end
        end)
      else
        []
      end
    end)
  end

  # Builds a map from each name to the suspect it belongs to. A suspect
  # belongs to themselves, so "same butler study" and "same knife study"
  # are checked the same way. Enum.zip pairs the nth name of a list
  # with the nth suspect.
  defp owners(lists, suspects) do
    lists
    |> Enum.flat_map(fn names -> Enum.zip(names, suspects) end)
    |> Map.new()
  end

  # A clue is only checked once both of its names have an owner, so the
  # weapon-only stage skips clues that mention rooms.
  defp consistent?(clues, owners) do
    Enum.all?(clues, fn {_type, a, b} = clue ->
      not (Map.has_key?(owners, a) and Map.has_key?(owners, b)) or holds?(clue, owners)
    end)
  end

  # Unlike Prolog, Elixir does not unify, so "same" is an explicit
  # equality test between the two owners.
  defp holds?({"same", a, b}, owners), do: owners[a] == owners[b]
  defp holds?({"not", a, b}, owners), do: owners[a] != owners[b]

  defp allowed_culprit?(culprit, owners, excluded) do
    case Map.fetch(owners, culprit) do
      {:ok, who} -> who not in excluded
      :error -> true
    end
  end

  # With two solutions, a second search looks for any solution whose
  # culprit is not the first one's. Enum.empty?/1 only needs the first
  # item of the stream, so it stops as soon as one is found. If there is
  # none, the culprit is certain even though other details are not.
  defp solve(c) do
    case Enum.take(solutions(c, []), 2) do
      [] -> :none
      [one] -> {:solved, one}
      [{_, who}, _] -> if Enum.empty?(solutions(c, [who])), do: {:partial, who}, else: :ambiguous
    end
  end

  # ---------------------------------------------------------------------
  # Reading a case file
  #
  # Problems in a case file are returned as {:error, message} instead
  # of being thrown. Each step returns {:ok, value} or {:error, message},
  # and `with` chains the steps: it keeps going while each result
  # matches the pattern on the left of <-, and returns the first result
  # that does not match. So the first error found falls straight out of
  # the chain, much like a throw in the Prolog version, but the error is
  # an ordinary return value that is visible in each function's result.
  # ---------------------------------------------------------------------

  defp read_case(file) do
    with {:ok, content} <- read_file(file),
         {:ok, entries} <- parse_lines(content) do
      build_case(entries)
    end
  end

  defp read_file(file) do
    if File.regular?(file),
      do: {:ok, file |> File.read!() |> String.replace_prefix(<<0xFEFF::utf8>>, "")},
      else: {:error, "cannot read file"}
  end

  # Enum.with_index(1) numbers the lines from 1 before blank lines are
  # removed, so error messages show the real line number.
  # Enum.reduce_while/3 walks the lines and stops at the first one that
  # cannot be parsed: {:cont, acc} keeps going and {:halt, acc} stops.
  defp parse_lines(content) do
    content
    |> String.downcase()
    |> String.split("\n")
    |> Enum.map(&trim/1)
    |> Enum.with_index(1)
    |> Enum.reject(fn {line, _n} -> line == "" end)
    |> Enum.reduce_while({:ok, []}, fn {line, n}, {:ok, entries} ->
      case parse_line(line, n) do
        {:ok, entry} -> {:cont, {:ok, [entry | entries]}}
        error -> {:halt, error}
      end
    end)
    |> case do
      {:ok, entries} -> {:ok, Enum.reverse(entries)}
      error -> error
    end
  end

  # Removes spaces, tabs and carriage returns from both ends, the same
  # characters the Prolog version strips.
  defp trim(text), do: String.replace(text, ~r/^[ \t\r]+|[ \t\r]+$/, "")

  # A line with a colon is a heading such as "suspects: a, b, c".
  # Anything else is a clue such as "not chef study". parts: 2 splits
  # only at the first colon.
  defp parse_line(line, n) do
    entry =
      if String.contains?(line, ":") do
        [key, value] = String.split(line, ":", parts: 2)
        names = value |> String.split(",") |> Enum.map(&trim/1) |> Enum.reject(&(&1 == ""))
        heading(trim(key), names, n)
      else
        line |> String.split([" ", "\t"]) |> Enum.reject(&(&1 == "")) |> clue(n)
      end

    case entry do
      nil -> {:error, "line #{n}: cannot understand '#{line}'"}
      entry -> {:ok, entry}
    end
  end

  # Guards (the `when` part) add conditions a clause must meet before it
  # is chosen. The culprit heading must name exactly one item, and a
  # heading needs at least one name. A clause that returns nil means
  # the line was not understood.
  defp heading("culprit", [_] = names, n), do: {:head, "culprit", n, names}
  defp heading("culprit", _names, _n), do: nil
  defp heading(key, [_ | _] = names, n) when key in @headings, do: {:head, key, n, names}
  defp heading(_key, _names, _n), do: nil

  defp clue([type, a, b], n) when type in ["same", "not"], do: {:clue, n, type, a, b}
  defp clue(_words, _n), do: nil

  # Checks that the case is complete and that every name in the clues
  # was declared. The patterns on the left of <- also pull values out,
  # e.g. {:ok, _, suspects} keeps the list of suspect names.
  defp build_case(entries) do
    with :ok <- no_repeated_headings(entries),
         {:ok, _, suspects} <- required(entries, "suspects"),
         {:ok, _, weapons} <- required(entries, "weapons"),
         {:ok, _, rooms} <- required(entries, "rooms"),
         {:ok, culprit_line, [culprit]} <- required(entries, "culprit"),
         :ok <- same_sizes(suspects, weapons, rooms),
         :ok <- size_limit(suspects),
         all = suspects ++ weapons ++ rooms,
         :ok <- no_duplicate_names(all),
         :ok <- known_names(entries, culprit, culprit_line, all) do
      clues = for {:clue, _n, type, a, b} <- entries, do: {type, a, b}

      {:ok,
       %{suspects: suspects, weapons: weapons, rooms: rooms, clues: clues, culprit: culprit}}
    end
  end

  # Walks the entries in file order while remembering the headings
  # already seen in a MapSet. The first heading seen twice is reported.
  defp no_repeated_headings(entries) do
    Enum.reduce_while(entries, MapSet.new(), fn
      {:head, key, n, _names}, seen ->
        if key in seen,
          do: {:halt, {:error, "line #{n}: repeated '#{key}' line"}},
          else: {:cont, MapSet.put(seen, key)}

      _clue, seen ->
        {:cont, seen}
    end)
    |> case do
      {:error, _} = error -> error
      _seen -> :ok
    end
  end

  # Enum.find_value/2 returns the first non-nil result, here the line
  # number and names of the matching heading.
  defp required(entries, key) do
    found =
      Enum.find_value(entries, fn
        {:head, ^key, n, names} -> {:ok, n, names}
        _ -> nil
      end)

    found || {:error, "missing '#{key}' line"}
  end

  defp same_sizes(suspects, weapons, rooms) do
    if length(suspects) == length(weapons) and length(weapons) == length(rooms),
      do: :ok,
      else: {:error, "suspects, weapons and rooms must have the same number of names"}
  end

  defp size_limit(suspects) do
    if length(suspects) <= @max_suspects,
      do: :ok,
      else: {:error, "cases can have at most #{@max_suspects} suspects"}
  end

  defp no_duplicate_names(all) do
    Enum.reduce_while(all, MapSet.new(), fn name, seen ->
      if name in seen,
        do: {:halt, {:error, "name '#{name}' is used more than once"}},
        else: {:cont, MapSet.put(seen, name)}
    end)
    |> case do
      {:error, _} = error -> error
      _seen -> :ok
    end
  end

  # The comprehension lists every name used in a clue with its line
  # number, in file order, and the culprit's name goes last.
  defp known_names(entries, culprit, culprit_line, all) do
    used =
      for({:clue, n, _type, a, b} <- entries, name <- [a, b], do: {name, n}) ++
        [{culprit, culprit_line}]

    case Enum.find(used, fn {name, _n} -> name not in all end) do
      nil -> :ok
      {name, n} -> {:error, "line #{n}: unknown name '#{name}'"}
    end
  end

  # ---------------------------------------------------------------------
  # Output
  #
  # Each case gives one line:
  #   STATUS | case | culprit | details
  # ---------------------------------------------------------------------

  # Errors from the case file come back from read_case/1 as
  # {:error, message}. try/rescue only catches unexpected crashes, such
  # as a file that exists but cannot be opened, so one bad case gives an
  # error result and the program carries on with the next case.
  def case_result(file) do
    name = file |> Path.basename() |> Path.rootname()

    outcome =
      try do
        case read_case(file) do
          {:ok, c} -> solve(c)
          {:error, message} -> {:error, message}
        end
      rescue
        _ -> {:error, "unexpected error while reading or solving the case"}
      end

    {name, outcome}
  end

  def case_line({name, outcome}) do
    {status, culprit, details} = describe(outcome)
    "#{status} | #{name} | #{culprit} | #{details}"
  end

  defp describe(:none), do: {"NO SOLUTION", "-", "the clues contradict each other"}

  defp describe({:solved, {people, who}}) do
    details = Enum.map_join(people, "; ", fn {s, w, r} -> "#{s}: #{w}, #{r}" end)
    {"SOLVED", "culprit: #{who}", details}
  end

  defp describe({:partial, who}), do: {"PARTIAL", "culprit: #{who}", "other details are not certain"}
  defp describe(:ambiguous), do: {"AMBIGUOUS", "-", "more than one suspect fits the clues"}
  defp describe({:error, message}), do: {"ERROR", "-", message}

  # Prints one result in the terminal. A solved case shows who had what
  # in a table; every other result shows its message.
  def show({name, outcome}) do
    {status, culprit, details} = describe(outcome)
    IO.puts("#{name}: #{status}")
    if culprit != "-", do: IO.puts("  #{culprit}")

    case outcome do
      {:solved, {people, _who}} ->
        IO.puts("")
        show_table(people)

      _ ->
        IO.puts("  #{details}")
    end

    IO.puts("")
  end

  # Each column is as wide as its longest entry plus two spaces.
  # String.pad_trailing/2 adds spaces on the right up to that width.
  defp show_table(people) do
    rows = [{"suspect", "weapon", "room"} | people]
    width1 = rows |> Enum.map(&String.length(elem(&1, 0))) |> Enum.max()
    width2 = rows |> Enum.map(&String.length(elem(&1, 1))) |> Enum.max()

    Enum.each(rows, fn {a, b, c} ->
      IO.puts("  " <> String.pad_trailing(a, width1 + 2) <> String.pad_trailing(b, width2 + 2) <> c)
    end)
  end

  # ---------------------------------------------------------------------
  # Running
  # ---------------------------------------------------------------------

  # __DIR__ is the folder this file is in, so the paths work no matter
  # where elixir is started from. File.mkdir_p!/1 creates the output
  # folder if it is missing.
  defp solve_all do
    input_dir = Path.expand("../../inputs/mystery", __DIR__)
    output_dir = Path.expand("../../output/elixir", __DIR__)

    results =
      input_dir
      |> File.ls!()
      |> Enum.filter(&(String.downcase(Path.extname(&1)) == ".txt"))
      |> Enum.sort()
      |> Enum.map(&case_result(Path.join(input_dir, &1)))

    File.mkdir_p!(output_dir)
    File.write!(Path.join(output_dir, "mystery.txt"), Enum.map_join(results, &(case_line(&1) <> "\n")))
    Enum.each(results, &show/1)
  end

  # With no arguments every case in inputs/mystery is solved and saved.
  # Otherwise each argument is treated as a case file and its result is
  # only printed.
  def main([]), do: solve_all()
  def main(files), do: Enum.each(files, &(&1 |> case_result() |> show()))
end

# System.argv() is the list of words typed after the file name.
Mystery.main(System.argv())
