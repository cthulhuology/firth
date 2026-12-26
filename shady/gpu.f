\ Headless GPU checks. slug-gpu dispatches the full curve loop.
\ slug-band dispatches the banded kernel. Both compare against brute-coverage.

variable gpu-out

gpu-out cell volatile

variable gpu-curve

gpu-curve cell volatile

variable gpu-band

gpu-band cell volatile

variable listpos

\ Largest curve count in any one band.

: maxcount ( -- n )
    0
    HBANDS 0 ?do
        hband-count i cells + @ max
    loop
    VBANDS 0 ?do
        vband-count i cells + @ max
    loop ;

\ Bytes in the single-glyph band buffer, including its list.

: band-bytes ( -- n )
    128 nlist @ maxcount + 4 * + ;

\ Store one header. cnt is the curve count and off is the list index.

: store-band ( base hdr off cnt -- )
    wr-cnt !
    wr-off !
    wr-hi !
    dup wr-hi @ 8 * +
    wr-cnt @ over l!
    listpos @ swap 4 + l!
    wr-cnt @ 0 ?do
        band-list wr-off @ i + cells + @ 24 *
        over listpos @ + l!
        4 listpos +!
    loop
    drop ;

\ Serialize horizontal bands, then vertical bands.

: fill-bands ( base -- )
    dup band-bytes erase
    128 listpos !
    HBANDS 0 ?do
        dup i hband-off i cells + @ hband-count i cells + @ store-band
    loop
    VBANDS 0 ?do
        dup HBANDS i + vband-off i cells + @ vband-count i cells + @ store-band
    loop
    drop ;

\ Bind the output and the curves, then dispatch the unbanded kernel.

: dispatch-curves ( c -- )
    build-one slug-map
    128 gpu-context-open
    slug-n 16 * gpu-buffer gpu-out !
    ncurv @ 24 * 24 max gpu-buffer gpu-curve !
    gpu-out @ 0 gpu-bind
    gpu-curve @ 8 gpu-bind
    gpu-curve @ gpu-host drop fill-curves
    gpu-arguments >r
    ncurv @ r@ 16 + l!
    fregx0 f@ r@ 24 + sf!
    fregy0b f@ r@ 28 + sf!
    fempp f@ r@ 32 + sf!
    fppe f@ r> 36 + sf!
    build-kernel gpu-kernel
    slug-n 1 gpu-dispatch ;

\ Compare one glyph and close the GPU.

: gpu-one ( c -- )
    ." '" dup emit ." ' curves="
    dispatch-curves
    ncurv @ . 
    gpu-out @ gpu-host drop gpu-diff
    ." max |gpu-cpu| = "
    1e-2 diff-limit
    gpu-close cr ;

\ Compare the unbanded kernel with the CPU reference.

: (slug-gpu) ( a u -- )
    load-font
    [char] A gpu-one
    [char] O gpu-one
    [char] B gpu-one
    [char] g gpu-one ;

\ Compare the unbanded kernel with the CPU reference.

: slug-gpu ( a u -- )
    ['] (slug-gpu) slug-guard ;

\ Bind curves and bands, then dispatch the banded kernel.

: dispatch-bands ( c -- )
    build-one slug-map
    128 gpu-context-open
    slug-n 16 * gpu-buffer gpu-out !
    ncurv @ 24 * 24 max gpu-buffer gpu-curve !
    band-bytes gpu-buffer gpu-band !
    gpu-out @ 0 gpu-bind
    gpu-curve @ 8 gpu-bind
    gpu-band @ 16 gpu-bind
    gpu-curve @ gpu-host drop fill-curves
    gpu-band @ gpu-host drop fill-bands
    gpu-arguments >r
    fregx0 f@ r@ 24 + sf!
    fregy0b f@ r@ 28 + sf!
    fempp f@ r@ 32 + sf!
    fppe f@ r@ 36 + sf!
    bscaleX f@ r@ 40 + sf!
    bscaleY f@ r@ 44 + sf!
    boffX f@ r@ 48 + sf!
    boffY f@ r@ 52 + sf!
    maxcount r> 56 + l!
    build-banded-kernel gpu-kernel
    slug-n 1 gpu-dispatch ;

\ Compare one banded glyph and close the GPU.

: band-one ( c -- )
    ." '" dup emit ." ' curves="
    dispatch-bands
    ncurv @ . ." maxband=" maxcount .
    gpu-out @ gpu-host drop gpu-diff
    ." max |gpu-cpu| = "
    1e-2 diff-limit
    gpu-close cr ;

\ Dispatch the banded kernel for A, O, B, and g.

: (slug-band) ( a u -- )
    load-font
    [char] A band-one
    [char] O band-one
    [char] B band-one
    [char] g band-one ;

\ Compare the banded kernel with the CPU reference.

: slug-band ( a u -- )
    ['] (slug-band) slug-guard ;

