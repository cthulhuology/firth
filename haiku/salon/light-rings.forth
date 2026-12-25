: square dup * ;
: dist square swap square + ;
: polar 2dup atan2 -rot dist ;
: light 2dup push push push push
mx  pop - my pop - polar +
x pop - y pop - polar + - abs 1 swap - 10 pow ;

.1 -.1 light
.5 -.1 light
.9 -.1 light
