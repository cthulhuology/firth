: secs t 60 mod floor ;
: mins t 60 / 60 mod floor ;
: hrs t 3600 / floor ;

: dist
 y - dup * swap
 x - dup *
 + sqrt
;

: bin
  dup
  2 / floor swap
  2 mod
  push
;

: dot dist 0.06 < pop 0.1 max * ;

: sdot 0.20 dot ;
: mdot 0.50 dot ;
: hdot 0.80 dot ;

secs
bin bin bin bin bin bin drop
0.10 sdot
0.26 sdot
0.42 sdot
0.58 sdot
0.74 sdot
0.90 sdot
+ + + + +

mins
bin bin bin bin bin bin drop
0.10 mdot
0.26 mdot
0.42 mdot
0.58 mdot
0.74 mdot
0.90 mdot
+ + + + +

hrs
bin bin bin bin bin drop
0.26 hdot
0.42 hdot
0.58 hdot
0.74 hdot
0.90 hdot
+ + + +
