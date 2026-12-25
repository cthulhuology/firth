: xy x 0.5 - y 0.5 - ;
: ang xy atan2 pi / 1 + 2 / .5 + 1 mod ;
: second t 60 mod floor 60 / ;
: minute t 60 / 60 mod floor 60 / ;
: hour t 60 / 60 / 12 mod floor 12 / ;
: incircle xy dup * swap dup * + .25 < * ;
: hand ang - abs 0.01 < incircle ;
second hand
minute hand
hour hand
