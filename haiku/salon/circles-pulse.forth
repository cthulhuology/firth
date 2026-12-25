: sqr 2 ** ;
: rep * dup floor - ;
: rou 2 * 1 - sqr ;
: cir y rep rou swap x rep rou +   ;
: neg 1 - negate ;
: to1 1 + 2 / ;
: mul * 3 / + sin to1 - ;
: t10 t pi 6 mul ;
: t11 t pi 3 mul  ;
: t20 t pi 2 mul ;
: t21 t pi 5 mul ;
: t30 t pi 4 mul ;
: t31 t pi 1 mul ;

3 t10 3 t10 cir neg t10  3 t10 3 t10 cir neg t11 max  
3 t20 3 t20 cir neg t20  3 t20 3 t20 cir neg t21 max  
3 t30 3 t30 cir neg t30  3 t30 3 t30 cir neg t31 max  







