: square dup * ;
: wump
  2dup atan2 x .87 - square y .54 - square + sqrt + 30 * cos
  2dup atan2 x .5 - square y .5 - square + sqrt + 10 * sin
  atan2 x x * y y * + sqrt + 19 * sin ;
x .5 - y t .5 - sin + wump
2dup atan2 x .8 - t 5 mod + square y .5 - t 7 mod + square + sqrt + *
x .3 + y t sin + wump
z* z*
x .67 - t 3 / sin + y t .3 - 95 mod + wump
x .87 - y t sin + wump
z* z+
*
