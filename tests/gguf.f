\ GGUF malformed-file matrix and transactional recovery checks.

\ Reserve storage for fixture.
create fixture 2048 allot

\ Store cursor state.
variable cursor

\ Store length state.
variable length

\ Store tests state.
variable tests

\ Implement byte,.
: byte, fixture cursor @ + c! 1 cursor +! ;

\ Implement long,.
: long, dup $ff and byte, 8 rshift dup $ff and byte,
   8 rshift dup $ff and byte, 8 rshift byte, ;

\ Implement quad,.
: quad, dup $ffffffff and long, 32 rshift long, ;

\ Implement text,.
: text, dup quad, bounds ?do i c@ byte, loop ;

\ Implement init fixture.
: init-fixture
   fixture 2048 erase 0 cursor !
   $46554747 long, 3 long, 1 quad, 0 quad,
   s" weights" text, 2 long, 33 quad, 3 quad, 0 long, 0 quad,
   cursor @ 31 + -32 and cursor !
   99 0 do i s>f fixture cursor @ + sf! 4 cursor +! loop
   cursor @ length ! ;

\ Implement save fixture.
: save-fixture
   s" /fixture.gguf" test-path w/o create-file throw >r
   fixture length @ r@ write-file throw r> close-file throw ;

\ Implement open fixture.
: open-fixture s" /fixture.gguf" test-path gguf-open ;

\ Implement reject fixture.
: reject-fixture
   save-fixture ['] open-fixture catch dup -2 <> s" malformed fixture did not fail cleanly" ?err drop
   map-addr @ kv-base @ or ti-base @ or gguf-fd @ 0<> or
      s" parser leaked resources after rejection" ?err
   init-fixture save-fixture open-fixture gguf-close 1 tests +! ;

\ Implement missing file.
: missing-file s" /no-such-fixture.gguf" test-path gguf-open ;

\ Implement bad index.
: bad-index -1 gguf-tensor-span 2drop ;

\ Implement bad dim.
: bad-dim 0 4 gguf-tensor-ne drop ;

\ Implement removed type.
: removed-type 32 4 type-nbytes drop ;

\ Implement partial block.
: partial-block 33 8 type-nbytes drop ;

\ Implement multiply overflow.
: multiply-overflow $7fffffffffffffff 2 size* drop ;

\ Implement add overflow.
: add-overflow $7fffffffffffffff 1 size+ drop ;

\ Implement reject word.
: reject-word ( xt -- ) catch 0= s" expected checked API rejection" ?err ;

\ Implement metadata header.
: metadata-header ( type -- )
   fixture 2048 erase 0 cursor !
   $46554747 long, 3 long, 0 quad, 1 quad,
   s" general.alignment" text, long, ;

\ Implement metadata errors.
: metadata-errors
   4 metadata-header 0 long, cursor @ length ! reject-fixture
   4 metadata-header 3 long, cursor @ length ! reject-fixture
   10 metadata-header 32 quad, cursor @ length ! reject-fixture
   12 metadata-header cursor @ length ! reject-fixture
   8 metadata-header -1 quad, cursor @ length ! reject-fixture
   8 metadata-header 4096 quad, cursor @ length ! reject-fixture
   9 metadata-header 4 long, -1 quad, cursor @ length ! reject-fixture
   9 metadata-header 4 long, $7fffffffffffffff quad, cursor @ length ! reject-fixture
   9 metadata-header 8 long, 1 quad, -1 quad, cursor @ length ! reject-fixture
   9 metadata-header 8 long, 2 quad, 0 quad, cursor @ length ! reject-fixture
   9 metadata-header 9 long, 0 quad, cursor @ length ! reject-fixture ;

\ Implement run safety.
: run-safety
   init-fixture save-fixture open-fixture
   0 gguf-tensor-span nip 396 <> s" valid tensor span mismatch" ?err
   gguf-retain ['] gguf-close reject-word gguf-release
   ['] bad-index reject-word ['] bad-dim reject-word gguf-close gguf-close
   ['] removed-type reject-word ['] partial-block reject-word
   ['] multiply-overflow reject-word ['] add-overflow reject-word
   ['] missing-file reject-word
   \ Reject EVERY truncated prefix, including metadata, padding and data.
   init-fixture length @ 0 do init-fixture i length ! reject-fixture loop
   init-fixture 2 fixture 4 + l! reject-fixture
   init-fixture -1 fixture 8 + ! reject-fixture
   init-fixture -1 fixture 16 + ! reject-fixture
   init-fixture -1 fixture 24 + ! reject-fixture
   \ rank at 39; dimensions at 43/51; type 59; offset 63; blob 96.
   init-fixture 5 fixture 39 + l! reject-fixture
   init-fixture 0 fixture 39 + l! reject-fixture
   init-fixture 0 fixture 43 + ! reject-fixture
   init-fixture $7fffffffffffffff fixture 43 + ! reject-fixture
   init-fixture 4 fixture 59 + l! reject-fixture
   init-fixture 43 fixture 59 + l! reject-fixture
   init-fixture 8 fixture 59 + l! reject-fixture
   init-fixture 1 fixture 63 + ! reject-fixture
   init-fixture -1 fixture 63 + ! reject-fixture
   init-fixture 4096 fixture 63 + ! reject-fixture
   metadata-errors
   ." GGUF safety: " tests @ . ." malformed files rejected, recovery and borrow/API checks passed" cr ;


run-safety

\ Keep a manifest alive while testing its borrow rejection and tensor views.
variable test-set

\ Keep an independent reader while the default reader remains closed.
variable test-context

\ Reject closing a borrowed manifest.
: close-test-set ( -- )
    test-set @ gguf-set-close ;

\ Build either shard with immutable split metadata and a distinct tensor name.
: init-shard ( ordinal -- )
    {: ordinal :}
    fixture 2048 erase 0 cursor !
    $46554747 long, 3 long, 1 quad, 3 quad,
    s" split.no" text, 2 long, ordinal byte, 0 byte,
    s" split.count" text, 2 long, 2 byte, 0 byte,
    s" split.tensors.count" text, 5 long, 2 long,
    ordinal if s" weights1" else s" weights0" then text,
    2 long, 33 quad, 3 quad, 0 long, 0 quad,
    cursor @ 31 + -32 and cursor !
    99 0 do i s>f fixture cursor @ + sf! 4 cursor +! loop
    cursor @ length ! ;

\ Save the current fixture to a counted path under the private test root.
: save-shard ( a n -- )
    test-path w/o create-file throw >r
    fixture length @ r@ write-file throw r> close-file throw ;

\ Check independent contexts, split ownership, indexing, and expert row slices.
: gguf-set-regressions ( -- )
    0 0 1 2 -1 0 mmap -1 = test-assert
    init-fixture save-fixture
    gguf-context-new test-context !
    s" /fixture.gguf" test-path test-context @ ['] gguf-open gguf-with
    test-context @ ['] gguf-n-tensors gguf-with 1 = test-assert
    parsed @ 0= test-assert
    test-context @ gguf-context-free
    s" /fixture.gguf" test-path gguf-set-open test-set !
    test-set @ gguf-set-count 1 = test-assert
    s" weights" test-set @ gguf-set-find 0= test-assert
    0 1 0 test-set @ gguf-set-row
    132 = test-assert sf@ 33e f= test-assert
    test-set @ gguf-set-retain ['] close-test-set test-reject
    test-set @ gguf-set-release test-set @ gguf-set-close
    0 init-shard s" /shard-00001-of-00002.gguf" save-shard
    1 init-shard s" /shard-00002-of-00002.gguf" save-shard
    s" /shard-00001-of-00002.gguf" test-path gguf-set-open test-set !
    test-set @ gguf-set-count 2 = test-assert
    test-set @ gguf-set-shards 2 = test-assert
    s" weights1" test-set @ gguf-set-find 1 = test-assert
    1 0 test-set @ gguf-set-ne 33 = test-assert
    test-set @ gguf-set-close
    ." gguf context and split-shard regressions passed" cr ;

gguf-set-regressions

