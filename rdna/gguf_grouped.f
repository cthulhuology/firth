\ Firth port of rdna35/gguf_grouped.f.
\ Checked resident grouped GEMV. One serial host owner; independent records
\ execute as concurrent GPU workgroups. No queue/descriptor mutation in flight.
\ limit.
4096 constant gguf-grouped/limit

\ record.
8 cells constant gguf-grouped//record

\ Storage for records.
create gguf-grouped/records gguf-grouped/limit gguf-grouped//record * allot
gguf-grouped/records here over - volatile

\ Storage for formats.
create gguf-grouped/formats

0 , 1 , 8 , 30 , 7 , 12 , 13 , 20 ,

\ Storage for paired count.
variable gguf-grouped/paired-count

\ Discard process-local runtime state in saved images.
gguf-grouped/paired-count cell volatile

\ Storage for count.
variable gguf-grouped/count

\ Discard process-local runtime state in saved images.
gguf-grouped/count cell volatile

\ Storage for columns.
variable gguf-grouped/columns

\ Discard process-local runtime state in saved images.
gguf-grouped/columns cell volatile

\ Storage for rows.
variable gguf-grouped/rows

\ Discard process-local runtime state in saved images.
gguf-grouped/rows cell volatile

\ Storage for table.
variable gguf-grouped/table

\ Discard process-local runtime state in saved images.
gguf-grouped/table cell volatile

\ Storage for capacity.
variable gguf-grouped/capacity

\ Discard process-local runtime state in saved images.
gguf-grouped/capacity cell volatile

\ Storage for slot mode.
variable gguf-grouped/slot-mode

\ Discard process-local runtime state in saved images.
gguf-grouped/slot-mode cell volatile

\ Storage for input start.
variable gguf-grouped/input-start

\ Discard process-local runtime state in saved images.
gguf-grouped/input-start cell volatile

\ Storage for input bytes.
variable gguf-grouped/input-bytes

\ Discard process-local runtime state in saved images.
gguf-grouped/input-bytes cell volatile

\ Storage for output start.
variable gguf-grouped/output-start

\ Discard process-local runtime state in saved images.
gguf-grouped/output-start cell volatile

\ Storage for output bytes.
variable gguf-grouped/output-bytes

\ Discard process-local runtime state in saved images.
gguf-grouped/output-bytes cell volatile

\ Storage for occupied.
create gguf-grouped/occupied gguf-grouped/limit allot
gguf-grouped/occupied here over - volatile

\ gguf-grouped helper: record.
: gguf-grouped/record
    gguf-grouped//record * gguf-grouped/records + ;

\ gguf-grouped helper: field.
: gguf-grouped/field
    cells + ;

\ gguf-grouped helper: overlap?.
: gguf-grouped/overlap?
    {: | l-a l-an l-b l-bn :}
    ( a an b bn -- flag )
    to l-bn to l-b to l-an to l-a l-a l-b l-bn + u< l-b l-a l-an + u< and ;

\ gguf-grouped helper: span.
: gguf-grouped/span
    {: | l-handle l-offset l-bytes l-writable l-address l-length :}
    ( handle offset bytes writable? -- address )
    to l-writable to l-bytes to l-offset to l-handle 0 to l-address 0 to l-length
    l-handle gpu-address to l-length to l-address
    l-offset 0< l-bytes 0< or l-offset 3 and or s" invalid grouped vector offset" ?err
    l-offset l-length > s" grouped vector offset outside buffer" ?err
    l-bytes l-length l-offset - > s" short grouped vector" ?err
    l-handle gpu-access l-writable if 2 else 1 then and 0= s" grouped vector access" ?err
    l-address l-offset + dup 3 and s" grouped vector alignment" ?err ;

\ gguf-grouped helper: row pitch.
: gguf-grouped/row-pitch
    ( kind -- bytes )
    dup 0= if drop gguf-grouped/columns @ 4 * exit then
    dup 1 = over 30 = or if drop gguf-grouped/columns @ 2* exit then
    8 = if gguf-grouped/columns @ 31 and s" incomplete grouped Q8 block" ?err gguf-grouped/columns @ 32 / 34 * exit then
    true s" internal grouped row-pitch kind" ?err 0 ;

\ gguf-grouped helper: pitch.
: gguf-grouped/pitch
    {: | l-elements l-bytes :}
    ( kind -- bytes )
    dup 7 = over 12 = or over 13 = or over 20 = or if
    quant-block to l-bytes to l-elements gguf-grouped/columns @ l-elements mod s" incomplete grouped quant block" ?err
    gguf-grouped/columns @ l-elements / l-bytes *
    else gguf-grouped/row-pitch then ;

\ Experimental choice, fixed before prepared capture. Count is the complete
\ paired format bucket; default keeps the established one-wave kernel.
\ Configurable gguf paired dual? operation.
defer gguf-paired-dual?

( format K M count -- flag )

\ gguf-grouped helper: anonymous 1.
: anonymous-1
    2drop 2drop false ;

['] anonymous-1 is gguf-paired-dual?

\ gguf-grouped helper: gguf single q8 dual?.
: gguf-single-q8-dual?
    {: | l-format l-k l-m l-used :}
    ( format K M count -- flag )
    to l-used to l-m to l-k to l-format l-format 8 = l-used 1 = and ;

\ gguf-grouped helper: gguf group open.
: gguf-group-open
    ( K M descriptors maximum -- )
    false gguf-grouped/slot-mode ! 0 gguf-grouped/count ! 0 gguf-grouped/paired-count !
    gguf-grouped/capacity ! gguf-grouped/table ! gguf-grouped/rows ! gguf-grouped/columns !
    gguf-grouped/columns @ tensor-count? drop gguf-grouped/rows @ tensor-count? drop
    gguf-grouped/capacity @ 1 gguf-grouped/limit 1+ within 0= s" grouped descriptor capacity" ?err
    gguf-grouped/table @ gguf-grouped/capacity @ 32 * true tensor-buffer-check
    gguf-grouped/table @ gpu-address drop 7 and s" grouped descriptor alignment" ?err ;

\ Linear validation for uniform vector slots. Every input/output must lie
\ inside these disjoint retained arenas. Matrix-vs-whole-output checks plus
\ unique output slots imply all cross-record checks of the general path.
\ gguf-grouped helper: gguf group open slots.
: gguf-group-open-slots
    {: | l-k l-m l-descriptors l-maximum l-input l-output :}
    ( K M descriptors maximum input-arena output-arena -- )
    to l-output to l-input to l-maximum to l-descriptors to l-m to l-k
    l-k l-m l-descriptors l-maximum gguf-group-open
    l-input gpu-address gguf-grouped/input-bytes ! gguf-grouped/input-start ! l-output gpu-address gguf-grouped/output-bytes ! gguf-grouped/output-start !
    l-input 0 gguf-grouped/input-bytes @ false gguf-grouped/span drop l-output 0 gguf-grouped/output-bytes @ true gguf-grouped/span drop
    gguf-grouped/input-bytes @ l-k 4 * mod gguf-grouped/output-bytes @ l-m 4 * mod or s" grouped arena vector geometry" ?err
    gguf-grouped/output-bytes @ l-m 4 * / gguf-grouped/limit > s" grouped arena slot capacity" ?err
    gguf-grouped/input-start @ gguf-grouped/input-bytes @ gguf-grouped/output-start @ gguf-grouped/output-bytes @ gguf-grouped/overlap? s" grouped arenas overlap" ?err
    gguf-grouped/table @ gpu-address gguf-grouped/input-start @ gguf-grouped/input-bytes @ gguf-grouped/overlap?
    gguf-grouped/table @ gpu-address gguf-grouped/output-start @ gguf-grouped/output-bytes @ gguf-grouped/overlap? or s" grouped table/arena overlap" ?err
    gguf-grouped/occupied gguf-grouped/limit erase true gguf-grouped/slot-mode ! ;

\ gguf-grouped helper: inside?.
: gguf-grouped/inside?
    {: | l-a l-bytes l-base l-span :}
    ( address bytes arena span -- flag )
    to l-span to l-base to l-bytes to l-a l-a l-base u< l-bytes l-span > or if false exit then l-a l-base - l-span l-bytes - u> 0= ;

\ Temporary e used by gguf-grouped/add-record.
0 value gguf-grouped/add-record$e

\ Temporary old used by gguf-grouped/add-record.
0 value gguf-grouped/add-record$old

\ gguf-grouped helper: add record.
: gguf-grouped/add-record
    {: | l-tensor l-expert l-set l-input l-input-offset l-output l-output-offset l-up-weights l-up-bytes l-weights l-bytes l-k l-m l-kind l-x l-y :}
    ( tensor expert set input input-offset output output-offset up-weights up-bytes -- )
    to l-up-bytes to l-up-weights to l-output-offset to l-output to l-input-offset to l-input to l-set to l-expert to l-tensor 0 to l-weights 0 to l-bytes 0 to l-k 0 to l-m 0 to l-kind 0 to l-x 0 to l-y 0 to
    gguf-grouped/add-record$e 0 to gguf-grouped/add-record$old
    gguf-grouped/count @ gguf-grouped/capacity @ >= s" grouped record capacity" ?err
    l-tensor l-expert l-set gguf-set-resident-matrix to l-kind to l-m to l-k to l-bytes to l-weights
    l-k gguf-grouped/columns @ <> l-m gguf-grouped/rows @ <> or s" grouped matrix shape mismatch" ?err
    l-k 4 tensor-byte-product drop l-m 4 tensor-byte-product drop
    l-input l-input-offset l-k 4 * false gguf-grouped/span to l-x l-output l-output-offset l-m 4 * true gguf-grouped/span to l-y
    l-weights l-bytes l-y l-m 4 * gguf-grouped/overlap? l-x l-k 4 * l-y l-m 4 * gguf-grouped/overlap? or s" grouped operand overlap" ?err
    gguf-grouped/table @ gpu-address l-x l-k 4 * gguf-grouped/overlap? s" grouped table/input overlap" ?err
    gguf-grouped/table @ gpu-address l-y l-m 4 * gguf-grouped/overlap? s" grouped table/output overlap" ?err
    gguf-grouped/table @ gpu-address l-weights l-bytes gguf-grouped/overlap? s" grouped table/weight overlap" ?err
    l-up-bytes if
    l-up-weights l-up-bytes l-y l-m 4 * gguf-grouped/overlap? s" grouped paired weight/output overlap" ?err
    gguf-grouped/table @ gpu-address l-up-weights l-up-bytes gguf-grouped/overlap? s" grouped table/paired weight overlap" ?err
    then
    gguf-grouped/slot-mode @ if
    l-x l-k 4 * gguf-grouped/input-start @ gguf-grouped/input-bytes @ gguf-grouped/inside? 0= s" grouped input outside arena" ?err
    l-y l-m 4 * gguf-grouped/output-start @ gguf-grouped/output-bytes @ gguf-grouped/inside? 0= s" grouped output outside arena" ?err
    l-x gguf-grouped/input-start @ - l-k 4 * mod l-y gguf-grouped/output-start @ - l-m 4 * mod or s" grouped vector is not an arena slot" ?err
    l-y gguf-grouped/output-start @ - l-m 4 * / to gguf-grouped/add-record$old gguf-grouped/occupied gguf-grouped/add-record$old + c@ s" duplicate grouped output slot" ?err
    l-weights l-bytes gguf-grouped/output-start @ gguf-grouped/output-bytes @ gguf-grouped/overlap? s" grouped weight/output arena overlap" ?err
    l-up-bytes if l-up-weights l-up-bytes gguf-grouped/output-start @ gguf-grouped/output-bytes @ gguf-grouped/overlap?
    s" grouped paired weight/output arena overlap" ?err then
    else
    gguf-grouped/count @ 0 ?do i gguf-grouped/record to gguf-grouped/add-record$old
    gguf-grouped/add-record$old 2 gguf-grouped/field @ l-m 4 * l-y l-m 4 * gguf-grouped/overlap? s" grouped outputs overlap" ?err
    gguf-grouped/add-record$old cell+ @ l-k 4 * l-y l-m 4 * gguf-grouped/overlap? s" grouped cross-record overlap" ?err
    gguf-grouped/add-record$old 2 gguf-grouped/field @ l-m 4 * l-x l-k 4 * gguf-grouped/overlap? s" grouped cross-record overlap" ?err
    gguf-grouped/add-record$old @ gguf-grouped/add-record$old 4 gguf-grouped/field @ l-y l-m 4 * gguf-grouped/overlap? s" grouped weight/output overlap" ?err
    l-weights l-bytes gguf-grouped/add-record$old 2 gguf-grouped/field @ l-m 4 * gguf-grouped/overlap? s" grouped weight/output overlap" ?err
    gguf-grouped/add-record$old 6 gguf-grouped/field @ if gguf-grouped/add-record$old 5 gguf-grouped/field @ gguf-grouped/add-record$old 6 gguf-grouped/field @ l-y l-m 4 * gguf-grouped/overlap?
    s" grouped paired weight/output overlap" ?err then
    l-up-bytes if l-up-weights l-up-bytes gguf-grouped/add-record$old 2 gguf-grouped/field @ l-m 4 * gguf-grouped/overlap?
    s" grouped paired weight/output overlap" ?err then
    loop
    then
    l-kind gguf-grouped/pitch gguf-grouped/rows @ * l-bytes <> s" grouped matrix span mismatch" ?err
    gguf-grouped/slot-mode @ if 1 gguf-grouped/occupied gguf-grouped/add-record$old + c! then
    gguf-grouped/count @ gguf-grouped/record to gguf-grouped/add-record$e l-weights gguf-grouped/add-record$e ! l-x gguf-grouped/add-record$e cell+ ! l-y gguf-grouped/add-record$e 2 gguf-grouped/field ! l-kind
    gguf-grouped/add-record$e 3 gguf-grouped/field ! l-bytes gguf-grouped/add-record$e 4 gguf-grouped/field !
    l-up-weights gguf-grouped/add-record$e 5 gguf-grouped/field ! l-up-bytes gguf-grouped/add-record$e 6 gguf-grouped/field ! l-up-bytes 0<> gguf-grouped/add-record$e 7 gguf-grouped/field !
    l-up-bytes if 1 gguf-grouped/paired-count +! then 1 gguf-grouped/count +! ;

\ gguf-grouped helper: gguf group add.
: gguf-group-add
    ( tensor expert set input input-offset output output-offset -- )
    0 0 gguf-grouped/add-record ;

\ Temporary gate-m used by gguf-group-pair-add.
0 value gguf-group-pair-add$gate-m

\ Temporary gate-kind used by gguf-group-pair-add.
0 value gguf-group-pair-add$gate-kind

\ gguf-grouped helper: gguf group pair add.
: gguf-group-pair-add
    {: | l-gate l-up l-expert l-set l-input l-input-offset l-output l-output-offset l-weights l-bytes l-k l-m l-kind l-gate-weights l-gate-bytes l-gate-k :}
    ( gate up expert set input input-offset output output-offset -- )
    to l-output-offset to l-output to l-input-offset to l-input to l-set to l-expert to l-up to l-gate 0 to l-weights 0 to l-bytes 0 to l-k 0 to l-m 0 to l-kind 0 to l-gate-weights 0 to l-gate-bytes 0 to l-gate-k 0 to
    gguf-group-pair-add$gate-m 0 to gguf-group-pair-add$gate-kind
    l-up l-expert l-set gguf-set-resident-matrix to l-kind to l-m to l-k to l-bytes to l-weights
    l-gate l-expert l-set gguf-set-resident-matrix to gguf-group-pair-add$gate-kind to gguf-group-pair-add$gate-m to l-gate-k to l-gate-bytes to l-gate-weights
    l-k l-gate-k <> l-m gguf-group-pair-add$gate-m <> or l-kind gguf-group-pair-add$gate-kind <> or l-bytes l-gate-bytes <> or
    s" grouped paired matrix mismatch" ?err
    l-gate l-expert l-set l-input l-input-offset l-output l-output-offset l-weights l-bytes gguf-grouped/add-record ;

\ Storage for group views.
create gguf-grouped/group-views 16 cells allot
gguf-grouped/group-views here over - volatile

\ Storage for group view count.
variable gguf-grouped/group-view-count

\ Discard process-local runtime state in saved images.
gguf-grouped/group-view-count cell volatile

\ gguf-grouped helper: release views.
: gguf-grouped/release-views
    0 gpu-unbind
    begin gguf-grouped/group-view-count @ while -1 gguf-grouped/group-view-count +!
    gguf-grouped/group-views gguf-grouped/group-view-count @ cells + @ gpu-free repeat ;

\ gguf-grouped helper: run bucket.
: gguf-grouped/run-bucket
    {: | l-kind l-paired l-offset l-used l-dest l-e l-view l-dual :}
    ( kind paired offset -- next-offset )
    to l-offset to l-paired to l-kind 0 to l-used 0 to l-dest 0 to l-e 0 to l-view 0 to l-dual
    0 to l-used gguf-grouped/table @ gpu-host drop l-offset + to l-dest
    gguf-grouped/count @ 0 ?do i gguf-grouped/record to l-e
    l-e 3 gguf-grouped/field @ l-kind = l-e 7 gguf-grouped/field @ l-paired = and if
    l-e l-dest l-used 32 * + 3 cells move
    l-e 5 gguf-grouped/field @ l-dest l-used 32 * + 3 cells + ! l-used 1+ to l-used
    then
    loop
    l-used if
    gguf-grouped/table @ l-offset l-used 32 * gpu-view to l-view
    l-view gguf-grouped/group-views gguf-grouped/group-view-count @ cells + ! 1 gguf-grouped/group-view-count +!
    false to l-dual l-paired if l-kind gguf-grouped/columns @ gguf-grouped/rows @ l-used gguf-paired-dual? to l-dual then
    l-kind gguf-grouped/columns @ gguf-grouped/rows @ l-paired if
    l-dual if grouped-swiglu-dual-code else grouped-swiglu-code then
    else grouped-gemv-shaped-code then gpu-kernel
    l-view gguf-grouped/columns @ gguf-grouped/rows @ l-kind gguf-grouped/pitch l-used
    l-dual if grouped-swiglu-dual-launch else grouped-gemv-launch then
    0 gpu-unbind
    then l-offset l-used 32 * + ;

\ gguf-grouped helper: run batch.
: gguf-grouped/run-batch
    {: | l-offset :}
    0 to l-offset gpu-batch-begin 0 to l-offset
    8 0 do gguf-grouped/formats i cells + @ false l-offset gguf-grouped/run-bucket to l-offset loop
    gguf-grouped/paired-count @ if 8 0 do gguf-grouped/formats i cells + @ true l-offset gguf-grouped/run-bucket to l-offset loop then
    gpu-batch-end ;

\ gguf-grouped helper: gguf group run.
: gguf-group-run
    gguf-grouped/count @ 0= s" empty grouped product" ?err
    0 gguf-grouped/group-view-count ! ['] gguf-grouped/run-batch catch >r
    r@ if gpu-batch-abort then
    gguf-grouped/release-views r> throw ;

