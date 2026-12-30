\ Native automatic-compilation integration; the oracle supplies a private job path.

\ Preserve the private filename across native source refills.
create ea-job-path 257 allot

\ Remember the active unsaved source across a live locate command.
variable ea-locate-document

\ Initial source executes a counter once and publishes a callable word.
create ea-native-source
    118 c, 97 c, 114 c, 105 c, 97 c, 98 c, 108 c, 101 c, 32 c, 101 c, 97 c, 45 c,
    101 c, 102 c, 102 c, 101 c, 99 c, 116 c, 10 c, 10 c, 49 c, 32 c, 101 c, 97 c,
    45 c, 101 c, 102 c, 102 c, 101 c, 99 c, 116 c, 32 c, 43 c, 33 c, 10 c, 10 c,
    58 c, 32 c, 101 c, 97 c, 45 c, 108 c, 105 c, 118 c, 101 c, 32 c, 52 c, 50 c,
    32 c, 59 c, 10 c, 10 c,

\ Run the exact transition-generated job through the real native compiler.
: ea-run-job ( -- )
    {: | fd :}
    ea-job-path ed-counted w/o create-file throw to fd
    ed-eval-job @ ed-eval-job-length @ fd write-file throw
    10 io-byte c! io-byte 1 fd write-file throw io-byte 1 fd write-file throw
    fd close-file throw ea-job-path ed-counted run ;

\ A native run reached EOF, including the final blank scratch boundary.
: ea-native-complete ( -- )
    0 ed-evaluating ! 1 ed-eval-finishing ! ed-eval-complete ;

\ Enter the REPL on a fresh document and compile its snapshot without a window.
: editor-auto-tests ( path-a path-n -- )
    dup ea-job-path c! ea-job-path 1+ swap move
    ea-native-source 52 ed-text 0 ed-focus ! ed-focus-repl
    ed-evaluating @ require ea-run-job ;

