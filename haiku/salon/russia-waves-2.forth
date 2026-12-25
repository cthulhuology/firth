( Why 'r@' not defined ? )
: r@ pop dup push ;
: sinn sin 1 + 2 / ;
: y y 2 * ;
: wave0 ( freq pos - k ) >r x * t 2 * + sinn r> - 2 / y - abs 0.01 - abs sin 14 pow ;

: wave ( pow - k ) >r 3 r> wave0 ;

: c*k ( r g b k - r*k b*k g*k )
>r rot r@ * rot r@ * rot r> * ;

: c+k ( r g b k - r*k b*k g*k )
>r rot r@ + rot r@ + rot r> + ;

: c-k ( r g b k - r*k b*k g*k )
>r rot r@ - rot r@ - rot r> - ;

: fix ( c - c' in [0,1] ) 0 max 1 min ;

: shadow
4.8 3.5 wave0 sinn 1.1 pow
4.2 1.6 wave0 sinn 1.1 pow + 2 / 5 pow 5 * ;

: scene
0.9 wave 2 pow 4 * >r
( R ) 3.3 wave 2 pow r@ + fix
( G ) 1.0 wave 6 pow r@ + fix
( B ) 2.1 wave 2 * 4 pow r@ + fix
shadow 0.8 * c-k 0.2 c+k
r> drop ;

scene
