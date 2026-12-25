: p 2 * pi * cos 0.5 * 0.5 + ;
: col dup dup p swap 1 3 / + p rot 2 3 / + p ;
: x' x 0.5 - t sin 0.2 * + ;
: y' y 0.5 - t 1.5 * cos 0.2 * + ;
: dist x' x' * y' y' * + sqrt ;
: b / floor 2 mod ;
: w dup x' y' atan2 pi / 512 * t 100 * + 256 mod 128 dist / t 500 * + 256 mod rot dup rot swap b -rot b + abs 2 mod *  + ;
0 4 w 8 w 16 w 32 w 64 w 128 w 256 / t + col
dist 2 * * swap dist 2 * * rot dist 2 * *
