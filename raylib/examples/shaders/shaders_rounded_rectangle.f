\ Port of raylib examples/shaders/shaders_rounded_rectangle.c

800 constant screenWidth
450 constant screenHeight

create shd 32 allot
create recSize 8 allot
create recScale 4 allot
create recRadius 4 allot
create recColor 16 allot
create recShadow 16 allot
create shadowOff 8 allot
create shadowRadius 4 allot

: example
   screenWidth screenHeight z" raylib [shaders] example - rounded rectangle" InitWindow
   shd 0 z" /home/dave/Code/raylib/examples/shaders/resources/shaders/glsl330/rounded_rectangle.fs" LoadShader drop
   256e 64e recSize Vector2!
   1e recScale sf!
   0.2e recRadius sf!
   1e 0e 0e 1e recColor Vector4!
   0e 0e 0e 0.5e recShadow Vector4!
   0e 8e shadowOff Vector2!
   0.1e shadowRadius sf!
   shd dup z" rectangleSize" GetShaderLocation recSize SHADER_UNIFORM_VEC2 SetShaderValue
   shd dup z" rectangleRadius" GetShaderLocation recRadius SHADER_UNIFORM_FLOAT SetShaderValue
   60 SetTargetFPS
   begin
      BeginDrawing
         RAYWHITE ClearBackground
         shd BeginShaderMode
            200 180 400 80 RED DrawRectangle
         EndShaderMode
         z" Rounded rectangle shader" 10 10 20 DARKGRAY DrawText
      EndDrawing
   WindowShouldClose until
   shd UnloadShader
   CloseWindow ;

example-end

