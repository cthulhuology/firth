( early preview, very raw code )
: ' 0.5 - ;
: d dup ;
: lx t 1 + 1.9 * sin .6 * ;
: ly t 1 + 1.7 * sin .6 * ;
: lz 1 ;
: r2 d * swap d * + sqrt ;
: r3 lx d * ly d * lz d * + + sqrt ;
: z x ' 80 * y ' 80 * r2 sin 0.2 * 0.8 + ;
x ' x ' y ' r2 /
lx r3 /
*
y ' x ' y ' r2 /
ly r3 /
*
z
lz r3 /
*
+ +
1
x ' lx - d * y ' ly - d * + z lz - d * + sqrt
-
over 1 swap - 2 /
