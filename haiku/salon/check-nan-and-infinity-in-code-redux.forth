( Get normal number if evaluation makes +INF on NaN )
: inf? 1 min ;
x .5 - 5 * log
dup >r
y .5 > *
r>
inf? y .5 < *
