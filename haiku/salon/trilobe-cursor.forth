: x x mx - .5 + ;
: y y my - .5 + ;

: #rays 3 ;
: n 1 + 2 / ;
: ' .5 - 10 * ;
: x' x ' t negate cos * y ' t negate sin * - n ;
: y' x ' t negate sin * y ' t negate cos * + n ;
: ds dup * .3 * swap #rays * + sin 3 * 1 + ;
: fc 2dup ds - swap drop ;
: x2 x' 0.5 - 2 * ;
: y2 y' 0.5 - 2 * ;

y2 x2 atan2 x2 x2 * y2 y2 * + sqrt fc abs 1 - negate
dup sin over dup cos swap tan min
 
