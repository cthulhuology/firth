\ Firth port of rdna35/rdna_block_select.f.
\ Checked serial Forth selection over completed FP32 scores; no C dependency.
\ Bounded worst-first heap, deterministic score-descending / ID-ascending rank.
\ Publish selected IDs and expanded rows in ascending token order for attention.
\ magic.
$42534c31 constant rdna-block-select/magic

\ owner.
11 cells constant rdna-block-select//owner

\ Storage for score data.
variable rdna-block-select/score-data

\ Discard process-local runtime state in saved images.
rdna-block-select/score-data cell volatile

\ Storage for heap.
variable rdna-block-select/heap

\ Discard process-local runtime state in saved images.
rdna-block-select/heap cell volatile

\ Storage for used.
variable rdna-block-select/used

\ Discard process-local runtime state in saved images.
rdna-block-select/used cell volatile

\ rdna-block-select helper: field.
: rdna-block-select/field
    cells + ;

\ rdna-block-select helper: checked.
: rdna-block-select/checked
    dup @ rdna-block-select/magic <> s" invalid block-selection owner" ?err ;

\ rdna-block-select helper: item.
: rdna-block-select/item
    cells rdna-block-select/heap @ + ;

\ rdna-block-select helper: better?.
: rdna-block-select/better?
    {: | l-a l-b :}
    ( a b -- flag )
    to l-b to l-a rdna-block-select/score-data @ l-a 4 * + sf@ rdna-block-select/score-data @ l-b 4 * + sf@ f>
    if true else rdna-block-select/score-data @ l-a 4 * + sf@ rdna-block-select/score-data @ l-b 4 * + sf@ f= l-a l-b < and then ;

\ rdna-block-select helper: exchange.
: rdna-block-select/exchange
    {: | l-a l-b l-saved :}
    ( a b -- )
    to l-b to l-a 0 to l-saved l-a rdna-block-select/item @ to l-saved l-b rdna-block-select/item @ l-a rdna-block-select/item ! l-saved l-b rdna-block-select/item ! ;

\ rdna-block-select helper: up.
: rdna-block-select/up
    {: | l-node l-parent :}
    ( index -- )
    to l-node 0 to l-parent begin l-node 0> while
    l-node 1- 2 / to l-parent l-parent rdna-block-select/item @ l-node rdna-block-select/item @ rdna-block-select/better? 0= if exit then
    l-parent l-node rdna-block-select/exchange l-parent to l-node repeat ;

\ rdna-block-select helper: down.
: rdna-block-select/down
    {: | l-node l-child l-right :}
    ( -- )
    0 to l-node 0 to l-child 0 to l-right 0 to l-node begin l-node 2* 1+ rdna-block-select/used @ < while
    l-node 2* 1+ to l-child l-child 1+ to l-right
    l-right rdna-block-select/used @ < if l-child rdna-block-select/item @ l-right rdna-block-select/item @ rdna-block-select/better? if l-right to l-child then then
    l-node rdna-block-select/item @ l-child rdna-block-select/item @ rdna-block-select/better? 0= if exit then
    l-node l-child rdna-block-select/exchange l-child to l-node repeat ;

\ rdna-block-select helper: sort ids.
: rdna-block-select/sort-ids
    {: | l-value l-cursor :}
    ( -- )
    0 to l-value 0 to l-cursor rdna-block-select/used @ 2 < if exit then rdna-block-select/used @ 1 do
    i rdna-block-select/item @ to l-value i to l-cursor
    begin l-cursor 0> if l-cursor 1- rdna-block-select/item @ l-value > else false then while
    l-cursor 1- rdna-block-select/item @ l-cursor rdna-block-select/item ! l-cursor 1- to l-cursor repeat
    l-value l-cursor rdna-block-select/item ! loop ;

\ rdna-block-select helper: cleanup.
: rdna-block-select/cleanup
    {: | l-owner :}
    ( owner -- )
    to l-owner 10 8 do l-owner i rdna-block-select/field @ ?dup if gpu-free 0 l-owner i rdna-block-select/field ! then loop
    l-owner 10 rdna-block-select/field @ ?dup if free throw 0 l-owner 10 rdna-block-select/field ! then ;

\ rdna-block-select helper: build.
: rdna-block-select/build
    {: | l-owner l-count l-rows :}
    ( owner -- )
    to l-owner 0 to l-count 0 to l-rows
    l-owner 3 rdna-block-select/field @ l-owner 1 rdna-block-select/field @ / l-owner 2 rdna-block-select/field @ min 1 max to l-count
    l-owner 2 rdna-block-select/field @ l-owner 1 rdna-block-select/field @ * l-owner 1 rdna-block-select/field @ 1- + l-owner 3 rdna-block-select/field @ min to l-rows
    l-count 4 * gpu-buffer l-owner 8 rdna-block-select/field ! l-rows 4 * gpu-buffer l-owner 9 rdna-block-select/field !
    l-count cells allocate throw l-owner 10 rdna-block-select/field ! ;

\ Fields: magic,block-size,budget,token-capacity,valid,position,ID-count,row-count,
\         GPU IDs,GPU rows,host heap. Capacity must fit nonnegative I32 row IDs.
\ rdna-block-select helper: block selection create.
: block-selection-create
    {: | l-block l-budget l-capacity l-owner l-error :}
    ( block-size block-budget token-capacity -- owner )
    to l-capacity to l-budget to l-block 0 to l-owner 0 to l-error
    l-block 1 33 within 0= s" unsupported selection block size" ?err
    l-budget 1 65537 within 0= s" selection budget must be 1..65536 blocks" ?err
    l-capacity 1 $80000000 within 0= s" selection capacity must fit I32 rows" ?err
    l-budget l-block * l-block 1- + l-capacity min 4 tensor-byte-product drop
    rdna-block-select//owner allocate throw to l-owner l-owner rdna-block-select//owner erase rdna-block-select/magic l-owner !
    l-block l-owner 1 rdna-block-select/field ! l-budget l-owner 2 rdna-block-select/field ! l-capacity l-owner 3 rdna-block-select/field !
    l-owner ['] rdna-block-select/build catch ?dup if to l-error drop l-owner rdna-block-select/cleanup l-owner free throw l-error throw then l-owner ;

\ rdna-block-select helper: block selection valid?.
: block-selection-valid?
    rdna-block-select/checked 4 rdna-block-select/field @ 0<> ;

\ rdna-block-select helper: block selection position.
: block-selection-position
    rdna-block-select/checked 5 rdna-block-select/field @ ;

\ Storage getters do not publish counts; only successful selection makes bytes live.
\ rdna-block-select helper: block selection ids buffer.
: block-selection-ids-buffer
    rdna-block-select/checked 8 rdna-block-select/field @ ;

\ rdna-block-select helper: block selection rows buffer.
: block-selection-rows-buffer
    rdna-block-select/checked 9 rdna-block-select/field @ ;

\ rdna-block-select helper: block selection ids.
: block-selection-ids
    ( owner -- borrowed-handle count )
    rdna-block-select/checked dup block-selection-valid? 0= s" selected blocks unavailable" ?err dup 8 rdna-block-select/field @ swap 6 rdna-block-select/field @ ;

\ rdna-block-select helper: block selection rows.
: block-selection-rows
    ( owner -- borrowed-handle count )
    rdna-block-select/checked dup block-selection-valid? 0= s" selected rows unavailable" ?err dup 9 rdna-block-select/field @ swap 7 rdna-block-select/field @ ;

\ rdna-block-select helper: block selection reset.
: block-selection-reset
    {: | l-owner :}
    rdna-block-select/checked to l-owner 8 4 do 0 l-owner i rdna-block-select/field ! loop ;

\ rdna-block-select helper: block selection close.
: block-selection-close
    rdna-block-select/checked dup rdna-block-select/cleanup dup 0 swap ! free throw ;

\ Scores are finite, nonnegative F32 for exactly floor(tokens/block) blocks.
\ With no completed block scores may be zero; all tokens are the causal tail.
\ Preflight failures preserve the preceding published selection byte-for-byte.
\ rdna-block-select helper: block select.
: block-select
    {: | l-scores l-tokens l-owner l-count l-limit l-data l-ids l-rows l-offset :}
    ( score-handle tokens owner -- )
    to l-owner to l-tokens to l-scores 0 to l-count 0 to l-limit 0 to l-data 0 to l-ids 0 to l-rows 0 to l-offset l-owner rdna-block-select/checked drop
    l-tokens 1 l-owner 3 rdna-block-select/field @ 1+ within 0= s" selection token count exceeds capacity" ?err
    l-tokens l-owner 1 rdna-block-select/field @ / to l-count l-count l-owner 2 rdna-block-select/field @ min to l-limit
    l-count if
    l-scores l-count 4 tensor-byte-product false tensor-buffer-check
    l-scores l-owner block-selection-ids-buffer tensor-disjoint
    l-scores l-owner block-selection-rows-buffer tensor-disjoint
    l-scores gpu-host drop to l-data
    l-count 0 do l-data i 4 * + u32-field@ $7f800000 and $7f800000 =
    s" nonfinite block-selection score" ?err
    l-data i 4 * + sf@ f0< s" negative block-selection score" ?err loop
    else 0 to l-data then
    false l-owner 4 rdna-block-select/field ! l-data rdna-block-select/score-data ! l-owner 10 rdna-block-select/field @ rdna-block-select/heap ! 0 rdna-block-select/used !
    l-count 0 ?do rdna-block-select/used @ l-limit < if i rdna-block-select/used @ rdna-block-select/item ! rdna-block-select/used @ rdna-block-select/up 1 rdna-block-select/used +!
    else i 0 rdna-block-select/item @ rdna-block-select/better? if i 0 rdna-block-select/item ! rdna-block-select/down then then loop
    rdna-block-select/sort-ids l-owner 8 rdna-block-select/field @ gpu-host drop to l-ids l-owner 9 rdna-block-select/field @ gpu-host drop to l-rows
    0 to l-offset rdna-block-select/used @ 0 ?do
    i rdna-block-select/item @ dup l-ids i 4 * + l! l-owner 1 rdna-block-select/field @ *
    l-owner 1 rdna-block-select/field @ 0 do dup i + l-rows l-offset 4 * + l! l-offset 1+ to l-offset loop drop loop
    l-tokens l-owner 1 rdna-block-select/field @ mod 0 ?do
    l-count l-owner 1 rdna-block-select/field @ * i + l-rows l-offset 4 * + l! l-offset 1+ to l-offset loop
    l-tokens l-owner 5 rdna-block-select/field ! rdna-block-select/used @ l-owner 6 rdna-block-select/field ! l-offset l-owner 7 rdna-block-select/field ! true l-owner 4 rdna-block-select/field ! ;

