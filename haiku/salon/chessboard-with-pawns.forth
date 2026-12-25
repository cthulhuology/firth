: board y 8 * floor x 8 * floor + 2 mod 0.5 + dup 0.5 * dup 0.6 * ;
: circle  ( l xp yp -- ) y - dup * swap x - dup * + sqrt swap < ;
board
: wp 0.125 * 0.0625 - swap 0.125 * 0.0625 - swap 0.03 -rot circle dup dup push push + rot pop + rot pop + rot ;
: bp 0.125 * 0.0625 - swap 0.125 * 0.0625 - swap 0.03 -rot circle 1 swap - dup dup push push * rot pop * rot pop * rot ;

1 2 wp 2 2 wp 3 2 wp 4 2 wp 5 2 wp 6 2 wp 7 2 wp 8 2 wp
1 7 bp 2 7 bp 3 7 bp 4 7 bp 5 7 bp 6 7 bp 7 7 bp 8 7 bp
