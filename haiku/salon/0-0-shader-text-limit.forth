( Pixel Draw 8 coor )
( Note: shader text limits )
: width 32 ;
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

: ss t floor 60 mod ;
: mm t 60 / floor 60 mod ;
: hh t 3600 / floor 24 mod ;

: v+ ( x y x1 y1 - x+x1 y+y1 ) swap + -rot + swap ; 

: , ( k c x y x1 y1 - k c x y ) rot dup >r + >r over >r + r> r> swap >r rot dup >r -rot ! r> r> r> ;

: d0 ( c x y - c' ) 1 0 , 0 1 , 2 1 , 0 2 , 2 2 , 0 3 , 2 3 , 1 4 , drop drop drop ;

[
1 0 0 d0
5 4 0 d0
7 9 0 ! 7 10 0 ! 7 11 0 !
]


