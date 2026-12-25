: t t 20 / ;
: rbus 5 / t + 1 mod x - abs .01 < ;
: lbus 5 / t negate + 1 mod x - abs .01 < ;

0 rbus
1 rbus or
2 rbus or
3 rbus or
4 rbus or
5 rbus or
0.5 lbus
1.5 lbus or
2.5 lbus or
3.5 lbus or
4.5 lbus or
5.5 lbus or
