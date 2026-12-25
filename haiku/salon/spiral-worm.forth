( from Hipnotism )
: q dup * ;
: r t 2.7 / cos + q swap t 1.3 / cos + q + sqrt ;
: spiral .5 - swap .5 - 2dup r
>r atan2 0.02 * r> + 50 * sin ;
x y spiral
