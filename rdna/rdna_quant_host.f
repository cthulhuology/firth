\ Firth port of rdna35/rdna_quant_host.f.
\ Reusable CPU block decoding. GGML type numbers are on-disk format IDs.
\ No GGUF, GPU or model dependency. Forth floats are rounded when stored SF!.
\ Storage for scratch float.
create rdna-quant-host/scratch-float 8 allot
rdna-quant-host/scratch-float here over - volatile

\ Storage for iq values.
create rdna-quant-host/iq-values

-127 , -104 , -83 , -65 , -49 , -35 , -22 , -10 ,
1 , 13 , 25 , 38 , 53 , 69 , 89 , 113 ,

\ quant q5 1.
7 constant quant-q5-1

\ quant q4 k.
12 constant quant-q4-k

\ quant q5 k.
13 constant quant-q5-k

\ quant iq4 nl.
20 constant quant-iq4-nl

\ Reject unsupported execution formats even when a GGUF parser knows their size.
\ rdna-quant-host helper: quant kind?.
: quant-kind?
    ( kind -- kind )
    dup quant-q5-1 = over quant-q4-k = or over quant-q5-k = or over quant-iq4-nl = or
    0= s" unsupported Q0 quantized format" ?err ;

\ rdna-quant-host helper: quant block.
: quant-block
    ( kind -- elements bytes ) quant-kind? case
    quant-q5-1 of 32 24 endof quant-q4-k of 256 144 endof
    quant-q5-k of 256 176 endof quant-iq4-nl of 32 18 endof endcase ;

\ Exact binary16 expansion, including signed zero/subnormal/Inf/NaN encodings.
\ rdna-quant-host helper: quant half>bits.
: quant-half>bits
    {: | l-half :}
    ( half -- bits )
    to l-half l-half $8000 and 16 lshift
    l-half 10 rshift 31 and case
    0 of l-half $3ff and dup if
    113 begin over $400 and 0= while 1- swap 2* swap repeat
    23 lshift swap $3ff and 13 lshift or then or endof
    31 of l-half $3ff and 13 lshift $7f800000 or or endof
    l-half 10 rshift 31 and 112 + 23 lshift l-half $3ff and 13 lshift or rot or swap
    endcase ;

\ rdna-quant-host helper: quant half@.
: quant-half@
    ( a -- ) ( F: -- f ) w@ quant-half>bits rdna-quant-host/scratch-float l! rdna-quant-host/scratch-float sf@ ;

\ rdna-quant-host helper: quant iq value.
: quant-iq-value
    ( index -- signed ) dup 0 16 within 0= s" IQ4 code outside table" ?err cells rdna-quant-host/iq-values + @ ;

\ Six-bit scale/min unpacking shared by Q4_K and Q5_K. Group is 0..7.
\ rdna-quant-host helper: quant k scales.
: quant-k-scales
    {: | l-a l-g :}
    ( scales group -- scale min )
    to l-g to l-a l-g 4 < if l-a l-g + c@ 63 and l-a l-g 4 + + c@ 63 and else
    l-a l-g 4 + + c@ 15 and l-a l-g 4 - + c@ 6 rshift 4 lshift or
    l-a l-g 4 + + c@ 4 rshift l-a l-g + c@ 6 rshift 4 lshift or then ;

\ Decode one logical element. Caller proves the complete row/span first.
\ The column determines both its block and the format-specific nibble lane.
\ rdna-quant-host helper: quant value.
: quant-value
    {: | l-row l-column l-kind l-block l-elements l-bytes l-lane l-group l-code l-scale l-minimum :}
    ( row column kind -- ) ( F: -- value )
    to l-kind to l-column to l-row 0 to l-block 0 to l-elements 0 to l-bytes 0 to l-lane 0 to l-group 0 to l-code 0 to l-scale 0 to l-minimum
    l-kind quant-block to l-bytes to l-elements
    l-row l-column l-elements / l-bytes * + to l-block l-column l-elements mod to l-lane
    l-kind quant-iq4-nl = if
    l-block 2 + l-lane 15 and + c@ l-lane 16 and 2 rshift rshift 15 and quant-iq-value s>f
    l-block quant-half@ f* exit then
    l-kind quant-q5-1 = if
    l-block 8 + l-lane 15 and + c@ l-lane 16 and 2 rshift rshift 15 and
    l-block 4 + u32-field@ l-lane rshift 1 and 4 lshift or s>f
    l-block quant-half@ f* l-block 2 + quant-half@ f+ exit then
    l-lane 5 rshift to l-group
    l-block l-kind quant-q5-k = if 48 else 16 then + l-lane 6 rshift 32 * + l-lane 31 and + c@
    l-group 1 and 4 * rshift 15 and to l-code
    l-kind quant-q5-k = if l-block 16 + l-lane 31 and + c@ l-group rshift 1 and 4 lshift l-code or to l-code then
    l-block 4 + l-group quant-k-scales to l-minimum to l-scale
    l-block quant-half@ l-scale s>f f* l-code s>f f*
    l-block 2 + quant-half@ l-minimum s>f f* f- ;

\ CPU row decoding is also the lazy PLE gather path: read only requested rows,
\ retain 64-bit host addresses, and write a compact FP32 upload buffer.
\ rdna-quant-host helper: quant row.
: quant-row
    {: | l-source l-columns l-kind l-dest :}
    ( source columns kind destination -- )
    to l-dest to l-kind to l-columns to l-source l-kind quant-block drop l-columns swap mod s" incomplete quantized row" ?err
    l-columns 0< s" negative quantized row length" ?err
    l-columns 0 ?do l-source i l-kind quant-value l-dest i 4 * + sf! loop ;

