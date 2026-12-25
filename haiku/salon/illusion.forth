\ illusion 迷幻
\ 這是我做過最酷炫的，這真的很酷!

: 角度 x 0.5 - y 0.5 - atan2 20 + ;
: sine push x * t pop * + sin y 0.3 - 1 * - 0.3 ** 1 swap - ; 
角度 1 + cos x +  
角度 2 + cos y /
角度 3 + cos y + cos x * 
角度 dup * cos * 
dup
角度 3 sine **
角度 2 sine **
角度 1 sine **
