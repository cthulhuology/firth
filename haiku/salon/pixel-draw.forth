: width 64 ; : tile 11 ;
: =? width * floor tile mod = ;
: ! y =? swap x =? and or ;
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
