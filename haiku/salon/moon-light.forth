( math 3-dim vectors )
: ^2 dup * ;
: r@ r> dup >r ;
: 3dup ( abc - abc abc ) dup >r >r 2dup r> -rot r> ;
: 3r ( abc - r ) ^2 swap ^2 + swap ^2 + sqrt ;
: nn ( abc - abc/d ) 3dup 3r >r r@ / -rot r@ / -rot r> / ;
: dot ( v1:abc v2:def - cos[a] ) >r rot r> * >r ( ab de R:c*f ) rot * -rot * + r> + ;

: asin ( x - y ) 1 over ^2 - sqrt / 1 atan2 ;
: xy' x y -.5 -.5 z+ ;
: r ( xy - r ) ^2 swap ^2 + sqrt ;
: normal xy' 2dup r 1 - negate asin pi / ;
: light t 3 * sin ^2 t 5 * cos ^2 t sin t cos * ;
: asin-test xy' swap pi 0 z* asin < ;

: in? xy' r .5 < ;

( asin-test )

normal nn light nn dot
in? * dup dup
