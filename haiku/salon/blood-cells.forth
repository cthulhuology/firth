: r dup 631 * cos abs swap 127 * log * dup floor - ;
: d r> r r> r 2dup >r >r y - dup * swap x - dup * + ;
: c 2dup > if swap then drop ;

.27 .31 >r >r
d d d d d d d d d d d d d
c c c c c c c c c c c c

r> r> drop drop
20 * 1 min
1 over - 99 ** 3 / +
