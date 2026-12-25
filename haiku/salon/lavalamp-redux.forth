: px x 5 * ;
: py y 5 * t - ;
: z dup floor - ;
: mix dup push * swap 1 pop - *  + ;
: a z dup dup 5 * 5 swap - * * ;
: r -1 exp * sin 5 exp * z ;
: v px floor py floor 4 exp * + ;
: c y * y pop mix ;
v r v 1 + r px f mix
v 3 exp + dup push r pop 2 + r px a mix
py a mix 
y 0.5 * 0.2 + > dup dup push push push
0.3 c 0.5 c 0.9 c
