: n0 255 ;
: p0 ( float -- integer ) n0 * floor ;
: s0 ( integer -- r g b ) n0 1 - / dup dup ;
: v! 0 ! ; : v@ 0 @ ;
: xor2 ( acc xval yval lvl -- acc xval yval )
v! ( -- acc xval yval )
swap dup v@ - 0 >= ( -- acc yval xval xflag )
dup if swap v@ - swap then
rot dup v@ - 0 >= ( -- acc xval xflag yval yflag )
dup if swap v@ - swap then
rot over over or -rot and not and ( -- acc xval yval xyflag )
if rot v@ + -rot then ( -- acc xval yval ) ;
0
x p0 y p0
( 8 d0 4 d0 2 d0 1 d0 )
( acc xval yval -- )
256 xor2 128 xor2 64 xor2 32 xor2 16 xor2 8 xor2 4 xor2 2 xor2 1 xor2
( acc xval yval -- )
drop drop ( acc )
s0
