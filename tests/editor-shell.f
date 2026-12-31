
\ Compare the archived shell output with an exact expected byte string.
: sh-log= ( a n -- ) ed-log @ ed-log-length @ 2swap compare 0= require ;

\ Capture shell output through the same text sink installed by the window.
['] ed-output to cli-writer 1 ed-opened ! 777

$ printf 'normal'; printf 'error' >&2; exit 7

1792 = require 777 = require

s" normalerror" sh-log=

\ Clearing the display must not prevent later subprocess output or erase the archive.
ed-log-clear

$ printf 'later'

0= require

s" normalerrorlater" sh-log=

\ The capture loop must handle output exceeding its buffer, preserving every byte.
: sh-large
    {: | start :} ed-log-length @ to start
    s" head -c 10000 /dev/zero" dup to shell-len shell-cmd swap move ed-shell-run 0= require
    ed-log-length @ start - 10000 = require
    10000 0 do ed-log @ start + i + c@ 0= require loop ;

sh-large

\ Preserve all eight live floating registers while spawning and reading a child.
1e 2e 3e 4e 5e 6e 7e 8e

$ printf 'floats\n'

0= require fdepth 8 = require

f>s 8 = require f>s 7 = require f>s 6 = require f>s 5 = require

f>s 4 = require f>s 3 = require f>s 2 = require f>s 1 = require

\ Leave the ordinary terminal shell path intact after closing the editor.
0 ed-opened ! 0 to cli-writer

$ exit 3

768 = require

s" editor shell capture passed" type cr bye

