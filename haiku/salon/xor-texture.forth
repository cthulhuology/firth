: xor + abs 2 mod ;
: b / floor 2 mod ;
: m 256 * floor ;
: a dup rot swap b -rot b xor ;
: w dup x m y m rot a * ;
1 w 2 w 4 w 8 w 16 w 32 w 64 w 128 w
 + + + + + + + 256 / dup dup
