\ Firth port of rdna35/gguf_products.f.
\ Bounded expert/ordinary GEMV through shared GGUF sets. No fixed Llama slots.
\ Requires tensor/quant, tensor_host, set GPU leases. One vector, FP32 output.
\ gguf-products helper: supported.
: gguf-products/supported
    ( kind -- kind )
    dup 0= over 1 = or over 8 = or over 30 = or if exit then quant-kind? ;

\ gguf-products helper: kernel kind.
: gguf-products/kernel-kind
    ( ggml-kind -- tensor-operation ) case
    0 of tensor-gemv-f32 endof 1 of tensor-gemv-f16 endof
    8 of tensor-gemv-q8 endof 30 of tensor-gemv-bf16 endof endcase ;

\ gguf-products helper: row bytes.
: gguf-products/row-bytes
    ( columns kind -- bytes )
    dup type-blck >r type-size swap r> / swap size* ;

\ gguf-products helper: execute product.
: gguf-products/execute-product
    {: | l-input l-output l-lease l-a l-k l-rows l-kind l-pitch :}
    ( input output lease -- )
    to l-lease to l-output to l-input 0 to l-a 0 to l-k 0 to l-rows 0 to l-kind 0 to l-pitch
    l-lease gguf-set-lease gguf-products/supported to l-kind to l-rows to l-k to l-a l-k l-kind gguf-products/row-bytes to l-pitch
    l-kind 0= l-kind 1 = or l-kind 8 = or l-kind 30 = or if
    l-kind gguf-products/kernel-kind l-k l-rows tensor-shaped-code gpu-kernel l-a l-input l-output tensor-buffers
    l-k l-rows 1 l-pitch l-k 4 * l-rows 4 * tensor-gemv-layout tensor-run
    else l-kind l-k l-rows quant-shaped-code gpu-kernel l-a l-input l-output quant-buffers
    l-k l-rows 1 l-pitch l-k 4 * l-rows 4 * quant-layout quant-run then ;

\ Shared lease path, with an explicit FP32 vector batch and no allocation.
\ gguf-products helper: execute batch.
: gguf-products/execute-batch
    {: | l-input l-output l-vectors l-lease l-a l-k l-rows l-kind l-pitch :}
    ( input output vectors lease -- )
    to l-lease to l-vectors to l-output to l-input 0 to l-a 0 to l-k 0 to l-rows 0 to l-kind 0 to l-pitch
    l-lease gguf-set-lease gguf-products/supported to l-kind to l-rows to l-k to l-a l-k l-kind gguf-products/row-bytes to l-pitch
    l-kind l-k l-rows projection-code gpu-kernel l-a l-input l-output quant-buffers
    l-k l-rows l-vectors l-pitch l-k 4 * l-rows 4 * quant-layout projection-run ;

\ gguf-products helper: execute strided.
: gguf-products/execute-strided
    {: | l-input l-output l-vectors l-xp l-yp l-lease l-a l-k l-rows l-kind l-pitch :}
    ( input output vectors input-pitch output-pitch lease -- )
    to l-lease to l-yp to l-xp to l-vectors to l-output to l-input 0 to l-a 0 to l-k 0 to l-rows 0 to l-kind 0 to l-pitch
    l-lease gguf-set-lease gguf-products/supported to l-kind to l-rows to l-k to l-a l-k l-kind gguf-products/row-bytes to l-pitch
    l-kind l-k l-rows projection-code gpu-kernel l-a l-input l-output quant-buffers
    l-k l-rows l-vectors l-pitch l-xp l-yp quant-layout projection-run ;

\ gguf-products helper: gguf product batch.
: gguf-product-batch
    {: | l-tensor l-expert l-set l-input l-output l-vectors l-lease l-error :}
    ( tensor expert set input output vectors -- )
    to l-vectors to l-output to l-input to l-set to l-expert to l-tensor 0 to l-lease 0 to l-error
    l-vectors tensor-count? drop l-tensor l-set gguf-set-type gguf-products/supported drop
    l-tensor l-expert l-set gguf-set-lock-matrix to l-lease
    l-input l-output l-vectors l-lease ['] gguf-products/execute-batch catch ?dup if to l-error 2drop 2drop else 0 to l-error then
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind l-lease gguf-set-unlock-matrix l-error throw ;

\ FP32 vector columns may have retained padding between token rows.
\ gguf-products helper: gguf product batch strided.
: gguf-product-batch-strided
    {: | l-tensor l-expert l-set l-input l-output l-vectors l-xp l-yp l-lease l-error :}
    ( tensor expert set input output vectors input-pitch output-pitch -- )
    to l-yp to l-xp to l-vectors to l-output to l-input to l-set to l-expert to l-tensor 0 to l-lease 0 to l-error
    l-vectors tensor-count? drop l-tensor l-set gguf-set-type gguf-products/supported drop
    l-tensor l-expert l-set gguf-set-lock-matrix to l-lease
    l-input l-output l-vectors l-xp l-yp l-lease ['] gguf-products/execute-strided catch ?dup if
    to l-error 2drop 2drop 2drop else 0 to l-error then
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind l-lease gguf-set-unlock-matrix l-error throw ;

\ Descriptor rank is cached at cell 5 in the shared immutable set record.
\ gguf-products helper: gguf rank?.
: gguf-rank?
    {: | l-tensor l-rank l-set :}
    ( tensor expected-rank set -- )
    to l-set to l-rank to l-tensor l-tensor l-set gguf-set-tensor 5 cells + @ l-rank <> s" GGUF tensor rank mismatch" ?err ;

\ gguf-products helper: gguf product.
: gguf-product
    {: | l-tensor l-expert l-set l-input l-output l-lease l-error :}
    ( tensor expert set input output -- )
    to l-output to l-input to l-set to l-expert to l-tensor 0 to l-lease 0 to l-error
    l-tensor l-set gguf-set-type gguf-products/supported drop
    l-tensor l-expert l-set gguf-set-lock-matrix to l-lease
    l-input l-output l-lease ['] gguf-products/execute-product catch ?dup if to l-error 2drop drop else 0 to l-error then
    0 gpu-unbind 8 gpu-unbind 16 gpu-unbind l-lease gguf-set-unlock-matrix l-error throw ;

\ Small FP32 vectors/norm tables are copied; their lifetime is independent of
\ the mmap once returned. Span/product checks precede allocating GPU storage.
\ Static model execution assigns each constant a dedicated retained region.
\ Its immutable bytes are initialized at load, then reused without recopying.
\ Configurable gguf f32 initialize? operation.
defer gguf-f32-initialize?

['] rdna-true is gguf-f32-initialize?

\ gguf-products helper: gguf f32 copy.
: gguf-f32-copy
    {: | l-tensor l-elements l-set l-a l-n l-handle :}
    ( tensor elements set -- handle )
    to l-set to l-elements to l-tensor 0 to l-a 0 to l-n 0 to l-handle
    l-tensor l-set gguf-set-type 0<> s" expected FP32 GGUF vector" ?err
    l-tensor l-set gguf-set-span to l-n to l-a l-elements 4 size* l-n <> s" GGUF FP32 span mismatch" ?err
    l-n $100000000 > s" FP32 vector exceeds GPU ABI" ?err
    l-n gpu-buffer to l-handle gguf-f32-initialize? if l-a l-handle gpu-host drop l-n move then l-handle ;

