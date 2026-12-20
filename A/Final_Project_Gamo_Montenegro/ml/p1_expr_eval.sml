(* ======================================================================
   Program 1: Arithmetic expression evaluator  (Standard ML '97, SML/NJ)
   CCS 238 Final Project: ML (1973) vs Rust (2015)
   Authors: Kirk Henrich C. Gamo, Karlo Roel F. Montenegro (BSCS 4A)

   Run:  sml ml/p1_expr_eval.sml < /dev/null      (Linux, macOS, WSL)
         sml ml\p1_expr_eval.sml < NUL            (Windows Command Prompt)
   Topics: Data Types and Type Systems; Expressions and Control Structures;
           Subprograms and Parameter Passing (recursion)
   ====================================================================== *)

(* ---------------------------------------------------------------------
   1. The expression type: an ALGEBRAIC DATA TYPE.

   `datatype` declares a brand-new type together with its CONSTRUCTORS.
   Each `|` alternative is one case; `of` says what data the case carries.
   `expr * expr` is a TUPLE type, so `Add` carries a pair of sub-expressions.

   The type is RECURSIVE (an expr contains exprs). ML needs no pointer or
   Box here: every constructed value lives on the garbage-collected heap
   and is referred to uniformly, so the compiler always knows its size.
   --------------------------------------------------------------------- *)
datatype expr =
    Num of int
  | Add of expr * expr
  | Mul of expr * expr
  | Neg of expr
  | Div of expr * expr

(* ---------------------------------------------------------------------
   2. eval : expr -> int option

   No type annotations are written anywhere below. SML/NJ INFERS every
   type (Hindley-Milner inference) and prints it when the file loads,
   e.g.  val eval = fn : expr -> int option

   `fun eval (Num n) = ... | eval (Add (a, b)) = ...` is a CLAUSAL function
   definition: one clause per constructor. Each clause is a PATTERN that
   both tests which constructor was used and BINDS the names inside it
   (n, a, b, e) to the constructor's fields.

   Division by zero is reported with the built-in `option` datatype:
   `SOME v` means success and `NONE` means failure. (Program 3 uses
   exceptions instead, for comparison.)

   `fun ... and ...` declares MUTUALLY RECURSIVE functions: eval calls
   combine and combine calls eval.
   --------------------------------------------------------------------- *)
fun eval (Num n)       = SOME n
  | eval (Add (a, b))  = combine (a, b, fn (x, y) => SOME (x + y))
  | eval (Mul (a, b))  = combine (a, b, fn (x, y) => SOME (x * y))
  | eval (Neg e)       = (case eval e of
                              SOME x => SOME (~ x)   (* ~ is unary minus in SML *)
                            | NONE   => NONE)
  | eval (Div (a, b))  =
      (* An anonymous function (`fn`) may itself have several clauses.
         The constant pattern 0 matches a zero divisor.
         Int.quot truncates toward zero, matching Rust's `/`.
         (SML's `div` would round toward negative infinity: ~7 div 2 = ~4.) *)
      combine (a, b, fn (_, 0) => NONE
                      | (x, y) => SOME (Int.quot (x, y)))

(* combine evaluates both operands; if either failed, the whole result fails.
   The `case` on a PAIR of options shows a NESTED pattern. The wildcard `_`
   matches every remaining case, so the match is exhaustive.
   Inferred type: expr * expr * (int * int -> int option) -> int option *)
and combine (a, b, f) =
      case (eval a, eval b) of
          (SOME x, SOME y) => f (x, y)
        | _                => NONE

(* ---------------------------------------------------------------------
   3. show : expr -> string

   SML prints negative integers with a tilde: Int.toString ~8 = "~8".
   The spec asks for "-8", so intToString converts it.
   `^` is string concatenation.
   --------------------------------------------------------------------- *)
fun intToString n =
      if n < 0 then "-" ^ Int.toString (~ n) else Int.toString n

fun show (Num n)      = intToString n
  | show (Add (a, b)) = "(" ^ show a ^ " + " ^ show b ^ ")"
  | show (Mul (a, b)) = "(" ^ show a ^ " * " ^ show b ^ ")"
  | show (Neg e)      = "-(" ^ show e ^ ")"
  | show (Div (a, b)) = "(" ^ show a ^ " / " ^ show b ^ ")"

(* ---------------------------------------------------------------------
   4. size : expr -> int   (number of nodes in the tree)

   NOTE on names and binding: the Basis Library already has a top-level
   `size` (String.size : string -> int). This declaration SHADOWS it for
   the rest of the file. SML allows rebinding a name; the newest binding wins.
   --------------------------------------------------------------------- *)
fun size (Num _)      = 1
  | size (Add (a, b)) = 1 + size a + size b
  | size (Mul (a, b)) = 1 + size a + size b
  | size (Neg e)      = 1 + size e
  | size (Div (a, b)) = 1 + size a + size b

(* ---------------------------------------------------------------------
   5. Tests from specs/PROGRAM_SPECS.md
   Negative literals are written with ~ in SML source: Num ~8.
   --------------------------------------------------------------------- *)
fun report e =
  let
    val value = case eval e of
                    SOME n => intToString n
                  | NONE   => "error: division by zero"
  in
    print (show e ^ " = " ^ value ^ "   [size " ^ Int.toString (size e) ^ "]\n")
  end

val tests =
  [ Add (Num 2, Mul (Num 3, Num 4))
  , Neg (Add (Num 5, Num ~8))
  , Div (Num 20, Add (Num 3, Num 2))
  , Div (Num 7, Add (Num 2, Neg (Num 2)))
  , Div (Num ~7, Num 2)
  ]

(* `val _ = ...` evaluates an expression for its side effect and discards
   the result. List.app applies `report` to every element of the list. *)
val _ = List.app report tests

(* After the file loads, SML/NJ prints the type it inferred for every
   top-level binding (val eval = fn : expr -> int option, ...). Run with
   empty standard input (see README) so the REPL then exits by itself. *)
