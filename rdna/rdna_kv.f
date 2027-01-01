\ Firth port of rdna35/rdna_kv.f.
\ Append aliases are retained with the cache and rebound between idle steps.
\ FP32 token-major K/V storage and transactional one-token GPU append.
\ Load tensor_host and rdna_tensor first. Records are owned Forth pointers;
\ buffers use the existing HSA handle registry and serial completion contract.
\ cache magic.
$4b564331 constant rdna-kv/cache-magic

\ cache.
10 cells constant rdna-kv//cache

\ Storage for creating.
variable rdna-kv/creating

\ Discard process-local runtime state in saved images.
rdna-kv/creating cell volatile

\ Storage for appending.
variable rdna-kv/appending

\ Discard process-local runtime state in saved images.
rdna-kv/appending cell volatile

\ Storage for source k.
variable rdna-kv/source-k

\ Discard process-local runtime state in saved images.
rdna-kv/source-k cell volatile

\ Storage for source v.
variable rdna-kv/source-v

\ Discard process-local runtime state in saved images.
rdna-kv/source-v cell volatile

\ Storage for target k.
variable rdna-kv/target-k

\ Discard process-local runtime state in saved images.
rdna-kv/target-k cell volatile

\ Storage for target v.
variable rdna-kv/target-v

\ Discard process-local runtime state in saved images.
rdna-kv/target-v cell volatile

\ rdna-kv helper: cache?.
: rdna-kv/cache?
    ( cache -- cache ) dup @ rdna-kv/cache-magic <> s" invalid KV cache record" ?err ;

\ rdna-kv helper: slot.
: rdna-kv/slot
    ( cache index -- address ) cells + ;

\ rdna-kv helper: token bytes.
: rdna-kv/token-bytes
    ( cache -- bytes ) dup cell+ @ swap 2 rdna-kv/slot @ * 4 * ;

\ Both FP32 cache rows are copied in one dispatch, with no arithmetic.
\ rdna-kv helper: append code base.
: rdna-kv/append-code-base
    ( -- elf bytes )
    reset-code flow-reset 4 0 0 s-load-b64, 6 0 8 s-load-b64,
    8 0 16 s-load-b64, 10 0 24 s-load-b64, 12 0 48 s-load-b32, wait-scalar,
    1 2 v-mov, 1 133 1 24 vop2, 1 257 0 37 vop2,
    12 1 v-index-below, 26 wave-mask, 2 130 1 24 vop2,
    3 2 4 0 global-load-b32, 4 2 6 0 global-load-b32, wait-loads,
    2 3 8 0 global-store-b32, 2 4 10 0 global-store-b32,
    26 wave-restore, wait-stores, endpgm, flow-resolve elf-defaults 8 elf-vgprs !
    code@ 128 make-code-object ;

\ rdna-kv helper: append code.
: rdna-kv/append-code
    0 0 0 0 ['] rdna-kv/append-code-base prepared-code ;

\ rdna-kv helper: allocate buffers.
: rdna-kv/allocate-buffers
    rdna-kv/creating @ 7 rdna-kv/slot @ gpu-buffer rdna-kv/creating @ 5 rdna-kv/slot !
    rdna-kv/creating @ 7 rdna-kv/slot @ gpu-buffer rdna-kv/creating @ 6 rdna-kv/slot !
    rdna-kv/creating @ 5 rdna-kv/slot @ 0 0 gpu-view rdna-kv/creating @ 8 rdna-kv/slot !
    rdna-kv/creating @ 6 rdna-kv/slot @ 0 0 gpu-view rdna-kv/creating @ 9 rdna-kv/slot !
    rdna-kv/append-code gpu-kernel ;

\ rdna-kv helper: release views.
: rdna-kv/release-views
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind 24 gpu-unbind
    0 rdna-kv/target-k ! 0 rdna-kv/target-v ! ;

\ rdna-kv helper: cache size.
: rdna-kv/cache-size
    {: | l-dim l-heads l-capacity :}
    ( dim heads capacity -- bytes )
    to l-capacity to l-heads to l-dim
    l-dim tensor-count? drop l-heads tensor-count? drop l-capacity tensor-count? drop
    l-dim 4 tensor-byte-product l-heads swap tensor-byte-product
    l-capacity swap tensor-byte-product ;

\ rdna-kv helper: kv length.
: kv-length
    ( cache -- tokens ) rdna-kv/cache? 4 rdna-kv/slot @ ;

\ rdna-kv helper: kv capacity.
: kv-capacity
    ( cache -- tokens ) rdna-kv/cache? 3 rdna-kv/slot @ ;

\ rdna-kv helper: kv dimension.
: kv-dimension
    ( cache -- n ) rdna-kv/cache? cell+ @ ;

\ rdna-kv helper: kv heads.
: kv-heads
    ( cache -- n ) rdna-kv/cache? 2 rdna-kv/slot @ ;

\ rdna-kv helper: kv keys.
: kv-keys
    ( cache -- handle ) rdna-kv/cache? 5 rdna-kv/slot @ ;

\ rdna-kv helper: kv values.
: kv-values
    ( cache -- handle ) rdna-kv/cache? 6 rdna-kv/slot @ ;

\ Each record owns separate K/V allocations. No ring eviction or automatic
\ growth: capacity is explicit and a full append fails before touching memory.
\ rdna-kv helper: kv create.
: kv-create
    {: | l-dim l-heads l-capacity l-bytes :}
    ( head-dim KV-heads token-capacity -- cache )
    3dup rdna-kv/cache-size to l-bytes to l-capacity to l-heads to l-dim
    rdna-kv//cache allocate throw dup rdna-kv//cache erase rdna-kv/creating !
    rdna-kv/cache-magic rdna-kv/creating @ ! l-dim rdna-kv/creating @ cell+ ! l-heads rdna-kv/creating @ 2 rdna-kv/slot !
    l-capacity rdna-kv/creating @ 3 rdna-kv/slot ! l-bytes rdna-kv/creating @ 7 rdna-kv/slot !
    ['] rdna-kv/allocate-buffers catch ?dup if
    >r rdna-kv/creating @ 8 rdna-kv/slot @ ?dup if gpu-free then rdna-kv/creating @ 9 rdna-kv/slot @ ?dup if gpu-free then
    rdna-kv/creating @ 5 rdna-kv/slot @ ?dup if gpu-free then rdna-kv/creating @ 6 rdna-kv/slot @ ?dup if gpu-free then
    rdna-kv/creating @ free throw
    0 rdna-kv/creating ! r> throw then
    rdna-kv/creating @ 0 rdna-kv/creating ! ;

\ Reset visibility only. Old data remains physically present, but attention
\ receives the new length and cannot read those stale tokens through this API.
\ rdna-kv helper: kv reset.
: kv-reset
    ( cache -- ) rdna-kv/cache? 0 swap 4 rdna-kv/slot ! ;

\ rdna-kv helper: append worker.
: rdna-kv/append-worker
    {: | l-cache l-bytes :}
    rdna-kv/appending @ dup rdna-kv/token-bytes to l-bytes to l-cache
    l-cache 8 rdna-kv/slot @ rdna-kv/target-k ! l-cache kv-keys l-cache kv-length l-bytes * l-bytes rdna-kv/target-k @ gpu-alias!
    l-cache 9 rdna-kv/slot @ rdna-kv/target-v ! l-cache kv-values l-cache kv-length l-bytes * l-bytes rdna-kv/target-v @ gpu-alias!
    rdna-kv/append-code gpu-kernel
    rdna-kv/source-k @ 0 gpu-bind rdna-kv/source-v @ 8 gpu-bind rdna-kv/target-k @ 16 gpu-bind rdna-kv/target-v @ 24 gpu-bind
    l-bytes 4 / gpu-arguments 48 + l! l-bytes 4 / 31 + 32 / 32 * 1 gpu-dispatch ;

\ Source K must already be rotated; V is unrotated. Both source spans are
\ validated BEFORE either dispatch. Length advances only after both copies
\ complete. An interrupted append leaves its slot invisible until overwritten.
\ This loads the paired-copy kernel and releases argument slots 0/8/16/24;
\ callers reload/rebind their next kernel as with other serial tensor builders.
\ rdna-kv helper: kv append.
: kv-append
    {: | l-cache :}
    ( K-source V-source cache -- )
    rdna-kv/cache? rdna-kv/appending ! rdna-kv/source-v ! rdna-kv/source-k !
    rdna-kv/appending @ to l-cache
    l-cache kv-length l-cache kv-capacity >= s" KV cache is full" ?err
    rdna-kv/source-k @ l-cache rdna-kv/token-bytes false tensor-buffer-check
    rdna-kv/source-v @ l-cache rdna-kv/token-bytes false tensor-buffer-check
    l-cache kv-keys l-cache 7 rdna-kv/slot @ true tensor-buffer-check
    l-cache kv-values l-cache 7 rdna-kv/slot @ true tensor-buffer-check
    rdna-kv/source-k @ l-cache kv-keys tensor-disjoint rdna-kv/source-k @ l-cache kv-values tensor-disjoint
    rdna-kv/source-v @ l-cache kv-keys tensor-disjoint rdna-kv/source-v @ l-cache kv-values tensor-disjoint
    0 rdna-kv/target-k ! 0 rdna-kv/target-v !
    ['] rdna-kv/append-worker catch >r rdna-kv/release-views r> throw
    1 l-cache 4 rdna-kv/slot +! ;

\ Call after unbinding any attention arguments referring to the owned buffers.
\ As with gpu-free, bound buffers refuse destruction. Completed frees are
\ recorded immediately so a later failure cannot make a retry double-free.
\ rdna-kv helper: kv destroy.
: kv-destroy
    {: | l-cache :}
    ( cache -- )
    rdna-kv/cache? to l-cache
    l-cache 8 rdna-kv/slot @ ?dup if gpu-free 0 l-cache 8 rdna-kv/slot ! then
    l-cache 9 rdna-kv/slot @ ?dup if gpu-free 0 l-cache 9 rdna-kv/slot ! then
    l-cache 5 rdna-kv/slot @ ?dup if gpu-free 0 l-cache 5 rdna-kv/slot ! then
    l-cache 6 rdna-kv/slot @ ?dup if gpu-free 0 l-cache 6 rdna-kv/slot ! then
    0 l-cache ! l-cache free throw ;

