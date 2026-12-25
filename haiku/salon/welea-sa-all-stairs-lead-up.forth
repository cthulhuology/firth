: i x 14 * floor ;
: j y 29 * floor ;
: has_bit swap 2 swap ** dup -rot 5 * mod swap >= ;

i j - 4 + 37 has_bit
i j + 7 - 21 has_bit

\ 3 * + dup 1 >= swap 7 = 
dup rot + swap
