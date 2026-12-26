\ Native renderer regressions. Run in firth-shady; no GPU or fonts required.
\ The SwiftForth image oracle builds the complete image before running this.

\ Retain private host buffers for atlas, cell, color, and argument checks.
create test-cells 256 allot

\ Keep all 64 RGBA cell records available to the row-color test.
create test-colors 1024 allot

\ Serialize one four-curve glyph without opening HSA.
create test-curves 65536 allot

\ Serialize the glyph's bands and their lists.
create test-bands 65536 allot

\ Hold two atlas descriptors, including an empty glyph.
create test-desc 64 allot

\ Hold grid arguments without opening HSA.
create test-args 128 allot

\ Require a throw with the text set by ?err.
: test-error ( xt -- )
    catch -2 = require ;

\ Deliberately fail the numerical comparison.
: bad-gap ( -- )
    1e 0e diff-limit ;

\ Exhaust a nonempty playlist whose only path cannot be opened.
: bad-salon ( -- )
    z" /firth-no-such-salon-haiku.forth" show-flist !
    1 show-files ! 0 show-hidx ! load-haiku ;

\ Try serializing past the curve buffer before any write takes place.
: bad-atlas ( -- )
    65536 curvepos ! 0 append-glyph ;

\ Keep the sort's inputs on the floating stack and every caller cell intact.
: test-sort ( -- )
    3e cxmax f! 1e cxmax float+ f! 2e cxmax 2 floats + f!
    1 band-list ! 2 band-list cell+ ! 0 band-list 2 cells + !
    777 cxmax 0 3 sort-seg 777 = require
    band-list @ 0= require
    band-list cell+ @ 2 = require
    band-list 2 cells + @ 1 = require
    fdepth 0= require ;

\ Build a unit square, verify both references, then serialize its atlas.
: test-coverage ( -- )
    0 nquads !
    0 0 0 1000 0 1000 quad!
    0 1000 1000 1000 1000 1000 quad!
    1000 1000 1000 0 1000 0 quad!
    1000 0 0 0 0 0 quad!
    1000 units-per-em !
    build-curves setup-bands clear-bands build-hbands build-vbands
    32 32 coverage-gap 1e-6 f< require
    0.5e 0.5e brute-coverage 1e f= require
    -1e -1e brute-coverage 0e f= require
    test-curves curve-host ! test-bands band-host ! test-desc desc-host !
    0 curvepos ! 0 bandpos ! 0 gmax !
    0 append-glyph
    curvepos @ 96 = require
    test-desc l@ 0= require
    test-bands l@ 2 = require
    test-bands 4 + l@ 128 = require
    ['] bad-atlas test-error
    0 nquads ! build-curves setup-bands clear-bands
    spanx f@ 1e f= require spany f@ 1e f= require
    0.5e 0.5e banded-coverage 0e f= require ;

\ Exercise grid placement, row coloring, and the distinct cell-size constant.
: test-grid ( -- )
    test-cells cell-host ! test-cells 256 erase
    s"  AB" set-atlas 8 grid-cols !
    s" AB" 2 3 lay-text
    test-cells 26 4 * + l@ 1 = require
    test-cells 27 4 * + l@ 2 = require
    test-cells 24 4 * + l@ 0= require
    test-colors color-host ! test-colors 1024 erase
    0.25e 0.5e 1e 3 row-color
    test-colors 24 16 * + sf@ 0.25e f= require
    test-colors 31 16 * + 8 + sf@ 1e f= require
    test-colors 32 16 * + sf@ 0e f= require
    test-args arguments ! grid-args
    test-args 40 + sf@ 32e f= require ;

\ Require signed branch fixups and then build all five kernels without HSA.
: test-kernels ( -- )
    flow-reset reset-code flow-label dup flow-mark flow-jump, flow-resolve
    code-buffer l@ $ffffffff and $bfa0ffff = require
    build-kernel nip 0> require
    build-banded-kernel nip 0> require
    build-grid-kernel nip 0> require
    build-crawl-kernel nip 0> require
    build-composite-kernel nip 0> require
    elf-data 456 + l@ 128 = require
    fdepth 0= require ;

\ Check fill, stack contracts, coverage, serialization, and error paths.
: shady-regressions ( -- )
    test-cells 256 $a5 fill
    test-cells c@ $a5 = require test-cells 255 + c@ $a5 = require
    test-sort test-coverage test-grid test-kernels
    ['] bad-gap test-error
    ['] bad-salon test-error
    ." shady regressions passed" cr ;

shady-regressions

