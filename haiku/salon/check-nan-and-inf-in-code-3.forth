( Get normal number if evaluation makes INF on NaN )
: inf? 1 min 0 max ;
x .5 - 5 * log
dup >r
y .5 > *
r>
inf? y .5 < *
