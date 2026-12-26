\ Direct gfx1151 branches. Labels are compilation-local integers.
\ Reset with the code buffer. Resolve every label before the ELF is wrapped.
\ There is no GPU call stack.

64 constant label-limit

256 constant fixup-limit

create flow-targets label-limit cells allot

create flow-fixups fixup-limit 3 cells * allot

variable flow-labels

variable flow-branches

\ Forget labels and fixups. Unmarked targets stay at -1.

: flow-reset ( -- )
    0 flow-labels !
    0 flow-branches !
    flow-targets label-limit cells $ff fill ;

\ Allocate the next label number.

: flow-label ( -- label )
    flow-labels @ label-limit >= s" too many RDNA labels" ?err
    flow-labels @ 1 flow-labels +! ;

\ Reject a label this compilation has not allocated.

: flow-label? ( label -- label )
    dup 0 flow-labels @ within 0= s" invalid RDNA label" ?err ;

\ Bind a label to the current instruction address.

: flow-mark ( label -- )
    flow-label? cells flow-targets + dup @ -1 <> s" RDNA label already defined" ?err
    code-size @ dup 3 and s" unaligned RDNA label" ?err swap ! ;

\ Record a 16-bit relative branch and emit a placeholder dword.
\ Opcode 32 is unconditional. 33 and 34 test SCC. 37 and 38 test EXEC.

: flow-branch, ( label opcode -- )
    dup 32 = over 33 = or over 34 = or over 37 = or over 38 = or
    0= s" unsupported RDNA branch condition" ?err
    {: label opcode :}
    label flow-label? drop
    flow-branches @ fixup-limit >= s" too many RDNA branches" ?err
    label flow-fixups flow-branches @ 3 cells * + !
    code-size @ flow-fixups flow-branches @ 3 cells * + cell+ !
    opcode flow-fixups flow-branches @ 3 cells * + 2 cells + !
    opcode 16 lshift $bf800000 or d,
    1 flow-branches +! ;

\ Unconditional branch.

: flow-jump, ( label -- )
    32 flow-branch, ;

\ Branch when SCC is clear.

: flow-scc0, ( label -- )
    33 flow-branch, ;

\ Branch when SCC is set.

: flow-scc1, ( label -- )
    34 flow-branch, ;

\ Branch when EXEC is zero.

: flow-execz, ( label -- )
    37 flow-branch, ;

\ Branch when EXEC is nonzero.

: flow-execnz, ( label -- )
    38 flow-branch, ;

\ Patch each placeholder with a signed dword displacement.

: flow-resolve ( -- )
    flow-branches @ 0 ?do
        flow-fixups i 3 cells * + dup @ cells flow-targets + @
        dup -1 = s" unresolved RDNA label" ?err
        over cell+ @ 4 + -
        dup 3 and s" unaligned RDNA branch target" ?err
        4 / dup -32768 32768 within 0= s" RDNA branch out of range" ?err
        $ffff and swap cell+ @ code-buffer + w!
    loop ;

