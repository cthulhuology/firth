: a ( -- angle ) t sin dup x + swap y + atan2 ;
: p ( i -- angle ) 10 / pi * ;
: s ( b e -- f ) a swap p < a rot p > and ;
1 4 s
1 2 s 3 5 s or
0 1 s 3 4 s or
