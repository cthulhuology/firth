\ One frame of the perspective crawl. Coverage is grayscale.
\ The picture is /tmp/crawl.png. Index 0 of the atlas is a space.

16 constant crawl-cols

24 constant crawl-rows

crawl-cols crawl-rows * constant crawl-cells

variable crawl-out

crawl-out cell volatile

variable crawl-curve

crawl-curve cell volatile

variable crawl-band

crawl-band cell volatile

variable crawl-desc

crawl-desc cell volatile

variable crawl-text

crawl-text cell volatile

fvariable crawl-scroll

fvariable crawl-yh

fvariable crawl-h0

fvariable crawl-kx

fvariable crawl-kv

fvariable crawl-ppe

\ Place the opening crawl into the text plane.

: lay-crawl ( -- )
    crawl-cols grid-cols !
    cell-host @ crawl-cells 4 * erase
    s" A LONG TIME" 2 2 lay-text
    s" AGO IN A" 2 4 lay-text
    s" GALAXY FAR" 2 6 lay-text
    s" FAR AWAY" 2 8 lay-text
    s" SHADY RENDERS" 1 11 lay-text
    s" VECTOR FONTS" 1 13 lay-text
    s" ON RDNA 35 GPU" 0 15 lay-text ;

\ Scroll, perspective, and the text-plane size.

: crawl-args ( -- )
    gpu-arguments >r
    gmax @ r@ 40 + l!
    crawl-scroll f@ r@ 44 + sf!
    crawl-yh f@ r@ 48 + sf!
    crawl-h0 f@ r@ 52 + sf!
    crawl-kx f@ r@ 56 + sf!
    crawl-kv f@ r@ 60 + sf!
    crawl-ppe f@ r@ 64 + sf!
    crawl-cols s>f r@ 68 + sf!
    crawl-rows s>f r> 72 + sf! ;

\ Build the atlas at scroll 0 and write /tmp/crawl.png.

: (slug-crawl) ( a u -- )
    load-font
    s"  ALONGTIMEGINYFRWSHDVCO35PU" set-atlas
    0e crawl-scroll f!
    0.85e crawl-yh f!
    1e crawl-h0 f!
    8e crawl-kx f!
    8e crawl-kv f!
    10e crawl-ppe f!
    128 gpu-context-open
    slug-n 16 * gpu-buffer crawl-out !
    65536 gpu-buffer crawl-curve !
    65536 gpu-buffer crawl-band !
    4096 gpu-buffer crawl-desc !
    crawl-cells 4 * gpu-buffer crawl-text !
    crawl-curve @ gpu-host drop curve-host !
    crawl-band @ gpu-host drop band-host !
    crawl-desc @ gpu-host drop desc-host !
    crawl-text @ gpu-host drop cell-host !
    crawl-out @ 0 gpu-bind
    crawl-curve @ 8 gpu-bind
    crawl-band @ 16 gpu-bind
    crawl-text @ 24 gpu-bind
    crawl-desc @ 32 gpu-bind
    build-atlas
    curvepos @ 65536 > s" curve atlas exceeded its buffer" ?err
    bandpos @ 65536 > s" band atlas exceeded its buffer" ?err
    lay-crawl
    crawl-args
    build-crawl-kernel gpu-kernel
    slug-n 1 gpu-dispatch
    crawl-out @ gpu-host drop read-rgba
    s" /tmp/crawl.png" export-rgba
    ." atlas=" natlas @ . ." gmax=" gmax @ . cr
    ." wrote /tmp/crawl.png" cr
    gpu-close ;

\ Render one crawl frame. The path is the TrueType file.

: slug-crawl ( a u -- )
    ['] (slug-crawl) slug-guard ;

