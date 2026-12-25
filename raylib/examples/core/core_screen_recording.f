\ Port of raylib examples/core/core_screen_recording.c

800 constant screenWidth
450 constant screenHeight

create p0 8 allot
create p1 8 allot

: example
   screenWidth screenHeight z" raylib [core] example - screen recording" InitWindow
   60 SetTargetFPS
   begin
      BeginDrawing
         RAYWHITE ClearBackground
         0e 0e p0 Vector2!
         screenWidth s>f screenHeight s>f p1 Vector2!
         p0 p1 2e RED DrawLineEx
         0e screenHeight s>f p0 Vector2!
         screenWidth s>f 0e p1 Vector2!
         p0 p1 2e RED DrawLineEx
         z" example base code template" 260 400 20 LIGHTGRAY DrawText
      EndDrawing
   WindowShouldClose until
   CloseWindow ;

example-end

