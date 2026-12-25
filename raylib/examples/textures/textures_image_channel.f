\ Port of raylib examples/textures/textures_image_channel.c

800 constant screenWidth
450 constant screenHeight

create fudesumiImage 32 allot
create imageAlpha 32 allot
create imageRed 32 allot
create imageGreen 32 allot
create imageBlue 32 allot
create backgroundImage 32 allot
create fudesumiTexture 32 allot
create textureAlpha 32 allot
create textureRed 32 allot
create textureGreen 32 allot
create textureBlue 32 allot
create backgroundTexture 32 allot
create fudesumiRec 16 allot
create fudesumiPos 16 allot
create redPos 16 allot
create greenPos 16 allot
create bluePos 16 allot
create alphaPos 16 allot
create origin 16 allot

: Rec! ( a F: x y w h -- )
   dup 12 + sf!  dup 8 + sf!  dup 4 + sf!  sf! ;

: example
   screenWidth screenHeight z" raylib [textures] example - image channel" InitWindow
   fudesumiImage z" /home/dave/Code/raylib/examples/textures/resources/fudesumi.png" LoadImage drop
   imageAlpha fudesumiImage 3 ImageFromChannel drop
   imageAlpha imageAlpha ImageAlphaMask
   imageRed fudesumiImage 0 ImageFromChannel drop
   imageRed imageAlpha ImageAlphaMask
   imageGreen fudesumiImage 1 ImageFromChannel drop
   imageGreen imageAlpha ImageAlphaMask
   imageBlue fudesumiImage 2 ImageFromChannel drop
   imageBlue imageAlpha ImageAlphaMask
   backgroundImage screenWidth screenHeight screenWidth 20 / screenHeight 20 / ORANGE YELLOW GenImageChecked drop
   fudesumiTexture fudesumiImage LoadTextureFromImage drop
   textureAlpha imageAlpha LoadTextureFromImage drop
   textureRed imageRed LoadTextureFromImage drop
   textureGreen imageGreen LoadTextureFromImage drop
   textureBlue imageBlue LoadTextureFromImage drop
   backgroundTexture backgroundImage LoadTextureFromImage drop
   fudesumiImage image_width l@ s>f  fudesumiImage image_height l@ s>f
   0e 0e 2swap fudesumiRec Rec!
   50e 10e fudesumiRec 8 + sf@ 0.8e f* fudesumiRec 12 + sf@ 0.8e f* fudesumiPos Rec!
   410e 10e fudesumiPos 8 + sf@ 2e f/ fudesumiPos 12 + sf@ 2e f/ redPos Rec!
   600e 10e fudesumiPos 8 + sf@ 2e f/ fudesumiPos 12 + sf@ 2e f/ greenPos Rec!
   410e 230e fudesumiPos 8 + sf@ 2e f/ fudesumiPos 12 + sf@ 2e f/ bluePos Rec!
   600e 230e fudesumiPos 8 + sf@ 2e f/ fudesumiPos 12 + sf@ 2e f/ alphaPos Rec!
   0e 0e origin Vector2!
   fudesumiImage UnloadImage
   imageAlpha UnloadImage
   imageRed UnloadImage
   imageGreen UnloadImage
   imageBlue UnloadImage
   backgroundImage UnloadImage
   60 SetTargetFPS
   begin
      BeginDrawing
         backgroundTexture 0 0 WHITE DrawTexture
         fudesumiTexture fudesumiRec fudesumiPos origin 0e WHITE DrawTexturePro
         textureRed fudesumiRec redPos origin 0e RED DrawTexturePro
         textureGreen fudesumiRec greenPos origin 0e GREEN DrawTexturePro
         textureBlue fudesumiRec bluePos origin 0e BLUE DrawTexturePro
         textureAlpha fudesumiRec alphaPos origin 0e WHITE DrawTexturePro
      EndDrawing
   WindowShouldClose until
   backgroundTexture UnloadTexture
   fudesumiTexture UnloadTexture
   textureRed UnloadTexture
   textureGreen UnloadTexture
   textureBlue UnloadTexture
   textureAlpha UnloadTexture
   CloseWindow ;

example-end

