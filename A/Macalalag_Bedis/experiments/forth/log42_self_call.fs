\ Log #42: a word cannot call itself by name; its name is hidden until ;
: fact ( n -- n! )
  dup 2 < if drop 1 else dup 1- fact * then ;
