\ Original 256 bytes DOS intro by unlord / xylem
\ Released on Function 2017 demo

: a x .5 - 2 ** y .5 - 2 ** + sqrt .3 - ;
: b y .5 - x .5 - atan2 ;

: s' t + b + b sin t sin * 2 * + cos .1 * ;

: $ 1.6 + 6.4 mod s' ;

: h
1.6 * >r
  r@ s'   r@ $ - 40 *
a r@ s' - r> $ a - min 256 * 0 max 1 min
* +
;

: g 1.6 * dup dup s' .1 - r@ * a rot s' - rot $ a - min - ;

0 0 h 1 h 2 h 3 h >r
  0 g 3 g * 1 g 3 g * 2 g 3 g * r> drop
