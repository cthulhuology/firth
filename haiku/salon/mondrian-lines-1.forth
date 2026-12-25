: r y > swap x > and swap y < rot x < and and not and ;
: v x > swap x < and or ;
: h y > swap y < and or ;
: vl 0    0.14 v 0.16 0.26 v 0.28 0.34 v
     0.36 0.39 v 0.41 0.59 v 0.61 0.78 v
     0.80 0.84 v 0.86 0.94 v 0.96 1    v ;
: hl 0    0.19 h 0.22 0.34 h 0.37 0.46 h
     0.49 0.63 h 0.66 1    h ;
: grid 0 vl 0 hl and ;
: r1 0    0    0.14 0.19 r ;
: r2 0.61 0.66 0.78 0.83 r ;
: r3 0.61 0.83 0.84 0.86 r ;
: r4 0.16 0.85 0.39 0.89 r ;
: r5 0.96 0.85 1    0.89 r ;
: r6 0.61 0.93 0.84 0.96 r ;
grid       r3 r4    r6
grid    r2 r3 r4 r5 r6
grid r1 r2 r3    r5 r6


