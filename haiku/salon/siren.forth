: '  .5 -  2  * ;
: x'  x ' ;
: y'  y ' ;
: x''  x ' mx ' - ;
: y''  y ' my ' - ;
: 2pi  2 pi * ;
: pi2  pi 2 / ;
: t'  t 16 mod 16 / ;
: r  x' dup *  y' dup *  +  sqrt ;
: r'  x'' dup *  y'' dup *  +  sqrt ;
: phi  y' x' atan2 pi / 1 + 2 / ;
: phi'  y'' x'' atan2 pi / 1 + 2 / ;
: t+  t' + 1 mod ;
: ~=  - abs dt < ;
r' 8 * 1 mod  phi' t+  ~=
.8
r' 2 / t' ~=
1.2 r' -
