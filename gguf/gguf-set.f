\ Owned multi-file GGUF manifest. Requires ggml-types.f and gguf.f.
\ No GPU dependency; shard data remains mmap'd and quantized.

\ Set fields: contexts, shard count, descriptors, tensor count, hash index,
\ hash slots, borrowers. Descriptor fields cache validated immutable metadata.
7 cells constant /set

\ Define the /descriptor constant.
14 cells constant /descriptor

\ field.
: field ( object index -- address ) cells + ;

\ contexts.
: contexts 0 field ;

\ shards.
: shards 1 field ;

\ records.
: records 2 field ;

\ tensors.
: tensors 3 field ;

\ index table.
: index-table 4 field ;

\ slots.
: slots 5 field ;

\ borrows.
: borrows 6 field ;

\ shard.
: shard ( i set -- context ) contexts @ swap cells + @ ;

\ descriptor.
: descriptor ( i set -- record ) records @ swap /descriptor * + ;

\ release field.
: release-field ( address -- ) dup @ ?dup if free throw 0 swap ! else drop then ;

\ alloc.
: alloc ( bytes -- a ) allocate throw ;

\ hash.
: hash ( a n -- u ) $cbf29ce484222325 -rot bounds ?do i c@ xor $100000001b3 * loop ;

\ Split keys use integer GGUF types. Never accept signed negatives or silently
\ narrow a 64-bit size. A missing key returns -1 for single-file detection.

\ metadata integer.
: metadata-integer ( a n -- value|-1 )
   gguf-find-key dup -1 = if exit then
   dup gguf-kv-type case
      GT_UINT16 of gguf-val-u16 endof GT_UINT32 of gguf-val-u32 endof
      GT_INT32 of gguf-val-i32 endof GT_UINT64 of gguf-val-u64 endof
      GT_INT64 of gguf-val-i64 endof
      true s" split metadata must be integer" ?err
   endcase dup 0< s" negative split metadata" ?err ;

\ split number.
: split-number s" split.no" metadata-integer ;

\ split count.
: split-count s" split.count" metadata-integer ;

\ split total.
: split-total s" split.tensors.count" metadata-integer ;

\ count tensors.
: count-tensors gguf-n-tensors ;

\ close preflight.
: close-preflight ( set -- )
   dup borrows @ s" GGUF set still borrowed" ?err
   dup contexts @ if dup shards @ 0 ?do i over shard ?dup if
      gguf-context-borrows 1 > s" GGUF shard still borrowed" ?err then loop then drop ;

\ destroy.
: destroy ( set -- )
   {: set :} set close-preflight
   set contexts @ if set shards @ 0 ?do i set shard ?dup if
      dup gguf-context-borrows if dup ['] gguf-release gguf-with then gguf-context-free then loop then
   set contexts release-field set records release-field set index-table release-field set free throw ;

\ All tensors carry their original owner/context. Returned addresses are valid
\ only while the set is open or retained by a GPU lease.

\ record tensor.
: record-tensor ( local context record -- )
   {: local context record :}
   local context ['] gguf-tensor-name gguf-with record cell+ ! record !
   context record 2 field ! local record 3 field !
   local context ['] gguf-tensor-type gguf-with record 4 field !
   local context ['] gguf-tensor-ndims gguf-with record 5 field !
   4 0 do local i context ['] gguf-tensor-ne gguf-with record 6 i + field ! loop
   local context ['] gguf-tensor-span gguf-with record 11 field ! record 10 field !
   record 6 field @ record 4 field @ type-blck / record 4 field @ type-size size*
   record 12 field ! ;

\ record name.
: record-name ( record -- a n ) dup @ swap cell+ @ ;

\ insert record.
: insert-record ( i set -- )
   {: i set :} i set descriptor record-name hash set slots @ 1- and
   begin dup cells set index-table @ + @ ?dup while
      1- set descriptor record-name i set descriptor record-name compare 0= s" duplicate tensor name across GGUF set" ?err
      1+ set slots @ 1- and
   repeat cells set index-table @ + i 1+ swap ! ;

\ build index.
: build-index ( total set -- )
   {: total set | index context :} total set tensors ! total 1 max /descriptor size* alloc set records !
   2 total 2* 1 max begin 2dup < while swap 2* swap repeat drop
   dup set slots ! cells alloc dup set index-table ! set slots @ cells erase
   0 to index set shards @ 0 ?do
      i set shard to context context ['] count-tensors gguf-with 0 ?do
         i context index set descriptor record-tensor index set insert-record
         index 1+ to index
      loop
   loop ;

\ A split filename ends -00001-of-00004.gguf. Build siblings with a fixed
\ five-digit field; verify this matches the first shard's metadata first.

\ digits5.
: digits5 ( n destination -- )
   {: n dest :} 5 0 do n 10 /mod to n 48 + dest 4 i - + c! loop
   n s" split filename number exceeds five digits" ?err ;

\ shard name.
: shard-name ( first n ordinal count buffer -- )
   {: first n ordinal count buffer :}
   n 20 < s" split GGUF filename is too short" ?err
   first buffer n move [char] - buffer n 20 - + c!
   ordinal buffer n 19 - + digits5
   s" -of-" drop buffer n 14 - + 4 move
   count buffer n 10 - + digits5
   s" .gguf" drop buffer n 5 - + 5 move ;

\ validate shard.
: validate-shard ( ordinal count total context -- )
   {: ordinal count total context :}
   context ['] split-number gguf-with ordinal <> s" wrong split.no" ?err
   context ['] split-count gguf-with count <> s" inconsistent split.count" ?err
   context ['] split-total gguf-with total <> s" inconsistent split tensor total" ?err ;

\ open context.
: open-context ( path n ordinal set -- context )
   {: path n ordinal set :} gguf-context-new dup set contexts @ ordinal cells + !
   path n 2 pick ['] gguf-open gguf-with
   dup ['] gguf-retain gguf-with ;

\ assemble.
: assemble ( path n set -- )
   {: path n set | first count total actual buffer :}
   1 set shards ! cell alloc dup set contexts ! 0 swap !
   path n 0 set open-context to first
   first ['] split-count gguf-with to count
   count -1 = if
      first ['] split-number gguf-with -1 <> first ['] split-total gguf-with -1 <> or
         s" incomplete split metadata" ?err
      first ['] count-tensors gguf-with set build-index exit
   then
   count 1 65 within 0= s" GGUF set supports 1..64 shards" ?err
   first ['] split-total gguf-with dup 0< over 1000000 > or s" invalid split tensor count" ?err to total
   0 count total first validate-shard
   count cells alloc dup count cells erase dup first swap !
   set contexts @ free throw set contexts ! count set shards !
   \ Path scratch is owned by the set temporarily, so failed opens free it too.
   n 1+ alloc dup set index-table ! to buffer
   path n 1 count buffer shard-name
   path n buffer n compare s" first split filename does not match metadata" ?err
   0 to actual
   count 0 ?do
      i if path n i 1+ count buffer shard-name buffer n i set open-context drop then
      i count total i set shard validate-shard
      i set shard ['] count-tensors gguf-with actual + to actual
   loop
   actual total <> s" split GGUF tensor total mismatch" ?err
   set index-table release-field total set build-index ;

\ Opening is transactional; the caller receives ownership only after every
\ shard and descriptor is validated and the unique-name index is complete.

\ gguf set open.
: gguf-set-open ( path n -- set )
   {: path n | set error :} /set alloc dup /set erase to set
   path n set ['] assemble catch ?dup if
      to error 2drop drop set destroy error throw
   then set ;

\ gguf set close.
: gguf-set-close ( set -- ) destroy ;

\ gguf set retain.
: gguf-set-retain ( set -- ) borrows 1 swap +! ;

\ gguf set release.
: gguf-set-release ( set -- ) dup borrows @ 0= s" unmatched GGUF set release" ?err borrows -1 swap +! ;

\ gguf set count.
: gguf-set-count ( set -- n ) tensors @ ;

\ gguf set shards.
: gguf-set-shards ( set -- n ) shards @ ;

\ gguf set metadata.
: gguf-set-metadata ( set -- context ) 0 swap shard ;

\ gguf set tensor.
: gguf-set-tensor ( i set -- descriptor )
   {: i set :} i 0 set tensors @ within 0= s" GGUF set tensor index out of range" ?err
   i set descriptor ;

\ gguf set name.
: gguf-set-name ( i set -- a n ) gguf-set-tensor record-name ;

\ gguf set find.
: gguf-set-find ( a n set -- i|-1 )
   {: a n set :} a n hash set slots @ 1- and
   begin dup cells set index-table @ + @ ?dup while
      1- dup set descriptor record-name a n compare 0= if nip exit then drop
      1+ set slots @ 1- and
   repeat drop -1 ;

\ gguf set type.
: gguf-set-type ( i set -- kind ) gguf-set-tensor 4 field @ ;

\ gguf set ne.
: gguf-set-ne ( i dimension set -- n )
   {: i dim set :} dim 0 4 within 0= s" invalid GGUF set dimension" ?err
   i set gguf-set-tensor 6 dim + field @ ;

\ gguf set span.
: gguf-set-span ( i set -- host bytes ) gguf-set-tensor dup 10 field @ swap 11 field @ ;

\ Return one 2-D matrix from a 2-D/3-D tensor, without copying or narrowing
\ its host offset. This is the shared expert view contract.

\ gguf set matrix.
: gguf-set-matrix ( i expert set -- host bytes K M kind )
   {: i expert set | record bytes :} i set gguf-set-tensor to record
   record 5 field @ 2 4 within 0= s" tensor is not a matrix/expert stack" ?err
   expert 0 record 8 field @ within 0= s" expert index out of range" ?err
   record 12 field @ record 7 field @ size* to bytes
   record 10 field @ expert bytes size* size+ bytes
   record 6 field @ record 7 field @ record 4 field @ ;

\ Select a row inside one expert. CPU PLE gather uses this 64-bit host path
\ even when the full embedding table exceeds the GPU u32 offset ABI.

\ gguf set row.
: gguf-set-row ( i row expert set -- host bytes )
   {: i row expert set | record :} i set gguf-set-tensor to record
   row 0 record 7 field @ within 0= s" tensor row out of range" ?err
   i expert set gguf-set-matrix drop 2drop drop
   row record 12 field @ size* size+ record 12 field @ ;

