\ Host checks for the TrueType reader and the CPU coverage reference.
\ ttf-dump prints outlines. slug-check requires banded coverage to match
\ the brute-force reference.

variable check-cols

variable check-rows

\ Print one stored quadratic.

: .quad ( idx -- )
    6 * cells quads +
    ." {(" dup @ . ." ," dup cell+ @ . ." ) ("
    dup 2 cells + @ . ." ," dup 3 cells + @ . ." ) ("
    dup 4 cells + @ . ." ," 5 cells + @ . ." )}" ;

\ Print metrics and quads for one character.

: dump-char ( c -- )
    cr ." char '" dup emit ." ' (U+" dup . ." ) "
    char->gid
    dup ." gid=" .
    dup advance-width ." adv=" .
    load-glyph
    ." quads=" nquads @ .
    nquads @ 0 ?do
        cr ."     " i .quad
    loop ;

\ Print A, O, B, and space from the font on the stack.

: (ttf-dump) ( a u -- )
    load-font
    ." unitsPerEm=" units-per-em @ .
    ." numGlyphs=" num-glyphs @ .
    ." locaFormat=" loca-format @ .
    ." numHMetrics=" num-hmetrics @ . cr
    [char] A dump-char
    [char] O dump-char
    [char] B dump-char
    bl dump-char
    cr ;

\ Dump four sample glyphs. A failure exits the process.

: ttf-dump ( a u -- )
    ['] (ttf-dump) slug-guard ;

\ X of a sample column in em space.

: check-x ( col -- ) ( F: -- x )
    s>f 0.5e f+ check-cols @ s>f f/ spanx f@ f* gxmin f@ f+ ;

\ Y of a sample row in em space. Row 0 is the bottom.

: check-y ( row -- ) ( F: -- y )
    s>f 0.5e f+ check-rows @ s>f f/ spany f@ f* gymin f@ f+ ;

\ Largest gap between banded and brute coverage on a sample grid.

: coverage-gap ( cols rows -- ) ( F: -- diff )
    check-rows ! check-cols !
    check-cols @ s>f spanx f@ f/ ppex f!
    check-rows @ s>f spany f@ f/ ppey f!
    0e
    check-rows @ 0 ?do
        check-cols @ 0 ?do
            i check-x tsx f!
            check-rows @ 1- j - check-y tsy f!
            tsx f@ tsy f@ banded-coverage
            tsx f@ tsy f@ brute-coverage
            f- fabs fmax
        loop
    loop ;

\ Draw the banded coverage of the current glyph.

: render-checked ( -- )
    check-rows @ 0 ?do
        cr
        check-cols @ 0 ?do
            i check-x check-rows @ 1- j - check-y banded-coverage shade-emit
        loop
    loop
    cr ;

\ Build one character, draw it, and require the two coverages to agree.

: check-char ( c -- )
    cr ." === '" dup emit ." ' ===" cr
    char->gid slug-build
    ." curves=" ncurv @ . cr
    32 32 coverage-gap
    render-checked
    ." banded-vs-brute "
    1e-6 diff-limit
    cr ;

\ Check A, O, B, and g. The gap must stay under one millionth.

: (slug-check) ( a u -- )
    load-font
    [char] A check-char
    [char] O check-char
    [char] B check-char
    [char] g check-char ;

\ Run the CPU coverage check. A failure exits the process.

: slug-check ( a u -- )
    ['] (slug-check) slug-guard ;

