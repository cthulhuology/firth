: p pi * 2 * dup cos .5 * swap sin -.5 * .5 .5 z+ ;
: l dup * swap dup * + sqrt ; 
: a -1 * x + swap -1 * y + l dup 2 < swap * -1 * 1 + ;
1 12 / t 5 / + dup p a swap 1 3 / + dup p a swap 1 3 / + p a
