: 1- 1 swap - ;
: x x .5 - ;
: y y .5 - ;

: cosh ( n -- n )
  dup exp swap negate exp +
  0.5 * ;
: sinh ( n -- n )
  dup exp swap negate exp -
  0.5 * ;
: zcos ( a b -- a b )
  2dup
  cosh swap cos * -rot
  sinh swap sin *
;

: z x y zcos ;

: u z drop ;
: v z swap drop ;

: m t sin 8 * ;
: b t cos 1 + 10 / ;
: b2 pi 2 / t + cos 1 + 10 / ;

: d - abs ;

: u u .87 - .23 / .5 - ;
: v v .25 + .5 / .5 - ;

u v m * - .1 mod b d .09 /
v u m * - .1 mod b2 d .09 /
2dup + .5 * 1- swap
