\ use W A S D keys and be quick!
\ check thesands.ru/forth-demotool/

: w 2dup ! -1 1 z+ ;

0 @ not
if
317 1
w w w w w w w w w w w w w w w
drop drop
-1 0 !
then

: p
r> dup 1 + >r
@ dup 32 / floor x 32 * floor =
swap 32 mod y 32 * floor = * +
;

: m dup @ over 1 - ! 1 + ;

1 button 0 @ 32 <> and if -32 0 ! then
5 button 0 @ -32 <> and if 32 0 ! then
2 button 0 @ -1 <> and if 1 0 ! then
3 button 0 @ 1 <> and if -1 0 ! then

1 >r
0
p p p p p p p p p p p p p p p

2 m m m m m m m m m m m m m m drop
15 @ 0 @ + 15 !

r> drop
dup .15 + over 2 /
