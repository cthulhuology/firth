: f dup floor - ;
: z1 x - 3 * t  sin * dup dup * * t tan * 0.02 + 0.52 + y swap - abs 0.02 < ;
0.3 z1 0.5 z1 0.7 z1
