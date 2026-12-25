x dup * y dup * + .5 - push
: ww 2dup z* ;    : y x y ww ww + ;
x y ww ww ww ww ww   x y *
pop
