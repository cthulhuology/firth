: ' 0.5 - 2 * ;
: ^2 dup * ;
: r2 x ' ^2 y ' ^2 + ;
: r r2 sqrt ;
: fi y ' x ' atan2 pi + t 3 * + ;
: steps 50 ;
: ef x ' ^2 1 - .5 * y ' ;
: eyed ef - ^2 -10000 * exp ;
: eyeu ef + ^2 -10000 * exp ;
: ineyeu x ' ^2 1 - .5 * y ' + 0 < ;
: ineyed x ' ^2 1 - .5 * y ' - 0 < ;
: ineye ineyed ineyeu and ;
: neye 1 ineye - ;
: inpupil x ' ^2 y ' ^2 + 0.18 < ;
: inppb  x ' ^2 y ' ^2 + 0.18 - ^2 -1000 * exp ;
: pp inpupil inppb + inpupil inppb * - ;
: eye eyed eyeu + ineye + ;
: spiral steps r * fi + sin ;
: sp3 swap push swap push swap push ;
: pd pop dup ;
: newcolor 1 pd push - * pd pop swap push * + ;
: addr sp3 swap drop push rot newcolor -rot ;
: addg swap newcolor swap ;
: addb newcolor pop drop 1 ;
: addimage addr addg addb ;
0 0 0 0
1 1 1 eye
addimage
0 0 0 pp
addimage
1 1 0 pp spiral *
addimage
0.5 0.5 0.5 eyed
addimage
0.5 0.5 0.5 eyeu
addimage
