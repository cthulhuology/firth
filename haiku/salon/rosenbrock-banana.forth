( Rosenbrock banana function )

: n 1 + 2 / ;
: q dup * ;

: banana ( dx dy - ) over >r y x z+ q - q 100 * 1 x r> + - q + pi * 10 / sin n ;

t sin 5 * t cos 5 * banana
