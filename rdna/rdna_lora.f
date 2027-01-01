\ Firth port of rdna35/rdna_lora.f.
\ Reusable packed-matrix runtime LoRA: Y += scale * B * (A * X).
\ A[R,K], B[M,R], FP32 X[K]/Y[M]; matrices may be F32/F16/BF16/Q8_0.
\ This module owns scratch and cached native ELF, independent of GGUF/models.
\ Requires the tensor emitters, host span checks and an open HSA context.
\ Storage for kernels.
create rdna-lora/kernels 26 2* cells allot rdna-lora/kernels 26 2* cells erase
rdna-lora/kernels here over - volatile

\ Storage for rank buffer.
variable rdna-lora/rank-buffer

\ Discard process-local runtime state in saved images.
rdna-lora/rank-buffer cell volatile

\ Storage for delta buffer.
variable rdna-lora/delta-buffer

\ Discard process-local runtime state in saved images.
rdna-lora/delta-buffer cell volatile

\ Storage for scale buffer.
variable rdna-lora/scale-buffer

\ Discard process-local runtime state in saved images.
rdna-lora/scale-buffer cell volatile

\ Storage for rank capacity.
variable rdna-lora/rank-capacity

\ Discard process-local runtime state in saved images.
rdna-lora/rank-capacity cell volatile

\ Storage for row capacity.
variable rdna-lora/row-capacity

\ Discard process-local runtime state in saved images.
rdna-lora/row-capacity cell volatile

\ Storage for scale count.
variable rdna-lora/scale-count

\ Discard process-local runtime state in saved images.
rdna-lora/scale-count cell volatile

\ Storage for active.
variable rdna-lora/active

\ Discard process-local runtime state in saved images.
rdna-lora/active cell volatile

\ Storage for scale bits.
create rdna-lora/scale-bits 8 allot
rdna-lora/scale-bits here over - volatile

\ Storage for previous scale.
create rdna-lora/previous-scale 8 allot
rdna-lora/previous-scale here over - volatile

\ rdna-lora helper: unbind.
: rdna-lora/unbind
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind 24 gpu-unbind ;

\ rdna-lora helper: row bytes.
: rdna-lora/row-bytes
    ( K type -- bytes ) case
    0 of 4 tensor-byte-product endof 1 of 2 tensor-byte-product endof
    30 of 2 tensor-byte-product endof
    8 of dup 31 and s" incomplete LoRA Q8 row" ?err 32 / 34 tensor-byte-product endof
    true s" unsupported LoRA matrix type" ?err 0 swap endcase ;

\ rdna-lora helper: kind.
: rdna-lora/kind
    ( type -- operation ) case
    0 of tensor-gemv-f32 endof 1 of tensor-gemv-f16 endof
    30 of tensor-gemv-bf16 endof 8 of tensor-gemv-q8 endof
    true s" unsupported LoRA matrix type" ?err 0 swap endcase ;

\ rdna-lora helper: compile one.
: rdna-lora/compile-one
    {: | l-op l-a l-n :}
    ( operation -- )
    dup tensor-code to l-n to l-a to l-op l-n allocate throw dup rdna-lora/kernels l-op 2* cells + !
    l-a swap l-n move l-n rdna-lora/kernels l-op 2* cells + cell+ ! ;

\ rdna-lora helper: select kernel.
: rdna-lora/select-kernel
    ( op -- ) dup tensor-select 2* cells rdna-lora/kernels + dup @ swap cell+ @ gpu-kernel ;

\ rdna-lora helper: product.
: rdna-lora/product
    {: | l-a l-x l-y l-k l-m l-type :}
    ( A X Y K M type -- )
    to l-type to l-m to l-k to l-y to l-x to l-a l-type rdna-lora/kind rdna-lora/select-kernel l-a l-x l-y tensor-buffers
    l-k l-m 1 l-k l-type rdna-lora/row-bytes l-k 4 * l-m 4 * tensor-gemv-layout tensor-run ;

\ rdna-lora helper: binary.
: rdna-lora/binary
    {: | l-a l-b l-y l-m l-op :}
    ( A B Y M op -- )
    to l-op to l-m to l-y to l-b to l-a l-op rdna-lora/select-kernel l-a l-b l-y tensor-buffers
    l-m 1 l-m 4 * dup tensor-layout l-m 4 * tensor-b-pitch! tensor-run ;

\ Refill shared scale storage only when FP32 bits change. This keeps constant
\ alpha/rank adapters from rebuilding identical vectors for every projection.
\ rdna-lora helper: prepare scale.
: rdna-lora/prepare-scale
    rdna-lora/scale-bits u32-field@ rdna-lora/previous-scale u32-field@ <> rdna-lora/scale-count @ 0= or if
    rdna-lora/scale-buffer @ gpu-host drop rdna-lora/row-capacity @ 0 do rdna-lora/scale-bits u32-field@ over i 4 * + l! loop drop
    rdna-lora/scale-bits u32-field@ rdna-lora/previous-scale l! rdna-lora/row-capacity @ rdna-lora/scale-count ! then ;

\ rdna-lora helper: lora compute close.
: lora-compute-close
    rdna-lora/unbind rdna-lora/rank-buffer @ ?dup if gpu-free 0 rdna-lora/rank-buffer ! then
    rdna-lora/delta-buffer @ ?dup if gpu-free 0 rdna-lora/delta-buffer ! then
    rdna-lora/scale-buffer @ ?dup if gpu-free 0 rdna-lora/scale-buffer ! then
    26 0 do rdna-lora/kernels i 2* cells + @ ?dup if free throw 0 rdna-lora/kernels i 2* cells + ! then loop
    false rdna-lora/active ! 0 rdna-lora/scale-count ! ;

\ rdna-lora helper: allocate compute.
: rdna-lora/allocate-compute
    rdna-lora/rank-capacity @ 4 tensor-byte-product gpu-buffer rdna-lora/rank-buffer !
    rdna-lora/row-capacity @ 4 tensor-byte-product dup gpu-buffer rdna-lora/delta-buffer ! gpu-buffer rdna-lora/scale-buffer !
    tensor-gemv-f32 rdna-lora/compile-one tensor-gemv-f16 rdna-lora/compile-one
    tensor-gemv-bf16 rdna-lora/compile-one tensor-gemv-q8 rdna-lora/compile-one
    tensor-multiply rdna-lora/compile-one tensor-add rdna-lora/compile-one true rdna-lora/active ! ;

\ rdna-lora helper: lora compute open.
: lora-compute-open
    ( max-rank max-rows -- )
    rdna-lora/active @ rdna-lora/rank-buffer @ or s" LoRA compute workspace already open" ?err
    tensor-count? rdna-lora/row-capacity ! tensor-count? rdna-lora/rank-capacity !
    ['] rdna-lora/allocate-compute catch ?dup if >r lora-compute-close r> throw then ;

\ Validate all public inputs before dispatch or changing Y. Y may alias X,
\ since X is consumed first, but cannot overwrite either adapter matrix.
\ rdna-lora helper: lora compute.
: lora-compute
    {: | l-a l-b l-x l-y l-k l-m l-r l-at l-bt :}
    ( A B X Y K M R A-type B-type -- ) ( F: scale -- )
    to l-bt to l-at to l-r to l-m to l-k to l-y to l-x to l-b to l-a rdna-lora/scale-bits sf!
    rdna-lora/active @ 0= s" LoRA workspace is not open" ?err
    rdna-lora/scale-bits u32-field@ $7f800000 and $7f800000 = s" nonfinite LoRA scale" ?err
    l-k tensor-count? drop l-m tensor-count? rdna-lora/row-capacity @ > l-r tensor-count? rdna-lora/rank-capacity @ > or
    s" LoRA shape exceeds workspace" ?err
    l-a l-k l-at rdna-lora/row-bytes l-r swap tensor-byte-product false tensor-buffer-check
    l-b l-r l-bt rdna-lora/row-bytes l-m swap tensor-byte-product false tensor-buffer-check
    l-x l-k 4 tensor-byte-product false tensor-buffer-check l-y l-m 4 tensor-byte-product true tensor-buffer-check
    l-a l-y tensor-disjoint l-b l-y tensor-disjoint
    l-a l-x rdna-lora/rank-buffer @ l-k l-r l-at rdna-lora/product
    l-b rdna-lora/rank-buffer @ rdna-lora/delta-buffer @ l-r l-m l-bt rdna-lora/product
    rdna-lora/prepare-scale rdna-lora/delta-buffer @ rdna-lora/scale-buffer @ rdna-lora/delta-buffer @ l-m tensor-multiply rdna-lora/binary
    l-y rdna-lora/delta-buffer @ l-y l-m tensor-add rdna-lora/binary ;

