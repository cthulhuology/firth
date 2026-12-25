: c+ ( a b c d e f - a+d b+e c+f ) rot >r z+ rot r> + -rot ;
: c*k ( a b c k - ak bk ck ) dup >r 0 z* rot r> * -rot ;
: [|]? ( x x0:xcenter h:halfrange - f, f=abs[x-x0]<h, x0=[a+b]/2, h=[b-a]/2 ) -rot - abs - 0 > ;
( x .35 - abs .1 - 0 < )
x .35 .1 [|]?
y .5 .1 [|]? or >r
0 0 1 r> dup >r c*k
1 1 0 1 r> - c*k c+
