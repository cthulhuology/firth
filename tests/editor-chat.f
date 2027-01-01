\ Verify progress, cancellation, callback restoration and all eight model floats.

\ Attempt a throwing chat turn without retaining restored prompt operands.
: ec-error ( -- ) s" fail" chat 2drop ;

\ Check the restored application callback rather than only its returned result.
: ec-restored ( -- )
    ed-chat/service-offset @d ['] ec-service = require ed-chat/active @ 0= require ed-runtime-active @ 1 = require ;

\ Exercise both open-window and terminal behavior without a real display or model.
: editor-chat-regressions ( -- )
    depth >r fdepth >r ['] ed-output to cli-writer 0 ed-opened ! s" test" chat s" reply" compare 0= require
    ec-frames @ 0= require 1 ed-runtime-active ! 1 ed-opened !
    1e 2e 3e 4e 5e 6e 7e 8e
    s" test" chat s" reply" compare 0= require
    f>s 8 = require f>s 7 = require f>s 6 = require f>s 5 = require
    f>s 4 = require f>s 3 = require f>s 2 = require f>s 1 = require
    ec-frames @ 0> require ec-services @ 2 = require ec-restored
    1 ec-cancel ! s" stop" chat s" cancelled" compare 0= require ec-restored
    0 ec-cancel ! 1 ec-failure ! ['] ec-error catch -777 = require ec-restored
    0 ec-failure ! s" again" chat s" reply" compare 0= require ec-restored
    0 to cli-writer 0 ed-runtime-active ! 0 ed-opened ! fdepth r> = require depth r> = require
    s" editor chat service regressions passed" type cr ;

editor-chat-regressions bye

