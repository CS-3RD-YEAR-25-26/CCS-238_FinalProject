\ Helper file for log #74: hide apply-markup in its own wordlist.
wordlist constant item-private
get-current  item-private set-current
: apply-markup ( price -- price' )  110 100 */ ;
set-current
item-private >order
: price-with-markup ( price -- price' )  apply-markup ;
previous
