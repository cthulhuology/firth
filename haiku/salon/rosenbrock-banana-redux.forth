( Rosenbrock banana function )

: n 1 + 2 / ;
: q dup * ;

: banana ( dx dy - ) over >r y x z+ q - q 100 * 1 x r> + - q + pi * 10 / sin n ;

t sin 0.5 * t cos 0.5 * banana
t sin 0.25 * t cos 0.25 * banana
t sin 0.125 * t cos 0.125 * banana
