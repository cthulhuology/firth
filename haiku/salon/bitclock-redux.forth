: h ( -- n ) t 3600 / floor ; 
: m ( -- n ) t 60 / floor 60 mod ; 
: s ( -- n ) t floor 60 mod ; 

: yh 0.74 ;
: ym 0.58 ;
: ys 0.42 ;

: x5 0.17 ;
: x4 0.33 ;
: x3 0.49 ;
: x2 0.65 ;
: x1 0.81 ;
: x0 0.97 ;

: check ( y y0 -- bool )
2dup > -rot 0.14 + < and ;

: bit ( y0 x0 n b -- bool )
/ floor 2 mod -rot
x check swap 
y check and and ; 

yh x5 h 32 bit 
yh x4 h 16 bit +
yh x3 h 8 bit +
yh x2 h 4 bit +
yh x1 h 2 bit +
yh x0 h 1 bit +

ym x5 m 32 bit 
ym x4 m 16 bit +
ym x3 m 8 bit +
ym x2 m 4 bit +
ym x1 m 2 bit +
ym x0 m 1 bit +

ys x5 s 32 bit  
ys x4 s 16 bit +
ys x3 s 8 bit +
ys x2 s 4 bit +
ys x1 s 2 bit +
ys x0 s 1 bit +
