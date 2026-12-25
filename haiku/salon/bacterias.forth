: t t 100 / ;
: x x .5 - 1.5 * ;
: y y .5 - 1.5 * ;
: n 2 / 1 + ;
: r dup * push dup * pop + sqrt ;

( z r x y r - abs 0 max 2 * )

: fp ( freq phase - y=sin[(freq*t+phase)*2*pi] )
push t * pop + 2 * pi * sin 2 / ; 

: f ( dx sx dy sy dz sz - k )
push push push push
fp x - abs 0.02 < 
pop pop fp y - abs 0.02 < *
pop pop fp 0.5 + 1.1 * * ;

0
11 0.00 9 3.00 10 0 f max
11 0.02 9 3.02 10 0 f max
11 0.04 9 3.04 10 0 f max
13 0.06 17 3.06 10 0 f max
13 0.08 17 3.08 10 0 f max
13 0.10 17 3.10 10 0 f max
13 0.12 17 3.12 10 0 f max
13 0.14 17 3.14 10 0 f max

0
15 0.00 21 3.00 10 0 f max
15 0.02 21 3.02 10 0 f max
15 0.04 21 3.04 10 0 f max
15 0.06 11 3.06 10 0 f max
15 0.08 11 3.08 10 0 f max
35 0.10 11 3.10 10 0 f max

0
27 0.00 21 3.00 10 0 f max
27 0.02 21 3.02 10 0 f max
27 0.04 21 3.04 10 0 f max
15 0.06 11 3.06 10 0 f max
35 0.12 11 3.12 10 0 f max
35 0.14 11 3.14 10 0 f max

