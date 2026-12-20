# Author: Luis Rafael L. Ajoc
# Elixir demo script for functional programming
# This script demonstrates concurrency using the Elixir language
# Compiler used: elixirc

# Each worker is an actor
# it receives a message, computes with its own state,
# and sends a result message back to the parent process

workers = 4
increments_per_worker = 100_000
parent = self()
request_ref = make_ref()

worker_pids =
  for _worker_id <- 1..workers do
    spawn(fn ->
      receive do
        {:count, ^request_ref, iterations} ->
          local_count =
            Enum.reduce(1..iterations, 0, fn _n, count ->
              count + 1
            end)

          send(parent, {:result, request_ref, self(), local_count})
      end
    end)
  end

Enum.each(worker_pids, fn worker_pid ->
  send(worker_pid, {:count, request_ref, increments_per_worker})
end)

total =
  Enum.reduce(1..workers, 0, fn _worker_number, sum ->
    receive do
      {:result, ^request_ref, _worker_pid, worker_count} ->
        sum + worker_count
    end
  end)

IO.puts("Workers: #{workers}")
IO.puts("Increments per worker: #{increments_per_worker}")
IO.puts("Total: #{total}")
