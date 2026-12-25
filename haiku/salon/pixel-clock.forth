( Pixel Draw 8 coor )
( Note: shader text limits )
: width 60 ;
: bg1 t 2 / sin 1 + 16 * floor ;
: bg 0 ;
: wf width * floor ;
: ?? ( x y - f ) y wf = swap x wf = * ;
: d ( x base - d x' ) 2dup mod -rot / floor ;
: c 2 d 2 d 2 d drop ;
: tween ( a b k - k[a-b]+b ) over push -rot - * pop + ;
: ?: ( a b f - f?a:b ) 0 <> 1 over - -rot * -rot * + ;
: ! ( c x y - ) ?? bg -rot ?: + ;
: [ 0 ;
: ] c ;
: w ( c y - ) >r x width * floor r> ! ;
: h ( c x - ) y wf ! ;

: carpet 
0 0 w 1 1 w 2 2 w 3 3 w
4 4 w 5 5 w 6 6 w 7 7 w
0 0 h 1 1 h 2 2 h 3 3 h
4 4 h 5 5 h 6 6 h 7 7 h
x width * 10 < *
y width * 10 < *
;

: crane
1 3 8 ! 1 4 8 ! 1 5 8 !
1 2 7 ! 1 6 7 !
1 1 6 ! 1 7 6 !
1 0 5 ! 1 8 5 !
1 0 4 ! 1 8 4 !
1 0 3 ! 1 8 3 !
1 1 2 ! 1 7 2 !
1 2 1 ! 1 6 1 !
1 2 0 ! 1 3 0 ! 1 4 0 ! 1 5 0 ! 1 6 0 !
6 2 5 ! 6 6 5 !
1 4 4 !
1 3 2 ! 1 5 2 !
1 4 1 !
;

[
crane ( or: carpet )
1 t floor width mod 20 !
2 t 60 / floor 60 mod 21 !
4 t 3600 / floor 24 mod 22 !
]
