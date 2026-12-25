\ try with sound!
: web push push 
         x 0.5 + y 0.3 + * pop * sin 0 max
         x 0.3 + y 0.5 + * pop * sin 0 max + ;
\ variables
: a! 0 ! ; : a 0 @ ;
: b! 0 ! ; : b 0 @ ;
\ t seems to work better than dt
t 31 mod a! t 23 mod b!  

a b web 17 17 web * x +
b a web 19 19 web * y x * +
a a web 07 07 web * y +
