: permute dup 34 * 5 + * 289 mod ;
: scale 0.5 - ;
1 x - scale permute
y scale permute
1 x - scale y scale + scale permute
