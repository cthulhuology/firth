( Hi! Use z* and z+ to shrink code )
: width 32 ; : tile 11 ;
: ! 1 1 z+ y width * tile mod - swap x width * tile mod - 2dup negate z* + .2 < or ;
: crane
0
3 8 ! 4 8 ! 5 8 !
2 7 ! 6 7 !
1 6 ! 7 6 !
0 5 ! 8 5 !
0 4 ! 8 4 !
0 3 ! 8 3 !
1 2 ! 7 2 !
2 1 ! 6 1 !
2 0 ! 3 0 ! 4 0 ! 5 0 ! 6 0 !
2 5 ! 6 5 !
4 4 !
3 2 ! 5 2 !
4 1 !
;
crane
