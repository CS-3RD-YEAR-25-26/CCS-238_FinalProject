% ==============================================================================
% Dynamic Viewer Runner — Prolog Mystery Solver Bridge
% Invokes prolog/mystery/mystery.pl predicates without mutating output files
% and emits structured JSON (status, culprit, assignments, clues, timing).
% ==============================================================================

:- use_module(library(http/json)).
:- use_module(library(readutil)).
:- consult('../../prolog/mystery/mystery.pl').

viewer_run :-
    (   getenv('VIEWER_MODE', Mode)
    ->  true
    ;   Mode = 'file'
    ),
    (   Mode == 'custom'
    ->  run_custom_mode(Dict)
    ;   run_file_mode(Dict)
    ),
    json_write_dict(current_output, Dict, [width(0)]),
    nl,
    halt(0).

run_file_mode(Dict) :-
    getenv('VIEWER_FILE_PATH', FilePath),
    prolog_to_os_filename(File, FilePath),
    file_base_name(File, Base),
    file_name_extension(CaseName, _, Base),
    get_time(T0),
    catch(
        (   read_case_bom_safe(File, Case),
            solve(Case, Result),
            get_time(T1),
            ElapsedMs is (T1 - T0) * 1000.0,
            build_result_dict(CaseName, Case, Result, ElapsedMs, Dict)
        ),
        Error,
        (   get_time(T1),
            ElapsedMs is (T1 - T0) * 1000.0,
            build_error_dict(CaseName, Error, ElapsedMs, Dict)
        )
    ).

run_custom_mode(Dict) :-
    read_string(current_input, _, RawContent),
    get_time(T0),
    catch(
        (   parse_case_string(RawContent, Case),
            solve(Case, Result),
            get_time(T1),
            ElapsedMs is (T1 - T0) * 1000.0,
            build_result_dict("custom", Case, Result, ElapsedMs, Dict)
        ),
        Error,
        (   get_time(T1),
            ElapsedMs is (T1 - T0) * 1000.0,
            build_error_dict("custom", Error, ElapsedMs, Dict)
        )
    ).

read_case_bom_safe(File, Case) :-
    (   exists_file(File)
    ->  true
    ;   throw(case_error("cannot read file"))
    ),
    read_file_to_string(File, Content, []),
    parse_case_string(Content, Case).

strip_bom(Str, Clean) :-
    (   sub_string(Str, 0, 1, After, "\uFEFF")
    ->  sub_string(Str, 1, After, 0, Clean)
    ;   Clean = Str
    ).

parse_case_string(Content0, Case) :-
    strip_bom(Content0, Content),
    string_lower(Content, Lower),
    split_string(Lower, "\n", " \t\r", Lines),
    findall(N-Line, (nth1(N, Lines, Line), Line \== ""), Numbered),
    maplist(parse_line, Numbered, Entries),
    build_case(Entries, Case).

build_result_dict(CaseName, case(Suspects, Weapons, Rooms, Clues, TargetItem), Result, ElapsedMs, Dict) :-
    describe(Result, Status, CulpritField, Details),
    format(string(OutLine), "~w | ~w | ~w | ~w", [Status, CaseName, CulpritField, Details]),
    result_culprit(Result, CulpritName),
    result_assignments(Result, Assignments),
    maplist(atom_string, Suspects, SuspectStrs),
    maplist(atom_string, Weapons, WeaponStrs),
    maplist(atom_string, Rooms, RoomStrs),
    maplist(clue_dict, Clues, ClueDicts),
    atom_string(TargetItem, TargetStr),
    atom_string(CaseName, CaseNameStr),
    Dict = _{
        ok: true,
        caseName: CaseNameStr,
        status: Status,
        culprit: CulpritName,
        culpritField: CulpritField,
        details: Details,
        line: OutLine,
        assignments: Assignments,
        parsed: _{
            suspects: SuspectStrs,
            weapons: WeaponStrs,
            rooms: RoomStrs,
            clues: ClueDicts,
            targetItem: TargetStr
        },
        timeMs: ElapsedMs,
        error: null
    }.

build_error_dict(CaseName, Error, ElapsedMs, Dict) :-
    error_text(Error, Details),
    atom_string(CaseName, CaseNameStr),
    format(string(OutLine), "ERROR | ~w | - | ~w", [CaseNameStr, Details]),
    Dict = _{
        ok: true,
        caseName: CaseNameStr,
        status: "ERROR",
        culprit: null,
        culpritField: "-",
        details: Details,
        line: OutLine,
        assignments: [],
        parsed: null,
        timeMs: ElapsedMs,
        error: Details
    }.

result_culprit(solved(_-Who), Str) :- !, atom_string(Who, Str).
result_culprit(partial(Who), Str) :- !, atom_string(Who, Str).
result_culprit(_, null).

result_assignments(solved(People-_), Dicts) :- !,
    maplist(person_dict, People, Dicts).
result_assignments(_, []).

person_dict(person(S, W, R), _{suspect: SS, weapon: WS, room: RS}) :-
    atom_string(S, SS),
    atom_string(W, WS),
    atom_string(R, RS).

clue_dict(clue(Type, A, B), _{type: TS, a: AS, b: BS}) :-
    atom_string(Type, TS),
    atom_string(A, AS),
    atom_string(B, BS).
