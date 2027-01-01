\ Firth port of rdna35/kernel_prepare.f.

\ Shared host-code retention for one loaded model. Disabled standalone emitters
\ keep their original behavior. Sealed models reject new compilation keys.

\ slots.
256
constant kernel-prepare/slots

\ entry.
7 cells
constant kernel-prepare//entry

\ byte limit.
4194304
constant kernel-prepare/byte-limit

\ Storage for table.
create kernel-prepare/table

kernel-prepare/slots kernel-prepare//entry * allot

\ Storage for arena.
variable kernel-prepare/arena

\ Storage for used.
variable kernel-prepare/used

\ Storage for count.
variable kernel-prepare/count

\ Storage for mode.
variable kernel-prepare/mode

\ Storage for hits.
variable kernel-prepare/hits

\ Storage for builds.
variable kernel-prepare/builds

\ Storage for sealed generation.
variable kernel-prepare/sealed-generation

\ kernel-prepare helper: entry.
: kernel-prepare/entry
    kernel-prepare//entry * kernel-prepare/table + ;

\ kernel-prepare helper: field.
: kernel-prepare/field
    cells + ;

\ kernel-prepare helper: hash key.
: kernel-prepare/hash-key
    ( a b c n xt -- slot )
    3 rshift xor 131 * xor 131 * xor 131 * xor kernel-prepare/slots 1- and ;

\ kernel-prepare helper: find.
: kernel-prepare/find
    {: | l-a l-b l-c l-n l-xt l-slot l-e :}
    ( a b c n xt -- entry )
    to l-xt to l-n to l-c to l-b to l-a 0 to l-slot 0 to l-e l-a l-b l-c l-n l-xt kernel-prepare/hash-key to l-slot
    kernel-prepare/slots 0 do l-slot kernel-prepare/entry to l-e
    l-e @ 0= if l-e unloop exit then
    l-e @ l-xt = l-e 1 kernel-prepare/field @ l-a = and l-e 2 kernel-prepare/field @ l-b = and
    l-e 3 kernel-prepare/field @ l-c = and l-e 4 kernel-prepare/field @ l-n = and if l-e unloop exit then
    l-slot 1+ kernel-prepare/slots 1- and to l-slot
    loop true s" prepared kernel table full" ?err 0 ;

\ kernel-prepare helper: compile.
: kernel-prepare/compile
    {: | l-a l-b l-c l-n l-xt :}
    ( a b c n xt -- elf bytes )
    to l-xt to l-n to l-c to l-b to l-a
    l-n case 0 of endof 1 of l-a endof 2 of l-a l-b endof 3 of l-a l-b l-c endof
    true s" prepared kernel arity" ?err
    endcase l-xt execute ;

\ kernel-prepare helper: prepared code.
: prepared-code
    {: | l-a l-b l-c l-n l-xt l-e l-source l-bytes l-dest :}
    ( a b c arity compiler -- elf bytes )
    to l-xt to l-n to l-c to l-b to l-a 0 to l-e 0 to l-source 0 to l-bytes 0 to l-dest
    kernel-prepare/mode @ 0= if l-a l-b l-c l-n l-xt kernel-prepare/compile exit then
    l-a l-b l-c l-n l-xt kernel-prepare/find to l-e
    l-e @ if 1 kernel-prepare/hits +! l-e 5 kernel-prepare/field @ l-e 6 kernel-prepare/field @ exit then
    kernel-prepare/mode @ 2 = s" unprepared kernel in sealed model" ?err
    l-a l-b l-c l-n l-xt kernel-prepare/compile to l-bytes to l-source
    l-bytes 0> 0= s" empty prepared kernel" ?err
    l-bytes kernel-prepare/byte-limit kernel-prepare/used @ - > s" prepared kernel byte capacity" ?err
    kernel-prepare/arena @ kernel-prepare/used @ + to l-dest l-source l-dest l-bytes move l-bytes kernel-prepare/used +!
    l-a l-e 1 kernel-prepare/field ! l-b l-e 2 kernel-prepare/field ! l-c l-e 3 kernel-prepare/field ! l-n l-e 4 kernel-prepare/field !
    l-dest l-e 5 kernel-prepare/field ! l-bytes l-e 6 kernel-prepare/field ! l-xt l-e ! 1 kernel-prepare/count +! 1 kernel-prepare/builds +! l-dest l-bytes ;

\ kernel-prepare helper: kernel prepare open.
: kernel-prepare-open
    kernel-prepare/arena @ s" prepared kernels already open" ?err
    kernel-prepare/byte-limit allocate throw kernel-prepare/arena ! kernel-prepare/table kernel-prepare/slots kernel-prepare//entry * erase
    0 kernel-prepare/used ! 0 kernel-prepare/count ! 0 kernel-prepare/hits ! 0 kernel-prepare/builds ! 1 kernel-prepare/mode ! ;

\ kernel-prepare helper: kernel prepare each.
: kernel-prepare-each
    {: | l-xt l-e :}
    ( callback -- )
    to l-xt 0 to l-e kernel-prepare/slots 0 do i kernel-prepare/entry to l-e l-e @ if l-e 5 kernel-prepare/field @ l-e 6 kernel-prepare/field @ l-xt execute then loop ;

\ kernel-prepare helper: kernel prepare seal.
: kernel-prepare-seal
    code-generation-count kernel-prepare/sealed-generation ! 2 kernel-prepare/mode ! ;

\ kernel-prepare helper: kernel prepare check.
: kernel-prepare-check
    kernel-prepare/mode @ 2 = if code-generation-count kernel-prepare/sealed-generation @ <>
    s" code generation inside prepared model execution" ?err then ;

\ kernel-prepare helper: kernel prepare stats.
: kernel-prepare-stats
    ( -- hits builds entries bytes ) kernel-prepare/hits @ kernel-prepare/builds @ kernel-prepare/count @ kernel-prepare/used @ ;

\ kernel-prepare helper: kernel prepare close.
: kernel-prepare-close
    kernel-prepare/arena @ ?dup if free throw 0 kernel-prepare/arena ! then 0 kernel-prepare/mode !
    kernel-prepare/table kernel-prepare/slots kernel-prepare//entry * erase 0 kernel-prepare/used ! 0 kernel-prepare/count ! ;

\ Prepared ELF addresses and registry state belong to the current process.
kernel-prepare/table kernel-prepare/slots kernel-prepare//entry * volatile

\ The host allocation cannot be reopened by restoring an old pointer.
kernel-prepare/arena cell volatile

\ Restart an empty preparation scope in saved images.
kernel-prepare/used cell volatile
kernel-prepare/count cell volatile
kernel-prepare/mode cell volatile
kernel-prepare/hits cell volatile
kernel-prepare/builds cell volatile
kernel-prepare/sealed-generation cell volatile

