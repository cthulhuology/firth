\ Native RDNA haiku viewer state and frame helpers.
\ haiku and salon open the window. export-haiku renders one hidden frame.

\ Pixel width of the compute canvas.

variable canvas-width

\ Pixel height of the compute canvas.

variable canvas-height

\ Width times height, excluding the wave padding.

variable pixels

\ Item count passed to the GPU, rounded up to a whole wave.

variable dispatch-pixels

\ Requested render width. Zero selects the mode default.

variable requested-width

\ Requested render height. Set this with the width.

variable requested-height

\ Host pointer of the RGBA8 image bytes.

variable pixel-data

\ Raylib Image passed to ExportImage and LoadTextureFromImage.

create image 24 allot

\ Raylib Texture filled from that image.

create texture 24 allot

\ Source text for one haiku. The compiler keeps pointers into this buffer.

create source-text 65536 allot

\ NUL-terminated path of the haiku being shown.

create source-path 1024 allot

\ NUL-terminated PNG path for export-haiku.

create output-path 1024 allot

\ Bytes between GPU pixels. 96 when the haiku touches state, else 16.

variable loaded-stride

\ Byte length of the text in source-text.

variable source-count

\ True after InitWindow.

variable window-open

\ True after LoadTextureFromImage.

variable texture-open

\ Modification time of the loaded source, for hot reload.

variable native-mtime

\ Stop after this many frames. Zero runs until the window closes.

variable frame-limit

\ Frames drawn in the current showing.

variable frame-count

\ Nonzero skips live mouse and clock updates.

variable fixed-time

\ Nonzero while export-haiku owns the frame.

variable sample-mode

\ Kernarg tail: time, dt, mouse, buttons, then 16 memory slots.

create uniform-time 88 allot

uniform-time 88 erase

\ timeval for seconds-today.

create tv 16 allot

\ Address of the pixel being packed.

variable pixel-destination

\ Seconds after midnight, local time, plus the fractional second.

: seconds-today ( -- ) ( F: -- r )
    tv 0 gettimeofday drop
    tv localtime >r
    r@ 8 + l@ s>f 3600e f*
    r@ 4 + l@ s>f 60e f* f+
    r@ l@ s>f f+
    r> drop
    tv 8 + @ s>f 1000000e f/ f+ ;

\ Read the current source path into source-text.

: read-source ( -- )
    source-path zcount r/o open-file throw >r
    r@ file-size throw 0<> s" source too large" ?err
    dup 65536 > s" source too large" ?err
    source-text swap r@ read-file throw source-count !
    r> close-file throw ;

\ Compile one haiku and install its code object.

: install-native ( a u -- )
    compile-native-haiku
    native-vgpr-count elf-vgprs !
    code@ 96 make-code-object gpu-kernel
    native-output-stride loaded-stride !
    unknown-count @ if
        ." legacy unknown-token resolutions: " unknown-count @ . cr
    then
    stub-count @ if
        ." fixed media stub uses: " stub-count @ . cr
    then
    language-warning-count @ if
        ." legacy definition fallbacks: " language-warning-count @ . cr
    then ;

\ Read source-path and install that haiku.

: load-native ( -- )
    read-source
    source-text source-count @ install-native ;

\ Allocate a canvas. Both sides are 1..16384, and the product fits the state budget.

: configure-canvas ( width height -- )
    2dup 1 16385 within swap 1 16385 within and 0=
    s" invalid canvas dimensions" ?err
    2dup * 11184800 > s" canvas too large (96-byte per-pixel state budget)" ?err
    canvas-height ! canvas-width !
    canvas-width @ native-width !
    canvas-height @ native-height !
    canvas-width @ canvas-height @ * pixels !
    pixels @ 31 + 32 / 32 * dispatch-pixels !
    pixel-data @ ?dup if free throw then
    pixels @ 4 * allocate throw pixel-data ! ;

\ Point the raylib image at the packed pixels. Format 7 is RGBA8.

: prepare-image ( -- )
    image 24 erase
    pixel-data @ image !
    canvas-width @ image 8 + l!
    canvas-height @ image 12 + l!
    1 image 16 + l!
    7 image 20 + l! ;

\ Quantize one float32 channel to a byte.

: float>byte ( a -- u )
    sf@ 255e f* fround f>s 0 max 255 min ;

\ Copy GPU output into the image, flipping bottom-up shader rows.

: read-pixels ( -- )
    gpu-output drop
    pixels @ 0 do
        \ Shader y=0 is the bottom. Texture row zero is the top.
        i canvas-width @ /mod canvas-height @ 1- swap - canvas-width @ * +
        4 * pixel-data @ + pixel-destination !
        4 0 do
            dup i 4 * + float>byte pixel-destination @ i + c!
        loop
        loaded-stride @ +
    loop drop ;

\ Launch the installed kernel and pack its output.

: render-native ( -- )
    fixed-time @ 0= if
        seconds-today uniform-time sf!
        GetFrameTime uniform-time 4 + sf!
        GetMouseX s>f GetScreenWidth s>f f/ uniform-time 8 + sf!
        1e GetMouseY s>f GetScreenHeight s>f f/ f- uniform-time 12 + sf!
        MOUSE_BUTTON_LEFT IsMouseButtonDown s>f uniform-time 16 + sf!
    then
    uniform-time gpu-arguments 8 + 88 move
    gpu-launch
    read-pixels ;

\ Recompile when the source file changes. A bad edit keeps the previous kernel.

: reload-if-changed ( -- )
    source-path GetFileModTime dup native-mtime @ <> if
        native-mtime !
        ['] load-native catch ?dup if
            dup -2 = if drop @errmsg type else ." reload error " . then
            cr
        else
            ." native shader reloaded" cr
        then
    else
        drop
    then ;

\ Write the current image to output-path.

: export-frame ( -- )
    image output-path ExportImage 1 and 0= s" image export failed" ?err ;

\ Release the window, the texture, the GPU context, and the pixel buffer.
\ A dispatch timeout leaves in-flight set; the process must exit instead.

: cleanup ( -- )
    texture-open @ if texture UnloadTexture 0 texture-open ! then
    window-open @ if CloseWindow 0 window-open ! then
    gpu-close
    pixel-data @ ?dup if free throw 0 pixel-data ! then ;

\ Remember a haiku path.

: set-source ( a u -- )
    dup 1023 > s" path too long" ?err
    source-path zplace ;

\ Remember a PNG path.

: set-output ( a u -- )
    dup 1023 > s" path too long" ?err
    output-path zplace ;

\ Store one float and stop the clock from overwriting it.

: set-time ( a u -- )
    >float 0= s" invalid time" ?err
    uniform-time sf!
    true fixed-time ! ;
