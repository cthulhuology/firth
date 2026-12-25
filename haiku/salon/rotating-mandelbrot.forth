: tx x 4 * 2 - ;
: ty y 4 * 2 - ;
: mx tx t sin * ty t cos * + 0.5 - ;
: my tx t cos * ty t sin * - ;
: sqabs dup * swap dup * + ;
: isnan 1 swap dup 0 > swap 0 <= - - ;  
: mit 2dup z* mx my z+ ;
0 0
mit mit mit mit mit mit
mit mit mit mit mit mit
mit mit mit mit mit
sqabs dup 4 > swap isnan or dup x * over y *
