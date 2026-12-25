: sq dup * ;

: xs  
  10 mod
  10 /
;

: ab            
  xs swap xs 
  x rot - sq 
  y rot - sq    
  + sqrt
;

: n negate ;

: bl t dup ;       
: br bl n ;      
: tl br swap ;    
: tr tl n ;      

tr ab 5 *
br ab 9 *
tl ab 3 *
bl ab 5 *
