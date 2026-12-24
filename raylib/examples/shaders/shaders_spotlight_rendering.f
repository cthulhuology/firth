\ Port of raylib examples/shaders/shaders_spotlight_rendering.c

800 constant screenWidth
450 constant screenHeight

create tex 32 allot
create shd 32 allot
create mousePos 8 allot
variable posLoc

: example
   screenWidth screenHeight z" raylib [shaders] example - spotlight rendering" InitWindow
   tex z" /home/dave/Code/raylib/examples/shaders/resources/raysan.png" LoadTexture drop
   shd 0 z" /home/dave/Code/raylib/examples/shaders/resources/shaders/glsl330/spotlight.fs" LoadShader drop
   shd z" spotlightPos" GetShaderLocation posLoc !
   60 SetTargetFPS
   begin
      mouse@ mousePos 8 move
      shd posLoc @ mousePos SHADER_UNIFORM_VEC2 SetShaderValue
      BeginDrawing
         DARKGRAY ClearBackground
         shd BeginShaderMode
            tex 300 100 WHITE DrawTexture
         EndShaderMode
         z" Move mouse - spotlight follows" 10 10 20 RAYWHITE DrawText
      EndDrawing
   WindowShouldClose until
   shd UnloadShader
   tex UnloadTexture
   CloseWindow ;

example-end

