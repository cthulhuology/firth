: x2 x 0.5 - ;
: y2 y 0.5 - ;
: radius x2 x2 * y2 y2 * + sqrt ;
: angle x2 y2 atan2 ;
angle cos abs radius /
angle sin abs radius /
radius 0.2 <



