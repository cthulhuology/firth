: q dup * ;
: i y + swap x + q swap q + sqrt 50 * sin ;
: o -0.5 * 0.5 - ;
: p t cos o ;
: g t sin o ;
p g i g p i +
1 + floor dup dup
