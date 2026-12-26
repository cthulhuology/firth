\ Metadata and tensor printer. gguf-dump takes a counted GGUF path.

\ Define the arr cap constant.
8 constant arr-cap                 \ max array elements shown per value

\ Reserve storage for fbuf.
create fbuf 8 allot

\ Implement .f32.
: .f32 ( bits -- ) fbuf l! fbuf sf@ f. ;

\ Implement .f64.
: .f64 ( bits -- ) fbuf !  fbuf f@  f. ;

\ Implement .gtype.
: .gtype ( gtype -- )              \ short gguf_type name
   case
     GT_UINT8   of ." u8"  endof   GT_INT8    of ." i8"  endof
     GT_UINT16  of ." u16" endof   GT_INT16   of ." i16" endof
     GT_UINT32  of ." u32" endof   GT_INT32   of ." i32" endof
     GT_UINT64  of ." u64" endof   GT_INT64   of ." i64" endof
     GT_FLOAT32 of ." f32" endof   GT_FLOAT64 of ." f64" endof
     GT_BOOL    of ." bool" endof  GT_STRING  of ." str" endof
     GT_ARRAY   of ." arr" endof
     ." ?"
   endcase ;

\ Print one fixed-width scalar value read from `addr` of gguf-type `t`.
: .fixval ( addr t -- )
   dup GT_FLOAT32 = if drop u32-field@ .f32 exit then
   dup GT_FLOAT64 = if drop @  .f64 exit then
   dup GT_UINT64  = if drop @  u. exit then
   dup GT_INT64   = if drop @  .  exit then
   dup GT_UINT32  = if drop u32-field@ u. exit then
   dup GT_INT32   = if drop u32-field@ dup $80000000 and if $100000000 - then . exit then
   dup GT_UINT16  = if drop w@ u. exit then
   dup GT_INT16   = if drop w@ dup 32767 > if 65536 - then . exit then
   dup GT_UINT8   = if drop c@ u. exit then
   dup GT_INT8    = if drop c@ dup 127 > if 256 - then . exit then
   dup GT_BOOL    = if drop c@ if ." true " else ." false " then exit then
   2drop ." ? " ;

\ Print one element at `addr` (type t), return address of the next element.
: .str-elem ( addr -- addr' )       \ prints the raw string, no quotes
   dup @ >r  dup 8 + r@ type  8 + r> + ;

\ Implement .elem.
: .elem ( addr t -- addr' )
   dup GT_STRING = if
      drop [char] " emit .str-elem [char] " emit
   else
      2dup .fixval scalar-size +
   then ;

\ Store ap state.
variable ap

\ Store at state.
variable at            \ array dump cursor + element type

\ Implement .array.
: .array ( idx -- )
   >r
   r@ gguf-arr-type at !
   r@ gguf-arr-n                     ( n )
   ." [" dup u. ." x " at @ .gtype ." ]"
   r@ gguf-arr-data ap !
   r> drop                           ( n )
   dup arr-cap min                   ( n shown )
   dup 0> if ."  {" then
   0 ?do
      i if ." , " then
      ap @ at @ .elem ap !
   loop                              ( n )
   dup arr-cap > if ."  ..." then
   dup 0> if ."  }" then
   drop ;

\ Implement .kv value.
: .kv-value ( idx -- )
   dup gguf-kv-type dup GT_ARRAY = if
      drop .array
   else
      ( idx t )
      dup GT_STRING = if drop [char] " emit gguf-val-str type [char] " emit
      else swap gguf-kv-data swap .fixval then
   then ;

\ Implement .kv.
: .kv ( idx -- )
   cr ."   " dup gguf-key type ." : " .kv-value ;

\ Implement .tensors.
: .tensors ( -- )
   gguf-n-tensors 0= if exit then
   cr ." tensors (" gguf-n-tensors u. ." ):"
   gguf-n-tensors 0 ?do
      cr ."   " i gguf-tensor-name type
      ."   " i gguf-tensor-type type-name type
      ."   ["
      i gguf-tensor-ndims 0 ?do
         j i gguf-tensor-ne u.
      loop
      ." ]  off=" i gguf-tensor-offset u.
      ." nbytes=" i gguf-tensor-nbytes u.
   loop ;

\ Implement gguf dump.
: gguf-dump ( a u -- )
   gguf-open
   ." version " gguf-version u.
   ." | tensors " gguf-n-tensors u.
   ." | kv " gguf-n-kv u.
   ." | alignment " gguf-alignment u.
   ." | data-offset " gguf-data-offset u.
   cr ." metadata:"
   gguf-n-kv 0 ?do i .kv loop
   .tensors
   cr
   gguf-close ;

