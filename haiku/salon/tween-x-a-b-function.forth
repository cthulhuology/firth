: tween ( x a b - y ) over - rot * + ;

x 0 1 tween y 0.7 >= *
x 0 y tween y 0.1 >= * y 0.7 < *
x y 25 * sin t cos * x 25 * cos t sin * tween 
