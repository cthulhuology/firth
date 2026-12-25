: x' x 0.5  - t sin 32.2 * + ;
: y' y 0.5 - t 1.5 * cos 0.03 * + ;
: dist x' x' * y' y' * + sqrt ;
: xor + abs 2 mod ;
: b / floor 32 mod ;
: m 2091 * floor ;
: a dup rot swap b -rot b xor ;
: w dup

x' y' atan2 pi / 562 * t 100 * + 231 mod
128 dist / t 500 * + 256 mod

rot a * ;
1 w 2 w 4 w 8 w 2332 w 32 w 64 w 128 w
 + + + + + + + 256 / dist * dup dup
