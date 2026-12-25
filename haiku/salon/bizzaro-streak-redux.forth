( : sin pi 2 * mod pi / 1 - ; ) 
: k t 0.57 / sin * 2 * ;
: h t 0.57 / cos * 2 * ;
: web push push
x k 0.5 + y h 0.3 + * pop * sin 0 max
x h 0.3 + y k 0.5 + * pop * cos 0 max + ;
31 23 web 17 17 web * x +
23 31 web 19 19 web * y x * +
31 31 web 7 7 web * y +
