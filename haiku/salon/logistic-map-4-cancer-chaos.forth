( Logistic map y' = 1-L*y^2 )
( Bifurcation )
: xz x 2 * ;
: yz y ;
: ' 128 * floor ;
: z ( y - 1-xyy ) dup * xz * 1 - negate ;
yz
z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z z
y - abs 1.2 - abs 111 pow sin
