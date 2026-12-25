: v t 3600 / floor ;        ( hour )
: u t   60 / floor 60 mod ; ( minute )
: s t        floor 60 mod ; ( second )

: z swap / floor 2 mod 0 <> ;

: x0 x 0.20 > x 0.25 < * * * * ;
: x1 x 0.30 > x 0.35 < * * * * ;
: x2 x 0.40 > x 0.45 < * * * * ;
: x3 x 0.50 > x 0.55 < * * * * ;
: x4 x 0.60 > x 0.65 < * * * * ;
: x5 x 0.70 > x 0.75 < * * * * ;
: x6 x 0.80 > x 0.85 < * * * * ;
: x7 x 0.90 > x 0.95 < * * * * ;

: y1 y 0.1 > y 0.15 < ;
: y2 y 0.2 > y 0.25 < ;
: y3 y 0.3 > y 0.35 < ;

: q7   1 v z ; ( hour )
: q6   2 v z ;
: q5   4 v z ;
: q4   8 v z ;
: q3  16 v z ;
: q2  32 v z ;
: q1  64 v z ;
: q0 128 v z ;

: c0 q0 y3 x0 ;
: c1 q1 y3 x1 ;
: c2 q2 y3 x2 ;
: c3 q3 y3 x3 ;
: c4 q4 y3 x4 ;
: c5 q5 y3 x5 ;
: c6 q6 y3 x6 ;
: c7 q7 y3 x7 ;

: p7   1 u z ; ( minute )
: p6   2 u z ;
: p5   4 u z ;
: p4   8 u z ;
: p3  16 u z ;
: p2  32 u z ;
: p1  64 u z ;
: p0 128 u z ;

: b0 p0 y2 x0 ;
: b1 p1 y2 x1 ;
: b2 p2 y2 x2 ;
: b3 p3 y2 x3 ;
: b4 p4 y2 x4 ;
: b5 p5 y2 x5 ;
: b6 p6 y2 x6 ;
: b7 p7 y2 x7 ;

: o7   1 s z ; ( second )
: o6   2 s z ;
: o5   4 s z ;
: o4   8 s z ;
: o3  16 s z ;
: o2  32 s z ;
: o1  64 s z ;
: o0 128 s z ;

: a0 o0 y1 x0 ;
: a1 o1 y1 x1 ;
: a2 o2 y1 x2 ;
: a3 o3 y1 x3 ;
: a4 o4 y1 x4 ;
: a5 o5 y1 x5 ;
: a6 o6 y1 x6 ;
: a7 o7 y1 x7 ;

c0 c1 c2 c3 c4 c5 c6 c7 + + + + + + + ( hour )
b0 b1 b2 b3 b4 b5 b6 b7 + + + + + + + ( minute )
a0 a1 a2 a3 a4 a5 a6 a7 + + + + + + + ( second )
