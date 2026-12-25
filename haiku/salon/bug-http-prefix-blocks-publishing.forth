( Maybe BUG:
if you need to use HTTP links within comments , the haiku will not be published 
http //google.ru/ - set space char vs colon )
: vk* ( x y z k - xk yk zk )
>r rot r@ * rot r@ * rot r> * ;
: v+ ( x1 y1 z1 x2 y2 z2 - x3 y3 z3 ) >r >r >r rot r> + rot r> + rot r> + ;
1 0.2 0 x 0.5 < vk*
0 1 0.5 y 0.5 > vk* v+
