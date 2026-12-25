: r random 2 * 1 - * + ;
: tr t 8 * sin 0.05 * r ;
: x' x 0.5 - tr ;
: y' y 0.5 - tr ;
: d x' dup * y' dup * + 0.1 < ;
d d d
