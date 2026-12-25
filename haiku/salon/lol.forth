: x x 2 * ;
: ^2 dup * ;

: clipx ( f x1 x2 - f' ) x > swap x < and * ;

: clipy ( f x1 x2 - f' ) y > swap y < and * ;

: hyperb ( xpos - f ) push 1 x pop - / y 20 * - abs negate 1 + ;

: circle ( xpos - f ) x - ^2 3 * y 0.42 - ^2 3.5 * + sqrt 0.6 - abs negate 1 + 30 pow ;

0.0 hyperb 0.03 0.5 clipx 0.0 0.7 clipy t 0.6 + cos max

0.85 circle t 1.2 + cos max

1.2 hyperb 1.2 1.8 clipx 0.0 0.7 clipy t 3.4 + cos max
