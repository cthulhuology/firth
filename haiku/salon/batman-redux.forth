\ Batman Code 蝙蝠俠標誌
: sqr ( n -- n*n ) dup * ; \ 平方
: /x/ ( fx L U -- fx' ) \ 取 fx 的 L < x < U 區間
  x >= push x < pop * * ;
: /y/ ( fy L U -- fy' ) \ 取 fy 的 L < y < U 區間
  y >= push y < pop * * ;
: k .01 ; \ 線寬
: 線 - abs k < ; : 反 1 swap - ; : 中 .5 - ;
: par1-l x sqrt 3 / y 中 線 ;
: par1-r x 反 sqrt 3 / y 中 線 ;
: par2-l .4 x - sqr 10 * y .59 - 線 ;
: par2-r .6 x - sqr 10 * y .59 - 線 ;
: head-ln x 中 abs .04 > y .68 - 線 ; 
: head x .5 - 1.6 * abs 4 * .31 - abs .15 - abs y .59 - - abs .013 < x 中 abs .04 > *
x .5 - abs .04 > y .68 - 線 + ;
: par3 x 中 1.2 / sqr y .372 - 1.2 * 線 ;
: par4 x 中 20 * sin abs sqrt x 中 .5 pow + 8 / y .283 - 線 ;
0 x .122 線 + x .878 線 + y .25 線 + y .77 線 +
x .122 - pi 9.28 * * sin 8 / y .25 - 線 +
0
par2-l + par2-r + \ head +
.76 1 /y/
\ part3 + part4 + 0 .2 /y/
0
par1-l .0 .3 /x/ +
par1-r .7 1. /x/ +
par2-l 0.3 0.43 /x/ +
par2-r 0.57 0.7 /x/ +
head   0.43 0.57 /x/ +
head-ln +
par3   0.4238 0.7 /y/ +
par4   0.2 0.8 /x/ +
