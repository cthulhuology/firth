\ One glyph through the unbanded Slug kernel. slug-shot writes /tmp/slug.png.
\ slug-view opens a window. SPACE cycles A, O, B, and g. Q closes it.

128 constant view-maxc

variable view-out

view-out cell volatile

variable view-curve

view-curve cell volatile

variable view-index

create view-cycle char A c, char O c, char B c, char g c,

create view-source 16 allot

create view-dest 16 allot

create view-origin 8 allot

create view-texture 24 allot

view-texture 24 volatile

\ Fill the unbanded kernarg from the current glyph mapping.

: view-args ( -- )
    gpu-arguments >r
    ncurv @ r@ 16 + l!
    fregx0 f@ r@ 24 + sf!
    fregy0b f@ r@ 28 + sf!
    fempp f@ r@ 32 + sf!
    fppe f@ r> 36 + sf! ;

\ Rebuild one glyph, dispatch, and pack slug-pixels.

: draw-glyph ( c -- )
    build-one slug-map
    ncurv @ view-maxc > s" glyph has too many curves" ?err
    view-curve @ gpu-host drop fill-curves
    view-args
    slug-n 1 gpu-dispatch
    view-out @ gpu-host drop read-rgba ;

\ Open the GPU, render c, and write /tmp/slug.png.

: open-glyph ( c -- )
    view-origin 8 erase
    128 gpu-context-open
    slug-n 16 * gpu-buffer view-out !
    view-maxc 24 * gpu-buffer view-curve !
    view-out @ 0 gpu-bind
    view-curve @ 8 gpu-bind
    build-kernel gpu-kernel
    draw-glyph
    s" /tmp/slug.png" export-rgba
    ." wrote /tmp/slug.png" cr ;

\ Draw the glyph texture across the window.

: paint-glyph ( -- )
    view-source 16 erase
    slug-w s>f view-source 8 + sf!
    slug-w s>f view-source 12 + sf!
    view-dest 16 erase
    GetScreenWidth s>f view-dest 8 + sf!
    GetScreenHeight s>f view-dest 12 + sf!
    view-texture view-source view-dest view-origin 0e WHITE DrawTexturePro ;

\ SPACE advances to the next of the four glyphs.

: cycle-glyph ( -- )
    KEY_SPACE IsKeyPressed 1 and if
        view-index @ 1+ 4 mod dup view-index !
        view-cycle + c@ draw-glyph
        view-texture slug-pixels UpdateTexture
    then ;

\ Render A and close the GPU. No window.

: (slug-shot) ( a u -- )
    load-font
    [char] A open-glyph
    gpu-close ;

\ Write /tmp/slug.png for glyph A.

: slug-shot ( a u -- )
    ['] (slug-shot) slug-guard ;

\ Render A, then cycle glyphs until Q or the window closes.

: (slug-view) ( a u -- )
    {: | frames :}
    load-font
    0 view-index !
    [char] A open-glyph
    0 SetConfigFlags
    slug-w slug-w z" shady - Slug glyph (SPACE cycles, Q quits)" InitWindow
    view-texture slug-image LoadTextureFromImage drop
    60 SetTargetFPS
    begin
        cycle-glyph
        BeginDrawing
        BLACK ClearBackground
        paint-glyph
        EndDrawing
        frames 1+ to frames
        WindowShouldClose 1 and
        KEY_Q IsKeyPressed 1 and or
        frame-limit @ 0> if frames frame-limit @ >= or then
    until
    view-texture UnloadTexture
    CloseWindow
    gpu-close ;

\ Open the glyph window. The path is the TrueType file.

: slug-view ( a u -- )
    ['] (slug-view) slug-guard ;

