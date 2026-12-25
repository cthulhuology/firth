( See regularity of pseudo-random series )

: seed t 86400 / ;

( from haiku.js )
104053.0 seed * t 100003.0 mod + x 101869.0 * + 102533.0 y * + sin 103723.0 * 1 mod
y .5 > *

( as forth word )
random y .5 < *
