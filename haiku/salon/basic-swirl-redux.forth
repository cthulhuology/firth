: z x 0.5 - 4 * ;
: w y 0.5 - 4 * ;
: r z z * w w * + sqrt ;
: a w z atan2 ;
: n 2 ;
r n a * - cos 6 * sin 
r n a * - cos 12 * sin 
r n a * - cos 3 * sin 
