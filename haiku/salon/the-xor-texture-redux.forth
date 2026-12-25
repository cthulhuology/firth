: n0 256 ;
: p0 n0 * floor ;
: s0 n0 1 - / dup dup ;
: v! 0 ! ; : v@ 0 @ ;
: xr v! swap dup v@ - 0 >=
dup if swap v@ - swap then
rot dup v@ - 0 >=
dup if swap v@ - swap then
rot over over or -rot and not and 
if rot v@ + -rot then ;
0 x p0 y p0
256 xr 128 xr 64 xr 32 xr 16 xr
8 xr 4 xr 2 xr 1 xr drop drop
s0
