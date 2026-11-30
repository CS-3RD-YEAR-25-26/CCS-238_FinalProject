#!/usr/bin/env bash
# Builds and runs every companion program and demo, writing the results
# to outputs/. Requires `fpc` (Free Pascal 3.2.2) and `nim` (Nim 2.4.2)
# on PATH. Usage:  bash run_all.sh
set -u
ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="$ROOT/outputs"
mkdir -p "$OUT"
cd "$ROOT"

{ echo "fpc: $(fpc -iV)  target $(fpc -iTP)-$(fpc -iTO)"
  nim -v | head -1
  echo "C backend: $(gcc --version | head -1)"
  echo "OS: $(uname -sr)"
  echo "Run at: $(date -u '+%Y-%m-%d %H:%M UTC')"; } > "$OUT/00_versions.txt"

# run <logfile> <label> <command...>: records the command, its output and exit code
run() {
  local log="$1"; shift; local label="$1"; shift
  { echo "\$ $label"; "$@" 2>&1; echo "[exit code: $?]"; echo; } >> "$log"
}
# compile helpers that print only diagnostics but keep the COMPILER's exit code
pas() { local o; o=$(fpc -Miso "$@" 2>&1); local rc=$?; echo "$o" | grep -E "Error|Warning|Fatal"; return $rc; }
nimc() { local o; o=$(nim c --hints:off "$@" 2>&1); local rc=$?; echo "$o" | grep -iE "error|warning"; return $rc; }

# ---------- Program 1 ----------
L="$OUT/program_01_validation.txt"; : > "$L"
cd "$ROOT/pascal/program_01_validation"
fpc -Miso -Cr validation.pas >/dev/null
run "$L" "./validation < scores.txt   (Pascal)" sh -c './validation < scores.txt'
cd "$ROOT/nim/program_01_validation"
nim c --hints:off validation.nim
run "$L" "./validation < scores.txt   (Nim)" sh -c './validation < scores.txt'
run "$L" "diff Pascal-output Nim-output" bash -c "diff <(cd $ROOT/pascal/program_01_validation && ./validation < scores.txt) <(./validation < scores.txt) && echo 'outputs identical'"

L="$OUT/program_01_demos.txt"; : > "$L"
cd "$ROOT/pascal/program_01_validation/demos"
fpc -Miso -Cr -odemo_rt_checked demo_runtime_range.pas >/dev/null
fpc -Miso     -odemo_rt_unchecked demo_runtime_range.pas >/dev/null
run "$L" "Pascal -Cr (range checks on):  echo 101 | ./demo_rt_checked" sh -c 'echo 101 | ./demo_rt_checked'
run "$L" "Pascal default (checks off):   echo 101 | ./demo_rt_unchecked" sh -c 'echo 101 | ./demo_rt_unchecked'
run "$L" "Pascal default (checks off):   echo 300 | ./demo_rt_unchecked" sh -c 'echo 300 | ./demo_rt_unchecked'
run "$L" "fpc -Miso demo_static_range.pas      (default)" pas demo_static_range.pas
run "$L" "fpc -Miso -Cr demo_static_range.pas  (checks on)" pas -Cr demo_static_range.pas
fpc -Miso demo_case_gap.pas >/dev/null
run "$L" "fpc -Miso demo_case_gap.pas && ./demo_case_gap" ./demo_case_gap
cd "$ROOT/nim/program_01_validation/demos"
nim c --hints:off -o:demo_debug demo_runtime_range.nim
nim c --hints:off -d:release -o:demo_release demo_runtime_range.nim
nim c --hints:off -d:danger -o:demo_danger demo_runtime_range.nim
run "$L" "Nim debug build:     echo 101 | ./demo_debug" sh -c 'echo 101 | ./demo_debug'
run "$L" "Nim -d:release:      echo 101 | ./demo_release" sh -c 'echo 101 | ./demo_release'
run "$L" "Nim -d:danger:       echo 101 | ./demo_danger" sh -c 'echo 101 | ./demo_danger'
run "$L" "Nim -d:danger:       echo 300 | ./demo_danger" sh -c 'echo 300 | ./demo_danger'
run "$L" "nim c demo_static_range.nim" nimc demo_static_range.nim
run "$L" "nim c demo_case_gap.nim" nimc demo_case_gap.nim

# ---------- Program 2 ----------
L="$OUT/program_02_recursion.txt"; : > "$L"
cd "$ROOT/pascal/program_02_recursion"
fpc -Miso -Cr recursion.pas >/dev/null
run "$L" "./recursion   (Pascal)" ./recursion
cd "$ROOT/nim/program_02_recursion"
nim c --hints:off recursion.nim
run "$L" "./recursion   (Nim)" ./recursion
run "$L" "diff Pascal-output Nim-output" bash -c "diff <($ROOT/pascal/program_02_recursion/recursion) <(./recursion) && echo 'outputs identical'"
L="$OUT/program_02_demos.txt"; : > "$L"
cd "$ROOT/pascal/program_02_recursion/demos"
run "$L" "fpc -Miso demo_conformant.pas     (ISO level-1 conformant array)" pas demo_conformant.pas
run "$L" "fpc -Miso demo_type_mismatch.pas  (array[1..3] passed as array[1..6])" pas demo_type_mismatch.pas
cd "$ROOT/nim/program_02_recursion/demos"
run "$L" "nim c demo_readonly_param.nim  (write to a non-var parameter)" nimc demo_readonly_param.nim

# ---------- Program 3 ----------
L="$OUT/program_03_lifetime.txt"; : > "$L"
cd "$ROOT/pascal/program_03_lifetime"
fpc -Miso -Cr lifetime.pas >/dev/null
fpc -Miso -Cr -gh -gl -olifetime_heaptrc lifetime.pas >/dev/null
run "$L" "./lifetime   (Pascal)" ./lifetime
run "$L" "./lifetime_heaptrc   (Pascal, FPC heap tracer: summary lines only)" sh -c './lifetime_heaptrc 2>&1 | grep -E "memory blocks|unfreed"'
cd "$ROOT/nim/program_03_lifetime"
nim c --hints:off --mm:orc -o:lifetime_orc lifetime.nim
nim c --hints:off --mm:arc -o:lifetime_arc lifetime.nim
run "$L" "./lifetime_orc   (Nim, --mm:orc, the default)" ./lifetime_orc
run "$L" "./lifetime_arc   (Nim, --mm:arc)  [diff against ORC run]" bash -c 'diff <(./lifetime_orc) <(./lifetime_arc)'
run "$L" "nim c --expandArc:dequeue lifetime.nim   (compiler-inserted hooks)" sh -c 'nim c --hints:off --expandArc:dequeue -o:/tmp/expand_tmp lifetime.nim 2>&1'
nim c --hints:off -o:demos/demo_leak demos/demo_hook_forgets_field.nim
run "$L" "demos/demo_hook_forgets_field.nim   (custom hook omits =destroy(n.next))" sh -c './demos/demo_leak | tail -3'

# ---------- Program 4 ----------
L="$OUT/program_04_compile_time.txt"; : > "$L"
cd "$ROOT/pascal/program_04_compile_time"
fpc -Miso -Cr compile_time.pas >/dev/null
run "$L" "./compile_time   (Pascal)" ./compile_time
cd "$ROOT/nim/program_04_compile_time"
nim c --hints:off --nimcache:./nimcache compile_time.nim
run "$L" "./compile_time   (Nim)" ./compile_time
run "$L" "grep -c sieve nimcache/@mcompile_time.nim.c   (is the sieve in the generated C? grep exits 1 when the count is 0)" sh -c 'grep -c sieve nimcache/@mcompile_time.nim.c'
run "$L" "grep the generated C for the finished prime table" sh -c "grep -o -E '\{\(\(NI\) 2\).*47\)\}' nimcache/@mcompile_time.nim.c"
run "$L" "nim c demos/demo_static_assert.nim   (wrong compile-time assertion)" nimc demos/demo_static_assert.nim

# clean object files
find "$ROOT" -name '*.o' -delete
echo "Done. Results are in $OUT"
