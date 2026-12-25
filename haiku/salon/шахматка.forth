: kk 8 ;
: xx x kk * ceil 2 mod ;
: yy y kk * ceil 2 mod ;
xx kk * yy + 
yy kk * xx + + 
2 mod
