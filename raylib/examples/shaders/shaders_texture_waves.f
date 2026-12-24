\ Port of raylib examples/shaders/shaders_texture_waves.c

800 constant screenWidth
450 constant screenHeight

create tex 32 allot
create shd 32 allot
variable secondsLoc
create seconds 4 allot
create freqX 4 allot
create freqY 4 allot
create ampX 4 allot
create ampY 4 allot
create speedX 4 allot
create speedY 4 allot

: example
   screenWidth screenHeight z" raylib [shaders] example - texture waves" InitWindow
   tex z" /home/dave/Code/raylib/examples/shaders/resources/space.png" LoadTexture drop
   shd 0 z" /home/dave/Code/raylib/examples/shaders/resources/shaders/glsl330/wave.fs" LoadShader drop
   shd z" seconds" GetShaderLocation secondsLoc !
   25e freqX sf! 25e freqY sf! 5e ampX sf! 5e ampY sf! 8e speedX sf! 8e speedY sf!
   GetScreenWidth s>f GetScreenHeight s>f fvec2 Vector2!
   shd dup z" size" GetShaderLocation fvec2 SHADER_UNIFORM_VEC2 SetShaderValue
   shd dup z" freqX" GetShaderLocation freqX SHADER_UNIFORM_FLOAT SetShaderValue
   shd dup z" freqY" GetShaderLocation freqY SHADER_UNIFORM_FLOAT SetShaderValue
   shd dup z" ampX" GetShaderLocation ampX SHADER_UNIFORM_FLOAT SetShaderValue
   shd dup z" ampY" GetShaderLocation ampY SHADER_UNIFORM_FLOAT SetShaderValue
   shd dup z" speedX" GetShaderLocation speedX SHADER_UNIFORM_FLOAT SetShaderValue
   shd dup z" speedY" GetShaderLocation speedY SHADER_UNIFORM_FLOAT SetShaderValue
   0e seconds sf!
   60 SetTargetFPS
   begin
      GetFrameTime seconds sf@ f+ seconds sf!
      shd secondsLoc @ seconds SHADER_UNIFORM_FLOAT SetShaderValue
      BeginDrawing
         RAYWHITE ClearBackground
         shd BeginShaderMode
            tex 0 0 WHITE DrawTexture
            tex tex tex.w 0 WHITE DrawTexture
         EndShaderMode
      EndDrawing
   WindowShouldClose until
   shd UnloadShader
   tex UnloadTexture
   CloseWindow ;

example-end

