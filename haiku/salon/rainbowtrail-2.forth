x t + y mod dup
: trail t 1 * x + + sin y 2 * 1 - - abs 1 swap - ; 
t sin y  trail
y x + trail
mod
