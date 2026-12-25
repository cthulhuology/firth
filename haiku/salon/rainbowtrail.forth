x t + y mod dup
: trail t 4 * x + + sin y 2 * 1 - - abs 1 swap - ; 
t y + trail
t sin x - trail
t cos trail
mod
