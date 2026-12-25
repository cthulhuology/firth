: x' x 0.5 - 2 * ;
: y' y 0.5 - 2 * ;
: len dup * swap dup * + sqrt ;
: polar x' y' atan2 x' y' len ;
polar 130 * 100 swap - sqrt + 3 + cos .4 + 
polar 132 * 102 swap - sqrt + 3.1 + cos .4 + 
polar 134 * 104 swap - sqrt + 3.2 + cos .4 + 
x 0.5 - dup * y 0.5 - dup * + .25 / 10 pow 1 swap -
