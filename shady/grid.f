\ Character grid. One dispatch paints an 8 by 8 cell atlas.
\ The picture is /tmp/grid.png. Index 0 of the atlas is a space.

8 constant grid-n

32 constant grid-cell-size

grid-n grid-n * constant grid-cells

variable grid-out

grid-out cell volatile

variable grid-curve

grid-curve cell volatile

variable grid-band

grid-band cell volatile

variable grid-desc

grid-desc cell volatile

variable grid-cell

grid-cell cell volatile

variable grid-color

grid-color cell volatile

variable color-host

color-host cell volatile

fvariable row-r

fvariable row-g

fvariable row-b

\ Store r g b into one cell. b is the top float.

: cell-color ( i -- ) ( F: r g b -- )
    color-host @ swap 16 * + >r
    r@ 8 + sf!
    r@ 4 + sf!
    r> sf! ;

\ Paint one grid row with the current color.

: row-color ( row -- ) ( F: r g b -- )
    row-b f!
    row-g f!
    row-r f!
    grid-n * {: start :}
    grid-n 0 ?do
        row-r f@ row-g f@ row-b f@
        start i + cell-color
    loop
    ;

\ White cells, then cyan, yellow, and green on the text rows.

: fill-colors ( -- )
    grid-cells 0 ?do
        1e 1e 1e i cell-color
    loop
    0.4e 0.9e 1e 1 row-color
    1e 0.9e 0.35e 3 row-color
    0.5e 1e 0.6e 5 row-color ;

\ Place FORTH, GPU, and RDNA into the cell buffer.

: lay-grid ( -- )
    grid-n grid-cols !
    cell-host @ grid-cells 4 * erase
    s" FORTH" 1 1 lay-text
    s" GPU" 1 3 lay-text
    s" RDNA" 1 5 lay-text ;

\ Cell size and the largest band count.

: grid-args ( -- )
    gpu-arguments >r
    grid-cell-size s>f r@ 40 + sf!
    gmax @ r> 44 + l! ;

\ Build the atlas, dispatch the grid kernel, and write /tmp/grid.png.

: (slug-grid) ( a u -- )
    load-font
    s"  FORTHGPUDNA" set-atlas
    128 gpu-context-open
    slug-n 16 * gpu-buffer grid-out !
    65536 gpu-buffer grid-curve !
    65536 gpu-buffer grid-band !
    2048 gpu-buffer grid-desc !
    1024 gpu-buffer grid-cell !
    grid-cells 16 * gpu-buffer grid-color !
    grid-curve @ gpu-host drop curve-host !
    grid-band @ gpu-host drop band-host !
    grid-desc @ gpu-host drop desc-host !
    grid-cell @ gpu-host drop cell-host !
    grid-color @ gpu-host drop color-host !
    grid-out @ 0 gpu-bind
    grid-curve @ 8 gpu-bind
    grid-band @ 16 gpu-bind
    grid-cell @ 24 gpu-bind
    grid-desc @ 32 gpu-bind
    grid-color @ 48 gpu-bind
    build-atlas
    curvepos @ 65536 > s" curve atlas exceeded its buffer" ?err
    bandpos @ 65536 > s" band atlas exceeded its buffer" ?err
    lay-grid
    fill-colors
    grid-args
    build-grid-kernel gpu-kernel
    slug-n 1 gpu-dispatch
    grid-out @ gpu-host drop read-rgba
    s" /tmp/grid.png" export-rgba
    ." atlas=" natlas @ . ." gmax=" gmax @ . cr
    ." wrote /tmp/grid.png" cr
    gpu-close ;

\ Render the FORTH / GPU / RDNA grid. The path is the TrueType file.

: slug-grid ( a u -- )
    ['] (slug-grid) slug-guard ;

