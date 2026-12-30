\ Native editor file/journal checks; the oracle supplies a private filename.

\ Reject opening a nonexistent file while retaining the current document and journal.
: ei-missing ( -- ) s" /firth-no-such-editor-file" ed-open ;

\ Verify atomic saving, permissions, failed replacement, and replayable history export.
: editor-io-tests ( path-a path-n -- )
    {: path-a path-n | fd n :}
    path-a path-n w/o create-file throw to fd
    s" old" fd write-file throw fd close-file throw
    path-a path-n >path 420 sys_chmod, 0= require
    s" abc" ed-text path-n ed-path c! path-a ed-path 1+ path-n move ed-write
    ed-dirty? 0= require
    ed-file-name ed-file-stat sys_stat, 0= require ed-file-stat 24 + l@ 511 and 420 = require
    path-a path-n ed-open ed-buffer ed-length @ s" abc" compare 0= require
    ed-checkpoint s" X" ed-insert ed-dirty? require
    ['] ei-missing catch -2 = require ed-dirty? require ed-buffer 4 s" Xabc" compare 0= require
    ed-save-name zcount w/o create-file throw to fd
    s" occupied" fd write-file throw fd close-file throw
    ['] ed-write catch -2 = require ed-dirty? require
    path-a path-n r/o open-file throw to fd
    ed-yank 4 fd read-file throw 3 = require fd close-file throw
    ed-yank 3 s" abc" compare 0= require
    ed-save-name sys_unlink, 0= require ed-write ed-dirty? 0= require
    s" 3 4 + . cr" ed-record s" data 0" ed-record 1 ed-history-last @ 48 + !
    ed-line 256 32 fill s" data 0" ed-line swap move 34 ed-line 255 + c!
    ed-line 256 ed-record 1 ed-history-last @ 48 + !
    ed-save-name zcount ed-transcript-write
    ed-save-name zcount r/o open-file throw to fd fd file-size throw drop to n
    fd close-file throw n ed-log-length @ = require ed-save-name sys_unlink, 0= require
    path-a path-n ed-history-write
    s" editor file and journal I/O passed" type cr path-a path-n run ;

