: xor 2dup not and -rot swap not and or ;
: init 0 @ 0 = if 1 0 ! 0.6 1 ! 0 2 ! 3 3 ! 0 4 ! 0 5 ! 0 6 ! 1 @ 7 ! 2 @ 8 ! 3 @ 9 ! 1 @ 10 ! 2 @ 11 ! 3 @ 12 ! then ;
: mx0 x 0.5 - 3 @ * 1 @ - ;
: my0 y 0.5 - 3 @ * 2 @ - ;
: sq dup * ;
: c sq swap sq + 4 > ;
: it 2dup push push c + pop pop 2dup z* mx0 my0 z+ ;
: zoom
 1 @ 7 ! 2 @ 8 ! 3 @ 9 !
 mx 1 my - + 1.9 > if 9 @ 3 * 12 ! else
 mx 0.6667 >= if 7 @ 9 @ 3 / - 10 ! then
 mx 0.3333 <= if 7 @ 9 @ 3 / + 10 ! then
 my 0.6667 >= if 8 @ 9 @ 3 / - 11 ! then
 my 0.3333 <= if 8 @ 9 @ 3 / + 11 ! then
 9 @ 3 / 12 ! then 1 6 !
;
: anim 6 @ if t 5 @ - abs 3 * 1 min dup 1 = if 10 @ 1 ! 11 @ 2 ! 12 @ 3 ! 0 6 ! drop
 else dup dup >r >r >r 7 @ 10 @ 7 @ - r> * + 1 ! 8 @ 11 @ 8 @ - r> * + 2 ! 9 @ 12 @ 9 @ - r> * + 3 ! then then ;
: handle-click 0 button if 4 @ if else t 5 ! zoom 1 4 ! then else 0 4 ! then ;
: grid x 0.3333 mod 0.002 < y 0.3333 mod 0.002 < or x 1 y - + 1.9 > or ;

init handle-click anim
0 mx0 my0 
it it it it it it it it it it it it it it it it it it it
drop drop 0.8 swap dup 20 / swap 20 / 1.2 * 1 min
>r >r >r grid not dup dup r> * -rot r> * swap r> *
