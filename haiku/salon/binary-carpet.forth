: w 64 * floor 63 - negate ;
: d 2 swap ** / floor 2 mod ;
: ms t 1000 * 1000 mod floor ;
: ss t floor 60 mod ;
: mm t 60 / 60 mod floor ;
: hh t 3600 / 12 mod floor ;

ms x w d y w 10 = and
ss x w d y w 20 = and or
mm x w d y w 30 = and
hh x w d y w 40 = and
x w y .9 + w d or

