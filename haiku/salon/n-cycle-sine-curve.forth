: y-0.5  y .5 - ; \ -0.5~+0.5
: sin(0~2pi*n)/2 ( n Vm -- ) >r 2 pi *  x  * * sin 2 /  r>  
*  ; \ (-0.5 ~ +0.5)Vm
: sin? ( n Vm -- ) 
  sin(0~2pi*n)/2  y-0.5  -  abs .02 <  ; 
  1.5  1 sin?  \ R
  1.5 .5 sin?  \ G 
  1    0 sin?  \ B
