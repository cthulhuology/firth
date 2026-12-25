: space x y * ;
: time t 3600 mod ;
: waves 1 mod 2 * pi * cos 1 + 2 / ;
0 space time * waves 0
