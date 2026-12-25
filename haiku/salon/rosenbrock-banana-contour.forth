( Rosenbrock banana function )

: n 1 + 2 / ;
: q dup * ;

: banana ( x y - ) over q - q 100 * 1 swap - q + 100 / pi * sin ;

x .5 - y .25 - 3 0 z* banana
