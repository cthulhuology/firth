: x x y t + 400 * sin .04 * + ;
: y y x t + 401 * sin .04 * + ;
\ W, A, S, D keys moves rect
: bm button 0.05 ;
: ra dup 0 = 0.5 * + ;
: mm 0.95 min 0.05 max ;
: bf dup 0.05 - >r 0.05 + >r ;
1 @ ra 5 bm * + 1 bm * - mm
2 @ ra 2 bm * + 3 bm * - mm
over 1 ! dup 2 ! bf bf
x r> < x r> > *
y r> < y r> > * *
dup 1 @ * over 2 @ *
