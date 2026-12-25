: x x .5 - y .1 + 2.8 * * .5 + ;
\ W, A, S, D keys moves rect
: bm button 0.05 ;
: ra dup 0 = 0.5 * + ;
: mm 0.95 min 0.05 max ;
: bf dup 0.05 - >r 0.05 + >r ;
1 @ ra 5 bm * + 1 bm * - mm
2 @ ra 2 bm * + 3 bm * - mm
over 1 ! dup 2 ! bf bf
x t y + 11 * sin .02 * + r> swap - x r> - *
y t y + 27 * sin .02 * + r> swap - y r> - * + 300 *
dup 1 @ * over 2 @ * 
