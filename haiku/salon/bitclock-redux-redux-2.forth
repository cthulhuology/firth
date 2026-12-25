: h 0.74 t 3600 / floor ; 
: m 0.58 t 60 / floor 60 mod ; 
: s 0.42 t floor 60 mod ; 
: x5 0.17 32 ;
: x4 0.33 16 ;
: x3 0.49 8 ;
: x2 0.65 4 ;
: x1 0.81 2 ;
: x0 0.97 1 ;
: check 2dup > -rot 0.14 + < and ;
: bit rot / floor 2 mod -rot y check swap x check and and ; 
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
