: yl y - abs 0.002 < ;
: xl x - abs 0.002 < ;
: z 0.75 yl 0.5 yl + 0.25 yl + 
0.75 xl 0.5 xl + 0.25 xl + + ;
x 0.5 + 2 * pi * sin 4 / 0.25 + y < z +
x 2 * pi * cos 4 / 0.75 + y < z + 
z
