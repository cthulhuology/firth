: ox x ;
: oy y ;
: x x 1.1 * ;
: y y 1.5 * 0.25 - ;
: x x t + .7 * sin y x min 1.3 * t + 1.1 * sin * dup * 10 / x + ;
: y y t + 1.1 * sin x .7 * sin * dup * y + ;
: clip x 0 > x 1 < * y 0 > * y 1 < * * ;
: done clip push clip push clip push clip pop pop pop ;
( ---- )

: left x .5 < ;
: top x .5 - y .5 * > ;
: bot 1 x - y .5 * < ;
: rite top bot and 2 / ;
left rite + dup 1 rite - dup

( ---- )
done
