: s swap ;
: 3l rot ;
: 3r -rot ;
: d dup ;
: len d * s d * + sqrt ;
: dist 3l - 3r - len ;
: wave x y dist d >r * s t * s - + cos * r> / ;

.5 0 10 20 .5 .45 wave
.5 0 10 100 .5 .55 wave +
.5 2 10 20 .5 .45 wave
.5 2 10 100 .5 .55 wave +
.5 4 10 20 .5 .45 wave
.5 4 10 100 .5 .55 wave +
