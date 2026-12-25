: web push push 
         x 0.5 + y 0.3 + * pop * sin 0 max
         x 0.3 + y 0.5 + * pop * sin 0 max + ;
: drift t swap mod ;
31 drift 23 drift web 17 17 web * x +
23 31 drift web 19 19 web * y x * +
31 drift 31 web 7 7 web * y +
