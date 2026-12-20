% Mystery Solver (Prolog version)
%
% Every suspect has exactly one weapon and is in exactly one room. The
% solver finds the assignments that fit the clues and names the
% culprit. See prolog/README.md for how to run it, the case file
% format, and the meaning of each result.

% initialization(main, main) runs main/0 once the file is loaded and
% then halts.
:- initialization(main, main).

% prolog_load_context/2 gives the folder this file was loaded from, so
% the input and output paths work no matter where swipl is started.
:- dynamic script_dir/1.
:- prolog_load_context(directory, Dir), assertz(script_dir(Dir)).


% ---------------------------------------------------------------------
% Solving
%
% A case is stored as the term
%   case(Suspects, Weapons, Rooms, Clues, Culprit)
%
% The search is "generate and test". permutation/2 produces one
% ordering of the weapons, pairing the first suspect with the first
% weapon, and so on. The clues that only mention suspects and weapons
% are checked right away. Only if they pass does permutation/2 produce
% a room ordering, and then every clue is checked. If a check fails,
% Prolog backtracks into the most recent permutation/2 and gets the
% next ordering, so there is no loop written anywhere: backtracking
% does the looping. Checking weapons first means a bad weapon ordering
% is thrown away before any room ordering is tried for it.
%
% The number of orderings grows as (n!)^2, so cases are limited to 6
% suspects, which takes a few seconds at worst.
% ---------------------------------------------------------------------

% Excluded is a list of suspects who may not be the culprit. It is
% empty for a normal search; result/3 uses it to look for a solution
% with a different culprit. The culprit is checked as soon as its
% owner is known, so with a weapon as the culprit, a weapon ordering
% that gives it to an excluded suspect is dropped right away.
solution(case(Suspects, Weapons, Rooms, Clues, Culprit), Excluded, People-Who) :-
    permutation(Weapons, Ws),
    maplist([S, W, [S-S, W-S]]>>true, Suspects, Ws, WeaponGroups),
    append(WeaponGroups, WeaponOwners),
    consistent(Clues, WeaponOwners),
    allowed_culprit(Culprit, WeaponOwners, Excluded),
    permutation(Rooms, Rs),
    maplist([S, W, R, [S-S, W-S, R-S]]>>true, Suspects, Ws, Rs, Groups),
    append(Groups, Owners),
    consistent(Clues, Owners),
    allowed_culprit(Culprit, Owners, Excluded),
    memberchk(Culprit-Who, Owners),
    maplist([S, W, R, person(S, W, R)]>>true, Suspects, Ws, Rs, People).

% \+ Goal succeeds when Goal cannot be proven ("negation as failure").
allowed_culprit(Culprit, Owners, Excluded) :-
    (   memberchk(Culprit-Who, Owners)
    ->  \+ memberchk(Who, Excluded)
    ;   true
    ).

% Owners is a list of Item-Suspect pairs saying who each name belongs
% to. A suspect belongs to themselves, so "same butler study" and
% "same knife study" are checked the same way. [S, W, Group]>>Goal is
% a lambda (an unnamed predicate) from library(yall).
%
% A clue is only checked once both of its names have an owner, so the
% weapon-only stage skips clues that mention rooms.
consistent(Clues, Owners) :-
    forall(member(Clue, Clues),
           (   known(Clue, Owners)
           ->  holds(Clue, Owners)
           ;   true
           )).

known(clue(_, A, B), Owners) :-
    memberchk(A-_, Owners),
    memberchk(B-_, Owners).

% memberchk(A-Who, Owners) looks up A and binds Who to its owner. In
% the "same" clue, the second lookup reuses the bound Who, so it only
% succeeds if B has the same owner. No comparison is written out;
% unification does the check.
holds(clue(same, A, B), Owners) :-
    memberchk(A-Who, Owners),
    memberchk(B-Who, Owners).
holds(clue(not, A, B), Owners) :-
    memberchk(A-Who1, Owners),
    memberchk(B-Who2, Owners),
    Who1 \== Who2.

% limit(2, Goal) stops the search after two solutions, which is enough
% to tell "exactly one" apart from "more than one" without collecting
% every possible assignment.
%
% With two solutions, a second search looks for any solution whose
% culprit is not the first one's. The if-then-else (->) stops at the
% first such solution. If there is none, the culprit is certain even
% though other details are not.
solve(Case, Result) :-
    findall(Solution, limit(2, solution(Case, [], Solution)), Found),
    result(Found, Case, Result).

result([], _, none).
result([One], _, solved(One)).
result([_-Who, _], Case, Result) :-
    (   solution(Case, [Who], _)
    ->  Result = ambiguous
    ;   Result = partial(Who)
    ).


% ---------------------------------------------------------------------
% Reading a case file
%
% Problems in a case file are reported with throw/1 and caught with
% catch/3 in case_line/2. Throwing jumps straight out of however many
% predicates are running, so the checks below do not have to pass an
% error value back up by hand.
% ---------------------------------------------------------------------

read_case(File, Case) :-
    (   exists_file(File)
    ->  true
    ;   throw(case_error("cannot read file"))
    ),
    read_file_to_string(File, Content, []),
    string_lower(Content, Lower),
    split_string(Lower, "\n", " \t\r", Lines),
    findall(N-Line, (nth1(N, Lines, Line), Line \== ""), Numbered),
    maplist(parse_line, Numbered, Entries),
    build_case(Entries, Case).

% A line with a colon is a heading such as "suspects: a, b, c".
% Anything else is a clue such as "not chef study". The cut (!) at the
% end commits to the first clause once the line is understood, and the
% second clause only runs when it was not.
parse_line(N-Line, Entry) :-
    (   sub_string(Line, Before, _, After, ":")
    ->  sub_string(Line, 0, Before, _, KeyText),
        sub_string(Line, _, After, 0, ValueText),
        split_string(KeyText, "", " \t", [Key]),
        split_string(ValueText, ",", " \t", Parts0),
        exclude(==(""), Parts0, Parts),
        Parts \== [],
        maplist(atom_string, Names, Parts),
        heading(Key, Names, N, Entry)
    ;   split_string(Line, " \t", " \t", Words0),
        exclude(==(""), Words0, Words),
        maplist(atom_string, Atoms, Words),
        clue(Atoms, N, Entry)
    ),
    !.
parse_line(N-Line, _) :-
    format(string(Msg), "line ~w: cannot understand '~w'", [N, Line]),
    throw(case_error(Msg)).

% The culprit heading must name exactly one item.
heading(Key, Names, N, head(Key, N, Names)) :-
    memberchk(Key, ["suspects", "weapons", "rooms", "culprit"]),
    (   Key == "culprit"
    ->  Names = [_]
    ;   true
    ).

clue([Type, A, B], N, clue(N, Type, A, B)) :-
    memberchk(Type, [same, not]).

% Checks that the case is complete and that every name in the clues
% was declared. memberchk/2 with a partly filled pattern such as
% head("suspects", _, Suspects) finds the matching entry and fills in
% the rest of the pattern.
build_case(Entries, case(Suspects, Weapons, Rooms, Clues, Culprit)) :-
    no_repeated_headings(Entries),
    required("suspects", Entries, _, Suspects),
    required("weapons", Entries, _, Weapons),
    required("rooms", Entries, _, Rooms),
    required("culprit", Entries, CulpritLine, [Culprit]),
    (   length(Suspects, Size), length(Weapons, Size), length(Rooms, Size)
    ->  true
    ;   throw(case_error("suspects, weapons and rooms must have the same number of names"))
    ),
    (   Size =< 6
    ->  true
    ;   throw(case_error("cases can have at most 6 suspects"))
    ),
    append([Suspects, Weapons, Rooms], All),
    (   append(Before, [Dup|_], All), memberchk(Dup, Before)
    ->  format(string(Msg), "name '~w' is used more than once", [Dup]),
        throw(case_error(Msg))
    ;   true
    ),
    forall(member(clue(N, _, A, B), Entries),
           ( known_name(A, N, All), known_name(B, N, All) )),
    known_name(Culprit, CulpritLine, All),
    findall(clue(Type, A, B), member(clue(_, Type, A, B), Entries), Clues).

% append(Before, [Entry|_], Entries) walks through the entries in file
% order, with Before holding the ones already seen. The first heading
% that was already seen is reported.
no_repeated_headings(Entries) :-
    (   append(Before, [head(Key, N, _)|_], Entries),
        memberchk(head(Key, _, _), Before)
    ->  format(string(Msg), "line ~w: repeated '~w' line", [N, Key]),
        throw(case_error(Msg))
    ;   true
    ).

required(Key, Entries, N, Names) :-
    (   memberchk(head(Key, N, Names), Entries)
    ->  true
    ;   format(string(Msg), "missing '~w' line", [Key]),
        throw(case_error(Msg))
    ).

known_name(Name, N, All) :-
    (   memberchk(Name, All)
    ->  true
    ;   format(string(Msg), "line ~w: unknown name '~w'", [N, Name]),
        throw(case_error(Msg))
    ).


% ---------------------------------------------------------------------
% Output
%
% Each case gives one line:
%   STATUS | case | culprit | details
% ---------------------------------------------------------------------

% catch(Goal, Error, Recovery) runs Goal. If Goal throws, Error is
% unified with what was thrown and Recovery runs instead, so one bad
% case gives an error result and the program carries on with the next
% case.
case_result(File0, Name-Outcome) :-
    prolog_to_os_filename(File, File0),
    file_base_name(File, Base),
    file_name_extension(Name, _, Base),
    catch(( read_case(File, Case),
            solve(Case, Outcome) ),
          Error,
          ( error_text(Error, Msg), Outcome = error(Msg) )).

% Errors thrown by this program carry their own message. Anything else
% (running out of memory, a file that cannot be opened) gets a general
% message. The cut stops the general clauses from also matching.
error_text(case_error(Msg), Msg) :- !.
error_text(error(resource_error(_), _), "case is too large to solve") :- !.
error_text(_, "unexpected error while reading or solving the case").

case_line(Name-Outcome, Text) :-
    describe(Outcome, Status, Culprit, Details),
    format(string(Text), "~w | ~w | ~w | ~w", [Status, Name, Culprit, Details]).

describe(none, "NO SOLUTION", "-", "the clues contradict each other").
describe(solved(People-Who), "SOLVED", Culprit, Details) :-
    format(string(Culprit), "culprit: ~w", [Who]),
    maplist(person_text, People, Texts),
    atomic_list_concat(Texts, "; ", Details).
describe(partial(Who), "PARTIAL", Culprit, "other details are not certain") :-
    format(string(Culprit), "culprit: ~w", [Who]).
describe(ambiguous, "AMBIGUOUS", "-", "more than one suspect fits the clues").
describe(error(Msg), "ERROR", "-", Msg).

person_text(person(S, W, R), Text) :-
    format(string(Text), "~w: ~w, ~w", [S, W, R]).

% Prints one result in the terminal. A solved case shows who had what
% in a table; every other result shows its message.
show(Name-Outcome) :-
    describe(Outcome, Status, Culprit, Details),
    format("~w: ~w~n", [Name, Status]),
    (   Culprit \== "-"
    ->  format("  ~w~n", [Culprit])
    ;   true
    ),
    (   Outcome = solved(People-_)
    ->  nl,
        show_table(People)
    ;   format("  ~w~n", [Details])
    ),
    nl.

% Each column is as wide as its longest entry plus two spaces. In
% format/2, ~t~*| fills with spaces up to the column number given in
% the argument list, which lines the columns up.
show_table(People) :-
    maplist([person(S, W, R), [S, W, R]]>>true, People, Rows0),
    Rows = [[suspect, weapon, room]|Rows0],
    column_width(Rows, 1, Width1),
    column_width(Rows, 2, Width2),
    Stop1 is 2 + Width1 + 2,
    Stop2 is Stop1 + Width2 + 2,
    forall(member([A, B, C], Rows),
           format("  ~w~t~*|~w~t~*|~w~n", [A, Stop1, B, Stop2, C])).

column_width(Rows, N, Width) :-
    findall(Length,
            ( member(Row, Rows), nth1(N, Row, Item), atom_length(Item, Length) ),
            Lengths),
    max_list(Lengths, Width).


% ---------------------------------------------------------------------
% Running
% ---------------------------------------------------------------------

% The argv flag holds the words typed after the file name. With none,
% every case in inputs/mystery is solved and saved. Otherwise each
% argument is treated as a case file and its result is only printed.
main :-
    current_prolog_flag(argv, Args),
    (   Args == []
    ->  solve_all
    ;   forall(member(File, Args),
               ( case_result(File, Result), show(Result) ))
    ).

% directory_files/2 lists the folder, and include/3 keeps only the
% .txt files. msort/2 sorts them so the cases always come out in the
% same order. make_directory_path/1 creates the output folder if it is
% missing.
solve_all :-
    script_dir(Dir),
    atomic_list_concat([Dir, '/../../inputs/mystery'], InDir),
    atomic_list_concat([Dir, '/../../output/prolog'], OutDir),
    atomic_list_concat([OutDir, '/mystery.txt'], OutFile),
    directory_files(InDir, Files),
    include([F]>>file_name_extension(_, txt, F), Files, CaseFiles0),
    msort(CaseFiles0, CaseFiles),
    maplist([F, Path]>>atomic_list_concat([InDir, '/', F], Path), CaseFiles, Paths),
    maplist(case_result, Paths, Results),
    maplist(case_line, Results, Texts),
    make_directory_path(OutDir),
    setup_call_cleanup(
        open(OutFile, write, Out),
        forall(member(T, Texts), format(Out, "~w~n", [T])),
        close(Out)),
    forall(member(R, Results), show(R)).
