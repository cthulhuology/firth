\ TrueType reader. Simple glyphs become quadratic Beziers in font units.
\ Composite glyphs and hinting are skipped. A composite leaves no quads.
\ Multi-byte fields are big-endian. Table pointers address the loaded file.

variable font-data

font-data cell volatile

variable font-size

variable units-per-em

variable num-glyphs

\ 0 means short loca entries. 1 means long entries.

variable loca-format

variable num-hmetrics

variable loca-off

variable glyf-off

variable hmtx-off

\ Format-4 cmap subtable, or 0 when the font has none.

variable cmap4

\ Read a big-endian unsigned 16-bit field.

: be16 ( a -- u )
    dup c@ 8 lshift swap 1+ c@ or ;

\ Read a big-endian unsigned 32-bit field.

: be32 ( a -- u )
    dup be16 16 lshift swap 2 + be16 or ;

\ Read a big-endian signed 16-bit field.

: s16@ ( a -- n )
    be16 dup 32767 > if 65536 - then ;

2048 constant maxpts

4100 constant maxres

8192 constant maxquads

64 constant maxcontours

create fx maxpts cells allot

create fy maxpts cells allot

create ff maxpts cells allot

create ends maxcontours cells allot

create rx maxres cells allot

create ry maxres cells allot

create ron maxres cells allot

create quads maxquads 6 * cells allot

variable nquads

variable gp

variable ncv

variable npv

variable pix

variable cf

variable nr

variable rs

variable cs

variable ce

variable jj

variable ix

variable iy

variable kk

variable cx

variable cy

variable want-tag

variable segc

variable subb

variable cc

variable seg

variable startbase

variable deltabase

variable robase

\ Read one byte and advance the glyph cursor.

: g8 ( -- u )
    gp @ c@ 1 gp +! ;

\ Read an unsigned 16-bit glyph field.

: g16 ( -- u )
    gp @ be16 2 gp +! ;

\ Read a signed 16-bit glyph field.

: g16s ( -- n )
    gp @ s16@ 2 gp +! ;

\ Pack four characters as a big-endian table tag.

: str>tag ( a u -- n )
    drop
    dup c@ 8 lshift over 1+ c@ or 8 lshift
    over 2 + c@ or 8 lshift
    swap 3 + c@ or ;

\ Find a table by tag. Success leaves offset, length, and true.

: find-table ( tag -- off len true | false )
    want-tag !
    font-data @ 4 + be16 0 ?do
        font-data @ 12 + i 16 * +
        dup be32 want-tag @ = if
            dup 8 + be32 swap 12 + be32 -1
            unloop exit
        then
        drop
    loop
    0 ;

\ Absolute address of a required table.

: table-abs ( a u -- abs )
    str>tag find-table 0= s" missing TTF table" ?err
    drop font-data @ + ;

\ Remember the first format-4 cmap subtable.

: parse-cmap ( base -- )
    0 cmap4 !
    dup 2 + be16 0 ?do
        dup 4 + i 8 * + 4 + be32
        over +
        dup be16 4 = if
            cmap4 ! unloop drop exit
        then
        drop
    loop
    drop ;

\ Map a Unicode code point through cmap format 4. Missing maps return 0.

: char->gid ( c -- gid )
    cmap4 @ dup 0= if 2drop 0 exit then
    subb !
    cc !
    subb @ 6 + be16 2/ segc !
    subb @ 14 + segc @ 2* + 2 + startbase !
    startbase @ segc @ 2* + deltabase !
    deltabase @ segc @ 2* + robase !
    -1 seg !
    segc @ 0 ?do
        subb @ 14 + i 2* + be16 cc @ < 0= if
            i seg ! leave
        then
    loop
    seg @ 0< if 0 exit then
    startbase @ seg @ 2* + be16
    dup cc @ > if drop 0 exit then
    drop
    robase @ seg @ 2* + be16
    dup 0= if
        drop cc @ deltabase @ seg @ 2* + s16@ + 65535 and
    else
        robase @ seg @ 2* + +
        cc @ startbase @ seg @ 2* + be16 - 2* +
        be16
        dup if deltabase @ seg @ 2* + s16@ + 65535 and then
    then ;

\ Advance width for a glyph. Glyphs past the long metrics repeat the last one.

: advance-width ( gid -- aw )
    num-hmetrics @ 1- min 4 * hmtx-off @ + be16 ;

\ Byte offset of glyph i within glyf.

: loca@ ( i -- off )
    loca-format @ 0= if
        2* loca-off @ + be16 2*
    else
        4 * loca-off @ + be32
    then ;

\ Address of the next quad record.

: qaddr ( -- a )
    nquads @ 6 * cells quads + ;

\ Store one quadratic as x1 y1 x2 y2 x3 y3.

: quad! ( x1 y1 x2 y2 x3 y3 -- )
    nquads @ maxquads >= s" too many quads" ?err
    qaddr >r
    r@ 5 cells + !
    r@ 4 cells + !
    r@ 3 cells + !
    r@ 2 cells + !
    r@ cell+ !
    r@ !
    r> drop
    1 nquads +! ;

\ Append one resolved point. The flag is 1 when the point is on the curve.

: rpush ( x y on -- )
    nr @ maxres >= s" too many resolved points" ?err
    ron nr @ cells + !
    ry nr @ cells + !
    rx nr @ cells + !
    1 nr +! ;

\ Turn one contour into quadratics. Two off-curve points imply a midpoint.
\ A straight edge is stored as a quadratic whose control point repeats the end.

: build-contour ( cstart cend -- )
    ce ! cs !
    0 nr !
    ce @ 1+ cs @ ?do
        fx i cells + @ fy i cells + @ ff i cells + @ 1 and rpush
        i ce @ = if cs @ else i 1+ then jj !
        ff i cells + @ 1 and 0=
        ff jj @ cells + @ 1 and 0= and if
            fx i cells + @ fx jj @ cells + @ + 2/
            fy i cells + @ fy jj @ cells + @ + 2/
            1 rpush
        then
    loop
    nr @ 0= if exit then
    -1 rs !
    nr @ 0 ?do
        ron i cells + @ if i rs ! leave then
    loop
    rs @ 0< if exit then
    rx rs @ cells + @ cx !
    ry rs @ cells + @ cy !
    1 kk !
    begin
        kk @ nr @ <=
    while
        rs @ kk @ + nr @ mod ix !
        ron ix @ cells + @ if
            cx @ cy @ rx ix @ cells + @ ry ix @ cells + @ 2dup quad!
            rx ix @ cells + @ cx !
            ry ix @ cells + @ cy !
            1 kk +!
        else
            rs @ kk @ 1+ + nr @ mod iy !
            cx @ cy @
            rx ix @ cells + @ ry ix @ cells + @
            rx iy @ cells + @ ry iy @ cells + @
            quad!
            rx iy @ cells + @ cx !
            ry iy @ cells + @ cy !
            2 kk +!
        then
    repeat ;

\ Decode one simple glyph into quads. An empty or composite glyph stores none.

: load-glyph ( gid -- )
    0 nquads !
    dup loca@ swap 1+ loca@ 2dup = if 2drop exit then
    drop glyf-off @ + gp !
    g16s dup 0< if drop exit then
    dup maxcontours > s" glyph has too many contours" ?err
    ncv !
    gp @ 8 + gp !
    ncv @ 0 ?do
        g16 ends i cells + !
    loop
    ncv @ 0= if exit then
    ends ncv @ 1- cells + @ 1+
    dup maxpts > s" glyph has too many points" ?err
    npv !
    g16 gp +!
    0 pix !
    begin
        pix @ npv @ <
    while
        g8 dup ff pix @ cells + ! 1 pix +!
        dup 8 and if
            g8 0 ?do
                pix @ npv @ < if
                    dup ff pix @ cells + ! 1 pix +!
                then
            loop
        then
        drop
    repeat
    0 pix ! 0
    begin
        pix @ npv @ <
    while
        ff pix @ cells + @ cf !
        cf @ 2 and if
            g8 cf @ $10 and 0= if negate then
        else
            cf @ $10 and if 0 else g16s then
        then
        + dup fx pix @ cells + ! 1 pix +!
    repeat
    drop
    0 pix ! 0
    begin
        pix @ npv @ <
    while
        ff pix @ cells + @ cf !
        cf @ 4 and if
            g8 cf @ $20 and 0= if negate then
        else
            cf @ $20 and if 0 else g16s then
        then
        + dup fy pix @ cells + ! 1 pix +!
    repeat
    drop
    ncv @ 0 ?do
        i 0= if 0 else ends i 1- cells + @ 1+ then
        ends i cells + @
        build-contour
    loop ;

\ Release a previously loaded file image.

: drop-font ( -- )
    font-data @ dup 0= if drop exit then
    free drop
    0 font-data ! ;

\ Read a font file and cache head, maxp, hhea, loca, glyf, hmtx, and cmap.

: load-font ( a u -- )
    drop-font
    r/o open-file throw >r
    r@ file-size throw drop dup font-size !
    allocate throw dup font-data !
    font-size @ r@ read-file throw drop
    r> close-file throw
    s" head" table-abs dup 18 + be16 units-per-em ! 50 + s16@ loca-format !
    s" maxp" table-abs 4 + be16 num-glyphs !
    s" hhea" table-abs 34 + be16 num-hmetrics !
    s" loca" table-abs loca-off !
    s" glyf" table-abs glyf-off !
    s" hmtx" table-abs hmtx-off !
    s" cmap" table-abs parse-cmap ;

