\ Firth port of rdna35/rdna_ngram.f.
\ Owned uint64 n-gram hash contexts; no model, GPU or parser dependency.
\ History is newest-first; only predecessors at/before a reset token are cut.
\ magic.
$4e475231 constant rdna-ngram/magic

\ header.
8 cells constant rdna-ngram/header

\ rdna-ngram helper: field.
: rdna-ngram/field
    cells + ;

\ rdna-ngram helper: checked.
: rdna-ngram/checked
    dup @ rdna-ngram/magic <> s" invalid n-gram context" ?err ;

\ rdna-ngram helper: grams.
: rdna-ngram/grams
    1 rdna-ngram/field @ ;

\ rdna-ngram helper: per gram.
: rdna-ngram/per-gram
    2 rdna-ngram/field @ ;

\ rdna-ngram helper: heads.
: rdna-ngram/heads
    3 rdna-ngram/field @ ;

\ rdna-ngram helper: reset id.
: rdna-ngram/reset-id
    4 rdna-ngram/field @ ;

\ rdna-ngram helper: table rows.
: rdna-ngram/table-rows
    5 rdna-ngram/field @ ;

\ rdna-ngram helper: multipliers.
: rdna-ngram/multipliers
    rdna-ngram/header + ;

\ rdna-ngram helper: offsets.
: rdna-ngram/offsets
    dup rdna-ngram/grams cells swap rdna-ngram/multipliers + ;

\ rdna-ngram helper: moduli.
: rdna-ngram/moduli
    dup rdna-ngram/heads cells swap rdna-ngram/offsets + ;

\ rdna-ngram helper: history.
: rdna-ngram/history
    dup rdna-ngram/heads cells swap rdna-ngram/moduli + ;

\ rdna-ngram helper: bytes.
: rdna-ngram/bytes
    dup rdna-ngram/grams 2* 1- over rdna-ngram/heads 2* + cells rdna-ngram/header + nip ;

\ rdna-ngram helper: u mod.
: rdna-ngram/u-mod
    ( u divisor -- remainder ) >r 0 r> um/mod drop ;

\ rdna-ngram helper: ngram reset.
: ngram-reset
    ( context -- )
    rdna-ngram/checked dup rdna-ngram/grams 1- 0 ?do dup rdna-ngram/reset-id over rdna-ngram/history i cells + ! loop drop ;

\ Constructor copies the caller's immutable arrays, so no metadata borrow is
\ retained. Offsets/moduli fit signed-32-bit row indices, while products wrap u64.
\ rdna-ngram helper: ngram create.
: ngram-create
    {: | l-n l-p l-reset l-rows l-mult l-off l-mods l-count l-context :}
    ( ngram heads-per-ngram reset-token rows multipliers offsets moduli -- context )
    to l-mods to l-off to l-mult to l-rows to l-reset to l-p to l-n 0 to l-count 0 to l-context
    l-n 2 9 within l-p 1 33 within and l-rows 1 $80000000 within and
    l-reset 0 $80000000 within and 0= s" invalid n-gram geometry" ?err
    l-n 1- l-p * to l-count
    l-count 0 do l-mods i cells + @ dup 0> 0= over $7fffffff > or s" invalid n-gram modulus" ?err
    l-off i cells + @ dup 0< over l-rows > or s" invalid n-gram offset" ?err + l-rows > s" n-gram range exceeds table" ?err loop
    rdna-ngram/header l-n 2* 1- l-count 2* + cells + allocate throw to l-context
    l-context rdna-ngram/header erase rdna-ngram/magic l-context ! l-n l-context 1 rdna-ngram/field ! l-p l-context 2 rdna-ngram/field ! l-count l-context 3 rdna-ngram/field !
    l-reset l-context 4 rdna-ngram/field ! l-rows l-context 5 rdna-ngram/field !
    l-mult l-context rdna-ngram/multipliers l-n cells move l-off l-context rdna-ngram/offsets l-count cells move l-mods l-context rdna-ngram/moduli l-count cells move
    l-context ngram-reset l-context ;

\ rdna-ngram helper: ngram heads.
: ngram-heads
    ( context -- count ) rdna-ngram/checked rdna-ngram/heads ;

\ rdna-ngram helper: ngram close.
: ngram-close
    ( context -- ) rdna-ngram/checked dup dup rdna-ngram/bytes erase free throw ;

\ Every selected row is checked before writing or committing history. The
\ current reset token still hashes its own original context, as the reference does.
\ rdna-ngram helper: ngram step.
: ngram-step
    {: | l-token l-context l-dest l-capacity l-mixed l-cut l-t l-base l-h :}
    ( token context row-destination capacity-in-cells -- )
    to l-capacity to l-dest to l-context to l-token 0 to l-mixed 0 to l-cut 0 to l-t 0 to l-base 0 to l-h l-context rdna-ngram/checked drop
    l-token 0 $80000000 within 0= s" invalid n-gram token" ?err
    l-dest 0> 0= s" invalid n-gram destination" ?err
    l-capacity l-context rdna-ngram/heads < s" short n-gram row destination" ?err
    l-dest l-context dup rdna-ngram/bytes + u< l-context l-dest l-context rdna-ngram/heads cells + u< and s" n-gram output overlaps context" ?err
    l-token l-context rdna-ngram/multipliers @ * to l-mixed false to l-cut
    l-context rdna-ngram/grams 1 do
    l-context rdna-ngram/history i 1- cells + @ to l-t
    l-cut l-t l-context rdna-ngram/reset-id = or to l-cut l-cut if l-context rdna-ngram/reset-id to l-t then
    l-t l-context rdna-ngram/multipliers i cells + @ * l-mixed xor to l-mixed
    i 1- l-context rdna-ngram/per-gram * to l-base
    l-context rdna-ngram/per-gram 0 do l-base i + to l-h l-mixed l-context rdna-ngram/moduli l-h cells + @ rdna-ngram/u-mod
    l-context rdna-ngram/offsets l-h cells + @ + l-dest l-h cells + ! loop
    loop
    l-context rdna-ngram/grams 2 - begin dup 0> while
    l-context rdna-ngram/history over 1- cells + @ l-context rdna-ngram/history 2 pick cells + ! 1- repeat drop
    l-token l-context rdna-ngram/history ! ;

