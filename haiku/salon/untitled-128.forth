: center 2 * 1 - ;
: xc x center ;
: yc y center ;
t xc / sin
t y ** sin
/
dup 2 *
dup 1.5 yc * +
rot rot
xc 2 ** yc 2 ** + 1 <
