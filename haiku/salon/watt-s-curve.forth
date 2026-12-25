: ' .5 - 15 * ;
: sq dup * ;
: ^ ' t pi * .7 * sin sq -.5 * exp * ;
: a 1.2 ;
: b 3.2 ; 
: c 2.3 ;
: a2 a sq ;
: b2 b sq ;
: c2 c sq ;
: x2 x ^ sq ;
: y2 y ^ sq ;
: x2y2 x2 y2 + ;
: x2y2b2 x2y2 b2 - ;
: term2 x2y2b2 a2 - c2 + ;
: term3 a2 y2 * 4 * x2y2b2 * ;
: watt x2y2 term2 sq * term3 + ;
: ish watt 0.0000001 < ;
: noh watt 0.0000001 >= ;
noh -3 watt * * ish +
