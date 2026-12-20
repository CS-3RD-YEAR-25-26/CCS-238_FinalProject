% ==============================================================================
% Dynamic Viewer Runner — Prolog Sudoku Bridge
% Invokes prolog/sudoku/sudoku.pl directly and emits structured JSON to stdout.
% ==============================================================================

:- use_module(library(http/json)).
:- use_module('../../prolog/sudoku/sudoku.pl').

viewer_run :-
    (   getenv('VIEWER_MODE', Mode)
    ->  true
    ;   Mode = 'file'
    ),
    (   Mode == 'grid'
    ->  run_grid_mode(Dict)
    ;   run_file_mode(Dict)
    ),
    json_write_dict(current_output, Dict, [width(0)]),
    nl.

run_file_mode(Dict) :-
    getenv('VIEWER_FILE', FileName),
    catch(
        (   sudoku:load_puzzle_file(FileName, Board),
            solve_and_build(Board, Dict)
        ),
        invalid_board(Reason),
        build_error_dict(error(invalid_board(Reason)), null, Dict)
    ).

run_grid_mode(Dict) :-
    catch(
        (   json_read_dict(current_input, Board),
            solve_and_build(Board, Dict)
        ),
        Error,
        (   term_string(Error, Msg),
            Dict = _{
                ok: false,
                timeMs: null,
                verified: false,
                unique: false,
                hasMore: false,
                solutionCount: 0,
                solutions: [],
                status: "Error",
                output: Msg,
                rawTerm: Msg,
                errorKind: "parse_error",
                errorDetail: null
            }
        )
    ).

solve_and_build(Board, Dict) :-
    get_time(T0),
    sudoku:find_solutions(Board, 4, Result),
    get_time(T1),
    ElapsedMs is (T1 - T0) * 1000.0,
    (   Result = ok(AllSolutions)
    ->  build_ok_dict(AllSolutions, ElapsedMs, Dict)
    ;   build_error_dict(Result, ElapsedMs, Dict)
    ).

build_ok_dict(AllSolutions, ElapsedMs, Dict) :-
    AllSolutions = [First|_],
    (   sudoku:verify_solution(First)
    ->  Verified = true, VerLabel = "PASS"
    ;   Verified = false, VerLabel = "FAIL"
    ),
    length(AllSolutions, FoundCount),
    (   FoundCount =:= 1
    ->  Solutions = AllSolutions,
        Count = 1,
        Unique = true,
        HasMore = false,
        Status = VerLabel,
        Output = "ok(Solution) · Unique",
        RawTerm = "ok(Solution)"
    ;   FoundCount > 3
    ->  AllSolutions = [S1, S2, S3|_],
        Solutions = [S1, S2, S3],
        Count = 3,
        Unique = false,
        HasMore = true,
        Status = "3+ Sols",
        Output = "ok([S1, S2, S3, ...]) · CLP(FD)",
        RawTerm = "ok([S1, S2, S3, ...])"
    ;   Solutions = AllSolutions,
        Count = FoundCount,
        Unique = false,
        HasMore = false,
        format(string(Status), "~w Sols", [Count]),
        (   Count =:= 3
        ->  Output = "ok([S1, S2, S3]) · CLP(FD)",
            RawTerm = "ok([S1, S2, S3])"
        ;   Output = "ok([S1, S2]) · CLP(FD)",
            RawTerm = "ok([S1, S2])"
        )
    ),
    Dict = _{
        ok: true,
        timeMs: ElapsedMs,
        verified: Verified,
        unique: Unique,
        hasMore: HasMore,
        solutionCount: Count,
        solutions: Solutions,
        status: Status,
        output: Output,
        rawTerm: RawTerm,
        errorKind: null,
        errorDetail: null
    }.

build_error_dict(Result, ElapsedMs, Dict) :-
    term_string(Result, RawStr),
    classify_error(Result, Status, ErrKind, Detail),
    Dict = _{
        ok: false,
        timeMs: ElapsedMs,
        verified: false,
        unique: false,
        hasMore: false,
        solutionCount: 0,
        solutions: [],
        status: Status,
        output: RawStr,
        rawTerm: RawStr,
        errorKind: ErrKind,
        errorDetail: Detail
    }.

classify_error(error(unsolvable), "Unsolvable", "unsolvable", null) :- !.
classify_error(error(invalid_board(duplicate_clue(Kind, Idx, Val))), "Caught", "duplicate_clue",
               _{ unit: KindStr, index: Idx, value: Val }) :- !,
    atom_string(Kind, KindStr).
classify_error(error(invalid_board(wrong_row_count(N))), "Caught", "wrong_row_count",
               _{ count: N }) :- !.
classify_error(error(invalid_board(wrong_column_count(Row, N))), "Caught", "wrong_column_count",
               _{ row: Row, count: N }) :- !.
classify_error(error(invalid_board(invalid_cell_value(Row, Col, Val))), "Caught", "invalid_cell_value",
               _{ row: Row, col: Col, value: ValStr }) :- !,
    term_string(Val, ValStr).
classify_error(error(invalid_board(file_not_found(File))), "Caught", "file_not_found",
               _{ file: FileStr }) :- !,
    term_string(File, FileStr).
classify_error(_, "Caught", "invalid_board", null).
