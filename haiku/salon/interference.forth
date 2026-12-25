: l t 20 / sin 4 / ;
: s t 10 / sin ;

: x x 0.5 - s * ;
: y y 0.5 - s * ;
: x1 x l - ;
: x2 x l + ;

: r dup * y dup * + sqrt ;
: wave  r 50 * t 4 * - sin ;

x1 r 0.01 <
x2 r 0.01 < 
x1 wave x2 wave + dup *
