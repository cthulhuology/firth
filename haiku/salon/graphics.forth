: n 3 ;  : c 1 mod .5 - ;  : d n * ;
: x x d ;  : ix x floor ;  : x x c ;
: y y d ;  : iy y floor ;  : y y c ;  : | iy n * ix + = * + ;
: λ x 2 ** y 2 ** + sqrt ;  : θ x y atan2 ;
: n 0 @ ;  : n! 0 ! ;
: α pi 9 / ; \ half inner angle
: a pi n / ; \ outer angle
: β θ a 2 * mod a - abs ;
: star ( r n -- star ) n! >r pi 9 / sin r> *
  pi 9 / cos β sin *  β cos pi 9 / sin *  +  /  λ > ;
: polygon ( r n -- polygon ) n! >r pi 2 / sin r> *
  pi 2 / cos β sin *  β cos pi 2 / sin *  +  /  λ > ;

x abs .45 < y abs .45 < *                \ red
0                                        \ green
  λ .35 <                           7 |
  x abs .292 < y abs .292 < *       0 |
  x y - abs .4 < x y + abs .4 < *   1 |
  .22  3 polygon                    4 |
  .45  5 star                       2 |
  .44  8 star                       5 |
  .33  7 polygon                    3 |
  .35 12 polygon                    6 |
  .43 12 star                       8 |
0                                        \ blue brightness
x abs .49 < y abs .49 < *                \ trasparency
