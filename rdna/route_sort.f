\ Firth port of rdna35/route_sort.f.
\ Comparator-only introsort used by the pinned CPU GGML argsort. Ties are
\ deliberately not given an ID secondary key: that would select other experts
\ than the current reference on equal probabilities. Pointer ranges are half-open.
\ Storage for sort scores.
variable rdna-route/sort-scores

\ Discard process-local runtime state in saved images.
rdna-route/sort-scores cell volatile

\ rdna-route helper: score before.
: rdna-route/score-before
    {: | l-a l-b :}
    ( id-a id-b -- flag )
    to l-b to l-a l-a 4 * rdna-route/sort-scores @ + sf@ l-b 4 * rdna-route/sort-scores @ + sf@ f> ;

\ rdna-route helper: before.
: rdna-route/before
    ( pointer-a pointer-b -- flag ) @ swap @ swap rdna-route/score-before ;

\ rdna-route helper: exchange.
: rdna-route/exchange
    ( pointer-a pointer-b -- ) 2dup @ swap @ rot ! swap ! ;

\ rdna-route helper: heap push.
: rdna-route/heap-push
    {: | l-first l-hole l-top l-value l-parent :}
    ( first hole top value -- )
    to l-value to l-top to l-hole to l-first 0 to l-parent l-hole 1- 2/ to l-parent
    begin l-hole l-top > if l-first l-parent cells + @ l-value rdna-route/score-before else false then while
    l-first l-parent cells + @ l-first l-hole cells + ! l-parent to l-hole l-hole 1- 2/ to l-parent
    repeat l-value l-first l-hole cells + ! ;

\ rdna-route helper: heap adjust.
: rdna-route/heap-adjust
    {: | l-first l-hole l-length l-value l-top l-child :}
    ( first hole length value -- )
    to l-value to l-length to l-hole to l-first 0 to l-top 0 to l-child l-hole to l-top l-hole to l-child
    begin l-child l-length 1- 2/ < while
    l-child 1+ 2* to l-child
    l-first l-child cells + l-first l-child 1- cells + rdna-route/before if l-child 1- to l-child then
    l-first l-child cells + @ l-first l-hole cells + ! l-child to l-hole
    repeat
    l-length 1 and 0= l-child l-length 2 - 2/ = and if
    l-child 1+ 2* to l-child l-first l-child 1- cells + @ l-first l-hole cells + ! l-child 1- to l-hole
    then l-first l-hole l-top l-value rdna-route/heap-push ;

\ rdna-route helper: heap sort.
: rdna-route/heap-sort
    {: | l-first l-last l-length l-parent l-value :}
    ( first last -- )
    to l-last to l-first 0 to l-length 0 to l-parent 0 to l-value l-last l-first - cell / to l-length
    l-length 2 < if exit then l-length 2 - 2/ to l-parent
    begin l-first l-parent l-length l-first l-parent cells + @ rdna-route/heap-adjust l-parent 0> while l-parent 1- to l-parent repeat
    begin l-length 1 > while l-last cell- to l-last l-length 1- to l-length
    l-last @ to l-value l-first @ l-last ! l-first 0 l-length l-value rdna-route/heap-adjust repeat ;

\ rdna-route helper: median first.
: rdna-route/median-first
    {: | l-first l-a l-b l-c :}
    ( first a b c -- )
    to l-c to l-b to l-a to l-first
    l-a l-b rdna-route/before if l-b l-c rdna-route/before if l-first l-b else l-a l-c rdna-route/before if l-first l-c else l-first l-a then then
    else l-a l-c rdna-route/before if l-first l-a else l-b l-c rdna-route/before if l-first l-c else l-first l-b then then then rdna-route/exchange ;

\ rdna-route helper: partition.
: rdna-route/partition
    {: | l-first l-last l-left l-right :}
    ( first last -- cut )
    to l-last to l-first 0 to l-left 0 to l-right
    l-first l-first cell+ l-first l-last l-first - 2/ cell negate and + l-last cell- rdna-route/median-first
    l-first cell+ to l-left l-last to l-right
    begin begin l-left l-first rdna-route/before while l-left cell+ to l-left repeat l-right cell- to l-right
    begin l-first l-right rdna-route/before while l-right cell- to l-right repeat
    l-left l-right >= if l-left exit then l-left l-right rdna-route/exchange l-left cell+ to l-left
    again ;

\ rdna-route helper: intro sort.
: rdna-route/intro-sort
    {: | l-first l-last l-depth l-cut :}
    ( first last depth -- )
    to l-depth to l-last to l-first 0 to l-cut
    begin l-last l-first - 16 cells > while l-depth 0= if l-first l-last rdna-route/heap-sort exit then
    l-depth 1- to l-depth l-first l-last rdna-route/partition to l-cut
    l-first >r l-last >r l-depth >r l-cut >r
    l-cut l-last l-depth rdna-route/intro-sort
    r> to l-cut r> to l-depth r> to l-last r> to l-first
    l-cut to l-last
    repeat ;

\ rdna-route helper: insertion sort.
: rdna-route/insertion-sort
    {: | l-first l-last l-p l-next l-value :}
    ( first last -- )
    to l-last to l-first 0 to l-p 0 to l-next 0 to l-value l-first cell+ to l-p
    begin l-p l-last < while l-p @ to l-value l-p to l-next
    begin l-next l-first > if l-value l-next cell- @ rdna-route/score-before else false then while
    l-next cell- @ l-next ! l-next cell- to l-next repeat l-value l-next ! l-p cell+ to l-p
    repeat ;

\ rdna-route helper: reference sort.
: rdna-route/reference-sort
    {: | l-ids l-count l-scores l-depth l-n :}
    ( ids count scores -- )
    to l-scores to l-count to l-ids 0 to l-depth 0 to l-n l-scores rdna-route/sort-scores ! 0 to l-depth l-count to l-n
    begin l-n 1 > while l-n 2/ to l-n l-depth 1+ to l-depth repeat
    l-ids l-ids l-count cells + l-depth 2* rdna-route/intro-sort l-ids l-ids l-count cells + rdna-route/insertion-sort ;

