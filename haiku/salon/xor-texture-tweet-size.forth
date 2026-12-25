: b / floor 2 mod ;
: m 64 * ;
: a dup rot swap b -rot b + abs 2 mod ;
: w dup x m y m rot a * + ;
0 1 w 2 w 4 w 8 w 16 w 32 w 64 w 64 /
