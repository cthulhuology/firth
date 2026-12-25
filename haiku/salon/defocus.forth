: x x .5 - ;
: y y .5 - ;
: tfact t 10 mod 5 - abs exp ;

x 6 * cos tfact *
y 6 * cos tfact *
x y + 6 * cos tfact *
x y - 2 * cos tfact *
