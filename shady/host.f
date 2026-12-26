\ Shared host side of the Slug renderer. The canvas is 256 by 256.
\ Glyph atlases pack curves, band headers, and descriptors into caller buffers.

256 constant slug-w

slug-w slug-w * constant slug-n

fvariable fside

fvariable fregx0

fvariable fregy0b

fvariable fempp

fvariable fppe

variable curve-host

curve-host cell volatile

variable band-host

band-host cell volatile

variable desc-host

desc-host cell volatile

variable cell-host

cell-host cell volatile

variable curvepos

variable bandpos

variable gmax

variable cstart

variable bstart

variable listp

variable gdi

variable natlas

variable grid-cols

create achars 64 allot

16 constant band-pad

variable pix

variable wr-hi

variable wr-off

variable wr-cnt

create slug-pixels slug-n 4 * allot

create slug-image 24 allot

\ Place the glyph box in the 256-pixel canvas with a small margin.

: slug-map ( -- )
    spanx f@ spany f@ fmax 1.15e f* fside f!
    gxmin f@ gxmax f@ f+ 2e f/ fside f@ 2e f/ f- fregx0 f!
    gymin f@ gymax f@ f+ 2e f/ fside f@ 2e f/ f- fside f@ f+ fregy0b f!
    fside f@ slug-w s>f f/ fempp f!
    slug-w s>f fside f@ f/ fppe f! ;

\ Write the current curves as six f32 values each.

: fill-curves ( addr -- )
    ncurv @ 0 ?do
        curveloc i cells + @
        over i 24 * + >r
        dup 0 ctx@ r@ sf!
        dup 1 ctx@ r@ 4 + sf!
        dup 2 ctx@ r@ 8 + sf!
        dup 3 ctx@ r@ 12 + sf!
        dup 1+ 0 ctx@ r@ 16 + sf!
        1+ 1 ctx@ r@ 20 + sf!
        r> drop
    loop
    drop ;

\ Sample position matching the 256-wide kernels. y grows upward.

: sample-at ( i -- ) ( F: -- sx sy )
    dup 255 and s>f 0.5e f+ fempp f@ f* fregx0 f@ f+
    8 rshift s>f 0.5e f+ fempp f@ f* fregy0b f@ fswap f- ;

\ Largest absolute gap between a GPU coverage buffer and brute-coverage.

: gpu-diff ( addr -- ) ( F: -- diff )
    fppe f@ ppex f!
    fppe f@ ppey f!
    0e
    slug-n 0 ?do
        dup i 16 * + sf@
        i sample-at brute-coverage
        f- fabs fmax
    loop
    drop ;

\ Print one coverage sample as a character.

: shade-emit ( F: cov -- )
    fdup 0.75e f> if fdrop [char] @ emit exit then
    fdup 0.45e f> if fdrop [char] o emit exit then
    fdup 0.15e f> if fdrop [char] . emit exit then
    fdrop space ;

\ Coarse ASCII picture of an RGBA f32 coverage buffer.

: preview-coverage ( addr -- )
    pix !
    slug-w 0 ?do
        i 8 mod 0= if
            cr
            slug-w 0 ?do
                i 4 mod 0= if
                    pix @ j slug-w * i + 16 * + sf@ shade-emit
                then
            loop
        then
    loop
    cr ;

\ Print a difference and abort when it exceeds the limit.

: diff-limit ( F: diff limit -- )
    fover f.
    f> s" slug coverage diverged" ?err ;

\ Load one glyph and remember its curves. Band counts start at zero.

: build-one ( c -- )
    char->gid slug-build ;

\ Write one band header and its absolute curve offsets.

: wr-band ( hdr off cnt -- )
    wr-cnt !
    wr-off !
    wr-hi !
    band-host @ bstart @ + wr-hi @ 8 * + >r
    wr-cnt @ r@ l!
    listp @ r> 4 + l!
    wr-cnt @ 0 ?do
        band-list wr-off @ i + cells + @ 24 * cstart @ +
        band-host @ listp @ + l!
        4 listp +!
    loop ;

\ Append the current glyph to the shared atlas at descriptor index idx.

: append-glyph ( idx -- )
    gdi !
    curvepos @ ncurv @ 24 * + 65536 >
    s" curve atlas exceeded its buffer" ?err
    bandpos @ 128 + nlist @ band-pad + 4 * + 65536 >
    s" band atlas exceeded its buffer" ?err
    curvepos @ cstart !
    ncurv @ 0 ?do
        curveloc i cells + @ curve-host @ curvepos @ + >r
        dup 0 ctx@ r@ sf!
        dup 1 ctx@ r@ 4 + sf!
        dup 2 ctx@ r@ 8 + sf!
        dup 3 ctx@ r@ 12 + sf!
        dup 1+ 0 ctx@ r@ 16 + sf!
        1+ 1 ctx@ r@ 20 + sf!
        r> drop
        24 curvepos +!
    loop
    bandpos @ bstart !
    bstart @ 128 + listp !
    HBANDS 0 ?do
        i hband-off i cells + @ hband-count i cells + @ wr-band
    loop
    VBANDS 0 ?do
        HBANDS i + vband-off i cells + @ vband-count i cells + @ wr-band
    loop
    band-pad 0 ?do
        0 band-host @ listp @ + l!
        4 listp +!
    loop
    listp @ bandpos !
    HBANDS 0 ?do
        hband-count i cells + @ gmax @ max gmax !
    loop
    VBANDS 0 ?do
        vband-count i cells + @ gmax @ max gmax !
    loop
    desc-host @ gdi @ 32 * + >r
    bstart @ r@ l!
    bscaleX f@ r@ 4 + sf!
    bscaleY f@ r@ 8 + sf!
    boffX f@ r@ 12 + sf!
    boffY f@ r> 16 + sf! ;

\ Build a descriptor for every character in achars.

: build-atlas ( -- )
    0 curvepos !
    0 bandpos !
    0 gmax !
    natlas @ 0 ?do
        achars i + c@ build-one i append-glyph
    loop ;

\ Atlas index of a character. Unknown characters use index 0.

: find-atlas ( c -- idx )
    natlas @ 0 ?do
        achars i + c@ over = if drop i unloop exit then
    loop
    drop 0 ;

\ Place a string into the cell buffer. grid-cols is the row stride.

: lay-text ( a u col row -- )
    grid-cols @ * + {: a u start :}
    u 0 ?do
        a i + c@ find-atlas
        cell-host @ start i + 4 * + l!
    loop
    ;

\ Remember the atlas alphabet. Index 0 is the blank cell.

: set-atlas ( a u -- )
    dup 64 > s" atlas alphabet too long" ?err
    dup natlas !
    achars swap move ;

\ Pack an RGBA8 image and write it with raylib.

: export-rgba ( a u -- )
    slug-image 24 erase
    slug-pixels slug-image !
    slug-w slug-image 8 + l!
    slug-w slug-image 12 + l!
    1 slug-image 16 + l!
    PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 slug-image 20 + l!
    >path slug-image swap ExportImage 1 and 0=
    s" cannot export Slug image" ?err ;

\ Turn one f32 channel into a byte.

: f>byte ( faddr -- u )
    sf@ 255e f* fround f>s 0 max 255 min ;

\ Copy an RGBA f32 buffer into slug-pixels.

: read-rgba ( addr -- )
    slug-n 0 ?do
        dup i 16 * + slug-pixels i 4 * + >r
        dup f>byte r@ c!
        4 + dup f>byte r@ 1+ c!
        4 + dup f>byte r@ 2 + c!
        4 + f>byte r> 3 + c!
    loop
    drop ;

\ Report a thrown code. -2 prints the text stored by ?err.

: slug-caught ( code -- )
    cr
    dup -2 = if
        drop @errmsg type
    else
        ." error " .
    then
    cr
    1 sys_exit, ;

\ Run xt with the stack under it. A throw ends the process.

: slug-guard ( xt -- )
    catch ?dup if slug-caught then ;

