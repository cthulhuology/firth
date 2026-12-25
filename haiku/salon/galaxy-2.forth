\ www.thesands.ru/forth-demotoo;

: z t 9 / r@ + 0 mod ;
: m .3 - 1 z - * 1 + 512 * floor ;
: s
x t 7 / sin 2 / + m y m 1901 /
** sin
over
* 1 mod
.997 t 9 / sin .002 * + >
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
dup sqrt over 2 **
