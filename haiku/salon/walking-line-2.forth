( fixed width and antialiasing )
: line
y - swap x - rot y swap - *
rot x swap - rot *
- abs 144 
;
: width
rot - 2 ** -rot - 2 ** + sqrt
/ * 1 min 1 swap -
;
: x1 t 3.1 / sin abs ;
: y1 t 1.7 / sin abs ;
: x2 t 2.3 / cos abs ;
: y2 t 1.9 / cos abs ;
1 1 1
x1 y1 x2 y2 line
x1 y1 x2 y2 width
