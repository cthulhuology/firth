\ Port of raylib examples/core/core_basic_window.c

800 constant screenWidth
450 constant screenHeight

: example
   screenWidth screenHeight z" raylib [core] example - basic window" InitWindow
   60 SetTargetFPS
   begin
      BeginDrawing
         RAYWHITE ClearBackground
         z" Congrats! You created your first window!" 190 200 20 LIGHTGRAY DrawText
      EndDrawing
   WindowShouldClose until
   CloseWindow ;

example-end

