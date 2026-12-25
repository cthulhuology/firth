: q dup * ;
: r q swap q + sqrt ;
: xt 13 * 3 + sin 1 + 2 / ;
: yt 15 * 2 + sin 1 + 2 / ;
: r@ pop dup push ;
: z 60 / dup push t + 2 / push 1 r@ xt x - pop yt y - r pop sqrt / 10 * q q - max ;
: flash 0 0 z 1 z 2 z 3 z 4 z 5 z 6 z 7 z 8 z 9 z 10 z 11 z 12 z ;

1 flash 0
