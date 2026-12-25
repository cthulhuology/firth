: pt x 0.5 - y 0.5 - ;
: sq dup * ;
: dist sq swap sq + sqrt ;
pt dist 50 * pt atan2 + pt atan2 10 * sin + sin

 dup 0.05 + floor swap dup 0.05 + floor
