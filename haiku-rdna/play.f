\ Windowed and hidden-frame entry points for the native haiku compiler.
\ haiku shows one file. salon plays a directory. export-haiku writes one PNG.

\ Dwell starts at zero so the first salon can install the 8 second default.

dwell 4 erase

\ Open the raylib window at the given size.

: open-viewer ( w h -- )
    0 SetConfigFlags
    z" Forth Haiku - native RDNA 3.5" InitWindow
    true window-open ! ;

\ Select the render size, allocate the canvas, and open the GPU.
\ A zero requested width uses n for both sides.

: use-canvas ( n -- )
    requested-width @ 0= if
        dup requested-width !
        requested-height !
    else
        drop
    then
    requested-width @ requested-height @ configure-canvas
    prepare-image
    dispatch-pixels @ 96 gpu-open ;

\ Draw one frame and count it.

: show-frame ( -- )
    reload-if-changed
    render-native
    texture pixel-data @ UpdateTexture
    BeginDrawing
    BLACK ClearBackground
    draw-native
    EndDrawing
    1 frame-count +! ;

\ True when the user quits or the frame limit is reached.

: show-done? ( -- flag )
    WindowShouldClose 1 and
    KEY_Q IsKeyPressed 1 and or
    frame-limit @ if
        frame-count @ frame-limit @ >= or
    then ;

\ Run until show-done?. A slideshow also advances on its dwell.

: show-loop ( -- )
    begin
        slideshow-mode @ if
            show-keys
            skip? if 1 bump then
        then
        show-frame
        show-done?
    until ;

\ Run xt. Print a caught error. Skip cleanup while a dispatch is still in flight.

: guarded ( xt -- )
    catch ?dup if
        dup -2 = if
            drop @errmsg type
        else
            ." error " .
        then
        cr
    then
    in-flight @ 0= if cleanup then ;

\ Show one compiled file in a 256 window. The default render size is 512.

: show-file ( -- )
    256 256 open-viewer
    512 use-canvas
    load-native
    source-path GetFileModTime native-mtime !
    ." native gfx1151 haiku: " source-path zcount type cr
    texture image LoadTextureFromImage drop
    true texture-open !
    60 SetTargetFPS
    show-loop ;

\ Play the directory named by source-path. The default canvas is 800.

: show-salon ( -- )
    source-path zcount fill-playlist
    show-n @ 0= s" no haikus in directory" ?err
    800 800 open-viewer
    800 use-canvas
    ." salon: " show-n @ . ." haikus, " dwell sf@ f. ." sec each" cr
    0 show-i !
    0 paused !
    load-current
    texture image LoadTextureFromImage drop
    true texture-open !
    60 SetTargetFPS
    show-loop ;

\ Compile and show one haiku. Compatibility mode is the viewer default.

: haiku ( a n -- )
    true native-permissive !
    false fixed-time !
    false sample-mode !
    false slideshow-mode !
    0 frame-count !
    set-source
    ['] show-file guarded ;

\ Compile and play a directory. Dwell stays at 8 seconds unless already set.

: salon ( a u -- )
    true native-permissive !
    false fixed-time !
    false sample-mode !
    true slideshow-mode !
    0 frame-count !
    dwell sf@ f0= if 8e dwell sf! then
    set-source
    ['] show-salon guarded ;

\ Render one hidden 256 frame. The float is the shader time, in seconds.

: export-now ( -- )
    256 256 configure-canvas
    prepare-image
    dispatch-pixels @ 96 gpu-open
    load-native
    render-native
    export-frame ;

\ Write one PNG of a haiku. ( F: seconds -- )

: export-haiku ( src-a src-n dst-a dst-n -- )
    uniform-time sf!
    true fixed-time !
    true native-permissive !
    false slideshow-mode !
    true sample-mode !
    set-output
    set-source
    ['] export-now guarded ;
