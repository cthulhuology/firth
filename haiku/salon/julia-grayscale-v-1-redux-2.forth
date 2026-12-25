: c t 0.01398413 + sin t -0.9132423 + sin ;
: iterate 2dup z* c z+ ;
: norm dup * swap dup * + ;
: j 2dup >r >r norm 4 > + r> r> iterate ;
: scale 0.5 - 2 pi * * 0.5 * ;
: sclxy scale swap scale swap ;
: julia 0 x y sclxy j j j j j j j j j j j j j j j j drop drop ;
julia 16 / 

: n 1 + 2 / ;
dup 16 * 0 + t 2.34 + sin 2 * + sin n
swap dup 16 * t sin 13 * + 7 + sin n
swap 16 * t sin 2 * + 13 + sin n
