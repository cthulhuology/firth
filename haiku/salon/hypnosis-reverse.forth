\ fraction of time. The smaller the number (but bigger than zero), the more often the return
: fr t swap mod ;

\ The larger the number on the stack, the lower the return (in the range 0.0 and 1.0 -- 1.0 and 0.0 )
: rev 1 - abs ;

\ The farther from 5 the number on the stack, the closer to 0.5 the return ( in the range 0.0 and 1.0 -- 0.0 and 0.5 )
: 0to5 0.5 - abs ;

y 0to5 x 0to5 + fr dup dup
