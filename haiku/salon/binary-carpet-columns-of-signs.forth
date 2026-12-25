: d ( x n - d ) 2 swap ** / floor 2 mod ;
: pi 3.1415926 ;

y t 3 / pi mod x atan2 5 * * x t 10 / sin + * x 3 * t 3 / + pi * 2 * sin 10 * floor negate d
