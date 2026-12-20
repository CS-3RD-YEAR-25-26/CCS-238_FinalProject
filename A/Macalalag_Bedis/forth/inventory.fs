\ inventory.fs: named inventory records in Forth (Gforth).
\ Run with: gforth inventory.fs -e bye

\ ---------------------------------------------------------------------------
\ Record layout
\ ---------------------------------------------------------------------------
\ begin-structure ... end-structure (Forth-2012) describes a block of memory.
\ Each `field:` reserves one cell and defines a field word that turns a record
\ address into the address of that field:  ( item -- addr ).
\ This is the nearest Forth gets to a C struct or a TypeScript type, but no
\ type is checked: a field word just adds an offset to whatever address it gets.
\ `item-size` becomes a constant holding the record's size in bytes.
begin-structure item-size
  field: price   ( item -- addr )   \ offset 0: unit price
  field: qty     ( item -- addr )   \ offset 1 cell: quantity in stock
end-structure

\ ---------------------------------------------------------------------------
\ Defining word
\ ---------------------------------------------------------------------------
\ item ( price qty "name" -- )
\ `item` is a defining word: running it defines a new word. The "name" in the
\ stack comment means the name is read from the input after `item`, not taken
\ from the stack. So `120 50 item widget` defines a word called widget.
\ CREATE makes the new word, and by default that word pushes the address of
\ its data area when run. So `widget` pushes the record's address, like a
\ variable holding a reference to an object in JavaScript.
: item ( price qty "name" -- )
  create                 \ read the name and define the word
  here item-size allot   \ reserve space for one record; stack: price qty addr
  tuck qty !             \ store qty;   stack: price addr
  price ! ;              \ store price; stack: (empty)

\ ---------------------------------------------------------------------------
\ Operations
\ ---------------------------------------------------------------------------
\ restock ( n item -- )   add n to the item's quantity
\ +! adds a number to the value stored at an address, like `item.qty += n`.
: restock ( n item -- )
  qty +! ;

\ sell ( n item -- )   remove n from stock, but refuse if there isn't enough
: sell ( n item -- )
  2dup qty @ > if                 \ stack: n item flag; is n > qty?
    ." Refused: only "            \ ." prints the text up to the closing quote
    qty @ . ." in stock" cr       \ print the current qty
    drop                          \ drop n; stock is unchanged
  else
    swap negate swap qty +!       \ add -n to qty, i.e. qty -= n
  then ;

\ .item ( item -- )   helper that prints a record
: .item ( item -- )
  ." price " dup price @ .
  ." qty " qty @ . cr ;

\ ---------------------------------------------------------------------------
\ Demo
\ ---------------------------------------------------------------------------
120 50 item widget       \ price 120, qty 50
widget .item             \ price 120 qty 50
20 widget restock
widget .item             \ price 120 qty 70
30 widget sell
widget .item             \ price 120 qty 40
100 widget sell          \ Refused: only 40 in stock
widget .item             \ price 120 qty 40

\ ---------------------------------------------------------------------------
\ Negative-quantity tests (#83-85)
\ ---------------------------------------------------------------------------
\ These run in order, so each starts from the stock the one before it left.
\ The sell test goes first because it needs the stock at 40.

\ #84: a negative sale creates stock. The check in sell only asks "is n > qty?"
\ and -10 > 40 is false, so the sale goes through. Subtracting -10 adds 10.
\ Nothing in Forth marks a cell as unsigned, so a negative n looks like any
\ other number.
-10 widget sell
widget .item             \ expected: qty 50 (was 40)

\ #85: a negative restock pushes stock below zero. restock is just qty +!,
\ with no check at all, so adding -500 to 50 is accepted.
-500 widget restock
widget .item             \ expected: qty -450

\ #83: writing the field directly skips sell and restock completely. The field
\ word only returns an address, and ! will store any cell there. Nothing in
\ the record can stop code outside these words from writing to it.
-999 widget qty !
widget .item             \ expected: qty -999