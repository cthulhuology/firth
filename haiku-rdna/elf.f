\ Direct AMDHSA v5 ELF writer in SwiftForth; matches code_object.py layout.
package rdna-elf
131072 constant elf-capacity
create elf-data elf-capacity allot
variable ep variable code-address variable code-bytes variable args-bytes
variable dynamic-offset variable names-offset variable sections-offset variable elf-size
: at ( offset -- ) elf-data + ep ! ;
: e8 ( n -- ) ep @ c! 1 ep +! ;
: e16 ( n -- ) dup e8 8 rshift e8 ;
: e32 ( n -- ) dup e16 16 rshift e16 ;
: e64 ( n -- ) dup e32 32 rshift e32 ;
: estr ( a u -- ) bounds ?do i c@ e8 loop ;
: ez ( a u -- ) estr 0 e8 ;
: up8 7 + -8 and ;
: up4096 4095 + -4096 and ;
: segment ( type flags off size align -- )
   {: kind flags offset size alignment :}
   kind e32 flags e32 offset e64 offset e64 offset e64 size e64 size e64 alignment e64 ;
: section ( name type flags addr off size link info align entsize -- )
   {: name kind flags address offset size link info alignment entsize :}
   name e32 kind e32 flags e64 address e64 offset e64 size e64
   link e32 info e32 alignment e64 entsize e64 ;
: symbol, ( name info other section value size -- )
   {: name info other section value size :}
   name e32 info e8 other e8 section e16 value e64 size e64 ;
public
\ Wave32 VGPR blocks are eight registers on gfx1151. Default preserves the
\ original descriptor; frontends may set a checked allocation before packing.
variable elf-vgprs 32 elf-vgprs !
\ Opt-in system IDs. X is always present; Y adds incoming s3 at entry.
\ Workitems stay one-dimensional (v0); dispatch chooses whole-wave X size.
variable elf-workgroup-y 0 elf-workgroup-y !
\ Fixed workgroup-local bytes; AQL dispatch must reserve the same byte count.
\ Zero is the compatibility default. Dynamic LDS and scratch remain unsupported.
variable elf-lds-bytes 0 elf-lds-bytes !
: elf-defaults ( -- ) 32 elf-vgprs ! 0 elf-workgroup-y ! 0 elf-lds-bytes ! ;
: make-code-object ( code-address code-size kernarg-size -- elf-address elf-size )
   args-bytes ! code-bytes ! code-address !
   args-bytes @ dup 0< 0= swap $ffffffff <= and 0= s" invalid kernarg size" ?err
   elf-vgprs @ dup 8 257 within swap 7 and 0= and 0= s" invalid VGPR allocation" ?err
   elf-lds-bytes @ dup 0< swap 65536 > or s" invalid fixed LDS allocation" ?err
   code-bytes @ dup 0> swap 65536 <= and 0= s" invalid code size" ?err
   code-bytes @ 3 and s" code must contain complete DWORDs" ?err
   code-bytes @ 4096 + up4096 dynamic-offset !
   dynamic-offset @ 96 + names-offset !
   names-offset @ 64 + up8 sections-offset !
   sections-offset @ 576 + elf-size !
   elf-data elf-capacity erase
   0 at $7f e8 s" ELF" estr 2 e8 1 e8 1 e8 64 e8 3 e8
   16 at 3 e16 224 e16 1 e32 0 e64 64 e64 sections-offset @ e64 $4a e32
   64 e16 56 e16 4 e16 64 e16 9 e16 7 e16
   64 at 1 4 0 512 4096 segment
   1 5 4096 code-bytes @ 4096 segment
   1 6 dynamic-offset @ 96 4096 segment
   2 6 dynamic-offset @ 96 8 segment
   288 at 0 e8 s" experiment" ez s" experiment.kd" ez
   344 at 1 $12 3 5 4096 code-bytes @ symbol,
   12 $11 0 4 448 64 symbol,
   392 at 1 e32 3 e32 1 e32 0 e32 2 e32 0 e32
   448 at elf-lds-bytes @ e32
   456 at args-bytes @ e32
   464 at 3648 e64
   496 at $e0ac0000 elf-vgprs @ 1- 8 / or e32 $84 elf-workgroup-y @ if $100 or then e32 $408 e16
   code-address @ elf-data 4096 + code-bytes @ move
   dynamic-offset @ at
   6 e64 320 e64 11 e64 24 e64 5 e64 288 e64
   10 e64 26 e64 4 e64 392 e64 0 e64 0 e64
   names-offset @ at 0 e8
   s" .dynstr" ez s" .dynsym" ez s" .hash" ez s" .rodata" ez
   s" .text" ez s" .dynamic" ez s" .shstrtab" ez s" .symtab" ez
   sections-offset @ at
   0 0 0 0 0 0 0 0 0 0 section
   1 3 2 288 288 26 0 0 1 0 section
   9 11 2 320 320 72 1 1 8 24 section
   17 5 2 392 392 24 2 0 4 4 section
   23 1 2 448 448 64 0 0 64 0 section
   31 1 6 4096 4096 code-bytes @ 0 0 256 0 section
   37 6 3 dynamic-offset @ dynamic-offset @ 96 1 0 8 16 section
   46 3 0 0 names-offset @ 64 0 0 1 0 section
   56 2 0 0 320 72 1 1 8 24 section
   elf-data elf-size @ ;
end-package
