\ show circle, diamond, and square
\ 1 minute per case repeatedly

: cases ( max -- pic i )
  0 swap t swap mod floor ; 
: of ( pic i sel -- pic i flg )
  over = ; 
: endof ( pic i flg pic' -- pic" i )
  * rot + swap ;
: endcases ( pic i -- pic )
  drop ; 
: circle  x .5 - 2 **   y .5 - 2 **   +    sqrt         .3 <    ;
: diamond x .5 - y .5 - + abs .3 <  x .5 - y .5 - - abs .3 <  * ; 
: square  x .5 -          abs .3 <  y .5 -          abs .3 <  * ;
: demo
  3  cases \ 1 minute per case
  0 of circle  endof
  1 of diamond endof
  2 of square  endof
  endcases
; demo
