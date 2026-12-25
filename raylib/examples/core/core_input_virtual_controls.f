\ Port of raylib examples/core/core_input_virtual_controls.c

800 constant screenWidth
450 constant screenHeight

-1 constant BUTTON_NONE
 0 constant BUTTON_UP
 1 constant BUTTON_LEFT
 2 constant BUTTON_RIGHT
 3 constant BUTTON_DOWN
 4 constant BUTTON_MAX

create padPosition 8 allot
30e fconstant buttonRadius
create buttonPositions  BUTTON_MAX 8 * allot
create buttonLabels  BUTTON_MAX cells allot
create buttonLabelColors  BUTTON_MAX cells allot
variable pressedButton
create inputPosition 8 allot
create playerPosition 8 allot
75e fconstant playerSpeed

: btn-pos ( i -- addr ) 8 * buttonPositions + ;

: example
   100e 350e padPosition Vector2!
   padPosition v2x  padPosition v2y buttonRadius 1.5e f* f-  0 btn-pos Vector2!
   padPosition v2x buttonRadius 1.5e f* f-  padPosition v2y  1 btn-pos Vector2!
   padPosition v2x buttonRadius 1.5e f* f+  padPosition v2y  2 btn-pos Vector2!
   padPosition v2x  padPosition v2y buttonRadius 1.5e f* f+  3 btn-pos Vector2!
   z" Y" buttonLabels !
   z" X" buttonLabels 1 cells + !
   z" B" buttonLabels 2 cells + !
   z" A" buttonLabels 3 cells + !
   YELLOW buttonLabelColors !
   BLUE   buttonLabelColors 1 cells + !
   RED    buttonLabelColors 2 cells + !
   GREEN  buttonLabelColors 3 cells + !
   BUTTON_NONE pressedButton !
   screenWidth s>f 2e f/  screenHeight s>f 2e f/  playerPosition Vector2!
   screenWidth screenHeight z" raylib [core] example - input virtual controls" InitWindow
   60 SetTargetFPS
   begin
      GetTouchPointCount 0 > if
         inputPosition 0 GetTouchPosition drop
      else
         inputPosition GetMousePosition drop
      then
      BUTTON_NONE pressedButton !
      GetTouchPointCount 0 >  GetTouchPointCount 0= MOUSE_BUTTON_LEFT IsMouseButtonDown 1 and and  or if
         BUTTON_MAX 0 ?do
            i btn-pos v2x inputPosition v2x f- fabs
            i btn-pos v2y inputPosition v2y f- fabs
            f+ buttonRadius f< if
               i pressedButton !  leave
            then
         loop
      then
      pressedButton @ case
         BUTTON_UP    of playerPosition v2x  playerPosition v2y playerSpeed GetFrameTime f* f-  playerPosition Vector2! endof
         BUTTON_LEFT  of playerPosition v2x playerSpeed GetFrameTime f* f-  playerPosition v2y  playerPosition Vector2! endof
         BUTTON_RIGHT of playerPosition v2x playerSpeed GetFrameTime f* f+  playerPosition v2y  playerPosition Vector2! endof
         BUTTON_DOWN  of playerPosition v2x  playerPosition v2y playerSpeed GetFrameTime f* f+  playerPosition Vector2! endof
      endcase
      BeginDrawing
         RAYWHITE ClearBackground
         playerPosition 50e MAROON DrawCircleV
         BUTTON_MAX 0 ?do
            i btn-pos buttonRadius  i pressedButton @ = if DARKGRAY else BLACK then DrawCircleV
            i cells buttonLabels + @
            i btn-pos v2x f>s 7 -
            i btn-pos v2y f>s 8 -
            20
            i cells buttonLabelColors + @
            DrawText
         loop
         z" move the player with D-Pad buttons" 10 10 20 DARKGRAY DrawText
      EndDrawing
   WindowShouldClose until
   CloseWindow ;

example-end

