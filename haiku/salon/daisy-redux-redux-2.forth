: angle 10 x * pi * ;
: tri angle sin angle 3 * sin 9 / - angle 5 * sin 25 / + ;
: wave tri 2.5 + 5 / y < ;
: radius x 0.5 - dup * y 0.5 - dup * + sqrt ;
: theta x 0.5 - y 0.5 - atan2 t 20 mod 3 + * ;
: triangle theta sin theta 3 * sin 4 / - theta 5 * sin 8 / + ;
: star 0.2 triangle 10 / + radius > ;
: red star t sin 1 + * ;
: green star t 7 + sin 1 + * ;
: blue star t 14 + sin 1 + * ;

red green blue
