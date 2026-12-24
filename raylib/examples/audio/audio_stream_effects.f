\ Port of raylib examples/audio/audio_stream_effects.c
\ LPF/delay processors not bound; music stream still plays.

800 constant screenWidth
450 constant screenHeight

create music 64 allot
variable pause
create timePlayed 4 allot

: example
   0 pause !
   screenWidth screenHeight z" raylib [audio] example - stream effects" InitWindow
   InitAudioDevice
   music z" /home/dave/Code/raylib/examples/audio/resources/country.mp3" LoadMusicStream drop
   music PlayMusicStream
   60 SetTargetFPS
   begin
      music UpdateMusicStream
      KEY_SPACE IsKeyPressed if music StopMusicStream music PlayMusicStream then
      KEY_P IsKeyPressed if
         pause @ 0= dup pause !
         if music PauseMusicStream else music ResumeMusicStream then
      then
      music GetMusicTimePlayed music GetMusicTimeLength f/ 1e fmin timePlayed sf!
      BeginDrawing
         RAYWHITE ClearBackground
         z" MUSIC SHOULD BE PLAYING!" 255 150 20 LIGHTGRAY DrawText
         200 200 400 12 LIGHTGRAY DrawRectangle
         200 200 timePlayed sf@ 400e f* f>s 12 MAROON DrawRectangle
         200 200 400 12 GRAY DrawRectangleLines
         z" PRESS SPACE TO RESTART MUSIC" 215 250 20 LIGHTGRAY DrawText
         z" PRESS P TO PAUSE/RESUME" 208 280 20 LIGHTGRAY DrawText
         z" Stream LPF/delay processors not ported" 180 320 20 DARKGRAY DrawText
      EndDrawing
   WindowShouldClose until
   music UnloadMusicStream
   CloseAudioDevice
   CloseWindow ;

example-end

