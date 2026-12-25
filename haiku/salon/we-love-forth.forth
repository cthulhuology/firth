(
Hi, BradN!
Thank you for your work !
)

: pulse t 2 * sin 2 / ;
: x' x .5 - 4 pulse + * ;
: y' y .5 - 4 pulse + * ;

( use manual pow: )
: ^2 dup * ;
: ^3 dup dup * * ;

( cardioida heart )
: cardioida x' ^2 y' ^2 + 1 - ^3 x' ^2 y' ^3 * - ;
cardioida 0 <
