
: x x 1.1 * ;
: y y 1.5 * 0.25 - ;
: x x t + .7 * sin y x min 1.3 * t + 1.5 * sin * dup * 12 / x + ;
: y y t + 1.1 * sin x .7 * sin * dup * y + ;
: tenth 10 / ;
: hundredth 100 / ;
: japan 
1	
x 6 tenth - dup * y 5 tenth - dup * + 8 hundredth > 
dup
; 

japan
