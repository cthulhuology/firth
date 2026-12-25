\ move green bean with mouse
\ you'll see happy pacman once having it

: +! dup @ rot + swap ! ;
: px \ x position of pacman
  0 @ ;
: py \ y position of pacman
  1 @ ;
\ pacman moves along x
: px+ ( dx -- ) 
  0 +! ; \ dx add to px
\ pacman moves along y
: py+ ( dy -- )
  1 +! ; \ dy add to py
\ pacman moves to bean (mouse) slowly
: adj ( mx px -- dx ) 
  - dup if dup abs / .1 * dt * then ;
\ pacman moves to bean (mouse)
: move mx px adj px+  my py adj py+
; move
\ distance from x,y to pacman
: pr px x - 2 ** py y - 2 ** + sqrt ;
\ distance from x,y to bean (mouse)
: mr mx x - 2 ** my y - 2 ** + sqrt ;
\ facing angle of pacman
: pa y py - x px - atan2 ;
\ angle to bean from pacman
: ma my py - mx px - atan2 ; \ face to bean
: pacman
  pr .15 < \ big red head
  pa ma - \ faces to bean
  cos .9 t 3 * sin .1 * + < * \ mouth
; pacman
: bean
  mr .02 < \ small green been
; bean
