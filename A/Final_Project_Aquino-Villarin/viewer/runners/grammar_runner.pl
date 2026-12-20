% ==============================================================================
% Dynamic Viewer Runner — Prolog Grammar Checker Bridge
% Invokes prolog/grammar/grammar.pl predicates without mutating output files
% and emits structured JSON (including parse trees and live lexicon) to stdout.
% ==============================================================================

:- use_module(library(http/json)).
:- use_module(library(readutil)).
:- consult('../../prolog/grammar/grammar.pl').

viewer_run :-
    (   getenv('VIEWER_MODE', Mode)
    ->  true
    ;   Mode = 'file'
    ),
    (   Mode == 'sentence'
    ->  run_sentence_mode(Dict)
    ;   Mode == 'lexicon'
    ->  run_lexicon_mode(Dict)
    ;   run_file_mode(Dict)
    ),
    json_write_dict(current_output, Dict, [width(0)]),
    nl,
    halt(0).

run_lexicon_mode(Dict) :-
    extract_lexicon(Lexicon),
    Dict = _{
        ok: true,
        lexicon: Lexicon
    }.

run_sentence_mode(Dict) :-
    read_string(current_input, _, RawLine),
    split_string(RawLine, "", " \t\r\n", [Line]),
    eval_sentence(1, Line, Item),
    (   Item.valid == true
    ->  V = 1, I = 0
    ;   V = 0, I = 1
    ),
    extract_lexicon(Lexicon),
    Dict = _{
        ok: true,
        timeMs: Item.timeMs,
        total: 1,
        validCount: V,
        invalidCount: I,
        results: [Item],
        lexicon: Lexicon
    }.

run_file_mode(Dict) :-
    getenv('VIEWER_FILE_PATH', FilePath),
    (   exists_file(FilePath)
    ->  read_lines_bom_safe(FilePath, Lines),
        get_time(T0),
        eval_lines(Lines, 1, Items),
        get_time(T1),
        TotalMs is (T1 - T0) * 1000.0,
        length(Items, Total),
        include(is_valid_item, Items, ValidItems),
        length(ValidItems, ValidCount),
        InvalidCount is Total - ValidCount,
        extract_lexicon(Lexicon),
        Dict = _{
            ok: true,
            timeMs: TotalMs,
            total: Total,
            validCount: ValidCount,
            invalidCount: InvalidCount,
            results: Items,
            lexicon: Lexicon
        }
    ;   format(string(Msg), "file_not_found(~w)", [FilePath]),
        Dict = _{
            ok: false,
            timeMs: null,
            total: 0,
            validCount: 0,
            invalidCount: 0,
            results: [],
            error: Msg
        }
    ).

read_lines_bom_safe(File, Lines) :-
    read_file_to_string(File, Content0, []),
    (   sub_string(Content0, 0, 1, After, "\uFEFF")
    ->  sub_string(Content0, 1, After, 0, Content)
    ;   Content = Content0
    ),
    split_string(Content, "\n", " \t\r", Raw),
    exclude(==(""), Raw, Lines).

eval_lines([], _, []).
eval_lines([Line|Rest], Idx, [Item|Items]) :-
    eval_sentence(Idx, Line, Item),
    NextIdx is Idx + 1,
    eval_lines(Rest, NextIdx, Items).

eval_sentence(Idx, Line, Item) :-
    get_time(T0),
    tokenize(Line, Words),
    classify(Words, Result),
    get_time(T1),
    ElapsedMs is (T1 - T0) * 1000.0,
    (   Result = valid(Tree)
    ->  Valid = true,
        term_string(Tree, TreeStr),
        ReasonStr = null,
        format(string(OutLine), "VALID | ~w | ~w", [Line, Tree])
    ;   Result = invalid(Reason),
        Valid = false,
        TreeStr = null,
        atom_string(Reason, ReasonStr),
        format(string(OutLine), "INVALID | ~w | ~w", [Line, Reason])
    ),
    Item = _{
        index: Idx,
        sentence: Line,
        valid: Valid,
        tree: TreeStr,
        reason: ReasonStr,
        line: OutLine,
        timeMs: ElapsedMs
    }.

is_valid_item(Item) :-
    Item.valid == true.

extract_lexicon(_{
    determiners: Dets,
    nouns: Nouns,
    adjectives: Adjs,
    verbs: Verbs,
    prepositions: Preps
}) :-
    findall(S, (det(W, _), atom_string(W, S)), DetsRaw),
    findall(S, (noun(W, _), atom_string(W, S)), NounsRaw),
    findall(S, (adjective(W), atom_string(W, S)), AdjsRaw),
    findall(S, (verb(W, _, _), atom_string(W, S)), VerbsRaw),
    findall(S, (preposition(W), atom_string(W, S)), PrepsRaw),
    sort(DetsRaw, Dets),
    sort(NounsRaw, Nouns),
    sort(AdjsRaw, Adjs),
    sort(VerbsRaw, Verbs),
    sort(PrepsRaw, Preps).
