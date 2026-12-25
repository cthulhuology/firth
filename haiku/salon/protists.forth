: sq dup * ;
: xs  
  10 mod
  10 /
;
: q rot - sq ;
: ab            
  xs swap xs 
  x q
  y q    
  + sqrt
;

: n negate ;
: bl t dup ;       
: br bl n ;      
: tl br swap ;    
: tr tl n ;      

.6
tr ab 5 *
bl ab random 5 * *
br ab
