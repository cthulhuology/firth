: n 2 ;
: nx x n * ; : ny y n * ;
: row ( pic iy -- pic' ) swap over ny < * swap 1 + ny > * ;
: col ( pic ix -- pic' ) swap over nx < * swap 1 + nx > * ;
: cell ( pic ix iy -- pic' ) >r col r> row ;
: x nx 1 mod ; : y ny 1 mod ;
: a y .5 - x .5 - atan2 2 pi * / 1 mod ;
: r y .5 - 2 ** x .5 - 2 ** + .5 ** ;
: k 2 t 9 mod + ;
: pic0 r k * 1 mod               ;
: pic1 r k * 1 mod a k * 1 mod + ;
: pic2 r k * 1 mod a k * 1 mod * ;
: pic3             a k * 1 mod   ;
: fold ( v n -- v )  ;
  pic0 0 0 cell   pic3 1 1 cell +
  pic1 0 1 cell   pic3 1 1 cell +
  pic2 1 0 cell +
  0
  r .5 <
         
