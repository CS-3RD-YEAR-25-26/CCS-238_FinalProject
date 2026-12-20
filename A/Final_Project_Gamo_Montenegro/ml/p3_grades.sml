(* ======================================================================
   Program 3: Grade-record parser with error handling  (Standard ML '97)
   CCS 238 Final Project: ML (1973) vs Rust (2015)
   Authors: Kirk Henrich C. Gamo, Karlo Roel F. Montenegro (BSCS 4A)

   Run:  sml ml/p3_grades.sml < /dev/null      (Linux, macOS, WSL)
         sml ml\p3_grades.sml < NUL            (Windows Command Prompt)
   Topics: Exception Handling; Expressions and Control Structures;
           Data Types and Type Systems (records)
   ====================================================================== *)

(* ---------------------------------------------------------------------
   1. A RECORD type. `type` gives a name (an abbreviation) to an existing
   type; here a record with two labeled fields. Field order does not
   matter in SML records, and a field is read with #name r.
   --------------------------------------------------------------------- *)
type record = {name : string, score : int}

(* ---------------------------------------------------------------------
   2. EXCEPTION declarations.

   Each `exception` adds a new constructor to the built-in type `exn`.
   `exn` is an EXTENSIBLE datatype: unlike `datatype`, new constructors can
   be added anywhere in the program, so a `case` or `handle` on exn can
   never be checked for exhaustiveness. A wildcard clause is needed.
   `of` lets an exception carry data, exactly like a datatype constructor.
   --------------------------------------------------------------------- *)
exception WrongFieldCount of int
exception EmptyName
exception NotAnInteger of string
exception OutOfRange of int

(* trim: remove leading and trailing whitespace.
   Substring gives O(1) views into a string; dropl/dropr drop characters
   from the left/right while the predicate holds. *)
fun trim s =
  Substring.string (Substring.dropr Char.isSpace
                      (Substring.dropl Char.isSpace (Substring.full s)))

(* ---------------------------------------------------------------------
   3. parseScore : string -> int        (raises NotAnInteger)

   TRAP: Int.fromString reads the LONGEST VALID PREFIX and ignores the rest.
   Observed on SML/NJ:  Int.fromString "85abc" = SOME 85
                        Int.fromString " 85"   = SOME 85
                        Int.fromString "~5"    = SOME ~5
   So we first check that the whole field is an optional + or - sign
   followed by one or more digits (the same rule Rust's str::parse uses),
   and only then convert.

   Note that the exceptions this function can raise do NOT appear in its
   type. The inferred type is just  string -> int.

   `handle Overflow => ...` catches the Basis exception raised when the
   digits do not fit in an int, and re-raises it as our own exception.
   --------------------------------------------------------------------- *)
fun parseScore s =
  let
    val digits =
      if String.isPrefix "+" s orelse String.isPrefix "-" s
      then String.extract (s, 1, NONE)
      else s
    val wellFormed = digits <> "" andalso CharVector.all Char.isDigit digits
  in
    if not wellFormed then raise NotAnInteger s
    else
      (case Int.fromString s of
           SOME n => n
         | NONE   => raise NotAnInteger s)
      handle Overflow => raise NotAnInteger s
  end

(* ---------------------------------------------------------------------
   4. parseLine : string -> record      (raises any of the 4 exceptions)

   String.fields splits on every comma: "Dan" gives ["Dan"] (1 field).
   The list pattern [n, s] matches exactly two elements; the second
   clause `fields` matches every other list.
   The checks run in this order: field count, name, score format, range.
   --------------------------------------------------------------------- *)
fun parseLine line : record =
  case String.fields (fn c => c = #",") line of
      [n, s] =>
        let
          val name = trim n
        in
          if name = "" then raise EmptyName
          else
            let val score = parseScore (trim s)
            in
              if score < 0 orelse score > 100 then raise OutOfRange score
              else {name = name, score = score}
            end
        end
    | fields => raise WrongFieldCount (length fields)

(* ---------------------------------------------------------------------
   5. Turning exceptions into values.

   `reason` pattern-matches on exn values. The last clause is required:
   exn is open-ended, so the compiler cannot know these four constructors
   are the only ones. exnMessage gives a printable name for any exception.
   --------------------------------------------------------------------- *)
fun reason (WrongFieldCount n) = "expected 2 fields, found " ^ Int.toString n
  | reason EmptyName           = "name is empty"
  | reason (NotAnInteger s)    = "score is not an integer: \"" ^ s ^ "\""
  | reason (OutOfRange n)      = "score out of range 0-100: " ^ Int.toString n
  | reason e                   = "unexpected error: " ^ exnMessage e

(* An ordinary datatype for one line's outcome. Converting an exception
   into a value like this is how ML code passes errors around as data;
   Rust's Result<T, E> builds this pattern into the standard library. *)
datatype outcome = Ok of record | Err of int * string

(* `expr handle pat => expr` evaluates the left side; if it raises an
   exception matching the pattern, the right side is the result instead.
   The handler covers ONLY parseLine for this one line, so an error is
   always reported with the correct line number. *)
fun parseNumbered (i, line) =
  Ok (parseLine line) handle e => Err (i, reason e)

(* ---------------------------------------------------------------------
   6. Main program
   --------------------------------------------------------------------- *)
val input =
  [ "Ana,92"
  , "Ben,78"
  , "Cara,abc"
  , "Dan"
  , "Eve,105"
  , ",88"
  , " Fe , 85 "
  , "Gus,85abc"
  ]

(* Pair each line with its 1-based number. List.tabulate (n, f) builds
   [f 0, f 1, ..., f (n-1)]; List.nth (xs, i) is the i-th element. *)
val numbered = List.tabulate (length input, fn i => (i + 1, List.nth (input, i)))
val outcomes = map parseNumbered numbered

(* mapPartial keeps only the SOME results: one pass for records,
   one pass for errors. *)
val records = List.mapPartial (fn Ok r => SOME r | Err _ => NONE) outcomes
val errors  = List.mapPartial (fn Err e => SOME e | Ok _ => NONE) outcomes

val _ = List.app (fn r => print ("record: " ^ #name r ^ ", " ^ Int.toString (#score r) ^ "\n")) records
val _ = List.app (fn (i, msg) => print ("line " ^ Int.toString i ^ ": " ^ msg ^ "\n")) errors

val _ =
  case records of
      [] => print "valid records: 0\n"
    | first :: rest =>
        let
          val count = length records
          val total = foldl (fn (r, acc) => #score r + acc) 0 records
          val avg   = Real.fromInt total / Real.fromInt count
          (* Keep the FIRST record on ties: replace only if strictly greater. *)
          val best  = foldl (fn (r, b) => if #score r > #score b then r else b) first rest
        in
          print ("valid records: " ^ Int.toString count ^ "\n");
          print ("average score: " ^ Real.fmt (StringCvt.FIX (SOME 1)) avg ^ "\n");
          print ("highest: " ^ #name best ^ " (" ^ Int.toString (#score best) ^ ")\n")
        end
