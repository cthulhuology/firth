: line y - abs 0.012 < ;
: z 0.75 line 0.25 line + ;
x 0.5 * 2 * pi * sin 4 / 0.25 + y < z + floor
x 2 + pi - cos 4 / 0.75 + y < z -
z t + y mod 1
