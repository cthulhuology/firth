( based on work by visualpaul )
: mmx x mx - t 5 mod 5 * - 1.85 t 5 mod 5 * / * ;
: mmy y my - 1.85 t 5 mod 5 * / * ;
: sq dup * ;
: c sq swap sq + 4 > ;
0 mmx mmy 
: it 2dup push push c + pop pop 2dup z* mmx mmy z+ ;
it it it it it it it it it it it it it it it it it it it
drop drop 0.8 swap dup 20 / swap 20 / 1.2 * 1 min
