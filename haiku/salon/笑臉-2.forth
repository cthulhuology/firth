: :) t 4 * sin 4 pow 2 / + 12 / + ;
: z- ( a ib c id - a-c i[b-d] ) -1 0 z* z+ ;
: r ( x y - r ) over over negate z* + sqrt ;
: c ( x y r - k ) >r x y z- r r> < ;

0.4 0.6 0.025 c 
0.6 0.6 0.025 c or
0.5 0.5 0.25 c <

0.5 0.51 0.2 c
0.48 x 3 * cos :) 0.58 y 4 * sin :) y 4 * sin 35 / + 0.23 y :) c > 
: :) x t sin 3 / .5 + ;
: :) y t cos 3 / .5 + ;


