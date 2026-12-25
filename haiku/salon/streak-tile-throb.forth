: x x pi * 2 * ;
: y y pi * 2 * ;

: x x y cos + sin ;
: y y x sin + sin ;

: web push push 
         x 0.5 + y 0.3 + * pop * sin 0 max
         x 0.3 + y 0.5 + * pop * sin 0 max + ;
31 23 web 17 17 web * x +
23 31 web 19 19 web * y x * +
31 31 web 7 7 web * y +

: scale t sin * .5 min ;
scale push scale push scale pop pop
