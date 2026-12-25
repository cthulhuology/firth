: r2 r> r@ swap dup >r ;
: a
>r >r
r2 .2 - + abs .04 <
r2 .2 + - abs .04 <
r2 drop abs .02 <
+ +
r2 drop .2 < *
r2 + .2 < *
r> r@ - -.2 > *
r> -.2 > *
;

: yy .8 y - t 2 * sin abs 5 / + ;
: c x t 10 / + + 10 * 1 mod .5 - yy rot * .3 - 6 * .6 mod .3 - ;

1 .55 c a -1 0 c a
over + swap dup
x .5 - 2 ** yy .5 - 2 ** + sqrt .3 <
>r r@ * -rot r@ * -rot r> * -rot

.9 x .5 - 2 ** yy .5 - 2 ** + sqrt .3 - abs 0 max - 10 ** >r

rot .2 + r@ +
rot .2 + r@ +
rot 1 + y .1 < .5 * - r> +
