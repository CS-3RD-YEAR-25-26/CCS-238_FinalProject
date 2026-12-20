| x |

"Assign an integer"
x := 42.
x printNl.
x class printNl.

"Reassign to a string"
x := 'hello'.
x printNl.
x class printNl.
x size printNl.

"Reassign to nil"
x := nil.
x printNl.
x class printNl.

"nil is an object: it answers size here"
x size printNl.

"intentional runtime error"
x fly printNl 