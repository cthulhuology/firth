\ Slug preprocessor and CPU coverage. Load ttf.f first.
\ Curves are quadratic Beziers in em units. Eight horizontal bands partition
\ y and eight vertical bands partition x. brute-coverage walks every curve.
\ banded-coverage walks the packed bands. The two agree when the packing is
\ right. The math follows Eric Lengyel's Slug coverage (public domain).

8 constant HBANDS

8 constant VBANDS

4096 constant maxtex

2048 constant maxcurv

8192 constant maxlist

\ Texel (onX onY ctrlX ctrlY). Curve k uses texels loc and loc+1.

create ctex maxtex 4 * floats allot

variable ntex

create curveloc maxcurv cells allot

create cxmin maxcurv floats allot

create cxmax maxcurv floats allot

create cymin maxcurv floats allot

create cymax maxcurv floats allot

variable ncurv

create hband-off HBANDS cells allot

create hband-count HBANDS cells allot

create vband-off VBANDS cells allot

create vband-count VBANDS cells allot

create band-list maxlist cells allot

variable nlist

fvariable gxmin

fvariable gxmax

fvariable gymin

fvariable gymax

fvariable spanx

fvariable spany

fvariable bscaleX

fvariable bscaleY

fvariable boffX

fvariable boffY

fvariable dyH

fvariable dyV

fvariable epsf

fvariable sx

fvariable sy

fvariable ppex

fvariable ppey

fvariable p1x

fvariable p1y

fvariable p2x

fvariable p2y

fvariable p3x

fvariable p3y

fvariable xcov

fvariable xwgt

fvariable ycov

fvariable ywgt

fvariable ax

fvariable ay

fvariable bx

fvariable by

fvariable dh

fvariable t1

fvariable t2

fvariable rxA

fvariable rxB

fvariable ryA

fvariable ryB

fvariable epsL

fvariable by0

fvariable by1

fvariable bx0

fvariable bx1

fvariable tsx

fvariable tsy

variable qp

variable oi

variable bidx

variable boff

variable bcnt

variable ext-base

variable ext-k

variable sort-key

variable sort-off

variable sort-end

\ Clamp a coverage sample to 0..1.

: fsaturate ( F: r -- r' )
    0e fmax 1e fmin ;

\ Add the top float into the cell at a.

: f+! ( a -- ) ( F: r -- )
    dup f@ f+ f! ;

\ Keep the greater of the stored value and the top float.

: fmax! ( a -- ) ( F: r -- )
    dup f@ fmax f! ;

\ Store one component of curve texel idx.

: ctx! ( idx comp -- ) ( F: v -- )
    swap 4 * + floats ctex + f! ;

\ Fetch one component of curve texel idx.

: ctx@ ( idx comp -- ) ( F: -- v )
    swap 4 * + floats ctex + f@ ;

\ Sign bit of a float as 0 or 1.

: fsign ( F: r -- ) ( -- 0|1 )
    f0< 1 and ;

\ Root-eligibility bits. Bit 0 is the first root. Bit 8 is the second.
\ The three signs index the constant 0x2E74.

: rootcode3 ( F: a b c -- ) ( -- code )
    fsign 4 * fsign 2 * fsign + +
    $2E74 swap rshift $0101 and ;

\ Horizontal-ray parameters t where the quadratic crosses y = 0.
\ The two results are the corresponding x positions.

: solve-horiz ( -- ) ( F: -- rx1 rx2 )
    p1x f@ p2x f@ 2e f* f- p3x f@ f+ ax f!
    p1y f@ p2y f@ 2e f* f- p3y f@ f+ ay f!
    p1x f@ p2x f@ f- bx f!
    p1y f@ p2y f@ f- by f!
    by f@ fdup f* ay f@ p1y f@ f* f- 0e fmax fsqrt dh f!
    by f@ dh f@ f- ay f@ f/ t1 f!
    by f@ dh f@ f+ ay f@ f/ t2 f!
    ay f@ fabs epsL f@ f< if
        p1y f@ 0.5e by f@ f/ f* fdup t1 f! t2 f!
    then
    ax f@ t1 f@ f* bx f@ 2e f* f- t1 f@ f* p1x f@ f+
    ax f@ t2 f@ f* bx f@ 2e f* f- t2 f@ f* p1x f@ f+ ;

\ Vertical-ray parameters t where the quadratic crosses x = 0.

: solve-vert ( -- ) ( F: -- ry1 ry2 )
    p1x f@ p2x f@ 2e f* f- p3x f@ f+ ax f!
    p1y f@ p2y f@ 2e f* f- p3y f@ f+ ay f!
    p1x f@ p2x f@ f- bx f!
    p1y f@ p2y f@ f- by f!
    bx f@ fdup f* ax f@ p1x f@ f* f- 0e fmax fsqrt dh f!
    bx f@ dh f@ f- ax f@ f/ t1 f!
    bx f@ dh f@ f+ ax f@ f/ t2 f!
    ax f@ fabs epsL f@ f< if
        p1x f@ 0.5e bx f@ f/ f* fdup t1 f! t2 f!
    then
    ay f@ t1 f@ f* by f@ 2e f* f- t1 f@ f* p1y f@ f+
    ay f@ t2 f@ f* by f@ 2e f* f- t2 f@ f* p1y f@ f+ ;

\ Load the quadratic at texel loc, relative to the current sample.

: load-curve ( loc -- )
    dup 0 ctx@ sx f@ f- p1x f!
    dup 1 ctx@ sy f@ f- p1y f!
    dup 2 ctx@ sx f@ f- p2x f!
    dup 3 ctx@ sy f@ f- p2y f!
    dup 1+ 0 ctx@ sx f@ f- p3x f!
    1+ 1 ctx@ sy f@ f- p3y f! ;

\ Accumulate one horizontal-ray intersection into xcov and xwgt.

: acc-horiz ( -- )
    p1y f@ p2y f@ p3y f@ rootcode3
    dup 0= if drop exit then
    solve-horiz ppex f@ f* rxB f! ppex f@ f* rxA f!
    dup 1 and if
        rxA f@ 0.5e f+ fsaturate xcov f+!
        1e rxA f@ fabs 2e f* f- fsaturate xwgt fmax!
    then
    1 > if
        rxB f@ 0.5e f+ fsaturate fnegate xcov f+!
        1e rxB f@ fabs 2e f* f- fsaturate xwgt fmax!
    then ;

\ Accumulate one vertical-ray intersection into ycov and ywgt.

: acc-vert ( -- )
    p1x f@ p2x f@ p3x f@ rootcode3
    dup 0= if drop exit then
    solve-vert ppey f@ f* ryB f! ppey f@ f* ryA f!
    dup 1 and if
        ryA f@ 0.5e f+ fsaturate fnegate ycov f+!
        1e ryA f@ fabs 2e f* f- fsaturate ywgt fmax!
    then
    1 > if
        ryB f@ 0.5e f+ fsaturate ycov f+!
        1e ryB f@ fabs 2e f* f- fsaturate ywgt fmax!
    then ;

\ Nonzero-fill coverage from the four accumulators.

: calc-coverage ( -- ) ( F: -- cov )
    xcov f@ xwgt f@ f* ycov f@ ywgt f@ f* f+ fabs
    xwgt f@ ywgt f@ f+ epsL f@ fmax f/
    xcov f@ fabs ycov f@ fabs fmin
    fmax fsaturate ;

\ Clear the four coverage accumulators.

: zero-acc ( -- )
    0e xcov f! 0e xwgt f! 0e ycov f! 0e ywgt f! ;

\ Coverage at a sample, considering every curve.

: brute-coverage ( F: sx sy -- F: cov )
    sy f! sx f!
    zero-acc
    ncurv @ 0 ?do
        curveloc i cells + @ load-curve acc-horiz acc-vert
    loop
    calc-coverage ;

\ Coverage from the winding magnitudes only, without the optical weights.

: brute-min ( F: sx sy -- F: cov )
    sy f! sx f!
    zero-acc
    ncurv @ 0 ?do
        curveloc i cells + @ load-curve acc-horiz acc-vert
    loop
    xcov f@ fabs ycov f@ fabs fmin fsaturate ;

\ Convert a font-unit coordinate to em space.

: fu>em ( n -- ) ( F: -- v )
    s>f units-per-em @ s>f f/ ;

\ Record one curve's bounds and widen the glyph box.

: curve-extents ( base k -- )
    ext-k !
    ext-base !
    ext-base @ 0 ctx@ ext-base @ 2 ctx@ fmin ext-base @ 1+ 0 ctx@ fmin
    fdup cxmin ext-k @ floats + f! gxmin f@ fmin gxmin f!
    ext-base @ 0 ctx@ ext-base @ 2 ctx@ fmax ext-base @ 1+ 0 ctx@ fmax
    fdup cxmax ext-k @ floats + f! gxmax f@ fmax gxmax f!
    ext-base @ 1 ctx@ ext-base @ 3 ctx@ fmin ext-base @ 1+ 1 ctx@ fmin
    fdup cymin ext-k @ floats + f! gymin f@ fmin gymin f!
    ext-base @ 1 ctx@ ext-base @ 3 ctx@ fmax ext-base @ 1+ 1 ctx@ fmax
    fdup cymax ext-k @ floats + f! gymax f@ fmax gymax f! ;

\ Pack the current glyph's quads into the curve buffer, in em units.

: build-curves ( -- )
    nquads @ maxcurv > s" glyph has too many curves" ?err
    0 ntex ! 0 ncurv !
    nquads @ 0= if
        0e gxmin f! 0e gxmax f! 0e gymin f! 0e gymax f!
        exit
    then
    1e30 gxmin f! -1e30 gxmax f! 1e30 gymin f! -1e30 gymax f!
    nquads @ 0 ?do
        i 6 * cells quads + qp !
        qp @ @ fu>em ntex @ 0 ctx!
        qp @ cell+ @ fu>em ntex @ 1 ctx!
        qp @ 2 cells + @ fu>em ntex @ 2 ctx!
        qp @ 3 cells + @ fu>em ntex @ 3 ctx!
        qp @ 4 cells + @ fu>em ntex @ 1+ 0 ctx!
        qp @ 5 cells + @ fu>em ntex @ 1+ 1 ctx!
        ntex @ curveloc ncurv @ cells + !
        ntex @ ncurv @ curve-extents
        ntex @ 2 + ntex !
        1 ncurv +!
    loop ;

\ Band transform from the glyph box. A zero span becomes one em.

: setup-bands ( -- )
    1e 65536e f/ epsL f!
    1e 1024e f/ epsf f!
    gxmax f@ gxmin f@ f- spanx f!
    gymax f@ gymin f@ f- spany f!
    spanx f@ f0= if 1e spanx f! then
    spany f@ f0= if 1e spany f! then
    VBANDS s>f spanx f@ f/ bscaleX f!
    gxmin f@ fnegate bscaleX f@ f* boffX f!
    HBANDS s>f spany f@ f/ bscaleY f!
    gymin f@ fnegate bscaleY f@ f* boffY f!
    spanx f@ VBANDS s>f f/ dyV f!
    spany f@ HBANDS s>f f/ dyH f! ;

\ Selection-sort band-list[off,end) by descending keybase[entry].

: sort-seg ( keybase off end -- )
    sort-end !
    sort-off !
    sort-key !
    sort-end @ sort-off @ - 2 < if exit then
    sort-end @ 1- sort-off @ ?do
        i oi !
        sort-key @ band-list oi @ cells + @ floats + f@
        sort-end @ oi @ 1+ ?do
            sort-key @ band-list i cells + @ floats + f@
            fover fover f< if
                fswap fdrop i oi !
            else
                fdrop
            then
        loop
        fdrop
        band-list i cells + band-list oi @ cells +
        over @ over @ swap rot ! swap !
    loop ;

\ Append a curve index to the band list.

: band-append ( k -- )
    nlist @ maxlist >= s" too many band entries" ?err
    band-list nlist @ cells + !
    1 nlist +! ;

\ Y range of horizontal band j, expanded by the overlap epsilon.

: hband-range ( j -- )
    s>f dyH f@ f* gymin f@ f+
    fdup epsf f@ f- by0 f! dyH f@ f+ epsf f@ f+ by1 f! ;

\ True when curve k crosses horizontal band j's y range and is not flat.

: in-hband? ( k -- flag )
    >r
    cymin r@ floats + f@ cymax r@ floats + f@ f= if
        r> drop 0 exit
    then
    cymax r@ floats + f@ by0 f@ f< 0=
    cymin r@ floats + f@ by1 f@ f> 0= and
    r> drop ;

\ X range of vertical band j, expanded by the overlap epsilon.

: vband-range ( j -- )
    s>f dyV f@ f* gxmin f@ f+
    fdup epsf f@ f- bx0 f! dyV f@ f+ epsf f@ f+ bx1 f! ;

\ True when curve k crosses vertical band j's x range and is not flat.

: in-vband? ( k -- flag )
    >r
    cxmin r@ floats + f@ cxmax r@ floats + f@ f= if
        r> drop 0 exit
    then
    cxmax r@ floats + f@ bx0 f@ f< 0=
    cxmin r@ floats + f@ bx1 f@ f> 0= and
    r> drop ;

\ Fill the horizontal bands and sort each one by descending max x.

: build-hbands ( -- )
    0 nlist !
    HBANDS 0 ?do
        nlist @ hband-off i cells + !
        i hband-range
        ncurv @ 0 ?do
            i in-hband? if i band-append then
        loop
        nlist @ hband-off i cells + @ - hband-count i cells + !
        cxmax hband-off i cells + @ nlist @ sort-seg
    loop ;

\ Fill the vertical bands and sort each one by descending max y.

: build-vbands ( -- )
    VBANDS 0 ?do
        nlist @ vband-off i cells + !
        i vband-range
        ncurv @ 0 ?do
            i in-vband? if i band-append then
        loop
        nlist @ vband-off i cells + @ - vband-count i cells + !
        cymax vband-off i cells + @ nlist @ sort-seg
    loop ;

\ Zero every band count. An empty glyph keeps these zeros.

: clear-bands ( -- )
    HBANDS 0 ?do
        0 hband-count i cells + !
    loop
    VBANDS 0 ?do
        0 vband-count i cells + !
    loop
    0 nlist ! ;

\ Build curve and band buffers for one glyph id.

: slug-build ( gid -- )
    load-glyph
    build-curves
    setup-bands
    clear-bands
    ncurv @ 0= if exit then
    build-hbands
    build-vbands ;

\ Coverage at a sample, using only the curves in its two bands.

: banded-coverage ( F: sx sy -- F: cov )
    sy f! sx f!
    zero-acc
    sy f@ bscaleY f@ f* boffY f@ f+ floor f>s 0 max HBANDS 1- min bidx !
    hband-off bidx @ cells + @ boff !
    hband-count bidx @ cells + @ bcnt !
    bcnt @ 0 ?do
        band-list boff @ i + cells + @ curveloc swap cells + @ load-curve acc-horiz
    loop
    sx f@ bscaleX f@ f* boffX f@ f+ floor f>s 0 max VBANDS 1- min bidx !
    vband-off bidx @ cells + @ boff !
    vband-count bidx @ cells + @ bcnt !
    bcnt @ 0 ?do
        band-list boff @ i + cells + @ curveloc swap cells + @ load-curve acc-vert
    loop
    calc-coverage ;

