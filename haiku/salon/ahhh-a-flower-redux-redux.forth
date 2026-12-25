: x2 x 0.5 - ;
: y2 y 0.5 - ;
: x3 x2 t sin * y2 t cos * + ;
: y3 x2 t cos * y2 t sin * - ;
: radius x3 x3 * y3 y3 * + sqrt ;
: angle x3 y3 atan2 ;
angle cos abs radius /
angle sin abs radius /
radius 0.2 <



