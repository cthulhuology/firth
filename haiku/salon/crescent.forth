: sq dup * ;
: xs 10 mod 10 / ;
: q rot - sq ;
: ab            
  xs swap xs 
  x q y q + sqrt ;
: n negate ;
: bl t dup ;       
: br bl n ;      
: tl br swap ;    
: tr tl n ;      

5 5 ab .2 random xs - <
5 5 ab .3 <
5 4 ab .4 <
dup
