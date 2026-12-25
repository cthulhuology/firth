( Get normal number if evaluation makes +INF on NaN )
: inf? 1 min ;
1 x .5 - 10 * / dup inf? y > min
