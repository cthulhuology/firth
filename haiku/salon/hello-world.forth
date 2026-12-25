: n 1 + 2 / ;
: w 64 * floor ;
: d 2 swap ** / floor 2 mod ;
: ms t 1000 * 1000 mod floor ;
: ss t floor 60 mod ;
: mm t 60 / 60 mod floor ;
: hh t 3600 / 12 mod floor ;

: ~ ( bits x0 y0 - f ) y x 7 * sin 5 / n + w 2 - 8 mod = -rot x w - 20 + t -15 * floor + 64 mod d and or ;

0
572680  00 4 ~
198809  20 4 ~
205284  38 4 ~

565512  00 3 ~  
297125  20 3 ~
41108   38 3 ~

1030408 00 2 ~  
297637  20 2 ~
41108   38 2 ~

565545  00 1 ~  
305829  20 1 ~
205968  38 1 ~

572878  00 0 ~  
206105  20 0 ~
47588   38 0 ~
