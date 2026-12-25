( chaos in milliseconds of time )
: scale ( u k - u' ) >r .5 - r> / .5 + ;

: x x .5 scale ;
: y y .5 scale ;

t 1000 * y .5 - * y .5 - x .5 - * * 10 / floor 8 mod 8 / .31 >
