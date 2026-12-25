: n 3 ;  : a 2dup z* log ;
: dx t cos ;  : t t n / ;  : dy t cos ;
: x x .5 - ; : y y .5 - ;
: u x n * dx + ;
: v y n * dy + ;
u v a a log log over swap over a
x 2 ** y 2 ** + .5 ** .45 < *
