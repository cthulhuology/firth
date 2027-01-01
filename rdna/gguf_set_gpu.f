\ Firth port of rdna35/gguf_set_gpu.f.
\ Bounded on-demand GPU handoff for an owned GGUF set. One registered lease
\ retains its set; no GPU slot is allocated merely for indexing a tensor.
\ Requires gguf-set and HSA. Serial host/dispatch ownership matches hsa.f.
\ lease.
\ Lease: set, registered GPU owner, K, M, format, retained flag.
6 cells constant gguf-set-gpu//lease

\ gguf-set-gpu helper: field.
: gguf-set-gpu/field
    cells + ;

\ gguf-set-gpu helper: product matrix.
: gguf-set-gpu/product-matrix
    {: | l-i l-expert l-set :}
    ( i expert set -- host bytes K M kind )
    to l-set to l-expert to l-i
    l-i l-set gguf-set-tensor 5 cells + @ 1 = if
    l-expert s" vector product requires expert zero" ?err
    l-i l-set gguf-set-span l-i 0 l-set gguf-set-ne 1 l-i l-set gguf-set-type
    else l-i l-expert l-set gguf-set-matrix then ;

\ gguf-set-gpu helper: bounded matrix.
: gguf-set-gpu/bounded-matrix
    {: | l-host l-bytes l-k l-m l-kind :}
    ( i expert set -- host bytes K M kind )
    gguf-set-gpu/product-matrix to l-kind to l-m to l-k to l-bytes to l-host
    l-bytes $100000000 > s" matrix exceeds bounded GPU view; use CPU row gather" ?err
    l-host l-bytes l-k l-m l-kind ;

\ gguf-set-gpu helper: register matrix.
: gguf-set-gpu/register-matrix
    {: | l-i l-expert l-set l-lease l-host l-bytes :}
    ( i expert set lease -- )
    to l-lease to l-set to l-expert to l-i 0 to l-host 0 to l-bytes
    l-i l-expert l-set gguf-set-gpu/bounded-matrix l-lease 4 gguf-set-gpu/field ! l-lease 3 gguf-set-gpu/field ! l-lease 2 gguf-set-gpu/field ! to l-bytes to l-host
    l-set l-lease ! l-set gguf-set-retain true l-lease 5 gguf-set-gpu/field !
    l-host l-bytes gpu-lock l-lease cell+ ! ;

\ resident limit.
\ Resident single-session matrix owners. The optional excluded tensor stays
\ on the CPU row-gather path. Only complete interior pages are omitted.
128 constant gguf-set-gpu/resident-limit

\ Storage for resident owners.
create gguf-set-gpu/resident-owners gguf-set-gpu/resident-limit cells allot
gguf-set-gpu/resident-owners here over - volatile

\ Storage for resident count.
variable gguf-set-gpu/resident-count

\ Discard process-local runtime state in saved images.
gguf-set-gpu/resident-count cell volatile

\ Storage for resident set.
variable gguf-set-gpu/resident-set

\ Discard process-local runtime state in saved images.
gguf-set-gpu/resident-set cell volatile

\ Storage for resident alias.
variable gguf-set-gpu/resident-alias

\ Discard process-local runtime state in saved images.
gguf-set-gpu/resident-alias cell volatile

\ Storage for resident busy.
variable gguf-set-gpu/resident-busy

\ Discard process-local runtime state in saved images.
gguf-set-gpu/resident-busy cell volatile

\ Storage for excluded start.
variable gguf-set-gpu/excluded-start

\ Discard process-local runtime state in saved images.
gguf-set-gpu/excluded-start cell volatile

\ Storage for excluded end.
variable gguf-set-gpu/excluded-end

\ Discard process-local runtime state in saved images.
gguf-set-gpu/excluded-end cell volatile

\ Storage for resident lease.
create gguf-set-gpu/resident-lease gguf-set-gpu//lease allot
gguf-set-gpu/resident-lease here over - volatile

\ gguf-set-gpu helper: register span.
: gguf-set-gpu/register-span
    ( host bytes -- )
    dup 0= if 2drop exit then
    gguf-set-gpu/resident-count @ gguf-set-gpu/resident-limit >= s" resident mapping capacity" ?err
    gpu-lock gguf-set-gpu/resident-owners gguf-set-gpu/resident-count @ cells + ! 1 gguf-set-gpu/resident-count +! ;

\ gguf-set-gpu helper: register map.
: gguf-set-gpu/register-map
    {: | l-host l-bytes l-first l-last :}
    ( -- )
    gguf-mapping to l-bytes to l-host 0 to l-first 0 to l-last
    gguf-set-gpu/excluded-start @ l-host max to l-first gguf-set-gpu/excluded-end @ l-host l-bytes + min to l-last
    l-first l-last < if
    l-host l-first l-host - gguf-set-gpu/register-span l-last l-host l-bytes + l-last - gguf-set-gpu/register-span
    else l-host l-bytes gguf-set-gpu/register-span then ;

\ gguf-set-gpu helper: resident matrix.
: gguf-set-gpu/resident-matrix
    {: | l-tensor l-expert l-set l-host l-bytes l-k l-m l-kind l-owner l-start l-length :}
    ( i expert set -- lease )
    to l-set to l-expert to l-tensor 0 to l-host 0 to l-bytes 0 to l-k 0 to l-m 0 to l-kind 0 to l-owner 0 to l-start 0 to l-length
    l-set gguf-set-gpu/resident-set @ <> s" wrong resident GGUF set" ?err
    gguf-set-gpu/resident-busy @ s" resident matrix already in use" ?err
    l-tensor l-expert l-set gguf-set-gpu/bounded-matrix to l-kind to l-m to l-k to l-bytes to l-host
    gguf-set-gpu/resident-count @ 0 ?do gguf-set-gpu/resident-owners i cells + @ to l-owner
    l-owner gpu-host-span to l-length to l-start
    l-host l-start >= if l-host l-start - l-length <= if
    l-bytes l-length l-host l-start - - <= if
    l-owner l-host l-start - l-bytes gguf-set-gpu/resident-alias @ gpu-alias!
    l-set gguf-set-gpu/resident-lease ! gguf-set-gpu/resident-alias @ gguf-set-gpu/resident-lease cell+ !
    l-k gguf-set-gpu/resident-lease 2 gguf-set-gpu/field ! l-m gguf-set-gpu/resident-lease 3 gguf-set-gpu/field ! l-kind gguf-set-gpu/resident-lease 4 gguf-set-gpu/field !
    true gguf-set-gpu/resident-busy ! gguf-set-gpu/resident-lease unloop exit
    then
    then then
    loop true s" matrix outside resident weight mappings" ?err 0 ;

\ gguf-set-gpu helper: gguf set resident?.
: gguf-set-resident?
    ( set -- flag ) gguf-set-gpu/resident-set @ = ;

\ gguf-set-gpu helper: gguf set resident matrix.
: gguf-set-resident-matrix
    {: | l-tensor l-expert l-set l-host l-bytes l-k l-m l-kind l-owner l-start l-length :}
    ( tensor expert set -- address bytes K M kind )
    to l-set to l-expert to l-tensor 0 to l-host 0 to l-bytes 0 to l-k 0 to l-m 0 to l-kind 0 to l-owner 0 to l-start 0 to l-length
    l-set gguf-set-gpu/resident-set @ <> s" grouped product needs resident set" ?err
    l-tensor l-expert l-set gguf-set-gpu/bounded-matrix to l-kind to l-m to l-k to l-bytes to l-host
    gguf-set-gpu/resident-count @ 0 ?do gguf-set-gpu/resident-owners i cells + @ to l-owner
    l-owner gpu-host-span to l-length to l-start
    l-host l-start >= if l-host l-start - l-length <= if l-bytes l-length l-host l-start - - <= if
    l-owner gpu-address drop l-host l-start - + l-bytes l-k l-m l-kind unloop exit
    then then then
    loop true s" grouped matrix outside resident mappings" ?err 0 0 0 0 0 ;

\ gguf-set-gpu helper: gguf set resident close.
: gguf-set-resident-close
    gguf-set-gpu/resident-busy @ s" resident matrix still leased" ?err
    gguf-set-gpu/resident-alias @ ?dup if gpu-free 0 gguf-set-gpu/resident-alias ! then
    begin gguf-set-gpu/resident-count @ while -1 gguf-set-gpu/resident-count +!
    gguf-set-gpu/resident-owners gguf-set-gpu/resident-count @ cells + @ gpu-free repeat
    gguf-set-gpu/resident-set @ ?dup if gguf-set-release 0 gguf-set-gpu/resident-set ! then ;

\ gguf-set-gpu helper: gguf set resident open.
: gguf-set-resident-open
    {: | l-set l-excluded l-a l-n :}
    ( set excluded-tensor|-1 -- )
    to l-excluded to l-set 0 to l-a 0 to l-n
    gguf-set-gpu/resident-set @ s" resident GGUF set already open" ?err
    0 gguf-set-gpu/excluded-start ! 0 gguf-set-gpu/excluded-end !
    l-excluded -1 <> if l-excluded l-set gguf-set-span to l-n to l-a
    l-a 4095 + -4096 and gguf-set-gpu/excluded-start ! l-a l-n + -4096 and gguf-set-gpu/excluded-end ! then
    l-set gguf-set-retain l-set gguf-set-gpu/resident-set !
    l-set gguf-set-shards 0 ?do l-set @ i cells + @ ['] gguf-set-gpu/register-map gguf-with loop
    gguf-set-gpu/resident-count @ 0= s" no resident model weights" ?err
    gguf-set-gpu/resident-owners @ 0 0 gpu-view gguf-set-gpu/resident-alias ! ;

\ Stage a packed expert matrix into an independent owned GPU buffer. The
\ returned handle survives closing the set; callers free it through gpu-free.
\ gguf-set-gpu helper: gguf set stage matrix.
: gguf-set-stage-matrix
    {: | l-host l-bytes l-k l-m l-kind :}
    ( i expert set -- handle K M kind )
    gguf-set-gpu/bounded-matrix to l-kind to l-m to l-k to l-bytes to l-host
    l-bytes gpu-buffer dup >r gpu-host drop l-host swap l-bytes move r> l-k l-m l-kind ;

\ Register only the selected bounded matrix span, preserving the GPU alias.
\ Failed registration unwinds both the set borrow and the lease allocation.
\ gguf-set-gpu helper: gguf set lock matrix.
: gguf-set-lock-matrix
    {: | l-i l-expert l-set l-lease l-error :}
    ( i expert set -- lease )
    gguf-set-gpu/resident-set @ if gguf-set-gpu/resident-matrix exit then
    to l-set to l-expert to l-i 0 to l-lease 0 to l-error gguf-set-gpu//lease allocate throw dup gguf-set-gpu//lease erase to l-lease
    l-i l-expert l-set l-lease ['] gguf-set-gpu/register-matrix catch ?dup if
    to l-error 2drop 2drop l-lease 5 gguf-set-gpu/field @ if l-set gguf-set-release then
    l-lease free throw l-error throw
    then l-lease ;

\ Returns the read-only GPU owner plus its checked matrix metadata. Use this
\ owner directly, or create ordinary gpu-view children when reusing one span.
\ gguf-set-gpu helper: gguf set lease.
: gguf-set-lease
    {: | l-lease :}
    ( lease -- owner K M kind )
    to l-lease l-lease cell+ @ l-lease 2 gguf-set-gpu/field @ l-lease 3 gguf-set-gpu/field @ l-lease 4 gguf-set-gpu/field @ ;

\ Bound owners/live children reject before the set borrow is released. Unbind
\ and free children, then retry; closing the set first is never allowed.
\ gguf-set-gpu helper: gguf set unlock matrix.
: gguf-set-unlock-matrix
    ( lease -- )
    dup gguf-set-gpu/resident-lease = gguf-set-gpu/resident-set @ 0<> and if
    drop gguf-set-gpu/resident-busy @ 0= s" resident matrix not leased" ?err
    gguf-set-gpu/resident-alias @ gpu-unbound? 0= s" resident matrix still in use" ?err
    false gguf-set-gpu/resident-busy ! exit
    then
    dup cell+ @ gpu-free dup @ gguf-set-release free throw ;

