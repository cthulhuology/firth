( from Lissajous curve - acz )
x 0.5 - 41 * 5 t * cos +
y 0.5 - 6 * 7 t * sin + 2dup atan2 >r
2dup negate z* + sqrt 10 * sin sqrt 10 ** .0001 <
r> 10 / x .5 - y .5 - 2dup negate z* + sqrt - abs 0.01 < dup -rot - swap
