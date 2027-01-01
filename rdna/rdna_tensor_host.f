\ Firth port of rdna35/rdna_tensor_host.f.
\ Shared checked host-side tensor spans; no GGUF/model or allocation policy.
\ Load hsa.f first. Per-view device offsets are u32, base pointers are u64.
\ rdna-tensor-host helper: tensor u32?.
: tensor-u32?
    ( n -- n ) dup 0< over $ffffffff > or s" tensor field exceeds u32" ?err ;

\ rdna-tensor-host helper: tensor count?.
: tensor-count?
    ( n -- n ) tensor-u32? dup 0= s" tensor dimension is zero" ?err ;

\ rdna-tensor-host helper: tensor byte product.
: tensor-byte-product
    {: | l-count l-stride :}
    ( count stride -- bytes )
    to l-stride to l-count
    l-count tensor-count? drop l-stride tensor-count? drop
    l-count $100000000 l-stride / > s" tensor span exceeds u32 offsets" ?err l-count l-stride * ;

\ rdna-tensor-host helper: tensor buffer check.
: tensor-buffer-check
    {: | l-handle l-bytes l-writable l-address l-capacity :}
    ( handle bytes writable? -- )
    2 pick gpu-address to l-capacity to l-address to l-writable to l-bytes to l-handle
    l-bytes 0< l-bytes l-capacity > or s" short tensor buffer" ?err
    l-address 3 and s" tensor address must be DWORD aligned" ?err
    l-handle gpu-access 1 and 0= s" tensor buffer is not GPU readable" ?err
    l-writable if l-handle gpu-access 2 and 0= s" tensor output is read-only" ?err then ;

\ rdna-tensor-host helper: tensor overlap?.
: tensor-overlap?
    {: | l-b l-bn l-a l-an :}
    ( a b -- flag )
    gpu-address rot gpu-address to l-an to l-a to l-bn to l-b
    l-a l-b l-bn + u< l-b l-a l-an + u< and ;

\ rdna-tensor-host helper: tensor disjoint.
: tensor-disjoint
    ( a b -- ) tensor-overlap? s" tensor buffers overlap" ?err ;

\ Positive normal FP32 only, for RoPE base/factors and attention scale.
\ rdna-tensor-host helper: tensor positive f32?.
: tensor-positive-f32?
    ( bits -- flag )
    dup $80000000 and 0= over $7f800000 and $7f800000 < and
    swap $7fffffff and $00800000 >= and ;

