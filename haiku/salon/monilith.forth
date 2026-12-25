: rotate dup sin swap cos z* ;
: tri 0 max swap 0 max + 1 < ;
x .5 - 10 * y .5 - 10 * t 100 / sin 90 * rotate tri 0 0 rot 2 /
