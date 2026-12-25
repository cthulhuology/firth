: death x 256 * 1 swap / y 256 * * ;
: duty y 256 * 1 swap / x 256 * * ;
: is  0.001 * t * cos ;
: a dup * ;
: feather 1 x - 1 y - * + ;
: mountain 1 x - 1 y - * - ;

death is a feather
duty is a mountain
