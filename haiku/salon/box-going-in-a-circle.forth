: a t pi 2 * mod ;
: anoc a not 0.25 + ;
: cx 0.25 a cos * x + anoc ;
: cy 0.25 a sin * y + anoc ;


cx >=
cy >=
and
cx - 0.5 <=
cy - 0.5 <=
and
and

dup dup
