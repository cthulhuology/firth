: pat dup pi * x * sin swap pi * y * sin  * abs ;
: in 12 t 0.63 * sin 2 * + pat y / 0.1 >= 6 t 0.3 * sin - pat * x 0.1 + * 0.05 >= ;
: out in not ;
13 pat 17 pat * 1 x - 0.65 ** *
y in 1.6 * t * sin *
x out *
