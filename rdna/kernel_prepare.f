\ Shared host-code retention for one loaded model. Disabled standalone emitters
\ keep their original behavior. Sealed models reject new compilation keys.
package kernel-prepare
256 constant slots
7 cells constant /entry
4194304 constant byte-limit
create table slots /entry * allot
variable arena variable used variable count variable mode variable hits variable builds
variable sealed-generation
: entry /entry * table + ;
: field cells + ;
: hash-key ( a b c n xt -- slot )
   3 rshift xor 131 * xor 131 * xor 131 * xor slots 1- and ;
: find ( a b c n xt -- entry )
   {: a b c n xt | slot e :} a b c n xt hash-key to slot
   slots 0 do slot entry to e
      e @ 0= if e unloop exit then
      e @ xt = e 1 field @ a = and e 2 field @ b = and
      e 3 field @ c = and e 4 field @ n = and if e unloop exit then
      slot 1+ slots 1- and to slot
   loop true s" prepared kernel table full" ?err 0 ;
: compile ( a b c n xt -- elf bytes )
   {: a b c n xt :}
   n case 0 of endof 1 of a endof 2 of a b endof 3 of a b c endof
      true s" prepared kernel arity" ?err
   endcase xt execute ;
public
: prepared-code ( a b c arity compiler -- elf bytes )
   {: a b c n xt | e source bytes dest :}
   mode @ 0= if a b c n xt compile exit then
   a b c n xt find to e
   e @ if 1 hits +! e 5 field @ e 6 field @ exit then
   mode @ 2 = s" unprepared kernel in sealed model" ?err
   a b c n xt compile to bytes to source
   bytes 0> 0= s" empty prepared kernel" ?err
   bytes byte-limit used @ - > s" prepared kernel byte capacity" ?err
   arena @ used @ + to dest source dest bytes move bytes used +!
   a e 1 field ! b e 2 field ! c e 3 field ! n e 4 field !
   dest e 5 field ! bytes e 6 field ! xt e ! 1 count +! 1 builds +! dest bytes ;
: kernel-prepare-open
   arena @ s" prepared kernels already open" ?err
   byte-limit allocate throw arena ! table slots /entry * erase
   0 used ! 0 count ! 0 hits ! 0 builds ! 1 mode ! ;
: kernel-prepare-each ( callback -- )
   {: xt | e :} slots 0 do i entry to e e @ if e 5 field @ e 6 field @ xt execute then loop ;
: kernel-prepare-seal code-generation-count sealed-generation ! 2 mode ! ;
: kernel-prepare-check
   mode @ 2 = if code-generation-count sealed-generation @ <>
      s" code generation inside prepared model execution" ?err then ;
: kernel-prepare-stats ( -- hits builds entries bytes ) hits @ builds @ count @ used @ ;
: kernel-prepare-close
   arena @ ?dup if free throw 0 arena ! then 0 mode !
   table slots /entry * erase 0 used ! 0 count ! ;
end-package
