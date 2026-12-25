: p 2 * pi * cos 0.5 * 0.5 + ;
: col dup dup p swap 1 3 / + p rot 2 3 / + p ;
: dist y - dup * swap x - dup * + sqrt ;
t sin 1 + 2 / t 1.6 * cos 1 + 2 / dist
t 1.9 * sin 1 + 2 / t 1.3 * cos 1 + 2 / dist
t 1.2 * sin 1 + 2 / t 1.8 * cos 1 + 2 / dist
+ + t 5 / sin * 5 + 5 * tan cos col
