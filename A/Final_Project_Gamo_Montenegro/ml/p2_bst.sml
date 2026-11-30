(* ======================================================================
   Program 2: Polymorphic binary search tree  (Standard ML '97, SML/NJ)
   CCS 238 Final Project: ML (1973) vs Rust (2015)
   Authors: Kirk Henrich C. Gamo, Karlo Roel F. Montenegro (BSCS 4A)

   Run:  sml ml/p2_bst.sml < /dev/null      (Linux, macOS, WSL)
         sml ml\p2_bst.sml < NUL            (Windows Command Prompt)
   Topics: Data Types and Type Systems (parametric polymorphism, inference);
           Names, Bindings, Scope, and Lifetime; Functional Programming
   ====================================================================== *)

(* ---------------------------------------------------------------------
   1. A PARAMETERIZED datatype.

   'a (read "alpha") is a TYPE VARIABLE: `'a tree` is a tree of any element
   type. `int tree` and `string tree` are both instances of this one
   declaration. The constructor Node carries a triple:
   (left subtree, value, right subtree).
   --------------------------------------------------------------------- *)
datatype 'a tree =
    Leaf
  | Node of 'a tree * 'a * 'a tree

(* ---------------------------------------------------------------------
   2. insert : ('a * 'a -> order) -> 'a * 'a tree -> 'a tree

   Standard ML has no type classes or traits, so a polymorphic function
   cannot ask "does 'a support comparison?". Instead the caller passes the
   comparison function `cmp` explicitly. It returns the Basis datatype
   `order` = LESS | EQUAL | GREATER (e.g. Int.compare, String.compare).

   `insert cmp (x, t)` is CURRIED in its first argument: `insert Int.compare`
   is itself a function, a partial application.

   PERSISTENCE: insert never modifies the old tree. It builds new Nodes
   along the search path and SHARES the untouched subtrees with the old
   tree. The old tree stays valid; the garbage collector frees nodes once
   no tree refers to them.

   `t as Node (...)` is a LAYERED pattern: `t` names the whole value while
   the pattern also takes it apart.
   --------------------------------------------------------------------- *)
fun insert cmp (x, Leaf) = Node (Leaf, x, Leaf)
  | insert cmp (x, t as Node (l, v, r)) =
      (case cmp (x, v) of
           LESS    => Node (insert cmp (x, l), v, r)
         | GREATER => Node (l, v, insert cmp (x, r))
         | EQUAL   => t)                       (* duplicate: keep the tree *)

(* member: you might expect  ('a * 'a -> order) -> 'a * 'a tree -> bool
   but SML/NJ infers the MORE GENERAL (principal) type
       ('a * 'b -> order) -> 'a * 'b tree -> bool
   because nothing in the body forces the key and the elements to have the
   same type: member never puts x into the tree. Hindley-Milner inference
   always finds the most general type (Damas & Milner, 1982). insert, by
   contrast, stores x in a Node, so its key and element types must agree. *)
fun member cmp (_, Leaf) = false
  | member cmp (x, Node (l, v, r)) =
      (case cmp (x, v) of
           LESS    => member cmp (x, l)
         | GREATER => member cmp (x, r)
         | EQUAL   => true)

(* inorder : 'a tree -> 'a list
   No comparison needed, so no cmp parameter: the inferred type is fully
   polymorphic. `@` appends lists, `[v]` is a one-element list. *)
fun inorder Leaf = []
  | inorder (Node (l, v, r)) = inorder l @ [v] @ inorder r

(* height : 'a tree -> int   (empty tree = 0) *)
fun height Leaf = 0
  | height (Node (l, _, r)) = 1 + Int.max (height l, height r)

(* fromList : ('a * 'a -> order) -> 'a list -> 'a tree
   List.foldl walks the list left to right, threading the tree through.
   The anonymous function receives (element, accumulator). *)
fun fromList cmp xs = List.foldl (fn (x, t) => insert cmp (x, t)) Leaf xs

(* ---------------------------------------------------------------------
   3. Printing helpers. `map` and `String.concatWith` are higher-order
   Basis functions; `listToString` is polymorphic in the element type
   because the element-to-string function is a parameter.
   --------------------------------------------------------------------- *)
fun listToString f xs = "[" ^ String.concatWith ", " (map f xs) ^ "]"
fun quote s = "\"" ^ s ^ "\""

(* ---------------------------------------------------------------------
   4. Tests from specs/PROGRAM_SPECS.md
   The SAME insert/member/inorder/height code is used at two types.
   --------------------------------------------------------------------- *)
val intTree = fromList Int.compare [50, 30, 70, 20, 40, 60, 80, 30]
val strTree = fromList String.compare ["pear", "apple", "fig", "kiwi", "apple"]

val _ = print "Integer tree\n"
val _ = print ("  inorder:   " ^ listToString Int.toString (inorder intTree) ^ "\n")
val _ = print ("  height:    " ^ Int.toString (height intTree) ^ "\n")
val _ = print ("  member 60: " ^ Bool.toString (member Int.compare (60, intTree)) ^ "\n")
val _ = print ("  member 65: " ^ Bool.toString (member Int.compare (65, intTree)) ^ "\n")

val _ = print "String tree\n"
val _ = print ("  inorder:   " ^ listToString quote (inorder strTree) ^ "\n")
val _ = print ("  height:    " ^ Int.toString (height strTree) ^ "\n")
val _ = print ("  member \"fig\": " ^ Bool.toString (member String.compare ("fig", strTree)) ^ "\n")
val _ = print ("  member \"plum\": " ^ Bool.toString (member String.compare ("plum", strTree)) ^ "\n")

(* Persistence demo: inserting into intTree gives a NEW tree; the old
   binding `intTree` is unchanged and still usable. *)
val bigger = insert Int.compare (65, intTree)
val _ = print "Persistence\n"
val _ = print ("  after insert 65, new tree: " ^ listToString Int.toString (inorder bigger) ^ "\n")
val _ = print ("  old tree is unchanged:     " ^ listToString Int.toString (inorder intTree) ^ "\n")

(* SML/NJ then prints the inferred type of every binding above. *)
