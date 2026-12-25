: x x 0.5 - 100 t 3 / sin 50 * + * ;
: y y 0.5 - 200 t 3 / sin 10 * + * ;
: ^2 dup * ;
: a t cos 3 * ;
: b t sin 3 * ;
a x - ^2 b y x ^2 - * + sin 1.3 + 2 / 3 pow
