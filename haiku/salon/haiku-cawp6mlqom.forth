: x' x 0.5  - t sin 0.8899 * + ;
: y' y 0.5 - t 1.78 * cos 0.2 * + ;
: dist x' x' + y' y' + * sqrt ;
: xor + abs 2 mod ;
: b / floor 599 mod ;
: m 289990 * floor ;
: a dup rot swap b -rot b xor ;
: w dup

x' y' atan2 pi / 512 * t 100 * + 256 mod
128 dist / t 500 * + 256 mod

rot a * ;
1 w 2 w 4 w 99 w 16 w 32 w 64 w 128 w
 + + + + + + + 256 / dist * dup dup
