\ Firth port of rdna35/rdna_argmax.f.
\ Exact finite-F32 greedy selection. Ordered integer keys preserve subnormals;
\ signed zeros tie, lower token IDs win, and every nonfinite input sets status.
\ magic.
$41524731 constant rdna-argmax/magic

\ owner.
5 cells constant rdna-argmax//owner

\ tile.
1024 constant rdna-argmax/tile

\ rdna-argmax helper: field.
: rdna-argmax/field
    cells + ;

\ rdna-argmax helper: checked.
: rdna-argmax/checked
    dup @ rdna-argmax/magic <> s" invalid argmax owner" ?err ;

\ rdna-argmax helper: vv.
: rdna-argmax/vv
    256 + ;

\ Candidate v3/v4 versus best v6/v7. Selection uses key then lower ID.
\ rdna-argmax helper: better,.
: rdna-argmax/better,
    3 rdna-argmax/vv 6 76 vopc, 9 128 13 1 vop2,
    3 rdna-argmax/vv 6 74 vopc, 10 128 13 1 vop2,
    4 rdna-argmax/vv 7 73 vopc, 11 128 13 1 vop2,
    10 10 rdna-argmax/vv 11 27 vop2, 9 9 rdna-argmax/vv 10 28 vop2,
    128 9 73 vopc, 6 6 rdna-argmax/vv 3 1 vop2, 7 7 rdna-argmax/vv 4 1 vop2, ;

\ rdna-argmax helper: key,.
: rdna-argmax/key,
    9 255 3 27 vop2, $7fffffff d,
    10 255 3 29 vop2, $80000000 d,
    11 255 3 29 vop2, $ffffffff d,
    12 $80000000 v-literal, 12 rdna-argmax/vv 3 75 vopc, 3 10 rdna-argmax/vv 11 1 vop2,
    128 9 74 vopc, 3 3 rdna-argmax/vv 12 1 vop2,
    12 $7f800000 v-literal, 12 rdna-argmax/vv 9 75 vopc, 5 128 13 1 vop2, ;

\ rdna-argmax helper: build.
: rdna-argmax/build
    {: | l-partial l-again :}
    ( partial? -- elf bytes )
    to l-partial 0 to l-again reset-code flow-reset
    4 0 0 s-load-b64, 6 0 16 s-load-b64,
    12 0 48 s-load-b32, 16 0 60 s-load-b32, wait-scalar,
    l-partial if 1 256 v-mov, else
    1 2 v-mov, 1 138 1 24 vop2, 1 257 0 37 vop2, then
    13 129 v-mov, 6 128 v-mov, 7 $ffffffff v-literal, 8 128 v-mov,
    flow-label to l-again l-again flow-mark
    12 1 v-index-below, 26 wave-mask,
    2 l-partial if 132 else 130 then 1 24 vop2,
    3 2 4 0 global-load-b32,
    l-partial if 4 2 4 4 global-load-b32, 5 2 4 8 global-load-b32, wait-loads,
    else wait-loads, 4 257 v-mov, rdna-argmax/key, then
    8 8 rdna-argmax/vv 5 28 vop2, rdna-argmax/better, 26 wave-restore,
    1 160 1 37 vop2, 16 16 129 s-sub, 16 128 s-cmp-eq, l-again flow-scc0,
    5 0 do
    12 128 1 i lshift + 0 29 vop2, 12 130 12 24 vop2,
    3 12 6 ds-bpermute, 4 12 7 ds-bpermute, 5 12 8 ds-bpermute, wait-scalar,
    8 8 rdna-argmax/vv 5 28 vop2, rdna-argmax/better,
    loop
    2 2 v-mov, 2 132 2 24 vop2, 129 0 76 vopc, 26 wave-mask,
    2 6 6 0 global-store-b32, 2 7 6 4 global-store-b32, 2 8 6 8 global-store-b32,
    26 wave-restore, wait-stores, endpgm, flow-resolve
    elf-defaults 16 elf-vgprs ! code@ 128 make-code-object ;

\ rdna-argmax helper: code.
: rdna-argmax/code
    ( partial? -- elf bytes ) 0<> 0 0 1 ['] rdna-argmax/build prepared-code ;

\ rdna-argmax helper: cleanup.
: rdna-argmax/cleanup
    {: | l-owner :}
    ( owner -- )
    to l-owner 2 0 do l-owner i 3 + rdna-argmax/field @ ?dup if gpu-free then loop ;

\ rdna-argmax helper: initialize.
: rdna-argmax/initialize
    {: | l-owner :}
    ( owner -- )
    to l-owner l-owner cell+ @ rdna-argmax/tile 1- + rdna-argmax/tile / dup l-owner 2 rdna-argmax/field !
    16 * gpu-buffer l-owner 3 rdna-argmax/field ! 16 gpu-buffer l-owner 4 rdna-argmax/field !
    false rdna-argmax/code gpu-kernel true rdna-argmax/code gpu-kernel gpu-batch-prepare ;

\ rdna-argmax helper: unbind.
: rdna-argmax/unbind
    0 gpu-unbind 16 gpu-unbind ;

\ rdna-argmax helper: dispatch.
: rdna-argmax/dispatch
    {: | l-input l-count l-output l-groups l-partial :}
    ( input count output groups partial? -- )
    to l-partial to l-groups to l-output to l-count to l-input
    l-partial rdna-argmax/code gpu-kernel l-input 0 gpu-bind l-output 16 gpu-bind
    l-count gpu-arguments 48 + l! l-partial if l-count 31 + 32 / else 32 then gpu-arguments 60 + l!
    l-groups 32 * 1 gpu-dispatch ;

\ rdna-argmax helper: run.
: rdna-argmax/run
    {: | l-input l-count l-owner l-groups :}
    ( input count owner -- )
    to l-owner to l-count to l-input 0 to l-groups l-count rdna-argmax/tile 1- + rdna-argmax/tile / to l-groups
    l-input l-count l-owner 3 rdna-argmax/field @ l-groups false rdna-argmax/dispatch
    l-owner 3 rdna-argmax/field @ l-groups l-owner 4 rdna-argmax/field @ 1 true rdna-argmax/dispatch ;

\ rdna-argmax helper: queued run.
: rdna-argmax/queued-run
    ['] rdna-argmax/run gpu-chain-run ;

\ rdna-argmax helper: argmax create.
: argmax-create
    {: | l-count l-owner l-error :}
    ( vocabulary-capacity -- owner )
    to l-count 0 to l-owner 0 to l-error l-count 4 tensor-byte-product drop
    rdna-argmax//owner allocate throw to l-owner l-owner rdna-argmax//owner erase rdna-argmax/magic l-owner ! l-count l-owner cell+ !
    l-owner ['] rdna-argmax/initialize catch ?dup if
    to l-error drop l-owner rdna-argmax/cleanup l-owner free throw l-error throw then l-owner ;

\ rdna-argmax helper: argmax close.
: argmax-close
    rdna-argmax/checked dup rdna-argmax/cleanup dup 0 swap ! free throw ;

\ status=0 finite, status=1 if any NaN/infinity; ID is meaningful only at zero.
\ rdna-argmax helper: argmax run.
: argmax-run
    {: | l-input l-count l-owner l-result :}
    ( input count owner -- token status )
    to l-owner to l-count to l-input 0 to l-result l-owner rdna-argmax/checked drop
    l-count 1 l-owner cell+ @ 1+ within 0= s" argmax count outside capacity" ?err
    l-input l-count 4 * false tensor-buffer-check
    l-input l-owner 3 rdna-argmax/field @ tensor-disjoint l-input l-owner 4 rdna-argmax/field @ tensor-disjoint
    l-input l-count l-owner ['] rdna-argmax/queued-run catch >r r@ if 2drop drop then rdna-argmax/unbind r> throw
    l-owner 4 rdna-argmax/field @ gpu-host drop to l-result l-result 4 + u32-field@ l-result 8 + u32-field@ ;

