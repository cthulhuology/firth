: n0 377 ;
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
377 xr 233 xr 144 xr 89 xr
55 xr 34 xr 21 xr 13 xr 8 xr
5 xr 3 xr 2 xr 1 xr drop drop
s0
