: xor 2dup not and -rot swap not and or ;
: init 0 @ 0 = if 1 0 ! 0.6 1 ! 0 2 ! 3 3 ! 0 4 ! then ;
: mx0 x 0.5 - 3 @ * 1 @ - ;
: my0 y 0.5 - 3 @ * 2 @ - ;
: sq dup * ;
: c sq swap sq + 4 > ;
: it 2dup push push c + pop pop 2dup z* mx0 my0 z+ ;
: zoom
  mx 1 my - + 1.9 > if 3 @ 3 * 3 ! else
  mx 0.6667 >= if 1 @ 3 @ 3 / - 1 ! then
  mx 0.3333 <= if 1 @ 3 @ 3 / + 1 ! then
  my 0.6667 >= if 2 @ 3 @ 3 / - 2 ! then
  my 0.3333 <= if 2 @ 3 @ 3 / + 2 ! then
  3 @ 3 / 3 !
then ;
: handle-click 0 button if 4 @ if else zoom 1 4 ! then else 0 4 ! then ;
: grid x 0.3333 mod 0.002 < y 0.3333 mod 0.002 < or x 1 y - + 1.9 > or ;

init handle-click
0 mx0 my0 
it it it it it it it it it it it it it it it it it it it \ it
drop drop 0.8 swap dup 20 / swap 20 / 1.2 * 1 min
>r >r >r grid not dup dup r> * -rot r> * swap r> *
