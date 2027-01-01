\ Firth port of rdna35/gpu_static.f.
\ One retained model workspace. Load-time capture assigns every fixed-size
\ temporary its own aligned region; replay only selects existing handles.
\ No physical storage, registry records or mappings change during a step.
\ limit.
3072 constant gpu-static/limit

\ alias limit.
64 constant gpu-static/alias-limit

\ entry.
4 cells constant gpu-static//entry

\ Storage for entries.
create gpu-static/entries gpu-static/limit gpu-static//entry * allot
gpu-static/entries here over - volatile

\ Storage for slots.
create gpu-static/slots 4096 cells allot
gpu-static/slots here over - volatile

\ Storage for aliases.
create gpu-static/aliases gpu-static/alias-limit cells allot
gpu-static/aliases here over - volatile

\ Storage for alias live.
create gpu-static/alias-live gpu-static/alias-limit cells allot
gpu-static/alias-live here over - volatile

\ Storage for arena.
variable gpu-static/arena

\ Discard process-local runtime state in saved images.
gpu-static/arena cell volatile

\ Storage for arena bytes.
variable gpu-static/arena-bytes

\ Discard process-local runtime state in saved images.
gpu-static/arena-bytes cell volatile

\ Storage for used.
variable gpu-static/used

\ Discard process-local runtime state in saved images.
gpu-static/used cell volatile

\ Storage for count.
variable gpu-static/count

\ Discard process-local runtime state in saved images.
gpu-static/count cell volatile

\ Storage for cursor.
variable gpu-static/cursor

\ Discard process-local runtime state in saved images.
gpu-static/cursor cell volatile

\ Storage for mode.
variable gpu-static/mode

\ Discard process-local runtime state in saved images.
gpu-static/mode cell volatile

\ Storage for live count.
variable gpu-static/live-count

\ Discard process-local runtime state in saved images.
gpu-static/live-count cell volatile

\ gpu-static helper: entry.
: gpu-static/entry
    gpu-static//entry * gpu-static/entries + ;

\ gpu-static helper: align256.
: gpu-static/align256
    255 + -256 and ;

\ gpu-static helper: slot.
: gpu-static/slot
    gpu-handle-slot cells gpu-static/slots + ;

\ gpu-static helper: acquire buffer.
: gpu-static/acquire-buffer
    {: | l-bytes l-e l-handle :}
    ( bytes -- handle )
    to l-bytes 0 to l-e 0 to l-handle
    gpu-static/mode @ 0= if l-bytes gpu-buffer-base exit then
    gpu-static/mode @ 1 = if
    gpu-static/count @ gpu-static/limit >= s" static workspace handle capacity" ?err
    gpu-static/used @ l-bytes gpu-static/align256 + gpu-static/arena-bytes @ > s" static workspace byte capacity" ?err
    gpu-static/arena @ gpu-static/used @ l-bytes gpu-view-base to l-handle
    gpu-static/count @ gpu-static/entry to l-e l-handle l-e ! l-bytes l-e cell+ ! false l-e 2 cells + !
    gpu-static/used @ l-e 3 cells + ! l-bytes gpu-static/align256 gpu-static/used +!
    gpu-static/count @ 1+ l-handle gpu-static/slot ! 1 gpu-static/count +!
    else
    gpu-static/cursor @ gpu-static/count @ >= s" unexpected static workspace allocation" ?err
    gpu-static/cursor @ gpu-static/entry to l-e
    l-e cell+ @ l-bytes <> s" static workspace allocation size changed" ?err
    l-e @ to l-handle
    then
    l-e 2 cells + @ s" static workspace buffer still live" ?err
    true l-e 2 cells + ! 1 gpu-static/live-count +! 1 gpu-static/cursor +! l-handle ;

\ gpu-static helper: acquire view.
: gpu-static/acquire-view
    {: | l-parent l-offset l-bytes l-handle :}
    ( parent offset bytes -- handle )
    to l-bytes to l-offset to l-parent 0 to l-handle
    gpu-static/mode @ 0= if l-parent l-offset l-bytes gpu-view-base exit then
    gpu-static/alias-limit 0 do gpu-static/alias-live i cells + @ 0= if
    gpu-static/aliases i cells + @ to l-handle l-parent l-offset l-bytes l-handle gpu-alias!
    true gpu-static/alias-live i cells + ! l-handle unloop exit
    then loop true s" static alias capacity" ?err 0 ;

\ gpu-static helper: release.
: gpu-static/release
    {: | l-handle l-id l-e :}
    ( handle -- )
    to l-handle 0 to l-id 0 to l-e
    gpu-static/mode @ 0= if l-handle gpu-free-base exit then
    l-handle gpu-static/slot @ to l-id
    l-id 0= s" unexpected release outside static workspace" ?err
    l-handle gpu-unbound? 0= s" static workspace handle still in use" ?err
    l-id 0> if
    l-id 1- gpu-static/entry to l-e l-e @ l-handle <> s" stale static workspace handle" ?err
    l-e 2 cells + @ 0= s" duplicate static workspace release" ?err
    false l-e 2 cells + ! -1 gpu-static/live-count +!
    else
    l-id negate 1- to l-id gpu-static/alias-live l-id cells + @ 0= s" duplicate static alias release" ?err
    gpu-static/arena @ 0 0 l-handle gpu-alias! false gpu-static/alias-live l-id cells + !
    then ;

['] gpu-static/acquire-buffer is gpu-buffer
['] gpu-static/acquire-view is gpu-view
['] gpu-static/release is gpu-free

\ gpu-static helper: gpu static active?.
: gpu-static-active?
    gpu-static/mode @ 0<> ;

\ gpu-static helper: gpu static initializing?.
: gpu-static-initializing?
    gpu-static/mode @ 2 <> ;

\ gpu-static helper: gpu static stats.
: gpu-static-stats
    ( -- bytes handles ) gpu-static/used @ gpu-static/count @ ;

\ gpu-static helper: gpu static open.
: gpu-static-open
    ( bytes -- )
    gpu-static/arena @ s" static workspace already open" ?err
    dup gpu-static/arena-bytes ! gpu-buffer-base gpu-static/arena !
    gpu-static/entries gpu-static/limit gpu-static//entry * erase gpu-static/slots 4096 cells erase
    gpu-static/aliases gpu-static/alias-limit cells erase gpu-static/alias-live gpu-static/alias-limit cells erase
    0 gpu-static/used ! 0 gpu-static/count ! 0 gpu-static/cursor ! 0 gpu-static/live-count !
    gpu-static/alias-limit 0 do gpu-static/arena @ 0 0 gpu-view-base dup gpu-static/aliases i cells + !
    i 1+ negate swap gpu-static/slot ! loop 1 gpu-static/mode ! ;

\ gpu-static helper: gpu static begin.
: gpu-static-begin
    gpu-static/mode @ 2 = if gpu-static/live-count @ s" static workspace temporaries leaked" ?err 0 gpu-static/cursor ! then ;

\ gpu-static helper: gpu static end.
: gpu-static-end
    gpu-static/mode @ if
    gpu-static/live-count @ s" static workspace temporaries leaked" ?err
    gpu-static/alias-limit 0 do gpu-static/alias-live i cells + @ s" static workspace alias leaked" ?err loop
    gpu-static/cursor @ gpu-static/count @ <> s" static workspace execution changed" ?err
    then ;

\ A consume-only step may omit a known terminal allocation suffix. It must
\ reach the captured prefix exactly, with every logical buffer/view released.
\ gpu-static helper: gpu static position.
: gpu-static-position
    gpu-static/cursor @ ;

\ gpu-static helper: gpu static skip tail.
: gpu-static-skip-tail
    ( expected-prefix -- )
    gpu-static/mode @ 2 <> s" static tail skip requires sealed workspace" ?err
    gpu-static/cursor @ <> s" static output prefix changed" ?err
    gpu-static/live-count @ s" static output prefix still live" ?err
    gpu-static/alias-limit 0 do gpu-static/alias-live i cells + @ s" static output alias still live" ?err loop
    gpu-static/count @ gpu-static/cursor ! ;

\ Reuse a load-time captured, allocation-balanced region in a different graph
\ schedule. Every entry keeps its original address and immutable constants.
\ gpu-static helper: gpu static range begin.
: gpu-static-range-begin
    ( first -- )
    gpu-static/mode @ 2 <> s" static range requires sealed workspace" ?err
    dup 0 gpu-static/count @ 1+ within 0= s" invalid static range start" ?err
    gpu-static/live-count @ s" static range begins with live temporaries" ?err
    gpu-static/alias-limit 0 do gpu-static/alias-live i cells + @ s" static range begins with live alias" ?err loop gpu-static/cursor ! ;

\ gpu-static helper: gpu static range end.
: gpu-static-range-end
    ( last -- )
    gpu-static/mode @ 2 <> s" static range requires sealed workspace" ?err
    gpu-static/cursor @ <> s" static range allocation sequence changed" ?err
    gpu-static/live-count @ s" static range leaked temporaries" ?err
    gpu-static/alias-limit 0 do gpu-static/alias-live i cells + @ s" static range leaked alias" ?err loop
    gpu-static/count @ gpu-static/cursor ! ;

\ gpu-static helper: gpu static seal.
: gpu-static-seal
    gpu-static-end 2 gpu-static/mode ! ;

\ gpu-static helper: gpu static close.
: gpu-static-close
    \ Idle/unbound checks happen before any release; timeouts must retain owners.
    gpu-static/arena @ if
    gpu-static/alias-limit 0 do gpu-static/aliases i cells + @ ?dup if gpu-unbound? 0= s" static alias in use" ?err then loop
    gpu-static/count @ 0 ?do i gpu-static/entry @ gpu-unbound? 0= s" static temporary in use" ?err loop
    0 gpu-static/mode !
    gpu-static/alias-limit 0 do gpu-static/aliases i cells + @ ?dup if gpu-free-base 0 gpu-static/aliases i cells + ! then loop
    gpu-static/count @ 0 ?do i gpu-static/entry @ gpu-free-base loop
    gpu-static/arena @ gpu-free-base 0 gpu-static/arena ! 0 gpu-static/count ! 0 gpu-static/used ! 0 gpu-static/live-count !
    then ;

