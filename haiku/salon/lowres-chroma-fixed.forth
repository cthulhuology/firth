: sc 40 ;
: df .1 ;
x sc * floor .5 + sc /
y sc * floor .5 + sc /
bwsample push
x sc * floor .5 + sc /
y sc * floor .5 + sc / sample
r@ df + / rot
r@ df + / rot
pop df + / rot
x y bwsample
push
r@ df + * rot
r@ df + * rot
pop df + * rot
