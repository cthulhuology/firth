\ www.thesands.ru/forth-demotoo;

: z t 9 / r@ + 1 mod ;
: m .5 - 1 z - * 1 + 512 * floor ;
: s
x mx .5 - + m y my .5 - + m 1901 /
* sin
over
* sin
.997 t 9 / sin .002 * + swap <
z *
rot
+ swap
1 -
r> .1 + >r
;
0 >r
0
2371
s s s s s s s s s s
r> drop drop
dup 2 ** dup rot
