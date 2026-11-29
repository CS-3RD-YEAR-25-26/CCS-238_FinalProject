\ Log #73: require loads into one shared dictionary, so "private" helpers are reachable.
require log73_helper.fs
100 price-with-markup . cr    \ 110
100 apply-markup . cr         \ 110: the helper is reachable too
