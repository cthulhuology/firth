: x^2 x x* ;
: y^2 y y* ;
: r^2 x 0.5 - dup *
      y 0.5 - dup * + ;
: bezel? r^2 dup 0.22 < swap 0.2 > and ;
: bezel bezel? if 0 else 1 then ;
: tbase t over mod over / 2 * 3.14 * swap drop ;
: tscale 60 tbase ;
: xbase tbase sin * 2/ 0.5 + ;
: ybase tbase cos * 2/ 0.5 + ;
: xsec tscale sin 0.8 * 2 / 0.5 + ;
: ysec tscale cos 0.8 * 2 / 0.5 + ;
: sqr dup * ;
: isqr 1 / dup * 1 / ;

bezel
xsec x - sqr
ysec y - sqr + 1000 *

dup
