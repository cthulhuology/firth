: z^2 2dup z* ;
: rotate dup sin swap cos z* ;
: kr t 4 * sin 0.7 / ;
: k x .5 - kr * y .5 - kr * t 2 pi * mod rotate z^2 z^2 z^2 + 1e7 * 1 swap - ;

k 3 * k 2 / k 300 /

