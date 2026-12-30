\ Exercise live navigation with real session dictionary entries and native REPL commands.

\ Remember the unsaved document identity.
variable el-document

\ Documentation inserted before the live definition.
create el-prefix
    92 c, 32 c, 85 c, 110 c, 115 c, 97 c, 118 c, 101 c, 100 c, 32 c, 115 c, 101 c,
    115 c, 115 c, 105 c, 111 c, 110 c, 32 c, 100 c, 101 c, 102 c, 105 c, 110 c, 105 c,
    116 c, 105 c, 111 c, 110 c, 46 c, 10 c,

\ Model invalid retained-source metadata without touching a real dictionary entry.
create el-invalid-entry 24 allot

\ Reject invalid source offsets before reading outside the retained source segment.
: el-invalid-locate el-invalid-entry ed-locate ;

\ Define a word after loading the editor image.
: el-word 17 ;

s" : el-word 17 ;" ed-text ed-checkpoint 0 ed-cursor ! el-prefix 30 ed-insert

ed-document-id @ el-document ! 0 ed-cursor !

s" unsaved.f" dup ed-path c! ed-path 1+ swap move

0 el-invalid-entry ! 4 el-invalid-entry 8 + ! >SOURCE @d 10 + el-invalid-entry 16 + !

['] el-invalid-locate catch -2 = require ed-document-id @ el-document @ = require

999 1e 2e 3e 4e 5e 6e 7e 8e

1 ed-opened ! ['] ed-output to cli-writer

locate el-word

ed-cursor @ 30 = require ed-top @ 0= require ed-dirty? require

ed-document-id @ el-document @ = require ed-undo @ 0<> require

ed-path ed-counted s" unsaved.f" compare 0= require

ed-status ed-counted s" Definition: el-word" compare 0= require

el-word 17 = require dup 999 = require fdepth 8 = require

locate main

ed-document-id @ el-document @ = require ed-dirty? require dup 999 = require

where el-word

ed-document-id @ el-document @ = require ed-dirty? require dup 999 = require

0 ed-reference-active !

where-next

where-prev

0 goto-line

ed-status ed-counted s" line number must be positive" compare 0= require

dup 999 = require fdepth 8 = require

ed-revision @ ed-saved !

where el-word

ed-reference-valid? require ed-reference-count @ 2 > require

\ Redefine a word whose earlier source already appeared in the browser.
: el-word 18 ;

locate el-word

ed-buffer ed-cursor @ + 14 s" : el-word 18 ;" compare 0= require

el-word 18 = require dup 999 = require fdepth 8 = require

0 ed-opened ! 0 to cli-writer drop fdrop fdrop fdrop fdrop fdrop fdrop fdrop fdrop

s" live source navigation passed" type cr bye

