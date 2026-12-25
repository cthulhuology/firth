: x x .5 - 2 dup * * 2 * tan 1 + 2 / ;
: y y .5 - 2 dup * * 2 * tan 1 + 2 / ;
: q dup * ;
: d2 q swap q + ;
: acos dup q 1 - negate sqrt swap 1 + atan2 2 * ;

: r 0.5 ;
: r2 r q ;
: tl 1.58 t sin 5 / + ;

: ' 0.5 - ;
: 's ' tl cos * ;
: 'c ' tl sin * ;
: x' x 'c y 's - ;
: y' y 'c x 's + ;
: l2 x ' y ' d2 ;

: in? l2 r2 < ;
: z r2 l2 - sqrt ;

: th y' acos 2 * pi / ;
: ph z x' atan2 pi / t 9 / + ;

: zydup ( zyx - zyzyx ) >r 2dup r> ;
: zydrop ( zyx - x ) >r drop drop r> ;
: to-r ( x - x R: x ) dup >r ; 

: f ( N - k )
to-r to-r 
th pi * * tan
ph pi * r> * tan 2dup z* t sin t sin exp z* atan2 cos 1 + 2 / r> /
+ ;

: tile 0 4 f 8 f 16 f 32 f ( 64 f 128 f ) 2 * ;

: txtr tile zydrop ;

z in? * 1.5 *
ph th txtr
over * dup rot
