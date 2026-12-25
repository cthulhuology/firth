: r@ r> dup >r ;
: pulse t 2 * sin 2 / ;
: x' x .5 - 4 pulse + r@ + * ;
: y' y .5 - 4 pulse + r@ + * ;

( use manual pow: )
: ^2 dup * ;
: ^3 dup dup * * ;

( cardioida heart )
: cardioida x' ^2 y' ^2 + 1 - ^3 x' ^2 y' ^3 * - 0 < ;

0 >r cardioida r> drop
.2 >r cardioida r> drop -
