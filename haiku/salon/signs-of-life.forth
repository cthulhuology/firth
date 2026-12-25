: r x 0.5 - 2 ** y 0.5 - 2 ** + ; \ (x - 0.5)^2 + (y - 0.5)^2
: a push push y t pop * sin 0.5 * - y t pop * cos 0.5 * - atan2 ;
: sine r 10 * - 0.5 ** 1 swap - ; \ -(r * 10)^0.5 - 1  

( R ) 5 1 y t + x 0.2 + mod * sine a sine sine sine 
( G ) 5 1 y t + x 0.2 + mod * sine a sine sine sine
( B ) 5 1 y t + x 0.2 + mod * sine a sine sine sine
