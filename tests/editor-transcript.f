\ Preserve the original transcript prefix while exercising display clearing.
create tc-prefix 512 allot

\ Verify clearing, reflow, and replay records without discarding the session archive.
: tc-model
    {: | before length first second start :} depth to before
    s" 1 2 +" ed-record ed-history-last @ to first
    s" 3 4 +" ed-record ed-history-last @ to second
    ed-log-length @ to length ed-log @ tc-prefix length move
    10 ed-wrap-update ed-wrap-count @ 0> require 77 ed-log-scroll !
    s" log-clear" ed-ex-record ed-log-length @ to start
    ed-log-start @ start = require ed-log-scroll @ 0= require
    10 ed-wrap-update ed-wrap-count @ 0= require
    ed-log @ length tc-prefix length compare 0= require
    ed-history-count @ 3 = require 1 ed-record-find first = require 2 ed-record-find second = require
    s" fresh output" ed-log+ 5 ed-wrap-update ed-wrap-count @ 0> require ed-wrap-index @ @ start = require
    80 ed-wrap-update ed-wrap-count @ 1 = require ed-wrap-index @ @ start = require
    ed-log @ start + ed-log-length @ start - s" fresh output" compare 0= require
    ed-log-clear 80 ed-wrap-update ed-wrap-count @ 0= require
    1 2 ed-replay-range ed-replay @ first = require ed-replay-last @ second = require
    depth before = require ;

['] ed-output to cli-writer tc-model 0 to cli-writer

s" transcript clearing passed" type cr bye

