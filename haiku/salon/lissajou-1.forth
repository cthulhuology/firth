: =? - abs 256 * 0.5 < ;
: n 1 + 2 / ;
: xt 2 / t 2 + + cos n ;
: yt 3 / t + sin n ;
: l random pi * 40 * dup xt x - abs swap yt y - abs + sqrt + ;
0 0 l .25 < 0
