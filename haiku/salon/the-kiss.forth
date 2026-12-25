: t0 t 7 mod ;
: ~= - abs 0.05 < ;
0
y x 0.5 - dup * t0 * ~=
y x 0.5 - dup *  t0 negate * 1 + ~=
or
x y 0.5 - dup * t0 * ~=
x y 0.5 - dup *  t0 negate * 1 + ~=
or

