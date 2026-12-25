: x x .5 - ;
: y y .5 - ;
: r x 1 ** y 2.2 ** + sqrt ;
: r2 x 2 ** y - 1 - 2 ** + sqrt
;
: r3 x 1 ** y 0 - 2 ** + sqrt ;
: r4 x 2 ** y  0 - 1 ** + sqrt ;
r .5 > 
r   
r2 .245 > and 
r3 .22 < or
r4 .25 < or
dup dup
