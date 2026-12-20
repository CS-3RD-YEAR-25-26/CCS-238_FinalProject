\ Log #10: Forth accepts a negative stock quantity.
begin-structure item-size  field: qty  end-structure
create rice item-size allot
-999 rice qty !
rice qty @ . cr      \ -999, no error
