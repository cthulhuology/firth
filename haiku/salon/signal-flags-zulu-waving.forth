: ox x ;
: oy y ;
: x x 1.1 * ;
: y y 1.5 * 0.25 - ;
: x x t + .7 * sin y x min 1.3 * t + 1.1 * sin * dup * 10 / x + ;
: y y t + 1.1 * sin x .7 * sin * dup * y + ;
: clip x 0 > x 1 < * y 0 > * y 1 < * * ;
: done clip push clip push clip push clip pop pop pop ;
( ---- )

: t1 x y + 1 > ; : t2 x y - 0 > ;
t1 t2 or t1 t2 and not and
t1 t2 not and
t1 t2 and

( ---- )
1 done
