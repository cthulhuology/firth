\ Firth port of rdna35/rdna_reduce.f.
\ Wave32 register exchange and butterfly reductions, no LDS allocation/barrier.
\ Load rdna_asm.f and rdna_math.f first. ALL 32 lanes must be active, including
\ logical tails with neutral values. v0 must retain the local lane ID 0..31.
\ rdna-reduce helper: ds bpermute,.
: ds-bpermute,
    {: | l-target l-index l-source :}
    ( dst byte-index-vgpr source-vgpr -- )
    to l-source to l-index to l-target
    $dacc0000 d,
    l-index vgpr? l-source vgpr? 8 lshift or l-target vgpr? 24 lshift or d, ;

\ value is replaced by the sum/max in every lane; scratch/index are clobbered.
\ Sum neutral=+0, max neutral=-INF. No SCC/VCC/EXEC changes. Floating sum tree
\ order is explicit and differs from a serial host sum's rounding.
\ rdna-reduce helper: wave reduce,.
: wave-reduce,
    {: | l-value l-index l-scratch l-maximum :}
    ( value index scratch max? -- )
    to l-maximum to l-scratch to l-index to l-value
    l-value vgpr? drop l-index vgpr? drop l-scratch vgpr? drop
    l-value l-index = l-value l-scratch = or l-index l-scratch = or
    l-value 0= or l-index 0= or l-scratch 0= or s" reduction registers overlap" ?err
    5 0 do
    l-index 128 1 i lshift + 0 29 vop2,
    l-index 130 l-index 24 vop2,
    l-scratch l-index l-value ds-bpermute, wait-scalar,
    l-value l-value 256 + l-scratch l-maximum if 16 else 3 then vop2,
    loop ;

\ rdna-reduce helper: wave sum,.
: wave-sum,
    ( value index scratch -- ) false wave-reduce, ;

\ rdna-reduce helper: wave max,.
: wave-max,
    ( value index scratch -- ) true wave-reduce, ;

