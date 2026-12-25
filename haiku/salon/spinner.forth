: p 2 * pi * cos 0.5 * 0.5 + ;
: col dup dup p swap 1 3 / + p rot 2 3 / + p ;
t sin 1 + 2 / x - t 1.6 * cos 1 + 2 / y - atan2 pi /
t 1.9 * sin 1 + 2 / x -  t 1.3 * cos 1 + 2 / y - atan2 pi /
+ 2 * t 0.9 * sin 5 * + col
