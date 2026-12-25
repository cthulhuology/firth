: 1- 1 swap - ;
: x x .5 - ;
: y y .5 - ;

: tc0 t dup 5 - 20 mod 10 > if -1 else 1 then swap
      10 mod 5 - abs * exp ;
: tc1 1 tc0 / ;

: tf0 tc0 * ;
: tf1 tc1 * ;

x 6 * cos tf0
y 6 * cos tf1 +
y 6 * cos tf0
x 6 * cos tf1 +
x y + 6 * cos tf0
x negate y + 6 * cos tf1 +
x y - 2 * cos  tf0
x negate y - 2 * cos tf1 +
