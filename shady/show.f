\ Perspective crawl used as a mask for haiku color.
\ slug-frames writes /tmp/sw.png. slug-show opens a window.
\ The salon is haiku/salon. The canvas stays 256 by 256.

16 constant show-cols

28 constant show-rows

show-cols show-rows * constant show-cells

131072 constant show-cache

65536 constant show-src-limit

variable show-cov

show-cov cell volatile

variable show-color

show-color cell volatile

variable show-final

show-final cell volatile

variable show-curve

show-curve cell volatile

variable show-band

show-band cell volatile

variable show-desc

show-desc cell volatile

variable show-text

show-text cell volatile

fvariable show-scroll

fvariable show-yh

fvariable show-h0

fvariable show-kx

fvariable show-kv

fvariable show-ppe

fvariable show-time

variable show-hidx

variable show-last

variable show-stride

variable show-files

variable show-len

create show-src show-src-limit allot

create show-salon 256 allot

create show-dlist 32 allot

show-dlist 32 volatile

create show-flist 4096 cells allot

show-flist 4096 cells volatile

create show-crawl-elf show-cache allot

variable show-crawl-size

create show-comp-elf show-cache allot

variable show-comp-size

create show-haiku-elf show-cache allot

variable show-haiku-size

create show-source 16 allot

create show-dest 16 allot

create show-origin 8 allot

create show-texture 24 allot

show-texture 24 volatile

\ Copy one code object out of the shared ELF buffer.

: cache-elf ( src bytes dest sizevar -- )
    >r
    over show-cache > s" code object cache is too small" ?err
    swap dup r> !x move ;

\ True when the path ends in .forth.

: forth-file? ( z -- flag )
    z" .forth" IsFileExtension 1 and ;

\ Keep salon .forth paths. The list stays live until the driver finishes.

: scan-salon ( a u -- )
    dup 255 > s" salon path too long" ?err
    show-salon zplace
    0 show-files !
    show-dlist show-salon LoadDirectoryFiles drop
    show-dlist filePathList_count l@ 0 ?do
        i cells show-dlist filePathList_paths @ + @
        dup forth-file? show-files @ 4096 < and if
            show-flist show-files @ cells + !
            1 show-files +!
        else
            drop
        then
    loop ;

\ Read one haiku. The descriptor is closed before the source is compiled.

: read-haiku ( z -- a u )
    zcount r/o open-file throw >r
    r@ file-size throw 0<> s" haiku source too long" ?err
    dup show-src-limit > s" haiku source too long" ?err
    show-src swap r@ read-file throw show-len !
    r> close-file throw
    show-src show-len @ ;

\ Compile show-flist[show-hidx] and keep its ELF. A failure throws.

: compile-current ( -- )
    show-flist show-hidx @ cells + @ read-haiku
    slug-w native-width !
    slug-w native-height !
    true native-permissive !
    compile-native-haiku
    elf-defaults
    native-vgpr-count elf-vgprs !
    code@ 96 make-code-object
    show-haiku-elf show-haiku-size cache-elf
    native-output-stride show-stride !
    ." haiku " show-flist show-hidx @ cells + @ zcount type cr ;

\ Advance until one salon file compiles.

: load-haiku ( -- )
    show-files @ 0= s" salon has no haiku files" ?err
    show-files @ 0 ?do
        ['] compile-current catch ?dup if
            drop
            show-hidx @ 1+ show-files @ mod show-hidx !
        else
            unloop exit
        then
    loop
    true s" no salon file compiled" ?err ;

\ Place the crawl, including the Forth lines under the opening.

: lay-show ( -- )
    show-cols grid-cols !
    cell-host @ show-cells 4 * erase
    s" A LONG TIME" 2 2 lay-text
    s" AGO IN A" 2 4 lay-text
    s" GALAXY FAR" 2 6 lay-text
    s" FAR AWAY" 2 8 lay-text
    s" SHADY RENDERS" 1 11 lay-text
    s" VECTOR FONTS" 1 13 lay-text
    s" WITH SLUG ON" 1 15 lay-text
    s" AN RDNA 35 GPU" 0 17 lay-text
    s" PURE FORTH" 2 20 lay-text
    s" NO GLSL NO HIP" 0 22 lay-text ;

\ Cache the crawl and composite kernels. The next build reuses the ELF buffer.

: build-fixed ( -- )
    build-crawl-kernel show-crawl-elf show-crawl-size cache-elf
    build-composite-kernel show-comp-elf show-comp-size cache-elf ;

\ Perspective arguments for the crawl pass.

: show-args ( -- )
    gpu-arguments >r
    gmax @ r@ 40 + l!
    show-scroll f@ r@ 44 + sf!
    show-yh f@ r@ 48 + sf!
    show-h0 f@ r@ 52 + sf!
    show-kx f@ r@ 56 + sf!
    show-kv f@ r@ 60 + sf!
    show-ppe f@ r@ 64 + sf!
    show-cols s>f r@ 68 + sf!
    show-rows s>f r> 72 + sf! ;

\ Allocate the three pictures and the atlas buffers.

: alloc-show ( -- )
    slug-n 16 * gpu-buffer show-cov !
    slug-n 96 * gpu-buffer show-color !
    slug-n 16 * gpu-buffer show-final !
    65536 gpu-buffer show-curve !
    65536 gpu-buffer show-band !
    4096 gpu-buffer show-desc !
    show-cells 4 * gpu-buffer show-text !
    show-curve @ gpu-host drop curve-host !
    show-band @ gpu-host drop band-host !
    show-desc @ gpu-host drop desc-host !
    show-text @ gpu-host drop cell-host ! ;

\ Crawl coverage, haiku color, then the masked composite.

: one-frame ( -- )
    show-crawl-elf show-crawl-size @ gpu-kernel
    show-cov @ 0 gpu-bind
    show-curve @ 8 gpu-bind
    show-band @ 16 gpu-bind
    show-text @ 24 gpu-bind
    show-desc @ 32 gpu-bind
    show-args
    slug-n 1 gpu-dispatch
    show-haiku-elf show-haiku-size @ gpu-kernel
    show-color @ 0 gpu-bind
    show-time f@ gpu-arguments 8 + sf!
    slug-n 1 gpu-dispatch
    show-comp-elf show-comp-size @ gpu-kernel
    show-final @ 0 gpu-bind
    show-cov @ 8 gpu-bind
    show-color @ 16 gpu-bind
    show-stride @ gpu-arguments 24 + l!
    slug-n 1 gpu-dispatch ;

\ Point slug-image at the packed pixels.

: show-image ( -- )
    slug-image 24 erase
    slug-pixels slug-image !
    slug-w slug-image 8 + l!
    slug-w slug-image 12 + l!
    1 slug-image 16 + l!
    PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 slug-image 20 + l! ;

\ Draw the composite across the window.

: paint-show ( -- )
    show-source 16 erase
    slug-w s>f show-source 8 + sf!
    slug-w s>f show-source 12 + sf!
    show-dest 16 erase
    GetScreenWidth s>f show-dest 8 + sf!
    GetScreenHeight s>f show-dest 12 + sf!
    show-texture show-source show-dest show-origin 0e WHITE DrawTexturePro ;

\ Advance the crawl and wrap it back to the top.

: step-scroll ( -- )
    show-scroll f@ 0.12e f+
    fdup 25e f> if
        fdrop -4e
    then
    show-scroll f! ;

\ Load the font's atlas, the fixed kernels, and the first haiku.

: open-show ( -- )
    s"  ALONGTIMEGINYFRWSHDVCO35PUBK" set-atlas
    0e show-scroll f!
    0.85e show-yh f!
    1e show-h0 f!
    8e show-kx f!
    7e show-kv f!
    11e show-ppe f!
    0 show-hidx !
    0e show-time f!
    true native-permissive !
    slug-w native-width !
    slug-w native-height !
    show-origin 8 erase
    s" haiku/salon" scan-salon
    128 gpu-context-open
    alloc-show
    build-atlas
    curvepos @ 65536 > s" curve atlas exceeded its buffer" ?err
    bandpos @ 65536 > s" band atlas exceeded its buffer" ?err
    lay-show
    build-fixed
    load-haiku ;

\ Headless frames. n is the frame count and a u is the TrueType path.
\ The first drawn haiku is the first salon file that compiles.

: (slug-frames) ( n a u -- )
    2 pick 0> 0= s" frame count must be positive" ?err
    load-font
    open-show
    0 ?do
        step-scroll
        i s>f 0.05e f* show-time f!
        one-frame
    loop
    show-final @ gpu-host drop read-rgba
    s" /tmp/sw.png" export-rgba
    ." wrote /tmp/sw.png" cr
    show-dlist UnloadDirectoryFiles
    gpu-close ;

\ Write the last of n crawl frames to /tmp/sw.png.

: slug-frames ( n a u -- )
    ['] (slug-frames) slug-guard ;

\ Windowed crawl. The first drawn haiku is the second one that compiles,
\ because the loop treats the unset cycle as a change. Q closes the window.

: (slug-show) ( a u -- )
    {: | frames :}
    load-font
    open-show
    0 SetConfigFlags
    512 512 z" shady - haiku crawl (Q quits)" InitWindow
    one-frame
    show-final @ gpu-host drop read-rgba
    show-image
    show-texture slug-image LoadTextureFromImage drop
    60 SetTargetFPS
    -1 show-last !
    begin
        step-scroll
        GetTime show-time f!
        GetTime 8e f/ f>s
        dup show-last @ <> if
            show-last !
            show-hidx @ 1+ show-files @ mod show-hidx !
            load-haiku
        else
            drop
        then
        one-frame
        show-final @ gpu-host drop read-rgba
        show-texture slug-pixels UpdateTexture
        BeginDrawing
        BLACK ClearBackground
        paint-show
        EndDrawing
        frames 1+ to frames
        WindowShouldClose 1 and
        KEY_Q IsKeyPressed 1 and or
        frame-limit @ 0> if frames frame-limit @ >= or then
    until
    show-texture UnloadTexture
    CloseWindow
    show-dlist UnloadDirectoryFiles
    gpu-close ;

\ Open the crawl window. The path is the TrueType file.

: slug-show ( a u -- )
    ['] (slug-show) slug-guard ;

