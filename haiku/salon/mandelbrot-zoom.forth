( based on work by visualpaul )
: mx x t 5 mod 5 * - 1.85 t 5 mod 5 * / * ;
: my y 0.5 - 1.85 t 5 mod 5 * / * ;
: sq dup * ;
: c sq swap sq + 4 > ;
0 mx my 
: it 2dup push push c + pop pop 2dup z* mx my z+ ;
it it it it it it it it it it it it it it it it it it it it it it
drop drop 0.8 swap dup 20 / swap 20 / 1.2 * 1 min
