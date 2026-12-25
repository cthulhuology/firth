: f t sin log abs .32 + 200 * dup push * floor pop /  ; 
: x x f ; : y y f ;
: c t 0.01398413 + sin t -0.9132423 + sin ;
: i 2dup z* c z+ ;
: n dup * swap dup * + ;
: j 2dup >r >r n 16 > + r> r> i ;
: scale .5 - t sin abs .64 * 1.6 + pi * * .5 * ;
: sclxy scale swap scale swap ;
: i4 j j j j ;
: julia 0 x y sclxy i4 i4 i4 i4 drop drop ;
0 julia dup push 16 / pop sqrt
