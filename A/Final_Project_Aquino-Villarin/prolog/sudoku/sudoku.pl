% ==============================================================================
% CCS 238 Final Project (Aquino-Villarin) — Companion Program 1 (Prolog)
% Problem: 9x9 Sudoku Solver, Validator, and Uniqueness Checker
% ==============================================================================
%
% Language      : Prolog (Historical Language, 1972 — Alain Colmerauer &
%                 Philippe Roussel)
% Implementation: SWI-Prolog version 11.0.1 for x64-win64
% Shared Inputs : ../../inputs/sudoku/{easy,hard,multiple,invalid_duplicate,
%                 unsolvable,malformed}.txt
% Run (CLI)     : swipl -q -s prolog/sudoku/sudoku.pl -g main -t halt
% Run (REPL)    : swipl prolog/sudoku/sudoku.pl
%                 ?- main.
%                 ?- load_puzzle_file('easy.txt', P), solve_sudoku(P, Sol), print_board(Sol).
%
% CCS 238 Comparative Analysis Topics Exercised:
%   [Group A] Syntax and Semantics            : Horn clauses, facts, rules,
%                                               directive declarations (:-).
%   [Group A] Names, Bindings, Scope, Lifetime: Single-assignment logic
%                                               variables, unification (=),
%                                               clause-local lexical scope,
%                                               anonymous variables (_),
%                                               automatic unbinding on backtrack.
%   [Group A] Data Types and Type Systems     : Untyped/dynamically typed terms,
%                                               lists ([Head|Tail]), compound
%                                               terms (error/1, ok/1), finite-
%                                               domain constrained variables.
%   [Group B] Expressions & Control Structures: Backtracking, cut (!), if-then-
%                                               else (-> ;), structural list
%                                               recursion, failure-driven search.
%   [Group B] Subprograms & Parameter Passing : Predicates with unification-based
%                                               argument passing (no return
%                                               values; results unified into
%                                               output arguments).
%   [Group B] Abstraction & Modularity        : :- module/2 export lists,
%                                               higher-order meta-predicates
%                                               (maplist/2, maplist/3, include/3).
%   [Group B] Exception Handling              : ISO Prolog catch/3 and throw/1
%                                               contrasted with logical failure
%                                               (false) + file I/O error handling.
%   [Group B] Logic Programming               : Declarative constraint modeling
%                                               via CLP(FD) separating problem
%                                               specification from search
%                                               strategy (labeling/2).
% ==============================================================================

% LANGUAGE CONSTRUCT: Module Directive (:- module/2)
% Prolog programs organize predicates into modules using a directive (a clause
% with no head, prefixed by `:-`). The second argument is an explicit export
% list of `Name/Arity` predicate indicators. Everything not listed stays
% encapsulated inside the `sudoku` module.
:- module(sudoku, [
    main/0,
    load_puzzle_file/2,
    validate_board/1,
    solve_sudoku/2,
    solve_sudoku_safe/2,
    find_solutions/3,
    verify_solution/1,
    print_board/1
]).

% LANGUAGE CONSTRUCT: Standard Library Imports (:- use_module/1)
% - `library(clpfd)` provides Constraint Logic Programming over Finite Domains
%   (operators `ins/2`, `all_distinct/1`, `transpose/2`, `labeling/2`).
% - `library(lists)` supplies standard list utilities (`append/2`, `member/2`).
% - `library(solution_sequences)` supplies `limit/2` to bound backtracking.
% - `library(readutil)` supplies `read_file_to_string/3` for shared input files.
:- use_module(library(clpfd)).
:- use_module(library(lists)).
:- use_module(library(solution_sequences)).
:- use_module(library(readutil)).

% ==============================================================================
% 1. SHARED INPUT FILE LOADER (READS FROM ../../inputs/sudoku/*.txt)
% ==============================================================================
% Both Prolog and Elixir read the EXACT same `.txt` puzzle files so test inputs
% are single-source-of-truth and file-parsing idioms can be directly compared.

% Resolve path relative to this `.pl` source file so execution works from ANY cwd.
input_file_path(FileName, FullPath) :-
    source_file(main, SourcePath),
    file_directory_name(SourcePath, ScriptDir),
    file_directory_name(ScriptDir, PrologDir),
    file_directory_name(PrologDir, ProjectRoot),
    atomic_list_concat([ProjectRoot, '/inputs/sudoku/', FileName], FullPath).

% load_puzzle_file(+FileName, -Board)
% Reads a whitespace-separated integer grid, ignoring `#` comment lines and
% blank lines. Throws `invalid_board(file_not_found(FileName))` if missing.
load_puzzle_file(FileName, Board) :-
    input_file_path(FileName, FullPath),
    (   exists_file(FullPath)
    ->  read_file_to_string(FullPath, Content, []),
        split_string(Content, "\n", "\r", RawLines),
        include(is_data_line, RawLines, DataLines),
        maplist(parse_row_line, DataLines, Board)
    ;   throw(invalid_board(file_not_found(FileName)))
    ).

is_data_line(Line) :-
    split_string(Line, "", " \t\r", [Trimmed]),
    Trimmed \== "",
    \+ sub_string(Trimmed, 0, 1, _, "#").

parse_row_line(Line, Row) :-
    split_string(Line, " \t", " \t\r", Tokens),
    exclude(=(""), Tokens, NonEmpty),
    maplist(parse_cell_token, NonEmpty, Row).

parse_cell_token(".", 0) :- !.
parse_cell_token(Tok, Num) :-
    (   number_string(Num, Tok)
    ->  true
    ;   Num = Tok
    ).

% ==============================================================================
% 2. INPUT VALIDATION & STRUCTURED EXCEPTION HANDLING
% ==============================================================================
% In Prolog, a predicate that fails simply returns `false`, which conflates
% "no solution exists" with "invalid input was supplied". To distinguish
% structural errors from logical unsatisfiability, ISO Prolog provides
% `throw/1` and `catch/3` using arbitrary compound terms as error descriptors.

validate_board(Board) :-
    % LANGUAGE CONSTRUCT: Negation-as-Failure (\+) & Runtime Type Check (`is_list/1`)
    (   \+ is_list(Board)
    ->  throw(invalid_board(not_a_list))
    ;   true
    ),
    length(Board, RowCount),
    % LANGUAGE CONSTRUCT: If-Then-Else (`Cond -> Then ; Else`)
    (   RowCount =:= 9
    ->  true
    ;   throw(invalid_board(wrong_row_count(RowCount)))
    ),
    validate_rows(Board, 1),
    validate_no_initial_conflicts(Board).

% LANGUAGE CONSTRUCT: Structural List Recursion with `[Head|Tail]` Pattern Matching
validate_rows([], _).
validate_rows([Row|Rest], RowIdx) :-
    (   \+ is_list(Row)
    ->  throw(invalid_board(row_not_a_list(RowIdx)))
    ;   true
    ),
    length(Row, ColCount),
    (   ColCount =:= 9
    ->  true
    ;   throw(invalid_board(wrong_column_count(RowIdx, ColCount)))
    ),
    validate_cells(Row, RowIdx, 1),
    % LANGUAGE CONSTRUCT: Arithmetic Evaluation (`is/2`) vs. Unification (`=`)
    NextRow is RowIdx + 1,
    validate_rows(Rest, NextRow).

validate_cells([], _, _).
validate_cells([Cell|Rest], RowIdx, ColIdx) :-
    (   integer(Cell), Cell >= 0, Cell =< 9
    ->  true
    ;   throw(invalid_board(invalid_cell_value(RowIdx, ColIdx, Cell)))
    ),
    NextCol is ColIdx + 1,
    validate_cells(Rest, RowIdx, NextCol).

validate_no_initial_conflicts(Board) :-
    check_groups_unique(Board, row, 1),
    transpose(Board, Columns),
    check_groups_unique(Columns, column, 1),
    extract_blocks(Board, Blocks),
    check_groups_unique(Blocks, box, 1).

check_groups_unique([], _, _).
check_groups_unique([Group|Rest], Kind, Idx) :-
    % LANGUAGE CONSTRUCT: Higher-Order Meta-Predicate (`include/3`)
    include(non_zero, Group, Clues),
    (   find_duplicate(Clues, Dup)
    ->  throw(invalid_board(duplicate_clue(Kind, Idx, Dup)))
    ;   NextIdx is Idx + 1,
        check_groups_unique(Rest, Kind, NextIdx)
    ).

non_zero(X) :- X =\= 0.

% find_duplicate(+List, -Duplicate)
% LANGUAGE CONSTRUCT: Variable Binding Lifetime Across Failure
% In Prolog, bindings created inside a goal that subsequently fails are
% automatically UNDONE on backtracking. Therefore, to pass the offending
% duplicate digit back to the caller, this predicate MUST *succeed* when a
% duplicate is detected (keeping `Dup` bound in the `->` branch) and *fail*
% when all elements are distinct!
find_duplicate([H|T], H) :-
    member(H, T), !.
find_duplicate([_|T], Dup) :-
    find_duplicate(T, Dup).

% ==============================================================================
% 3. BOARD REPRESENTATION BRIDGE (INTEGERS 0..9 <-> LOGIC VARIABLES)
% ==============================================================================
board_to_vars(IntBoard, VarBoard) :-
    maplist(row_to_vars, IntBoard, VarBoard).

row_to_vars(IntRow, VarRow) :-
    maplist(cell_to_var, IntRow, VarRow).

% LANGUAGE CONSTRUCT: Multi-Clause Pattern Matching + Cut (`!`)
% Replaces `0` with a fresh UNBOUND anonymous logic variable `_`.
cell_to_var(0, _) :- !.
cell_to_var(N, N) :- integer(N), N >= 1, N =< 9.

% ==============================================================================
% 4. DECLARATIVE CLP(FD) SUDOKU SOLVER
% ==============================================================================
% Declares WHAT constitutes a valid Sudoku solution rather than writing
% imperative loops or manual backtracking stacks. CLP(FD) propagates finite
% domain reductions automatically and backtracks over remaining choices.

solve_sudoku(IntBoard, Solution) :-
    board_to_vars(IntBoard, Rows),
    append(Rows, Vars),
    % LANGUAGE CONSTRUCT: CLP(FD) Domain Constraint (`ins/2`)
    Vars ins 1..9,
    maplist(all_distinct, Rows),
    transpose(Rows, Columns),
    maplist(all_distinct, Columns),
    extract_blocks(Rows, Blocks),
    maplist(all_distinct, Blocks),
    % First-Fail (`ff`) search heuristic — branches on smallest remaining domain
    labeling([ff], Vars),
    Solution = Rows.

% LANGUAGE CONSTRUCT: Deep Structural Pattern Matching on Fixed-Length Lists
extract_blocks([R1, R2, R3, R4, R5, R6, R7, R8, R9], Blocks) :-
    band_blocks(R1, R2, R3, B1, B2, B3),
    band_blocks(R4, R5, R6, B4, B5, B6),
    band_blocks(R7, R8, R9, B7, B8, B9),
    Blocks = [B1, B2, B3, B4, B5, B6, B7, B8, B9].

band_blocks(
    [A1,A2,A3, B1,B2,B3, C1,C2,C3],
    [A4,A5,A6, B4,B5,B6, C4,C5,C6],
    [A7,A8,A9, B7,B8,B9, C7,C8,C9],
    [A1,A2,A3,A4,A5,A6,A7,A8,A9],
    [B1,B2,B3,B4,B5,B6,B7,B8,B9],
    [C1,C2,C3,C4,C5,C6,C7,C8,C9]
).

% LANGUAGE CONSTRUCT: ISO Exception Handling (`catch/3`)
solve_sudoku_safe(IntBoard, Result) :-
    catch(
        (   validate_board(IntBoard),
            (   once(solve_sudoku(IntBoard, Solution))
            ->  Result = ok(Solution)
            ;   Result = error(unsolvable)
            )
        ),
        invalid_board(Reason),
        Result = error(invalid_board(Reason))
    ).

% LANGUAGE CONSTRUCT: All-Solutions Meta-Predicate (`findall/3`) + `limit/2`
find_solutions(IntBoard, MaxSolutions, Result) :-
    catch(
        (   validate_board(IntBoard),
            findall(Sol, limit(MaxSolutions, solve_sudoku(IntBoard, Sol)), Sols),
            (   Sols == []
            ->  Result = error(unsolvable)
            ;   Result = ok(Sols)
            )
        ),
        invalid_board(Reason),
        Result = error(invalid_board(Reason))
    ).

% ==============================================================================
% 5. INDEPENDENT POST-SOLVE VERIFIER (PURE PROLOG — NO CLP(FD))
% ==============================================================================
verify_solution(Board) :-
    length(Board, 9),
    maplist(valid_complete_group, Board),
    transpose(Board, Columns),
    maplist(valid_complete_group, Columns),
    extract_blocks(Board, Blocks),
    maplist(valid_complete_group, Blocks).

valid_complete_group(Group) :-
    length(Group, 9),
    sort(Group, [1, 2, 3, 4, 5, 6, 7, 8, 9]).

% ==============================================================================
% 6. PRETTY PRINTING
% ==============================================================================
print_board(Rows) :-
    writeln('+-------+-------+-------+'),
    print_rows(Rows, 1).

print_rows([], _).
print_rows([Row|Rest], RowIdx) :-
    print_row(Row),
    (   0 =:= RowIdx mod 3
    ->  writeln('+-------+-------+-------+')
    ;   true
    ),
    NextIdx is RowIdx + 1,
    print_rows(Rest, NextIdx).

print_row([A,B,C, D,E,F, G,H,I]) :-
    maplist(cell_char, [A,B,C, D,E,F, G,H,I], [CA,CB,CC, CD,CE,CF, CG,CH,CI]),
    format('| ~w ~w ~w | ~w ~w ~w | ~w ~w ~w |~n',
           [CA,CB,CC, CD,CE,CF, CG,CH,CI]).

cell_char(0, '.') :- !.
cell_char(V, '.') :- var(V), !.
cell_char(N, N).

% ==============================================================================
% 7. MAIN TEST RUNNER (DRIVEN BY SHARED inputs/sudoku/*.txt FILES)
% ==============================================================================
main :-
    writeln('=================================================================='),
    writeln('  PROLOG (SWI-Prolog CLP(FD)) — 9x9 SUDOKU SOLVER & VALIDATOR'),
    writeln('=================================================================='),
    run_solve_file('easy.txt',              'Test 1: Classic Medium/Easy Puzzle (inputs/sudoku/easy.txt)'),
    run_solve_file('hard.txt',              'Test 2: Arto Inkala Hard Puzzle (inputs/sudoku/hard.txt)'),
    run_uniqueness_file('multiple.txt',     'Test 3: Multiple-Solution Detection (inputs/sudoku/multiple.txt)'),
    run_error_file('invalid_duplicate.txt', 'Test 4: Error Handling — Duplicate Clue (inputs/sudoku/invalid_duplicate.txt)'),
    run_error_file('unsolvable.txt',        'Test 5: Error Handling — Unsolvable Board (inputs/sudoku/unsolvable.txt)'),
    run_error_file('malformed.txt',         'Test 6: Error Handling — Malformed Dimensions (inputs/sudoku/malformed.txt)'),
    run_error_file('nonexistent.txt',       'Test 7: Error Handling — Missing Input File (inputs/sudoku/nonexistent.txt)'),
    writeln('=================================================================='),
    writeln('  All Prolog Sudoku test cases completed.'),
    writeln('==================================================================').

run_solve_file(FileName, Title) :-
    nl,
    format('--- ~w ---~n', [Title]),
    load_puzzle_file(FileName, Board),
    writeln('Input Puzzle:'),
    print_board(Board),
    get_time(T0),
    find_solutions(Board, 2, Result),
    get_time(T1),
    ElapsedMs is (T1 - T0) * 1000.0,
    (   Result = ok([Solution|More])
    ->  (verify_solution(Solution) -> Verified = 'PASS' ; Verified = 'FAIL'),
        (More == [] -> Uniqueness = 'Unique solution confirmed' ; Uniqueness = 'Multiple solutions exist'),
        writeln('Solved Board:'),
        print_board(Solution),
        format('Status   : OK | Verification: ~w | ~w | Time: ~2f ms~n',
               [Verified, Uniqueness, ElapsedMs])
    ;   format('Unexpected failure: ~w~n', [Result])
    ).

run_uniqueness_file(FileName, Title) :-
    nl,
    format('--- ~w ---~n', [Title]),
    load_puzzle_file(FileName, Board),
    get_time(T0),
    find_solutions(Board, 3, Result),
    get_time(T1),
    ElapsedMs is (T1 - T0) * 1000.0,
    (   Result = ok(Solutions)
    ->  length(Solutions, Count),
        format('Found ~w distinct solution(s) (capped at 3) in ~2f ms.~n',
               [Count, ElapsedMs]),
        Solutions = [First, Second|_],
        writeln('First Solution:'),
        print_board(First),
        writeln('Second Solution (differs via backtracking):'),
        print_board(Second)
    ;   format('Result: ~w~n', [Result])
    ).

run_error_file(FileName, Title) :-
    nl,
    format('--- ~w ---~n', [Title]),
    catch(
        (   load_puzzle_file(FileName, Board),
            solve_sudoku_safe(Board, Result)
        ),
        invalid_board(Reason),
        Result = error(invalid_board(Reason))
    ),
    format('Handled Result: ~w~n', [Result]).
