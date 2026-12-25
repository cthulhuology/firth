: sinc dup sin swap / ;
: square dup * ;
: len square swap square + sqrt ;
: 2dup over over ;
: burst x - swap y - 2dup len push atan2 pop 10 * + sin  ;
: junk t sin t cos z* 2dup 0.2 + swap 0.3 + burst push
2dup 0.7 + swap 0.2 + burst push
0.4 + swap 0.7 + burst pop pop
* * ;
0 t 1.3 * cos junk x t 1.1 * sin + y * + dup
0.2 t * cos 0.7 junk y t cos + + 0.7 * + dup
0.7 t * sin 0.2 junk x + +
