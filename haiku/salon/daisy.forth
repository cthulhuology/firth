: angle 10 x * pi * ;
: tri angle sin angle 3 * sin 9 / - angle 5 * sin 25 / + ;
: wave tri 2.5 + 5 / y < ;
: radius x 0.5 - dup * y 0.5 - dup * + sqrt ;
: theta y 0.5 - x 0.5 - atan2 t 21 mod * ;
: triangle theta sin theta 3 * sin 9 / - theta 5 * sin 25 / + ;
: star 0.2 triangle 15 / + radius > ;
: red star t 21 mod 21 / * ;
: green star t 7 + 21 mod 21 / * ;
: blue star t 14 21 mod 21 / * ;

red green blue
