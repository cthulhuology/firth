: d y - dup * swap x - dup * + sqrt ; 
: z d swap < ;
: dr t + pi 0.7 * * sin 1 + 2 / ;  
: f t * sin 1 + 2 / ;
0.2 0.7 f 0.4 dr z 0.3 2 f 2 dr z 0.25 3 f 3 dr z
