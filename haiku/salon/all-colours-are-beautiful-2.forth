: ^2 dup * ;
: s t * sin 0.5 * 0.5 + ;
: s2 t * sin abs ;
: circle y - ^2 swap x - ^2 + 0.01 < ;
: map 10 s2 0.5 > swap dup 10 t * sin * 10 s + swap 3 t * sin * 4 s + circle and ;
1.5 s2 0.1 map + 1.5 t * cos abs 0 map - 10 s2 -0.1 map +
