: n0 34 ;
: n2 0.618033988749895 ;
: n3 1.618033988749895 ;
: v! 0 ! ; : v@ 0 @ ; : x! 1 ! ; : x@ 1 @ ; : y! 2 ! ; : y@ 2 @ ; : a! 3 ! ; : a@ 3 @ ;
: t! 4 ! ; : t@ 4 @ ; : z1! 5 ! ; : z1@ 5 @ ; : z2! 6 ! ; : z2@ 6 @ ; : t2! 7 ! ; : t2@ 7 @ ;
: p0 swap * n0 * floor dup 255 > if 256 - then dup 0 < if 256 + then ;
: r0 ;
: s0 n0 1 - / dup dup ;
: x0r over over or -rot and not and ;
: xor2 v! y! x! a!
x@ v@ - dup 0 >= if x! 1 else drop 0 then
y@ v@ - dup 0 >= if y! 1 else drop 0 then
x0r if a@ v@ + a! then a@ x@ y@ ;
: f0 0 -rot 34 xor2 21 xor2 13 xor2 8 xor2 5 xor2 3 xor2 2 xor2 1 xor2 drop drop ;
t n3 / dup floor - t!
1 t@ - t2! 
t2@ n3 * t@ + z1!
t2@ t@ n2 * + z2!
z1@ x p0 z1@ y p0 f0 t@ *
z2@ x p0 z2@ y p0 f0 t2@ *
+ s0
