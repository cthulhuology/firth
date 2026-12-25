: z x 0.5 - 4 * ;
: w y 0.5 - 4 * ;
: r z z * w w * + sqrt ;
: a w z atan2 ;
: n t cos 16 * floor ;
r n a * - cos 6 * sin 
