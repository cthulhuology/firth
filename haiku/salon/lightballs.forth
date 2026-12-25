: p dup floor - ;
: vx t * sin  2.5 / x 0.5 - + ;
: vy t * cos  2.5 / y 0.5 - + ;

: r dup * swap dup * + sqrt ;

: h vy swap vx r dup 9 * dup * 1 swap - swap 0.1 < * ;

: ? vy swap vx r 0.1 > ;

: ! 1 2 ? * 
    2 3 ? * 
    3 5 ? * 
    3 4 ? * 
    4 5 ? * 
    2 5 ? * ;

x 10 * p !
  1 2 h +
  3 4 h +
  4 5 h +

y 10 * p !
   2 3 h +
   3 4 h +
   2 5 h +
   

   3 5 h
   4 5 h +
   2 5 h +
