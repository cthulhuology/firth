: s - 2 ** ;
: d y s swap x s + sqrt ;
: h 158 * tan tan tan 1 mod ;
: r r> 1 + dup >r h ;
: i r r d min ;
: 8i i i i i i i i i ;
1 0 >r 8i 8i r> drop
0.5 swap - 2 *
dup dup
