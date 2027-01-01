\ Firth port of rdna35/rdna_ops.f.
\ Small serial composition helpers. Reuse the existing checked tensor/NN
\ compilers; no model policy and no new external runtime dependency.
\ rdna-ops helper: op nn.
: op-nn
    {: | l-operation l-input l-gamma l-output l-k l-rows l-ap l-bp l-yp :}
    ( operation input gamma output K rows A-pitch B-pitch Y-pitch -- ) ( F: eps -- )
    to l-yp to l-bp to l-ap to l-rows to l-k to l-output to l-gamma to l-input to l-operation
    l-operation nn-code gpu-kernel l-input l-gamma l-output nn-buffers l-k l-rows l-ap l-bp l-yp nn-layout
    ['] nn-run catch >r nn-unbind r> throw ;

\ rdna-ops helper: op binary.
: op-binary
    {: | l-operation l-a l-b l-y l-count :}
    ( operation A B output count -- )
    to l-count to l-y to l-b to l-a to l-operation l-operation tensor-code gpu-kernel
    l-a l-b l-y tensor-buffers l-count 1 l-count 4 * dup tensor-layout l-count 4 * tensor-b-pitch!
    ['] tensor-run catch >r 0 gpu-unbind 8 gpu-unbind 16 gpu-unbind r> throw ;

\ rdna-ops helper: op mix.
: op-mix
    {: | l-operation l-streams l-width l-a l-b l-inject l-y :}
    ( operation streams width A B injection output -- )
    to l-y to l-inject to l-b to l-a to l-width to l-streams to l-operation
    l-operation l-streams mix-code gpu-kernel l-width mix-layout l-a l-b l-inject l-y mix-buffers
    ['] mix-run catch >r mix-unbind r> throw ;

\ GDN is rms(eps/D)/sqrt(D), equivalent in exact arithmetic to
\ x/sqrt(sum(x*x)+eps), not ordinary GGML l2_norm's max(sqrt(sum),eps).
\ rdna-ops helper: op gdn normalize.
: op-gdn-normalize
    {: | l-input l-output l-gamma l-width l-heads :}
    ( input output gamma-scale width heads -- ) ( F: eps -- )
    to l-heads to l-width to l-gamma to l-output to l-input l-width s>f f/
    nn-rms l-input l-gamma l-output l-width l-heads l-width 4 * 0 l-width 4 * op-nn ;

