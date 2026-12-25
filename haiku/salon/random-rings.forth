: ^2 dup * ;
: x x .5 - ;
: y y .5 - ;
: r ( x y - r ) over over negate z* + sqrt ; 
: d >r random 15 / + t r> * sin 5 / + ;

random x 3.1678 d y 2.937 d r 25 * cos ^2 * random 2 / random 2 /
