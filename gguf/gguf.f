\ GGUF (ggml binary model format, version 3) reader for Firth.
\ Format spec: ~/Code/llama.cpp/ggml/include/gguf.h (reference reader
\ ggml/src/gguf.cpp). Little-endian throughout; x86-64 matches, so multi-byte
\ fields are plain unsigned fetches (C@/W@/L@/@). The file is mmap'd read-only
\ and parsed by walking a cursor, so metadata strings and tensor data are
\ zero-copy pointers into the mapping. Load ggml-types.f first.

\ ---- gguf_type (KV value types) ----

\ GT UINT8.
0 constant GT_UINT8

\ GT INT8.
1 constant GT_INT8

\ GT UINT16.
2 constant GT_UINT16

\ GT INT16.
3 constant GT_INT16

\ GT UINT32.
4 constant GT_UINT32

\ GT INT32.
5 constant GT_INT32

\ GT FLOAT32.
6 constant GT_FLOAT32

\ GT BOOL.
7 constant GT_BOOL

\ GT STRING.
8 constant GT_STRING

\ GT ARRAY.
9 constant GT_ARRAY

\ GT UINT64.
10 constant GT_UINT64

\ GT INT64.
11 constant GT_INT64

\ GT FLOAT64.
12 constant GT_FLOAT64

\ default alignment.
32 constant default-alignment

\ ---- state ----
\ All parser state belongs to an explicit context. The static default preserves
\ the original gguf-open/accessor API; scoped calls restore it even on THROW.
13 cells constant /gguf-context

\ default context.
create default-context /gguf-context allot default-context /gguf-context erase
default-context /gguf-context volatile

\ active context.
variable active-context

\ Scoped selection is process-local; zero selects the static default reader.
active-context cell volatile

\ Return the selected reader, falling back to the empty static context.
: gguf-current ( -- context )
    active-context @ ?dup 0= if default-context then ;


\ map addr.
: map-addr ( -- field ) gguf-current 0 cells + ;

\ map size.
: map-size ( -- field ) gguf-current 1 cells + ;

\ gguf fd.
: gguf-fd ( -- field ) gguf-current 2 cells + ;

\ gcur.
: gcur ( -- field ) gguf-current 3 cells + ;

\ g version.
: g-version ( -- field ) gguf-current 4 cells + ;

\ kv count.
: kv-count ( -- field ) gguf-current 5 cells + ;

\ ti count.
: ti-count ( -- field ) gguf-current 6 cells + ;

\ kv base.
: kv-base ( -- field ) gguf-current 7 cells + ;

\ ti base.
: ti-base ( -- field ) gguf-current 8 cells + ;

\ data offset.
: data-offset ( -- field ) gguf-current 9 cells + ;

\ rec.
: rec ( -- field ) gguf-current 10 cells + ;

\ map borrows.
: map-borrows ( -- field ) gguf-current 11 cells + ;

\ parsed.
: parsed ( -- field ) gguf-current 12 cells + ;

\ /kv.
6 constant /kv

\ /ti.
9 constant /ti

\ ---- little-endian cursor readers ----
\ Every read and skip proves its whole span before touching the mapping.

\ remaining.
: remaining ( -- bytes ) map-size @ gcur @ map-addr @ - - ;

\ need.
: gguf-need ( bytes -- )
   dup 0< swap remaining > or s" truncated or oversized GGUF field" ?err ;

\ adv.
: adv ( n -- ) dup gguf-need gcur +! ;

\ u8@.
: u8@  ( -- u ) 1 gguf-need gcur @ c@ 1 adv ;

\ u16@.
: u16@ ( -- u ) 2 gguf-need gcur @ w@ 2 adv ;

\ u32@.
: u32@ ( -- u ) 4 gguf-need gcur @ u32-field@ 4 adv ;

\ u64@.
: u64@ ( -- u ) 8 gguf-need gcur @ @ 8 adv ;

\ rd str.
: rd-str ( -- a u ) u64@ dup gguf-need gcur @ swap dup adv ;

\ ---- gguf_type element sizes (fixed-width scalar types only) ----

\ scalar size.
: scalar-size ( gtype -- n )
   case
     GT_UINT8   of 1 endof   GT_INT8   of 1 endof
     GT_UINT16  of 2 endof   GT_INT16  of 2 endof
     GT_UINT32  of 4 endof   GT_INT32  of 4 endof
     GT_FLOAT32 of 4 endof   GT_BOOL   of 1 endof
     GT_UINT64  of 8 endof   GT_INT64  of 8 endof
     GT_FLOAT64 of 8 endof
     true s" unsupported gguf scalar type" ?err
   endcase ;

\ skip scalar.
: skip-scalar ( gtype -- )   \ advance the cursor past one scalar value
   dup GT_STRING = if drop rd-str 2drop else scalar-size adv then ;

\ ---- record addressing ----

\ kv[].
: kv[] ( idx -- addr )
   dup 0 kv-count @ within 0= s" invalid GGUF metadata index" ?err
   /kv cells * kv-base @ + ;

\ ti[].
: ti[] ( idx -- addr )
   dup 0 ti-count @ within 0= s" invalid GGUF tensor index" ?err
   /ti cells * ti-base @ + ;

\ ---- KV accessors (public) ----

\ gguf n kv.
: gguf-n-kv       ( -- n ) kv-count @ ;

\ gguf key.
: gguf-key        ( idx -- a u ) kv[] dup @ swap cell+ @ ;

\ gguf kv type.
: gguf-kv-type    ( idx -- t ) kv[] 2 cells + @ ;

\ gguf arr type.
: gguf-arr-type   ( idx -- t ) kv[] 3 cells + @ ;

\ gguf arr n.
: gguf-arr-n      ( idx -- n ) kv[] 4 cells + @ ;

\ gguf kv data.
: gguf-kv-data    ( idx -- a ) kv[] 5 cells + @ ;

\ gguf arr data.
: gguf-arr-data   ( idx -- a ) gguf-kv-data ;

\ gguf val u8.
: gguf-val-u8   ( idx -- u ) gguf-kv-data c@ ;

\ gguf val i8.
: gguf-val-i8   ( idx -- n ) gguf-kv-data c@ dup 127 > if 256 - then ;

\ gguf val u16.
: gguf-val-u16  ( idx -- u ) gguf-kv-data w@ ;

\ gguf val i16.
: gguf-val-i16  ( idx -- n ) gguf-val-u16 dup 32767 > if 65536 - then ;

\ gguf val u32.
: gguf-val-u32  ( idx -- u ) gguf-kv-data u32-field@ ;

\ gguf val i32.
: gguf-val-i32  ( idx -- n ) gguf-val-u32 dup $80000000 and if $100000000 - then ;

\ gguf val u64.
: gguf-val-u64  ( idx -- u ) gguf-kv-data @ ;

\ gguf val i64.
: gguf-val-i64  ( idx -- n ) gguf-val-u64 ;

\ gguf val f32.
: gguf-val-f32  ( idx -- bits ) gguf-kv-data u32-field@ ;   \ raw IEEE-754 bit pattern

\ gguf val f64.
: gguf-val-f64  ( idx -- bits ) gguf-kv-data @ ;

\ gguf val bool.
: gguf-val-bool ( idx -- flag ) gguf-kv-data c@ 0<> ;

\ gguf val str.
: gguf-val-str  ( idx -- a u ) gguf-kv-data dup @ swap 8 + swap ;

\ gguf find key.
: gguf-find-key ( a u -- idx | -1 )
   kv-count @ 0 ?do
      2dup i gguf-key compare 0= if 2drop i unloop exit then
   loop 2drop -1 ;

\ ---- tensor accessors (public) ----

\ gguf n tensors.
: gguf-n-tensors   ( -- n ) ti-count @ ;

\ gguf tensor name.
: gguf-tensor-name ( idx -- a u ) ti[] dup @ swap cell+ @ ;

\ gguf find tensor.
: gguf-find-tensor ( a u -- idx | -1 )
   ti-count @ 0 ?do
      2dup i gguf-tensor-name compare 0= if 2drop i unloop exit then
   loop 2drop -1 ;

\ gguf tensor type.
: gguf-tensor-type ( idx -- t ) ti[] 2 cells + @ ;

\ gguf tensor ndims.
: gguf-tensor-ndims ( idx -- n ) ti[] 3 cells + @ ;

\ gguf tensor ne.
: gguf-tensor-ne ( idx dim -- n )
   dup 0 4 within 0= s" invalid GGUF tensor dimension" ?err
   swap ti[] swap 4 + cells + @ ;

\ gguf tensor offset.
: gguf-tensor-offset ( idx -- off ) ti[] 8 cells + @ ;

\ gguf tensor nelems.
: gguf-tensor-nelems ( idx -- n )
   dup 0 gguf-tensor-ne  over 1 gguf-tensor-ne size*
   over 2 gguf-tensor-ne size*  over 3 gguf-tensor-ne size*  nip ;

\ gguf tensor nbytes.
: gguf-tensor-nbytes ( idx -- n )
   dup gguf-tensor-nelems swap gguf-tensor-type type-nbytes ;

\ gguf tensor data.
: gguf-tensor-data ( idx -- addr )   \ absolute address of tensor data in mapping
   gguf-tensor-offset data-offset @ + map-addr @ + ;

\ gguf version.
: gguf-version    ( -- u ) g-version @ ;

\ gguf data offset.
: gguf-data-offset ( -- off ) data-offset @ ;

\ gguf alignment.
: gguf-alignment ( -- a )
   s" general.alignment" gguf-find-key dup -1 = if
      drop default-alignment else
      dup gguf-kv-type GT_UINT32 <> s" alignment must be UINT32" ?err gguf-val-u32 then ;

\ ---- parsing ----

\ align up.
: align-up ( x a -- x' ) 1- dup >r size+ r> invert and ;

\ parse kv.
: parse-kv ( idx -- )
   kv[] rec !
   rd-str  rec @ cell+ !  rec @ !       \ key-u, key-a
   u32@ dup  rec @ 2 cells + !          \ type
   GT_ARRAY = if
      u32@ rec @ 3 cells + !            \ arr-type
      u64@ rec @ 4 cells + !            \ count
      gcur @ rec @ 5 cells + !          \ data-a (first element)
      rec @ 3 cells + @  rec @ 4 cells + @    ( atype count )
      over GT_STRING = if
         nip dup 0< over remaining 8 / > or s" oversized GGUF string array" ?err
         0 ?do rd-str 2drop loop
      else
         swap scalar-size size* adv
      then
   else
      0 rec @ 3 cells + !               \ arr-type n/a
      1 rec @ 4 cells + !               \ count 1
      gcur @ rec @ 5 cells + !          \ data-a (value start)
      rec @ 2 cells + @ skip-scalar
   then ;

\ parse tensor.
: parse-tensor ( idx -- )
   ti[] rec !
   rd-str  rec @ cell+ !  rec @ !       \ name-u, name-a
   u32@ dup 1 5 within 0= s" GGUF tensor rank must be 1..4" ?err
   dup rec @ 3 cells + !          \ n_dims
   1 rec @ 4 cells + !  1 rec @ 5 cells + !   \ ne defaults -> 1
   1 rec @ 6 cells + !  1 rec @ 7 cells + !
   0 ?do u64@ dup 0> 0= s" GGUF tensor dimensions must be positive signed cells" ?err
      rec @ 4 i + cells + ! loop      \ ne[0..n_dims-1]
   u32@ rec @ 2 cells + !               \ ggml type
   u64@ rec @ 8 cells + !               \ data offset
;

\ Prove the file span and quantized row geometry before exposing any tensor.

\ validate tensor.
: validate-tensor ( idx -- )
   {: idx :}
   idx gguf-tensor-type supported-type drop
   idx 0 gguf-tensor-ne idx gguf-tensor-type type-blck mod
      s" quantized tensor row is not block aligned" ?err
   idx gguf-tensor-nbytes dup 0> 0= s" invalid tensor byte count" ?err
   idx gguf-tensor-offset dup 0< s" oversized tensor offset" ?err
   dup gguf-alignment mod s" unaligned tensor offset" ?err
   dup map-size @ data-offset @ - > s" tensor starts outside file" ?err
   map-size @ data-offset @ - swap - > s" tensor extends outside file" ?err ;

\ finish parse.
: finish-parse ( -- )
   gguf-alignment dup 0> over dup 1- and 0= and 0= s" alignment must be a positive power of two" ?err
   gcur @ map-addr @ - swap align-up data-offset !
   ti-count @ if data-offset @ map-size @ > s" missing aligned tensor data" ?err then
   ti-count @ 0 ?do i validate-tensor loop true parsed ! ;

\ Borrow/release the selected validated mapping. Close refuses live borrowers;

\ the GPU bridge retains it through registration and every derived view.

\ gguf mapping.
: gguf-mapping ( -- host bytes )
   parsed @ 0= s" no validated GGUF mapping" ?err map-addr @ map-size @ ;

\ gguf retain.
: gguf-retain ( -- ) gguf-mapping 2drop 1 map-borrows +! ;

\ gguf release.
: gguf-release ( -- )
   map-borrows @ 0= s" unmatched GGUF mapping release" ?err -1 map-borrows +! ;

\ gguf tensor span.
: gguf-tensor-span ( idx -- host bytes )
   parsed @ 0= s" no validated GGUF mapping" ?err
   dup validate-tensor dup gguf-tensor-data swap gguf-tensor-nbytes ;

\ Safe after partial opens as well as normal closes; never close stdin or
\ unmap a live borrowed range. Resource slots reset immediately on release.

\ gguf close.
: gguf-close ( -- )
   map-borrows @ s" GGUF mapping still borrowed" ?err
   0 parsed !
   kv-base @ ?dup if free throw 0 kv-base ! then
   ti-base @ ?dup if free throw 0 ti-base ! then
   map-addr @ ?dup if map-size @ munmap s" GGUF unmap failed" ?err 0 map-addr ! then
   gguf-fd @ if gguf-fd @ 1- close-file throw 0 gguf-fd ! then
   0 map-size ! 0 gcur ! 0 kv-count ! 0 ti-count ! 0 data-offset ! ;

\ (gguf open).
: (gguf-open) ( a u -- )
   r/o open-file throw 1+ gguf-fd !
   gguf-fd @ 1- file-size throw dup s" GGUF file exceeds host size range" ?err drop
   dup 24 < over 0< or s" GGUF header is truncated or file is oversized" ?err map-size !
   0 map-size @ 1 2 gguf-fd @ 1- 0 mmap
   dup -1 = s" mmap failed" ?err dup map-addr ! gcur !
   u32@ $46554747 <> s" not a GGUF file" ?err
   u32@ dup 3 <> s" only GGUF version 3 is supported" ?err g-version !
   u64@ dup 0< over remaining 32 / > or s" oversized GGUF tensor count" ?err ti-count !
   u64@ dup 0< over remaining 13 / > or s" oversized GGUF metadata count" ?err kv-count !
   kv-count @ 1 max /kv cells size* allocate throw kv-base !
   ti-count @ 1 max /ti cells size* allocate throw ti-base !
   kv-count @ 0 ?do i parse-kv loop
   ti-count @ 0 ?do i parse-tensor loop finish-parse ;

\ Open is transactional. Failed parsing unwinds mapping/file/metadata before
\ rethrowing, so a subsequent valid open can succeed in the same process.

\ gguf open.
: gguf-open ( a u -- )
   gguf-fd @ s" GGUF reader already open" ?err
   ['] (gguf-open) catch ?dup if >r 2drop gguf-close r> throw then ;

\ Allocate an independent reader, initially closed. Caller owns the context.

\ gguf context new.
: gguf-context-new ( -- context )
   /gguf-context allocate throw dup /gguf-context erase
   ;

\ Run any existing accessor/open/close with this context. Other stack arguments
\ belong to XT. Restore the previous context before propagating an exception.

\ gguf with.
: gguf-with ( i*x context xt -- j*x )
   swap active-context @ >r active-context ! catch r> active-context ! throw ;

\ Used by composite owners to preflight all children before releasing any.

\ gguf context borrows.
: gguf-context-borrows ( context -- count ) 11 cells + @ ;

\ Close and free a caller-owned context. A borrow rejection leaves it intact.

\ gguf context free.
: gguf-context-free ( context -- )
   dup default-context = over gguf-current = or s" cannot free active/default GGUF context" ?err
   dup ['] gguf-close gguf-with free throw ;

