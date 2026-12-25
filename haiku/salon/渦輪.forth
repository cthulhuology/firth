: sq dup * ;
: x x .5 - ; : y y .5 - ;
: r y sq x sq + sqrt ;
: rr r 5.1 * 1 mod ;
: a y x atan2 pi / 2 / .5 + ;
: aa a t 3 / + 7 * 1 mod ;
: u aa cos rr * ; : v aa sin rr * ;
.75 u .3 - -
.6 v .3 - -
r
r .5 < r .07 > * r .07 < .5 * +
