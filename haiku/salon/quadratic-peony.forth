: sqr dup * ;
: x x .5 - ;
: y y .5 - ;


: u x x sqr y sqr + / ;
: v y x sqr y sqr + / ;
: m t 5 / sin  5 * ;
: b t cos 1 + 2 * ;

: d - abs ;
: r u sqr v sqr + sqrt ;

u v m * - 4 mod b d
r 20 t 10 / sin abs * mod 1 swap -
v u m * - 4 mod b d
