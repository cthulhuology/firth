: h 0.66 t 3600 / floor ; 
: m 0.50 t 60 / floor 60 mod ; 
: s 0.34 t floor 60 mod ; 
: x5 0.10 32 ;
: x4 0.26 16 ;
: x3 0.42 8 ;
: x2 0.58 4 ;
: x1 0.74 2 ;
: x0 0.90 1 ;
: circle y - 2.5 pow swap x - 2.5 pow + sqrt 0.04 < ;
: bit ( x0 b y0 n -- bool ) rot / floor 2 mod -rot circle and ; 
: hb h bit + ;
: mb m bit + ;
: sb s bit + ;
x5 h bit 
x4 hb
x3 hb
x2 hb
x1 hb
x0 hb
x5 m bit 
x4 mb
x3 mb 
x2 mb 
x1 mb 
x0 mb 
x5 s bit  
x4 sb
x3 sb 
x2 sb 
x1 sb 
x0 sb 
