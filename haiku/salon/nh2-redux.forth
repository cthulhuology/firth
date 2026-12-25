: x' x 0.5 - 1.6 * ;
: y' y 0.5 - 1.6 * ;
: len dup * swap dup * + sqrt ;
: polar x' y' atan2 x' y' len ;
polar 130 * t cos * 100 swap - sqrt + 3 + cos .4 + 
polar 132 * t cos * 102 swap - sqrt + 3.1 + cos .4 + 
polar * 134 t cos * 104 swap - sqrt + 3.2 + cos .4 + 
