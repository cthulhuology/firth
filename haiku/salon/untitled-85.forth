: ' 8 * 4 - 2 mod 1 -  3 * abs ; 
: f dup floor - ; 
: j + f  6 * 3 - abs 1 - 0 max 1 min r> * rot ; 
0.05 
x ' y ' + 1 - 
t * 0.3 * sin abs 
/ 
dup dup >r >r >r 
t 10 / f dup dup 
1 j 
2 3 / j 
1 3 / j
