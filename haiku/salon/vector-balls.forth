: peek pop dup push ;
: pos dup push t + sin 0.2 * 0.5 + peek t + pi * sin 0.2 * +
peek t + 1.1 * cos 0.2 * 0.5 + pop t + 3 * cos 0.2 * + ;
: p 2 * pi * cos 0.5 * 0.5 + ;
: col dup dup p swap 1 3 / + p rot 2 3 / + p ;

: b / floor 2 mod ;
: m 64 * ;
: a dup rot swap b -rot b + abs 2 mod ;
: w dup x m y m rot a * + ;
 
: dist y - dup * swap x - dup * + sqrt ;
: clrball dist 0.08 > * ;
: clrplane dist 0.07 <= ;
: 2peek pop pop 2dup push push ;
: drawball pos push push
2peek clrball rot
2peek clrball rot
2peek clrball rot
2peek clrplane 0.5 * + rot
2peek clrplane 1.0 * + rot
pop pop clrplane 0 * + rot ;

0 1 w 2 w 4 w 8 w 16 w 32 w 64 w 200 / 0.5 + t 10 / + col

0.5 * 0.5 + rot 0.5 * 0.5 + rot 0.5 * 0.5 + rot

0 drawball
0.3 drawball
0.6 drawball
0.9 drawball
