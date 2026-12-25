( see more at thesands.ru/forth-demotool/ )

: d dup * swap dup * + sqrt ;
: s t 2 * sin abs ;
: a x y s 19 / - z+ ;
: p a 2dup >r >r atan2 + pi 2 * mod > r> r> d rot < * ;
: c a d > ;

1

.43 .55 -1.8 s 16 / +
-.18 -.6 s 35 / + p

.07 .4 -1.7 s .8 * -
-.56 -.45 p +

.12 .57 -.25 s 5 / +
-.42 s 35 / - -.239 s 35 / + p +

.08 .5 4 s 2 / -
-.42 s 35 / - -.25 s 35 / + p +

.525 .3 -1.45 s 20 / -
-.23 -.616 s 50 / - p

.49 .07 -2 s 20 / +
-.25 -.7 p +

.37 -.23 -.62 c not * +
.08 -.6 -.58 c +
y .2 < +
1 min
.012 -.62 -.61 c -
.008 -.622 -.607 c +

- dup y * .15
