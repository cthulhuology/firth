: rgb  13 @ 8 / dup cos 0.4 swap ;
: gr x 0.3333 mod 0.002 < y 0.3333 mod 0.003 < or ;
: sq dup * ;
: dist  sq swap sq + sqrt ;
: center  rot - -rot swap - ;
: dot  x y center 2dup dist push atan2 pop swap
 13 @ * t + sin 1 + 100 13 @ 10 * - / - 0.01 < 13 @ 0 > and ;
: upd  dup dup >r >r * rot r> * rot r> * 11 @ + 11 !
 10 @ + 10 ! 12 @ + 12 ! ;
: draw
  12 ! 11 ! 10 !
  0 @ 13 ! rgb 0.167 0.167 dot upd
  1 @ 13 ! rgb 0.500 0.167 dot upd
  2 @ 13 ! rgb 0.833 0.167 dot upd
  3 @ 13 ! rgb 0.167 0.500 dot upd
  4 @ 13 ! rgb 0.500 0.500 dot upd
  5 @ 13 ! rgb 0.833 0.500 dot upd
  6 @ 13 ! rgb 0.167 0.833 dot upd
  7 @ 13 ! rgb 0.500 0.833 dot upd
  8 @ 13 ! rgb 0.833 0.833 dot upd
  10 @ 11 @ 12 @
;
: f 3 * floor ;
: fmx mx f ;
: fmy my f ;
: cell 3 * + ;
: mcell fmx fmy cell ;
: rc random 9 * floor ;
: swap-cell  2dup @ >r @ swap ! r> swap ! ;
: swap-mouse-cell
   fmx 1 - 0 max fmy cell dup @ 0 = if mcell swap-cell else drop then
   fmx fmy 1 + 2 min cell dup @ 0 = if mcell swap-cell else drop then
   fmx 1 + 2 min fmy cell dup @ 0 = if mcell swap-cell else drop then
   fmx fmy 1 - 0 max cell dup @ 0 = if mcell swap-cell else drop then
;
: rswap rc rc swap-cell ;
: init 0 @ 0 = 1 @ 0 = and if
  ( 0 0 ! ) 1 1 !  2 2 !  3 3 !  4 4 !  5 5 !  6 6 !  7 7 !  8 8 !
  rswap rswap rswap rswap then ;
: handle-click  0 button if 9 @ if else swap-mouse-cell 1 9 ! then
 else 0 9 ! then ;

init  handle-click gr dup dup draw
