: x x .5 - ; : y y .5 - ;

: w x 0.3 + y 0.5 + * * sin 0 max swap
    x 0.5 + y 0.3 + * * sin 0 max + ;

 33 23 w 15 17 w * x +

 23 31 w 19 19 w * y x * +

 31 31 w  7  7 w * y +
