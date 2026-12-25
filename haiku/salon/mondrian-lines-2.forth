: r y > swap x > and swap y < rot x < and and not and ;
: v x > swap x < and or ;
: h y > swap y < and or ;
: vl 0    0.06 v 0.08 0.20 v 0.22 0.68 v
     0.70 0.78 v 0.80 0.86 v 0.88 0.90 v ;
: hl 0    0.31 h 0.33 0.43 h 0.45 0.66 h
     0.68 1    h ;
: grid 0 vl 0 hl and ;
: r1 0.45 0    0.50 0.03 r ;
: r2 0.70 0    0.86 0.03 r ;
: r3 0    0.21 0.06 0.27 r ;
: r4 0    0.33 0.06 0.43 r ;
: r5 0    0.79 0.06 1    r ;
: r6 0.88 0.45 0.90 0.66 r ;
: r7 0.22 0.03 0.86 0.05 r ;
: r8 0.08 0.37 0.78 0.39 r ;
: r9 0    0.75 0.06 0.79 r ;
: r10 0.22 0.75 0.68 0.77 r ;
: r11 0.22 0.96 0.68 0.98 r ;
grid             r5    r7 r8 r9 r10 r11
grid r1    r3    r5 r6 r7 r8 r9 r10 r11
grid r1 r2 r3 r4    r6 r7 r8 r9 r10 r11


