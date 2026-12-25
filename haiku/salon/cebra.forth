: dist
 y - dup * swap
 x - dup *
 + sqrt
;

: ssin
 sin 2 / 0.5 +
;

: scos
 cos 2 / 0.5 +
;

: circles
  dist 50 * t 1 * sin 10 * +
  sin
;

: w dup dup ;

t ssin t scos circles
t 2 * scos t ssin circles
t scos t 3 * scos 0.5 * 0.25 + circles
+ +
w
