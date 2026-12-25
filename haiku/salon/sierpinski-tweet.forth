: b / floor 2 mod 0.5 * ;
: w 1 y - 0.5 * x + 0.5 + 256 * y 256 * rot dup rot swap b -rot b + floor + ;
0 2 w 4 w 8 w 16 w 32 w 64 w 128 w
