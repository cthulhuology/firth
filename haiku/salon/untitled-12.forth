: tm t dup 60 / floor - ;
: w 1 ;
w tm * x + sin y - abs 0.01 <= dup dup
