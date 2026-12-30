
\ Developer tools compiled by native Firth after the compiler and CLI.
\ Inspection uses retained source; disassembly decodes the assembler's actual bytes.
\ Breakpoints and signal contexts are process-local and never serialized.
\ Track the beginning of process-local developer-tool state.
here 'DATA @d - constant devel-data-start

\ Track the name being looked up by developer commands.
0 value dev-name

\ Track the length of the developer command's name.
0 value dev-length

\ Report a developer-tool error and resume input with clean stacks.
: dev-error ( a n -- ) diagnostic 10 io-byte c! io-byte 1 diagnostic cli-reset ;

\ Convert a signed Firth execution token to its live instruction address.
: >code ( xt -- a ) dup 0 < if negate then 'code + ;

\ Return the newest dictionary entry matching an explicit name.
: dev-find ( a n -- entry|0 )
    to dev-length to dev-name >LAST @d
    begin dup @ while
        dup 16 + @ source-origin + over 8 + @ dev-name dev-length compare 0= if exit then
        24 -
    repeat drop 0 ;

\ Finish pending scratch work before inspecting or patching its generated code.
: dev-flush >SCRATCH @d if scratch> >scratch then ;

\ Parse a developer command's word, using the CLI's normal unknown-word recovery.
: dev-word ( "name" -- entry ) dev-flush token dev-find dup 0= if drop cli-unknown then ;

\ Print the name belonging to a dictionary entry.
: .name ( entry -- ) dup 16 + @ source-origin + swap 8 + @ type ;

\ Print one hexadecimal digit without changing numeric input conventions.
: hex-digit ( n -- ) dup 10 < if 48 else 87 then + emit ;

\ Print a fixed-width hexadecimal value without changing numeric input conventions.
: .hex ( n digits -- )
    begin dup 0 > while 1- 2dup 4 * rshift 15 and hex-digit repeat 2drop ;

\ Return the number of live data-stack cells before pushing the result.
def depth
    rcx rbp mov, rdx DS0 [r13] mov, rcx rdx sub, rcx 3 #sar,
    0 [rbp] rax mov, rbp 8 #add, rax rcx mov, ret,

\ Display the current data stack from oldest to newest without consuming it.
: .s
    depth dup . dup 0 > if 0 do DS0 @d i 1+ cells + @ . loop else drop then ;

\ Track the address of the current dump row.
0 value dump-address

\ Track the remaining byte count of a memory dump.
0 value dump-left

\ Track the exact byte count in a short final row.
0 value dump-row

\ Display exactly the requested bytes as hexadecimal and printable ASCII.
: dump ( a n -- )
    dup 0 < if s" negative dump length" dev-error then
    to dump-left to dump-address
    begin dump-left 0 > while
        dump-left 16 min to dump-row
        dump-address 16 .hex space
        16 0 do i dump-row < if dump-address i + c@ 2 .hex space else s"    " type then loop
        space dump-row 0 do
            dump-address i + c@ dup 32 < over 126 > or if drop 46 then emit
        loop cr
        dump-address dump-row + to dump-address dump-left dump-row - to dump-left
    repeat ;

\ Track a one-based line number within the complete retained source segment.
0 value dev-line

\ Track the start of the selected physical source line.
0 value dev-line-start

\ Track a source scanner's byte pointer.
0 value dev-scan

\ Track the end of retained source while scanning.
0 value dev-source-end

\ Find a physical line's end without reading past retained source.
: dev-line-end ( a -- end )
    begin dup dev-source-end < while dup c@ 10 = if exit then 1+ repeat ;

\ Locate an address by its one-based line number in the internal source segment.
: source-location ( a -- )
    source-origin >SOURCE @d + to dev-source-end
    source-origin to dev-scan 0 to dev-line
    begin dev-scan over <= dev-scan dev-source-end < and while
        dev-scan to dev-line-start dev-line 1+ to dev-line
        dev-scan dev-line-end 1+ to dev-scan
    repeat drop ;

\ Print the internal source line selected by source-location.
: .location s" line " type dev-line . ;

\ Find the beginning of the physical line preceding a noninitial source line.
: previous-source-line ( a -- a' )
    1- begin dup source-origin > while dup 1- c@ 10 = if exit then 1- repeat ;

\ Test a physical line for an optionally indented backslash documentation comment.
: comment-line? ( a -- flag )
    dup dev-line-end >r begin dup r@ < while
        dup c@ dup 32 > if 92 = nip r> drop exit then drop 1+
    repeat drop r> drop 0 ;

\ Include the contiguous documentation block immediately preceding a definition.
: documented-start ( a -- a' )
    begin dup source-origin > while
        dup previous-source-line dup comment-line? if nip else drop exit then
    repeat ;

\ Display a definition's internal line, preceding documentation, and complete source block.
: locate ( "name" -- )
    dev-word 16 + @ source-origin + source-location
    .location cr dev-line-start documented-start to dev-scan
    begin dev-scan dev-source-end < while
        dev-scan dup dev-line-end over - dup 0= if 2drop exit then type cr
        dev-scan dev-line-end 1+ to dev-scan
    repeat ; immediate

\ Track the exact source name used by the reference scanner.
0 value where-name

\ Track the reference name's byte length.
0 value where-length

\ Track the next source byte examined for references.
0 value where-next

\ Skip source bytes through the next delimiter, respecting the retained source bound.
: dev-skip ( a delimiter -- a' )
    >r begin dup dev-source-end < while
        dup c@ r@ = if 1+ r> drop exit then 1+
    repeat r> drop ;

\ List exact source-token occurrences, excluding comments and quoted strings.
: where ( "name" -- )
    dev-word dup 16 + @ source-origin + to where-name 8 + @ to where-length
    source-origin >SOURCE @d + to dev-source-end source-origin to where-next
    begin where-next dev-source-end < while
        where-next c@ 32 <= if where-next 1+ to where-next else
            where-next dup begin dup dev-source-end < if dup c@ 32 > else 0 then while 1+ repeat
            dup to where-next over -
            2dup s" \" compare 0= if 2drop where-next 10 dev-skip to where-next else
                2dup s" (" compare 0= if 2drop where-next 41 dev-skip to where-next else
                    dup 2 = if over c@ 115 = >r over 1+ c@ 34 = r> and else 0 then
                    if 2drop where-next 34 dev-skip to where-next else
                        2dup where-name where-length compare 0= if
                            over source-location .location
                            dev-line-start dup dev-line-end over - type cr
                        then 2drop
                    then
                then
            then
        then
    repeat ; immediate

\ Return the permanent code frontier even while the evaluator emits scratch.
: code-limit ( -- a ) permanent-end ;

\ Track the start of a named word while finding its extent.
0 value dev-word-start

\ Track the next higher named address, allowing shared labels and early returns.
0 value dev-word-end

\ Bound a named word by the next strictly higher dictionary code address.
: word-end ( a -- end )
    to dev-word-start code-limit to dev-word-end >LAST @d
    begin dup @ while
        dup @ >code dup dev-word-start > over dev-word-end < and if to dev-word-end else drop then
        24 -
    repeat drop dev-word-end ;

\ Native byte decoder adapted from ~/forth/native/forth.f.
\ Native disassembler operand form with no operands.
0       constant operand.none

\ Native disassembler operand form with r/m destination and register source.
1       constant operand.rm.reg

\ Native disassembler operand form with register destination and r/m source.
2       constant operand.reg.rm

\ Native disassembler operand form with r/m destination and immediate source.
3       constant operand.rm.immediate

\ Native disassembler operand form with one register or memory operand.
4       constant operand.rm

\ Native disassembler operand form with register destination and immediate source.
5       constant operand.reg.immediate

\ Native disassembler operand form with one relative branch target.
6       constant operand.target

\ Native disassembler operand form with one explicit register operand.
7       constant operand.reg

\ Native disassembler operand form with an undecoded raw byte.
8       constant operand.byte

\ Native disassembler operand form with r/m destination and CL shift count.
9       constant operand.rm.cl

\ Architectural maximum encoded length of one x86 instruction.
15      constant instruction.bytes.max

\ Check an unsigned architectural opcode interval.
: dis.within ( n low high -- flag ) within ;

\ Return a signed magnitude for displacement formatting.
: dev-abs ( n -- n ) dup 0 < if negate then ;

\ Print a full cell of hexadecimal digits.
: dis.hex.digits ( n -- ) 16 .hex ;

\ Print one encoded byte.
: dev-byte ( n -- ) 2 .hex ;

\ Print a bounded run of spaces.
: dev-spaces ( n -- ) dup 0 > if 0 do space loop else drop then ;

\ Image origin used for code-byte reads and symbolic relative targets.
variable dis.image

\ Image-relative cursor of the next instruction byte.
variable dis.cursor

\ Exclusive code display boundary, not an inferred function end.
variable dis.limit

\ Image-relative address of the current instruction's first byte.
variable dis.start

\ True after a truncated, unsupported or overlong instruction is encountered.
variable dis.bad

\ REX prefix byte, or zero when no REX prefix is present.
variable dis.rex

\ REP prefix byte, or zero when no REP prefix is present.
variable dis.rep

\ Native address of the decoded mnemonic in mapped Forth source.
variable dis.name

\ Length of the decoded mnemonic text.
variable dis.name.length

\ Operand layout selected from the named operand.* constants.
variable dis.form

\ Decoded condition-code suffix, or minus one for an unconditional operation.
variable dis.condition

\ Register operand selected by the ModR/M reg field or opcode low bits.
variable dis.reg

\ Bit width of the explicit register operand.
variable dis.reg.width

\ Register or memory operand width in bits.
variable dis.rm.width

\ ModR/M mode: three means a register operand, otherwise memory addressing.
variable dis.mode

\ ModR/M extension before applying the REX register extension.
variable dis.group

\ Register operand or memory base register; minus one means no base.
variable dis.rm

\ Memory index register, or minus one when absent.
variable dis.index

\ Index scale multiplier decoded from the SIB byte.
variable dis.scale

\ True for an instruction-pointer-relative memory operand.
variable dis.rip

\ Signed memory displacement.
variable dis.displacement

\ Immediate operand or image-relative branch target.
variable dis.immediate

\ Accumulator used for bounded little-endian operand reads.
variable dis.value

\ Current bit shift while reading a little-endian operand.
variable dis.shift

\ Opcode byte retained while selecting its mnemonic and operand form.
variable dis.opcode

\ True for LEA, whose memory operand has no dereference-size qualifier.
variable dis.address.only

\ Cursor used to print the instruction's encoded bytes.
variable dis.print.cursor

\ Set the mnemonic to a string retained in the source image.
: dis.name! ( address length -- ) dis.name.length ! dis.name ! ;

\ Read an instruction byte dis.within both the code window and x86's 15-byte limit.
: dis.byte ( -- byte )
  dis.cursor @ dis.limit @ >= dis.cursor @ dis.start @ - instruction.bytes.max >= or if
    1 dis.bad ! 0 ;
  then dis.image @ dis.cursor @ + c@ 1 dis.cursor +! ;

\ Read an unsigned little-endian operand without reading beyond the code window.
: dis.unsigned ( bytes -- value )
  0 dis.value ! 0 dis.shift !
  begin dup while
    dis.byte dis.shift @ lshift dis.value @ or dis.value !
    8 dis.shift +! 1-
  repeat drop dis.value @ ;

\ Sign-extend a value containing the supplied number of bits.
: dis.signed ( value bits -- signed ) 1 swap 1- lshift tuck xor swap - ;

\ Read a signed four-byte immediate or displacement.
: dis.s32 ( -- value ) 4 dis.unsigned 32 dis.signed ;

\ Decode a SIB byte, retaining its base, optional index and scale.
: dis.sib
  dis.byte dup 6 rshift 1 swap lshift dis.scale !
  dup 3 rshift 7 and dis.rex @ 2 and 2 lshift +
  dup 4 = if drop -1 then dis.index !
  7 and dis.rex @ 1 and 3 lshift + dis.rm !
  dis.mode @ 0= dis.rm @ 7 and 5 = and if -1 dis.rm ! then ;

\ Decode ModR/M and any SIB/displacement emitted by the shared assembler.
: dis.modrm
  dis.byte dup 6 rshift dis.mode !
  dup 3 rshift 7 and dup dis.group ! dis.rex @ 4 and 1 lshift + dis.reg !
  7 and dis.rex @ 1 and 3 lshift + dis.rm !
  dis.mode @ 3 = if ; then
  dis.rm @ 7 and 4 = if dis.sib else
    dis.mode @ 0= dis.rm @ 7 and 5 = and if 1 dis.rip ! -1 dis.rm ! then
  then
  dis.mode @ 1 = if dis.byte 8 dis.signed dis.displacement ! ; then
  dis.mode @ 2 = dis.rm @ -1 = or if dis.s32 dis.displacement ! then ;

\ Select the mnemonic for an ALU opcode group extension.
: dis.alu
  dis.group @ dup 0 = if drop s" add" dis.name! ; then
  dup 1 = if drop s" or" dis.name! ; then
  dup 2 = if drop s" adc" dis.name! ; then
  dup 3 = if drop s" sbb" dis.name! ; then
  dup 4 = if drop s" and" dis.name! ; then
  dup 5 = if drop s" sub" dis.name! ; then
  dup 6 = if drop s" xor" dis.name! ; then
  7 = if s" cmp" dis.name! else 1 dis.bad ! then ;

\ Decode scalar SSE loads, arithmetic, comparisons and integer/float conversions.
: dis.scalar ( -- handled )
  dis.rep @ 0= if 0 ; then
  dis.rep @ $f3 = if
    dis.opcode @ $10 <> dis.opcode @ $11 <> and dis.opcode @ $5a <> and if 0 exit then
  then
  dis.opcode @ dup $10 = over $11 = or over $58 = or over $59 = or
  over $5c = or over $5e = or over $2a = or over $2c = or if
    dis.rep @ $f2 <> dis.rep @ $f3 <> and if drop 0 ; then
  else
    dup $5a = if dis.rep @ $f2 <> dis.rep @ $f3 <> and if drop 0 ; then else
      dup $2e <> dis.rep @ $66 <> or if drop 0 ; then
    then
  then
  drop dis.modrm 128 dis.reg.width ! 64 dis.rm.width ! operand.reg.rm dis.form !
  dis.opcode @ dup $10 = over $11 = or if
    dis.rep @ $f3 = if s" movss" 32 dis.rm.width ! else s" movsd" then dis.name!
    $11 = if operand.rm.reg dis.form ! then
  else
    dup $58 = if drop s" addsd" dis.name! else
    dup $59 = if drop s" mulsd" dis.name! else
    dup $5c = if drop s" subsd" dis.name! else
    dup $5e = if drop s" divsd" dis.name! else
    dup $2a = if drop s" cvtsi2sd" dis.name! else
    dup $2c = if drop s" cvttsd2si" dis.name! 64 dis.reg.width ! else
    $2e = if s" ucomisd" dis.name! else
      dis.rep @ $f3 = if s" cvtss2sd" 32 dis.rm.width ! else s" cvtsd2ss" then dis.name!
    then then then then then then then
  then
  dis.mode @ 3 = if dis.opcode @ $2a <> if 128 dis.rm.width ! then then
  0 dis.rep ! -1 ;

\ Decode the shared assembler's two-byte opcode families.
: dis.extended
  dis.byte dis.opcode ! dis.scalar if ; then
  dis.opcode @ $80 $90 dis.within if
    s" j" dis.name! dis.opcode @ 15 and dis.condition !
    operand.target dis.form ! dis.s32 dis.cursor @ + dis.immediate ! ;
  then
  dis.opcode @ $90 $a0 dis.within if
    s" set" dis.name! dis.opcode @ 15 and dis.condition !
    dis.modrm 8 dis.rm.width ! operand.rm dis.form ! ;
  then
  dis.opcode @ $05 = if s" syscall" dis.name! ; then
  dis.opcode @ $0b = if s" ud2" dis.name! ; then
  dis.opcode @ $af = if s" imul" dis.name! dis.modrm operand.reg.rm dis.form ! ; then
  dis.opcode @ $b6 = if s" movzx" dis.name! dis.modrm 8 dis.rm.width ! operand.reg.rm dis.form ! ; then
  dis.opcode @ $b7 = if s" movzx" dis.name! dis.modrm 16 dis.rm.width ! operand.reg.rm dis.form ! ; then
  1 dis.bad ! ;

\ Decode immediate ALU operations and register shift groups.
: dis.immediate.group
  dis.modrm operand.rm.immediate dis.form !
  dis.opcode @ $81 = if dis.alu dis.s32 dis.immediate ! ; then
  dis.opcode @ $83 = if dis.alu dis.byte 8 dis.signed dis.immediate ! ; then
  dis.group @ dup 4 = if drop s" shl" dis.name! else
    dup 5 = if drop s" shr" dis.name! else
      7 = if s" sar" dis.name! else 1 dis.bad ! then then
  then
  dis.opcode @ $c1 = if dis.byte dis.immediate ! else operand.rm.cl dis.form ! then ;

\ Decode F7 arithmetic and FF indirect control-transfer groups.
: dis.register.group
  dis.modrm operand.rm dis.form !
  dis.opcode @ $ff = if
    64 dis.rm.width !
    dis.group @ 0= if s" inc" dis.name! ; then
    dis.group @ 1 = if s" dec" dis.name! ; then
    dis.group @ dup 2 = if drop s" call" dis.name! ; then
    4 = if s" jmp" dis.name! else 1 dis.bad ! then ;
  then
  dis.group @ dup 0= if drop s" test" dis.name! dis.s32 dis.immediate ! operand.rm.immediate dis.form ! ; then
  dup 2 = if drop s" not" dis.name! ; then
  dup 3 = if drop s" neg" dis.name! ; then
  dup 4 = if drop s" mul" dis.name! ; then
  dup 5 = if drop s" imul" dis.name! ; then
  dup 6 = if drop s" div" dis.name! ; then
  7 = if s" idiv" dis.name! else 1 dis.bad ! then ;

\ Decode register/memory moves, address formation and binary ALU operations.
: dis.binary
  dis.modrm operand.rm.reg dis.form !
  dis.opcode @ $89 = if s" mov" dis.name! ; then
  dis.opcode @ $88 = if s" mov" dis.name! 8 dis.reg.width ! 8 dis.rm.width ! ; then
  dis.opcode @ $8b = if s" mov" dis.name! operand.reg.rm dis.form ! ; then
  dis.opcode @ $8a = if s" mov" dis.name! operand.reg.rm dis.form ! 8 dis.reg.width ! 8 dis.rm.width ! ; then
  dis.opcode @ $8d = if s" lea" dis.name! operand.reg.rm dis.form ! 1 dis.address.only ! ; then
  dis.opcode @ $63 = if s" movsxd" dis.name! 32 dis.rm.width ! operand.reg.rm dis.form ! ; then
  dis.opcode @ $01 = if s" add" dis.name! ; then
  dis.opcode @ $03 = if s" add" dis.name! operand.reg.rm dis.form ! ; then
  dis.opcode @ $09 = if s" or" dis.name! ; then
  dis.opcode @ $0b = if s" or" dis.name! operand.reg.rm dis.form ! ; then
  dis.opcode @ $21 = if s" and" dis.name! ; then
  dis.opcode @ $23 = if s" and" dis.name! operand.reg.rm dis.form ! ; then
  dis.opcode @ $29 = if s" sub" dis.name! ; then
  dis.opcode @ $2b = if s" sub" dis.name! operand.reg.rm dis.form ! ; then
  dis.opcode @ $31 = if s" xor" dis.name! ; then
  dis.opcode @ $33 = if s" xor" dis.name! operand.reg.rm dis.form ! ; then
  dis.opcode @ $39 = if s" cmp" dis.name! ; then
  dis.opcode @ $3b = if s" cmp" dis.name! operand.reg.rm dis.form ! ; then
  dis.opcode @ $85 = if s" test" dis.name! ; then
  dis.opcode @ $87 = if s" xchg" dis.name! ; then
  1 dis.bad ! ;

\ Decode the assembler's x87 memory, stack, constant, and environment instructions.
: dis.x87
    dis.opcode @ 8 lshift dis.byte +
    case
        $dec1 of s" faddp st(1), st(0)" dis.name! exit endof
        $dec9 of s" fmulp st(1), st(0)" dis.name! exit endof
        $dee9 of s" fsubp st(1), st(0)" dis.name! exit endof
        $dee1 of s" fsubrp st(1), st(0)" dis.name! exit endof
        $def9 of s" fdivp st(1), st(0)" dis.name! exit endof
        $def1 of s" fdivrp st(1), st(0)" dis.name! exit endof
        $ded9 of s" fcompp" dis.name! exit endof
        $d9fa of s" fsqrt" dis.name! exit endof
        $d9e1 of s" fabs" dis.name! exit endof
        $d9e0 of s" fchs" dis.name! exit endof
        $d9e8 of s" fld1" dis.name! exit endof
        $d9ee of s" fldz" dis.name! exit endof
        $d9eb of s" fldpi" dis.name! exit endof
        $d9e9 of s" fldl2t" dis.name! exit endof
        $d9ea of s" fldl2e" dis.name! exit endof
        $d9ec of s" fldlg2" dis.name! exit endof
        $d9ed of s" fldln2" dis.name! exit endof
        $d9e5 of s" fxam" dis.name! exit endof
        $d9e4 of s" ftst" dis.name! exit endof
        $d9fc of s" frndint" dis.name! exit endof
        $dfe0 of s" fnstsw ax" dis.name! exit endof
        $dbe3 of s" fninit" dis.name! exit endof
    endcase
    -1 dis.cursor +! dis.modrm operand.rm dis.form !
    dis.mode @ 3 = if
        80 dis.rm.width !
        dis.opcode @ $d8 = dis.group @ 0= and if s" fadd st(0)," dis.name! exit then
        dis.opcode @ $d9 = if
            dis.group @ 0= if s" fld" dis.name! exit then
            dis.group @ 1 = if s" fxch" dis.name! exit then
        then
        dis.opcode @ $dd = dis.group @ 3 = and if s" fstp" dis.name! exit then
        1 dis.bad ! exit
    then
    64 dis.rm.width !
    dis.opcode @ $d9 = if
        32 dis.rm.width !
        dis.group @ case
            0 of s" fld" dis.name! exit endof
            3 of s" fstp" dis.name! exit endof
            4 of s" fldenv" dis.name! 1 dis.address.only ! exit endof
            5 of s" fldcw" dis.name! 16 dis.rm.width ! exit endof
            6 of s" fnstenv" dis.name! 1 dis.address.only ! exit endof
            7 of s" fnstcw" dis.name! 16 dis.rm.width ! exit endof
        endcase
    then
    dis.opcode @ $dd = if
        dis.group @ case
            0 of s" fld" dis.name! exit endof
            3 of s" fstp" dis.name! exit endof
            4 of s" frstor" dis.name! 1 dis.address.only ! exit endof
            6 of s" fnsave" dis.name! 1 dis.address.only ! exit endof
        endcase
    then
    dis.opcode @ $df = if
        dis.group @ 5 = if s" fild" dis.name! exit then
        dis.group @ 7 = if s" fistp" dis.name! exit then
    then 1 dis.bad ! ;

\ Decode a primary opcode, with operands in Intel destination/source order.
: dis.primary
  dis.opcode @ $d8 $e0 dis.within if dis.x87 exit then
  dis.opcode @ $0f = if dis.extended ; then
  dis.opcode @ $c3 = if s" ret" dis.name! ; then
  dis.opcode @ $cc = if s" int3" dis.name! ; then
  dis.opcode @ $fc = if s" cld" dis.name! ; then
  dis.opcode @ $90 = if s" nop" dis.name! ; then
  dis.opcode @ $99 = if dis.rex @ 8 and if s" cqo" else s" cdq" then dis.name! ; then
  dis.opcode @ $a6 = if
    dis.rep @ if s" repe cmpsb" else s" cmpsb" then dis.name! ;
  then
  dis.opcode @ $a4 = if
    dis.rep @ if s" rep movsb" else s" movsb" then dis.name! ;
  then
  dis.opcode @ $aa = if
    dis.rep @ if s" rep stosb" else s" stosb" then dis.name! ;
  then
  dis.opcode @ $50 $60 dis.within if
    dis.opcode @ $58 < if s" push" else s" pop" then dis.name!
    dis.opcode @ 7 and dis.rex @ 1 and 3 lshift + dis.reg !
    64 dis.reg.width ! operand.reg dis.form ! ;
  then
  dis.opcode @ $b8 $c0 dis.within if
    s" mov" dis.name! dis.opcode @ 7 and dis.rex @ 1 and 3 lshift + dis.reg !
    dis.reg.width @ 8 / dis.unsigned dis.immediate ! operand.reg.immediate dis.form ! ;
  then
  dis.opcode @ $e8 = dis.opcode @ $e9 = or if
    dis.opcode @ $e8 = if s" call" else s" jmp" then dis.name!
    dis.s32 dis.cursor @ + dis.immediate ! operand.target dis.form ! ;
  then
  dis.opcode @ $eb = dis.opcode @ $70 $80 dis.within or if
    dis.opcode @ $eb = if s" jmp" else
      dis.opcode @ 15 and dis.condition ! s" j"
    then dis.name!
    dis.byte 8 dis.signed dis.cursor @ + dis.immediate ! operand.target dis.form ! ;
  then
  dis.opcode @ $81 = dis.opcode @ $83 = or
  dis.opcode @ $c1 = or dis.opcode @ $d3 = or if dis.immediate.group ; then
  dis.opcode @ $f7 = dis.opcode @ $ff = or if dis.register.group ; then
  dis.binary ;

\ Consume optional REX/REP prefixes, bounded by the maximum instruction length.
: dis.prefixes
  begin
    dis.byte dup $40 $50 dis.within if dis.rex ! else
      dup $f3 = over $f2 = or over $66 = or if dis.rep ! else dis.opcode ! ; then
    then
    dis.bad @ if ; then
  again ;

\ Decode one instruction, falling back to one explicit DB byte on invalid input.
: dis.decode
  dis.cursor @ dis.start ! 0 dis.bad ! 0 dis.rex ! 0 dis.rep !
  0 dis.name.length ! operand.none dis.form ! -1 dis.condition !
  -1 dis.index ! 0 dis.rip ! 0 dis.displacement ! 0 dis.address.only !
  dis.prefixes dis.rex @ 8 and if 64 else dis.rep @ $66 = if 16 else 32 then then
  dup dis.reg.width ! dis.rm.width !
  dis.rep @ $66 = if dis.opcode @ $0f <> if 0 dis.rep ! then then
  dis.bad @ 0= if dis.primary then
  dis.rep @ if dis.opcode @ $a4 <> dis.opcode @ $aa <> and dis.opcode @ $a6 <> and if 1 dis.bad ! then then
  dis.bad @ dis.name.length @ 0= or if
    dis.start @ 1+ dis.cursor ! s" db" dis.name! operand.byte dis.form !
    dis.image @ dis.start @ + c@ dis.immediate !
  then ;

\ Trim padding from a fixed-width source-backed name table entry.
: dis.trim ( address length -- address length )
  begin dup while 2dup + 1- c@ 32 <> if ; then 1- repeat ;

\ Render a register at its operand width, including REX low-byte register names.
: dis.register ( number width -- )
  dup 80 = if drop s" st(" type 48 + emit 41 emit exit then
  dup 128 = if drop s" xmm" type dup 10 >= if 49 emit 10 - then 48 + emit ; then
  dup 64 = if drop
    s" rax rcx rdx rbx rsp rbp rsi rdi r8  r9  r10 r11 r12 r13 r14 r15 "
  else dup 16 = if drop
    s" ax  cx  dx  bx  sp  bp  si  di  r8w r9w r10wr11wr12wr13wr14wr15w"
  else 32 = if
    s" eax ecx edx ebx esp ebp esi edi r8d r9d r10dr11dr12dr13dr14dr15d"
  else dis.rex @ if
    s" al  cl  dl  bl  spl bpl sil dil r8b r9b r10br11br12br13br14br15b"
  else
    s" al  cl  dl  bl  ah  ch  dh  bh  r8b r9b r10br11br12br13br14br15b"
  then then then then
  drop swap 4 * + 4 dis.trim type ;

\ Render an unsigned hexadecimal operand with an explicit radix marker.
: dis.hex ( value -- ) s" 0x" type dis.hex.digits ;

\ Render a signed immediate without obscuring its displacement sign.
: dis.number ( value -- ) dup 0 < if 45 emit negate then dis.hex ;

\ Print a memory operand or register, respecting operand size and SIB addressing.
: dis.operand
  dis.mode @ 3 = if dis.rm @ dis.rm.width @ dis.register ; then
  dis.address.only @ 0= if
    dis.rm.width @ dup 64 = if drop s" qword ptr " else
      dup 32 = if drop s" dword ptr " else 16 = if s" word ptr " else s" byte ptr " then then
    then type
  then
  91 emit
  dis.rip @ if s" rip" type else
    dis.rm @ -1 <> if dis.rm @ 64 dis.register then
  then
  dis.index @ -1 <> if
    dis.rm @ -1 <> dis.rip @ or if s"  + " type then
    dis.index @ 64 dis.register
    dis.scale @ 1 <> if 42 emit dis.scale @ . then
  then
  dis.displacement @ if
    dis.displacement @ 0 < if s"  - " type else
      dis.rm @ -1 <> dis.index @ -1 <> or dis.rip @ or if s"  + " type then
    then dis.displacement @ dev-abs dis.hex
  else dis.rm @ -1 = dis.index @ -1 = and dis.rip @ 0= and if 0 dis.hex then then
  93 emit ;

\ Annotate exact dictionary code targets without consulting compiler provenance.
: dis.symbol ( address -- )
    >r >LAST @d begin dup @ while
        dup @ >code r@ = if s"  <" type .name 62 emit r> drop exit then 24 -
    repeat drop r> drop ;

\ Render decoded operands in Intel order without changing the instruction cursor.
: dis.operands
  dis.form @ operand.none = if ; then space
  dis.form @ dup operand.rm.reg = if drop dis.operand s" , " type dis.reg @ dis.reg.width @ dis.register ; then
  dup operand.reg.rm = if drop dis.reg @ dis.reg.width @ dis.register s" , " type dis.operand ; then
  dup operand.rm.immediate = if drop dis.operand s" , " type dis.immediate @ dis.number ; then
  dup operand.rm = if drop dis.operand ; then
  dup operand.reg.immediate = if drop dis.reg @ dis.reg.width @ dis.register s" , " type dis.immediate @ dis.hex ; then
  dup operand.target = if drop dis.immediate @ dup dis.hex dis.symbol ; then
  dup operand.reg = if drop dis.reg @ dis.reg.width @ dis.register ; then
  operand.byte = if dis.immediate @ dis.hex else dis.operand s" , cl" type then ;

\ Display one decoded instruction with its address, actual bytes and mnemonic.
: dis.print
  s" 0x" type dis.start @ dis.hex.digits s" : " type
  dis.start @ dis.print.cursor !
  begin dis.print.cursor @ dis.cursor @ < while
    dis.image @ dis.print.cursor @ + c@ dev-byte space 1 dis.print.cursor +!
  repeat
  instruction.bytes.max dis.cursor @ dis.start @ - - 3 * dev-spaces
  dis.name @ dis.name.length @ type
  dis.condition @ -1 <> if
    s" o   no  b   ae  e   ne  be  a   s   ns  p   np  l   ge  le  g   " drop
    dis.condition @ 4 * + 4 dis.trim type
  then dis.operands cr ;

\ Display up to sixteen more instructions in the selected code range.
: more ( -- )
    16 0 do dis.cursor @ dis.limit @ >= if unloop exit then dis.decode dis.print loop ;

\ Disassemble an explicit byte range and retain its bounds for more.
: dasm-range ( a n -- )
    dup 0 < if s" negative disassembly length" dev-error then
    over + dis.limit ! dis.cursor ! 0 dis.image ! more ;

\ Start paged disassembly at an instruction address in the emitted code segment.
: dasm ( a -- )
    dup 'code < over code-limit >= or if s" dasm address is outside compiled code" dev-error then
    code-limit over - dasm-range ;

\ Disassemble a named body without treating early returns as definition boundaries.
: see ( "name" -- ) dev-word dup .name cr @ >code dup word-end over - dasm-range ; immediate

\ Reserve process-local debugger state; the kernel signal frame owns saved registers.
create debug-state 320 allot

\ Record a data-relative state offset for the native signal entry.
debug-state 'DATA @d - constant debug-state-offset

\ Reserve a separate data stack for the stopped CLI.
create debug-data 65536 allot

\ Record the stopped CLI's data-stack offset.
debug-data 'DATA @d - constant debug-data-offset

\ Reserve a separate return stack so inspection cannot overwrite interrupted frames.
create debug-return 65536 allot

\ Record the stopped CLI's return-stack end offset.
debug-return 'DATA @d - 65536 + constant debug-return-offset

\ Preserve the interrupted scratch fragment while the debugger uses scratch compilation.
create debug-scratch 4096 allot

\ Reserve sixteen breakpoint slots containing an address and its original byte.
create breakpoint-table 256 allot

\ Record a data-relative breakpoint-table offset for the native signal entry.
breakpoint-table 'DATA @d - constant breakpoint-table-offset

\ Reserve the Linux kernel sigaction record installed for SIGTRAP.
create trap-action 32 allot

\ Preserve the previous SIGTRAP disposition for traps-off.
create old-trap-action 32 allot

\ Address one cell of debugger state.
: debug-cell ( offset -- a ) debug-state + ;

\ Return whether the CLI is inspecting a suspended native context.
: trapped? ( -- flag ) 16 debug-cell @ 0= 0= ;

\ Return the kernel's saved general-register array while stopped.
: trap-registers ( -- a )
    trapped? 0= if s" no suspended trap" dev-error then debug-state @ 40 + ;

\ Print the saved instruction pointer and principal Firth registers.
: regs ( -- )
    trap-registers >r
    s" rip " type r@ 128 + @ 16 .hex s"  rax " type r@ 104 + @ 16 .hex cr
    s" rbp " type r@ 80 + @ 16 .hex s"  rsp " type r@ 120 + @ 16 .hex cr
    s" rbx " type r@ 88 + @ 16 .hex s"  r12 " type r@ 32 + @ 16 .hex cr
    s" r13 " type r@ 40 + @ 16 .hex s"  r14 " type r@ 48 + @ 16 .hex cr r> drop ;

\ Display the interrupted data stack without confusing it with the stopped CLI's stack.
: trap.s
    trap-registers 80 + @ 24 debug-cell @ -
    dup 0 < over |STACK| |PAGE| * > or if s" saved data stack is outside its reservation" dev-error then
    8 / dup . dup 0 > if
        1- dup if 0 do 24 debug-cell @ i 1+ cells + @ . loop else drop then
        trap-registers 104 + @ .
    else drop then ;

\ Restore every occupied slot's original opcode and release the breakpoint.
: unbreak-all
    16 0 do breakpoint-table i 16 * + dup @ dup if
        over 8 + c@ swap c! 0 swap !
    else 2drop then loop ;

\ Restore patched opcodes before inspection, retaining other occupied slots for cont.
\ The signal entry performs this operation without calling any patched Forth code.
\ Rearm the remaining breakpoints after the stopped CLI finishes inspection.
: rearm-breakpoints
    16 0 do breakpoint-table i 16 * + @ dup if 204 swap c! else drop then loop ;

\ Restore input/compiler context after debugger input; temporary definitions disappear.
: debug-restore
    rearm-breakpoints
    debug-scratch 'SCRATCH @d 4096 copy-bytes
    24 debug-cell @ DS0 !d 32 debug-cell @ RS0 !d 40 debug-cell @ >SCRATCH !d
    48 debug-cell @ 'TIB !d 56 debug-cell @ #TIB !d 64 debug-cell @ >IN !d
    72 debug-cell @ IN> !d 80 debug-cell @ #IN !d
    88 debug-cell @ to input-fd 96 debug-cell @ to argv-index
    104 debug-cell @ to eval-input 112 debug-cell @ to input-eof
    120 debug-cell @ to prompt? 128 debug-cell @ >LAST !d
    136 debug-cell @ >CALL !d 144 debug-cell @ #LINE !d 152 debug-cell @ 'LINE !d
    6 0 do
        208 i cells + debug-cell @ PENDING-HOOKS i cells + !d
        256 i cells + debug-cell @ >ACCEPT i cells + !d
    loop
    0 16 debug-cell ! ;

\ Return through the kernel's original signal restorer, recovering all registers and FP state.
def debug-resume
    r11 'DATA [r13] mov, r11 debug-state-offset #add,
    rsp 8 [r11] mov, ret,

\ Continue from a restored one-shot breakpoint or the instruction following trap.
: cont
    trapped? 0= if s" no suspended trap" dev-error then debug-restore debug-resume ;

\ Execute one native instruction, then stop again using the processor's trace flag.
: step
    trap-registers 136 + dup @ 256 or swap ! cont ;

\ Abandon the interrupted call, returning through sigreturn before resetting the main CLI.
: abort-trap
    trap-registers 128 + ['] cli-reset >code swap ! cont ;

\ Optional inspector filter: 0 stops, 2 quietly inspects, other values single-step.
0 value debug-filter

\ Save compiler/input state and enter the stopped CLI on its own two stacks.
: debug-enter
    DS0 @d 24 debug-cell ! RS0 @d 32 debug-cell ! >SCRATCH @d 40 debug-cell !
    'TIB @d 48 debug-cell ! #TIB @d 56 debug-cell ! >IN @d 64 debug-cell !
    IN> @d 72 debug-cell ! #IN @d 80 debug-cell !
    input-fd 88 debug-cell ! argv-index 96 debug-cell ! eval-input 104 debug-cell !
    input-eof 112 debug-cell ! prompt? 120 debug-cell ! >LAST @d 128 debug-cell !
    >CALL @d 136 debug-cell ! #LINE @d 144 debug-cell ! 'LINE @d 152 debug-cell !
    6 0 do
        PENDING-HOOKS i cells + @d 208 i cells + debug-cell !
        >ACCEPT i cells + @d 256 i cells + debug-cell !
        0 PENDING-HOOKS i cells + !d
    loop
    'SCRATCH @d debug-scratch 4096 copy-bytes
    40 debug-cell @ dup if 'code - to 'c else drop then
    debug-data DS0 !d debug-return 65536 + RS0 !d 0 >SCRATCH !d
    0 to input-fd 0 to argv-index 0 to input-eof
    0 $5401 tty-settings sys_ioctl, 0= to prompt?
    debug-filter if debug-filter execute else 0 then
    dup 2 <> if if step then 0 then
    2 <> if
        s" stopped at " type 168 debug-cell @ dup 16 .hex dis.symbol cr
        s" cont  step  regs  trap.s  abort-trap" type cr
    then cli-init cli-enter ;

\ Capture SIGTRAP or a guarded inspector signal before calling any patched Forth code.
def debug-signal
    org, r13 rbx mov, r13 |HDROFF| #add,
    r11 'DATA [r13] mov, r11 debug-state-offset #add,
    0 [r11] rdx mov, 8 [r11] rsp mov, 184 [r11] rdi mov,
    rcx 1 #mov, 16 [r11] rcx mov,
    rdi 168 [rdx] mov,
    rcx 8 [rsi] movl, 176 [r11] rcx mov, rcx 2 #cmp, 3 #je, rdi dec,
    rcx 184 [r11] mov, rcx 5 #cmp, 3 #je, rdi inc,
    168 [r11] rdi mov,
    rcx 176 [rdx] mov, rcx -257 #and, 176 [rdx] rcx mov,
    rcx rcx xor, 200 [r11] rcx mov,
    r8 'DATA [r13] mov, r8 breakpoint-table-offset #add, r10 16 #mov,
    mark
        r9 0 [r8] mov, r9 r9 test, 5 #jnz, patch
        rcx rcx xor, rcx 8 [r8] movb, 0 [r9] rcx movb,
        rcx 184 [r11] mov, rcx 5 #cmp, 5 #je, patch
        r9 rdi cmp, 5 #je, patch
        168 [rdx] r9 mov, rcx rcx xor, 0 [r8] rcx mov,
        rcx 1 #mov, 200 [r11] rcx mov,
        resolve resolve resolve
        r8 16 #add, r10 dec,
    mark 6 + - #jnz,
    rbp 'DATA [r13] mov, rbp debug-data-offset #add,
    rsp 'DATA [r13] mov, rsp debug-return-offset #add,
    r12 72 [rdx] mov, r14 88 [rdx] mov, r15 96 [rdx] mov,
    rax rax xor, fninit,
    offset debug-enter #jmp,

\ Return from a raw Linux signal frame; the kernel restores the blocked signal mask too.
def trap-restorer
    rax 15 #mov, syscall,

\ Install the native SIGTRAP handler lazily in this process.
: traps-on
    160 debug-cell @ if exit then
    ['] debug-signal >code trap-action ! $4000004 trap-action 8 + !
    ['] trap-restorer >code trap-action 16 + ! 0 trap-action 24 + !
    5 trap-action old-trap-action 8 sys_sigaction, 0= 0= if s" cannot install SIGTRAP handler" dev-error then
    1 160 debug-cell ! ;

\ Remove all breakpoints and restore the process's previous SIGTRAP disposition.
: traps-off
    trapped? if s" continue or abort-trap before traps-off" dev-error then
    160 debug-cell @ if
        unbreak-all 5 old-trap-action 0 8 sys_sigaction, 0= 0= if s" cannot restore SIGTRAP handler" dev-error then
        0 160 debug-cell !
    then ;

\ Emit the processor's breakpoint instruction in a normal callable word.
def (trap) $cc ,c ret,

\ Stop at an explicit trap, retaining the complete interrupted native context.
: trap
    trapped? if s" already stopped in a trap" dev-error then traps-on (trap) ;

\ Track a requested breakpoint address while searching its table.
0 value breakpoint-address

\ Plant one one-shot breakpoint at an instruction boundary supplied by the programmer.
: break-at ( a -- )
    dup 'code < over code-limit >= or if s" breakpoint is outside compiled code" dev-error then
    to breakpoint-address traps-on
    16 0 do breakpoint-table i 16 * + @ breakpoint-address = if unloop exit then loop
    breakpoint-address c@ 204 = if s" address already contains int3" dev-error then
    16 0 do breakpoint-table i 16 * + dup @ 0= if
        breakpoint-address over ! breakpoint-address c@ swap 8 + c!
        trapped? 0= if 204 breakpoint-address c! then unloop exit
    then drop loop s" breakpoint table is full" dev-error ;

\ Plant a one-shot breakpoint at the following named definition's first instruction.
: break ( "name" -- ) dev-word @ >code break-at ; immediate

\ Clear a breakpoint at an explicit instruction address.
: unbreak-at ( a -- )
    to breakpoint-address 16 0 do breakpoint-table i 16 * + dup @ breakpoint-address = if
        dup 8 + c@ breakpoint-address c! 0 swap ! unloop exit
    then drop loop ;

\ Remove a breakpoint on the following named definition.
: unbreak ( "name" -- ) dev-word @ >code unbreak-at ; immediate

\ List the currently armed breakpoint addresses and exact dictionary labels.
: breaks
    16 0 do breakpoint-table i 16 * + @ dup if dup 16 .hex dis.symbol cr else drop then loop ;

\ Restore armed instructions temporarily without discarding breakpoint records.
: suspend-breakpoints
    16 0 do breakpoint-table i 16 * + dup @ dup if over 8 + c@ swap c! drop else 2drop then loop ;

\ Save an ordinary live image with restored instructions and fresh debugger state.
: save ( a n -- )
    trapped? if s" continue or abort-trap before saving" dev-error then
    suspend-breakpoints save-image rearm-breakpoints ;

\ Developer buffers, breakpoint records, and signal frames belong only to this process.
devel-data-start >dfa here over - volatile

\ Remember the library path selected before binding system.

library-offset @ value prior-library-offset

\ Remember the library length selected before binding system.

library-length @ value prior-library-length

\ Run a shell command. The argument is a NUL-terminated string.

library libc libc.dll libc.so.6

function: system ( a -- i )

\ Restore the library length selected before system was bound.

prior-library-length dup library-length ! drop

\ Restore the library path selected before system was bound.

prior-library-offset dup library-offset ! drop

\ Hold one command copied from the remainder of a source line.

create shell-cmd 1024 allot

\ Byte count of the command in shell-cmd, excluding the NUL.

0 value shell-len

\ Copy the rest of the line and pass it to system. Spaces after $ are skipped.

: $ ( "rest-of-line" -- i )
    0 to shell-len
    begin
        >IN @d #TIB @d >= if
            0 shell-cmd shell-len + c!
            shell-cmd system exit
        then
        'TIB @d >IN @d + c@
        dup 10 = if
            drop
            >IN @d 1+ >IN !d
            0 shell-cmd shell-len + c!
            shell-cmd system exit
        then
        dup 9 = over 32 = or shell-len 0= and if
            drop
            >IN @d 1+ >IN !d
        else
            shell-len 1023 >= if
                drop
                s" shell command exceeds 1023 bytes" dev-error
            then
            shell-cmd shell-len + c!
            shell-len 1+ to shell-len
            >IN @d 1+ >IN !d
        then
    again ; immediate

