: r ( x y -- r ) \ distance from origin to x,y
  dup * swap dup * + sqrt ;
: swirl ( X Y -- ) \ center at X,Y
  y swap - ( X y' ) x rot - ( y' x' )
  2dup r t 9 / pi pi + mod - ( y' x' r' )
  -rot atan2 ( r' a' ) 2dup cos * ( r' a' x" )
  -rot sin * ( x" y" )
  2dup r push atan2 0.03 * pop + 50 * sin 96 ** ;
: z ( x n -- x' )
  t * sin .4 * .5 + ( x n' ) - ;
: b ( n -- ball )
  10 / 1 + ( n' ) x over z ( n' x' ) y rot 2 * z ( x' y' ) r .08 < ;
: lime 0 b ; : white 1 b ; : yellow 2 b ; : purple 3 b ;
: orange 4 b ; : cyan 5 b ; : pink 6 b ; : blue 4 b ; : | 6 / ;
: balls
  yellow red         grey | orange        pink      + + + + \ R
  yellow     yellow | purple | red | cyan           + + + + \ G
                     grey            cyan pink blue   + + + \ B
; balls
.6 .62 swirl +
x .5 - abs .45 < .2 + y .5 - abs .45 < .2 + *
