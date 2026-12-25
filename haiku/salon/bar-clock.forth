( Bar clock )
: n 1 + 2 / ;
: s t floor 60 mod ;
: m t 60 / floor 60 mod ;
: h t 3600 / floor 12 mod ;

x s 60 / - abs
0.01 < y 0.3 < *

x m 60 / - abs
0.01 < y 0.2 < *

x h 12 / - abs
0.01 < y 0.1 < *
