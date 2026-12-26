\ ggml_type traits for GGUF tensors. Transcribed from the enum in
\ ~/Code/llama.cpp/ggml/include/ggml.h and the type_traits table in
\ ggml/src/ggml.c (block sizes verified against the static_assert lines in
\ ggml/src/ggml-common.h). Index is the on-disk ggml_type value.

\ #ggml types.
43 constant #ggml-types

\ blck_size: number of logical elements packed per on-disk block.

\ ggml blck.
create ggml-blck
   1 ,   1 ,  32 ,  32 ,   0 ,   0 ,  32 ,  32 ,    \  0..7  F32 F16 Q4_0 Q4_1 (4,5 gone) Q5_0 Q5_1
  32 ,  32 , 256 , 256 , 256 , 256 , 256 , 256 ,    \  8..15 Q8_0 Q8_1 Q2_K Q3_K Q4_K Q5_K Q6_K Q8_K
 256 , 256 , 256 , 256 ,  32 , 256 , 256 , 256 ,    \ 16..23 IQ2_XXS IQ2_XS IQ3_XXS IQ1_S IQ4_NL IQ3_S IQ2_S IQ4_XS
   1 ,   1 ,   1 ,   1 ,   1 , 256 ,   1 ,   0 ,    \ 24..31 I8 I16 I32 I64 F64 IQ1_M BF16 (31 gone)
   0 ,   0 , 256 , 256 ,   0 ,   0 ,   0 ,  32 ,    \ 32..39 (32,33 gone) TQ1_0 TQ2_0 (36,37,38 gone) MXFP4
  64 , 128 ,  64 ,                                  \ 40..42 NVFP4 Q1_0 Q2_0

\ type_size: bytes per on-disk block.

\ ggml tsize.
create ggml-tsize
   4 ,   2 ,  18 ,  20 ,   0 ,   0 ,  22 ,  24 ,    \  0..7
  34 ,  36 ,  84 , 110 , 144 , 176 , 210 , 292 ,    \  8..15
  66 ,  74 ,  98 ,  50 ,  18 , 110 ,  82 , 136 ,    \ 16..23
   1 ,   2 ,   4 ,   8 ,   8 ,  56 ,   2 ,   0 ,    \ 24..31
   0 ,   0 ,  54 ,  66 ,   0 ,   0 ,   0 ,  17 ,    \ 32..39
  36 ,  18 ,  18 ,                                  \ 40..42

\ type ok?.
: type-ok? ( t -- flag ) 0 #ggml-types within ;

\ Sizes/ranges are nonnegative signed cells; reject before arithmetic wraps.

\ size*.
: size* ( a b -- product )
   2dup or 0< s" negative or oversized GGUF size" ?err
   dup if 2dup $7fffffffffffffff swap / > s" GGUF size multiplication overflow" ?err then * ;

\ size+.
: size+ ( a b -- sum )
   2dup or 0< s" negative or oversized GGUF size" ?err
   2dup $7fffffffffffffff swap - > s" GGUF size addition overflow" ?err + ;

\ supported type.
: supported-type ( t -- t )
   dup type-ok? 0= s" unknown ggml type" ?err
   dup cells ggml-blck + @ 0= s" removed ggml type" ?err ;

\ type blck.
: type-blck ( t -- n ) supported-type cells ggml-blck + @ ;

\ type size.
: type-size ( t -- n ) supported-type cells ggml-tsize + @ ;

\ Divide exact logical blocks first, then multiply without overflow. Tensor
\ parsing additionally checks ROW divisibility, not just total elements.

\ type nbytes.
: type-nbytes ( ne t -- bytes )
   {: ne kind :}
   ne 0< s" negative tensor size" ?err
   ne kind type-blck mod s" incomplete quantization block" ?err
   ne kind type-blck / kind type-size size* ;

\ Return the stable display name for an on-disk GGML type.
: type-name ( kind -- a n )
    case
        0 of s" f32" endof
        1 of s" f16" endof
        2 of s" q4_0" endof
        3 of s" q4_1" endof
        4 of s" REMOVED" endof
        5 of s" REMOVED" endof
        6 of s" q5_0" endof
        7 of s" q5_1" endof
        8 of s" q8_0" endof
        9 of s" q8_1" endof
        10 of s" q2_K" endof
        11 of s" q3_K" endof
        12 of s" q4_K" endof
        13 of s" q5_K" endof
        14 of s" q6_K" endof
        15 of s" q8_K" endof
        16 of s" iq2_xxs" endof
        17 of s" iq2_xs" endof
        18 of s" iq3_xxs" endof
        19 of s" iq1_s" endof
        20 of s" iq4_nl" endof
        21 of s" iq3_s" endof
        22 of s" iq2_s" endof
        23 of s" iq4_xs" endof
        24 of s" i8" endof
        25 of s" i16" endof
        26 of s" i32" endof
        27 of s" i64" endof
        28 of s" f64" endof
        29 of s" iq1_m" endof
        30 of s" bf16" endof
        31 of s" REMOVED" endof
        32 of s" REMOVED" endof
        33 of s" REMOVED" endof
        34 of s" tq1_0" endof
        35 of s" tq2_0" endof
        36 of s" REMOVED" endof
        37 of s" REMOVED" endof
        38 of s" REMOVED" endof
        39 of s" mxfp4" endof
        40 of s" nvfp4" endof
        41 of s" q1_0" endof
        42 of s" q2_0" endof
        s" UNKNOWN" rot
    endcase ;

