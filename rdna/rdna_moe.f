\ Firth port of rdna35/rdna_moe.f.
\ Routed SwiGLU expert products, weighted reduction and optional shared expert.
\ Row IDs/weights are explicit host arrays from route-select. All expert matrices
\ remain quantized in resident GGUF mappings. Nonresident sets retain the
\ original serial composer and its single bounded matrix lease.
\ Experimental selector must be fixed before model preparation/capture.
\ Default remains unfused. Test builds may select routed pairs independently.
\ Configurable moe routed fusion? operation.
defer moe-routed-fusion?

( gate up set used -- flag )

\ rdna-moe helper: anonymous 2.
: anonymous-2
    2drop 2drop false ;

['] anonymous-2 is moe-routed-fusion?

\ rdna-moe helper: moe quant routed fusion?.
: moe-quant-routed-fusion?
    {: | l-gate l-up l-set l-used l-kind :}
    ( gate up set used -- flag )
    to l-used to l-set to l-up to l-gate 0 to l-kind l-gate l-set gguf-set-type to l-kind
    l-used 1 > l-kind l-up l-set gguf-set-type = and
    l-kind 8 = l-kind 7 = or l-kind 12 = or l-kind 13 = or l-kind 20 = or and ;

\ Shared pairing requires routed fusion in this experiment. Default is off.
\ Configurable moe shared fusion? operation.
defer moe-shared-fusion?

( gate up set -- flag )

\ rdna-moe helper: anonymous 3.
: anonymous-3
    2drop drop false ;

['] anonymous-3 is moe-shared-fusion?

\ rdna-moe helper: moe q8 shared fusion?.
: moe-q8-shared-fusion?
    {: | l-gate l-up l-set :}
    ( gate up set -- flag )
    to l-set to l-up to l-gate l-gate l-set gguf-set-type 8 = l-up l-set gguf-set-type 8 = and ;

\ rdna-moe helper: expert.
: rdna-moe/expert
    {: | l-input l-output l-set l-gate l-up l-down l-index l-gate-work l-up-work l-activation l-rows :}
    ( input output set gate up down expert gate-work up-work activation -- )
    to l-activation to l-up-work to l-gate-work to l-index to l-down to l-up to l-gate to l-set to l-output to l-input 0 to l-rows
    l-gate 1 l-set gguf-set-ne to l-rows
    l-gate l-index l-set l-input l-gate-work gguf-product l-up l-index l-set l-input l-up-work gguf-product
    tensor-swiglu l-gate-work l-up-work l-activation l-rows op-binary l-down l-index l-set l-activation l-output gguf-product ;

\ Temporary gw used by rdna-moe/serial-worker.
0 value rdna-moe/serial-worker$gw

\ Temporary uw used by rdna-moe/serial-worker.
0 value rdna-moe/serial-worker$uw

\ Temporary act used by rdna-moe/serial-worker.
0 value rdna-moe/serial-worker$act

\ Temporary weight-buffer used by rdna-moe/serial-worker.
0 value rdna-moe/serial-worker$weight-buffer

\ Temporary shared-logit used by rdna-moe/serial-worker.
0 value rdna-moe/serial-worker$shared-logit

\ Temporary view used by rdna-moe/serial-worker.
0 value rdna-moe/serial-worker$view

\ rdna-moe helper: serial worker.
: rdna-moe/serial-worker
    {: | l-input l-output l-set l-gate l-up l-down l-ids l-weights l-used l-shared l-work l-hidden l-rows l-total l-all l-y :}
    ( input output set gate up down ids weights used shared work -- )
    to l-work to l-shared to l-used to l-weights to l-ids to l-down to l-up to l-gate to l-set to l-output to l-input 0 to l-hidden 0 to l-rows 0 to l-total 0 to l-all 0 to l-y 0 to rdna-moe/serial-worker$gw 0 to
    rdna-moe/serial-worker$uw 0 to rdna-moe/serial-worker$act 0 to rdna-moe/serial-worker$weight-buffer 0 to rdna-moe/serial-worker$shared-logit 0 to rdna-moe/serial-worker$view
    l-gate 0 l-set gguf-set-ne to l-hidden l-gate 1 l-set gguf-set-ne to l-rows l-used l-shared 0<> if 1+ then to l-total
    l-hidden l-total * 4 * l-work work-buffer to l-all l-rows 4 * l-work work-buffer to rdna-moe/serial-worker$gw
    l-rows 4 * l-work work-buffer to rdna-moe/serial-worker$uw l-rows 4 * l-work work-buffer to rdna-moe/serial-worker$act
    l-total 4 * l-work work-buffer to rdna-moe/serial-worker$weight-buffer l-weights rdna-moe/serial-worker$weight-buffer gpu-host drop l-used 4 * move
    l-used 0 do
    l-all i l-hidden * 4 * l-hidden 4 * l-work work-view to rdna-moe/serial-worker$view
    l-input rdna-moe/serial-worker$view l-set l-gate l-up l-down l-ids i cells + @ rdna-moe/serial-worker$gw rdna-moe/serial-worker$uw rdna-moe/serial-worker$act rdna-moe/expert
    loop
    l-shared if
    l-all l-used l-hidden * 4 * l-hidden 4 * l-work work-view to rdna-moe/serial-worker$view
    l-input rdna-moe/serial-worker$view l-set l-shared @ l-shared cell+ @ l-shared 2 cells + @ 0 rdna-moe/serial-worker$gw rdna-moe/serial-worker$uw rdna-moe/serial-worker$act rdna-moe/expert
    4 l-work work-buffer to rdna-moe/serial-worker$shared-logit l-shared 3 cells + @ 0 l-set l-input rdna-moe/serial-worker$shared-logit gguf-product
    rdna-moe/serial-worker$shared-logit gpu-host drop sf@ fdup 0e0 f< if fexp fdup 1e0 f+ f/ else fnegate fexp 1e0 f+ 1e0 fswap f/ then
    rdna-moe/serial-worker$weight-buffer gpu-host drop l-used 4 * + sf!
    then
    mix-weighted-sum l-total l-hidden l-all rdna-moe/serial-worker$weight-buffer 0 l-output op-mix ;

\ Each expert owns independent intermediate rows. All gates/ups are issued
\ together by format, followed by one activation and grouped down products.
\ Temporary uw used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$uw

\ Temporary act used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$act

\ Temporary weight-buffer used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$weight-buffer

\ Temporary shared-logit used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$shared-logit

\ Temporary descriptors used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$descriptors

\ Temporary fused used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$fused

\ Temporary shared-fused used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$shared-fused

\ Temporary gv used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$gv

\ Temporary uv used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$uv

\ Temporary av used by rdna-moe/grouped-worker.
0 value rdna-moe/grouped-worker$av

\ rdna-moe helper: grouped worker.
: rdna-moe/grouped-worker
    {: | l-input l-output l-set l-gate l-up l-down l-ids l-weights l-used l-shared l-work l-hidden l-rows l-total l-all l-gw :}
    ( input output set gate up down ids weights used shared work -- )
    to l-work to l-shared to l-used to l-weights to l-ids to l-down to l-up to l-gate to l-set to l-output to l-input 0 to l-hidden 0 to l-rows 0 to l-total 0 to l-all 0 to l-gw 0 to rdna-moe/grouped-worker$uw 0 to
    rdna-moe/grouped-worker$act 0 to rdna-moe/grouped-worker$weight-buffer 0 to rdna-moe/grouped-worker$shared-logit 0 to rdna-moe/grouped-worker$descriptors 0 to rdna-moe/grouped-worker$fused 0 to
    rdna-moe/grouped-worker$shared-fused 0 to rdna-moe/grouped-worker$gv 0 to rdna-moe/grouped-worker$uv 0 to rdna-moe/grouped-worker$av
    l-gate 0 l-set gguf-set-ne to l-hidden l-gate 1 l-set gguf-set-ne to l-rows l-used l-shared 0<> if 1+ then to l-total
    l-hidden l-total * 4 * l-work work-buffer to l-all
    l-rows l-total * 4 * l-work work-buffer to l-gw l-rows l-total * 4 * l-work work-buffer to rdna-moe/grouped-worker$uw
    l-rows l-total * 4 * l-work work-buffer to rdna-moe/grouped-worker$act
    l-total 4 * l-work work-buffer to rdna-moe/grouped-worker$weight-buffer l-weights rdna-moe/grouped-worker$weight-buffer gpu-host drop l-used 4 * move
    l-total 2* 32 * l-work work-buffer to rdna-moe/grouped-worker$descriptors
    l-gate l-up l-set l-used moe-routed-fusion? to rdna-moe/grouped-worker$fused false to rdna-moe/grouped-worker$shared-fused
    rdna-moe/grouped-worker$fused l-shared 0<> and if l-shared @ l-shared cell+ @ l-set moe-shared-fusion? to rdna-moe/grouped-worker$shared-fused then
    l-hidden l-rows rdna-moe/grouped-worker$descriptors l-total 2* gguf-group-open
    l-used 0 do rdna-moe/grouped-worker$fused if
    l-gate l-up l-ids i cells + @ l-set l-input 0 rdna-moe/grouped-worker$act i l-rows * 4 * gguf-group-pair-add
    else l-gate l-ids i cells + @ l-set l-input 0 l-gw i l-rows * 4 * gguf-group-add
    l-up l-ids i cells + @ l-set l-input 0 rdna-moe/grouped-worker$uw i l-rows * 4 * gguf-group-add then loop
    l-shared if rdna-moe/grouped-worker$shared-fused if
    l-shared @ l-shared cell+ @ 0 l-set l-input 0 rdna-moe/grouped-worker$act l-used l-rows * 4 * gguf-group-pair-add
    else l-shared @ 0 l-set l-input 0 l-gw l-used l-rows * 4 * gguf-group-add
    l-shared cell+ @ 0 l-set l-input 0 rdna-moe/grouped-worker$uw l-used l-rows * 4 * gguf-group-add then then
    gguf-group-run
    rdna-moe/grouped-worker$fused if l-shared rdna-moe/grouped-worker$shared-fused 0= and if
    l-gw l-used l-rows * 4 * l-rows 4 * l-work work-view to rdna-moe/grouped-worker$gv
    rdna-moe/grouped-worker$uw l-used l-rows * 4 * l-rows 4 * l-work work-view to rdna-moe/grouped-worker$uv
    rdna-moe/grouped-worker$act l-used l-rows * 4 * l-rows 4 * l-work work-view to rdna-moe/grouped-worker$av
    tensor-swiglu rdna-moe/grouped-worker$gv rdna-moe/grouped-worker$uv rdna-moe/grouped-worker$av l-rows op-binary
    then else tensor-swiglu l-gw rdna-moe/grouped-worker$uw rdna-moe/grouped-worker$act l-rows l-total * op-binary then
    l-rows l-hidden rdna-moe/grouped-worker$descriptors l-total gguf-group-open
    l-used 0 do l-down l-ids i cells + @ l-set rdna-moe/grouped-worker$act i l-rows * 4 * l-all i l-hidden * 4 * gguf-group-add loop
    l-shared if l-shared 2 cells + @ 0 l-set rdna-moe/grouped-worker$act l-used l-rows * 4 * l-all l-used l-hidden * 4 * gguf-group-add then
    gguf-group-run
    l-shared if
    4 l-work work-buffer to rdna-moe/grouped-worker$shared-logit l-shared 3 cells + @ 0 l-set l-input rdna-moe/grouped-worker$shared-logit gguf-product
    rdna-moe/grouped-worker$shared-logit gpu-host drop sf@ fdup 0e0 f< if fexp fdup 1e0 f+ f/ else fnegate fexp 1e0 f+ 1e0 fswap f/ then
    rdna-moe/grouped-worker$weight-buffer gpu-host drop l-used 4 * + sf!
    then
    mix-weighted-sum l-total l-hidden l-all rdna-moe/grouped-worker$weight-buffer 0 l-output op-mix ;

\ shared=0, or four host-cell tensor IDs [gate,up,down,router]. The shared
\ intermediate width must equal routed width in this first generic composer.
\ rdna-moe helper: moe run.
: moe-run
    {: | l-input l-output l-set l-gate l-up l-down l-ids l-weights l-used l-shared l-hidden l-rows l-experts :}
    ( input output set gate up down ids weights used shared -- )
    to l-shared to l-used to l-weights to l-ids to l-down to l-up to l-gate to l-set to l-output to l-input 0 to l-hidden 0 to l-rows 0 to l-experts
    l-gate 3 l-set gguf-rank? l-up 3 l-set gguf-rank? l-down 3 l-set gguf-rank?
    l-gate 0 l-set gguf-set-ne to l-hidden l-gate 1 l-set gguf-set-ne to l-rows l-gate 2 l-set gguf-set-ne to l-experts
    l-used 1 65 within l-used l-experts <= and 0= s" invalid selected expert count" ?err
    l-up 0 l-set gguf-set-ne l-hidden <> l-up 1 l-set gguf-set-ne l-rows <> or l-up 2 l-set gguf-set-ne l-experts <> or
    l-down 0 l-set gguf-set-ne l-rows <> or l-down 1 l-set gguf-set-ne l-hidden <> or l-down 2 l-set gguf-set-ne l-experts <> or
    s" expert product geometry mismatch" ?err
    l-used 0 do l-ids i cells + @ 0 l-experts within 0= s" routed expert index out of range" ?err
    l-weights i 4 * + u32-field@ dup $80000000 and swap $7f800000 and $7f800000 = or s" invalid routed weight" ?err loop
    l-shared if l-shared @ 2 l-set gguf-rank? l-shared cell+ @ 2 l-set gguf-rank? l-shared 2 cells + @ 2 l-set gguf-rank? then
    l-shared if l-shared @ 0 l-set gguf-set-ne l-hidden <> l-shared @ 1 l-set gguf-set-ne l-rows <> or
    l-shared cell+ @ 0 l-set gguf-set-ne l-hidden <> or l-shared cell+ @ 1 l-set gguf-set-ne l-rows <> or
    l-shared 2 cells + @ 0 l-set gguf-set-ne l-rows <> or l-shared 2 cells + @ 1 l-set gguf-set-ne l-hidden <> or
    l-shared 3 cells + @ 0 l-set gguf-set-ne l-hidden <> or l-shared 3 cells + @ 1 l-set gguf-set-ne 1 <> or
    s" shared expert geometry mismatch" ?err then
    l-input l-hidden 4 * false tensor-buffer-check l-output l-hidden 4 * true tensor-buffer-check l-input l-output tensor-disjoint
    l-input l-output l-set l-gate l-up l-down l-ids l-weights l-used l-shared l-used 12 + work-create
    l-set gguf-set-resident? if ['] rdna-moe/grouped-worker else ['] rdna-moe/serial-worker then work-run ;

