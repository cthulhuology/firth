: q dup * ;
: r q swap q + sqrt ;
: xt 2 * pi 2 / + sin 1 + 2 / ;
: yt 2 * sin 1 + 2 / ;
: arcsin 1 over dup * - sqrt atan2 ;
: tt 2 * 1 - arcsin 2 / ;
: =? - abs 0.03 <= ;
x 16 * tan 10 / y 0.5 - =?
y 16 * tan 10 / x 0.5 - =?
y x atan2 1 + sin x y r t 1 mod + =?
