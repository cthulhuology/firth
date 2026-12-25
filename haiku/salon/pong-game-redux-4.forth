: v t swap / dup floor - 1.96 * .98 - dup 0 > 2 * 1 - * .01 + ;
: px 2.9 v .94 * .025 + ;  : py 3.5 v ;
: ball px x - 2 **  py y - 2 **  +  .5 **  .02 < ;
: m .4 * .5 + - ;
py .9 * .04 + dup t 3 * sin m   px   * - y - abs .1 < x .03 < *
ball +
ball
py .9 * .04 + dup t 2 * cos m 1 px - * - y - abs .1 < x .97 > *
ball +
