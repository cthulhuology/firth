: sq dup * ;
: n 1 + 2 / ;
: a1 3.12 ; : a2 5.23411 ;
: b1 1 ; : b2 1 ;
: d1 t pi 2 / + 10 / ;
: d2 t 0.1 + 10 / ;
: xt t 10 / + a1 * d1 + sin b1 * n ;
: yt t 10 / + a2 * d2 + sin b2 * n ;
: =? - abs 0.01 <= ;
: near ( x1 y1 x2 y2 - k ) rot - sq -rot - sq + sqrt 0.8 / tan 1 - negate ;
: k*c ( k r g b - kr kg kb ) push push over * swap pop over * swap pop * ;
: c*k ( r g b k - kr kg kb ) swap over * push swap over * push * pop pop ;
: bg 1 t 1 mod - 0 t ;
: p dup push 10 / xt pop 10 / yt x y near * ;
: lissajou
1
0 p 1 p 2 p 3 p 4 p
5 p 6 p 7 p 8 p 9 p 10 p
bg k*c ;

lissajou
