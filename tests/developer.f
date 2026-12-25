
\ Shared SwiftForth checks of the native developer tools; included by extensions.f.
\ Reserve independent expected output for assembler-to-decoder checks.
create developer-expected 512 allot

\ Append a test fragment to a counted expected-output buffer.
: developer-append ( a n destination -- )
    dup >r count + swap dup >r move
    r> r> dup c@ rot + swap c! ;

\ Require captured output to contain an independently supplied string.
: developer-contains ( a n -- )
    cli-output-name zcount slurp 2dup >r >r
    2swap search 0= abort" developer output lacks expected text"
    2drop r> free throw r> drop ;

\ Count actual stop notifications so stepping cannot pass by silently continuing.
: developer-stops ( expected -- )
    >r cli-output-name zcount slurp over >r 0 -rot
    begin 2dup s" stopped at " search while
        2swap 2drop 11 /string rot 1+ -rot
    repeat 2drop 2drop r> free throw r> <> abort" unexpected debugger stop count" ;

\ Check a real assembler emission against its independently specified length and mnemonic.
: developer-decode-check ( op-a op-n bytes name-a name-n -- )
    developer-expected place
    0 <# #s #> pad place s"  " pad developer-append
    developer-expected count pad developer-append s"  " pad developer-append
    pad count developer-expected place
    0 to extension-case-length s" def probe " extension-case+
    2dup extension-case+ s"  ret, [ ['] probe >code dup dis.cursor ! 15 + dis.limit ! 0 dis.image ! dis.decode dis.cursor @ dis.start @ - . dis.name @ dis.name.length @ type space" extension-case+
    to label-length to label-address
    extension-case extension-case-length 0 cli-run
    developer-expected count cli-output-name contents= report ;

\ Exercise the assembler's emitted integer, SSE, x87, and control-transfer families.
: developer-decoder-tests
    s" rax r8 mov," 3 s" mov" developer-decode-check
    s" r9 0 [rbp] mov," 4 s" mov" developer-decode-check
    s" 128 [r12] r11 mov," 8 s" mov" developer-decode-check
    s" rax -8 [rsp] mov," 5 s" mov" developer-decode-check
    s" rax rbx movb," 3 s" mov" developer-decode-check
    s" rax rdi movw," 4 s" mov" developer-decode-check
    s" rax r8 movl," 3 s" mov" developer-decode-check
    s" r9 $123456789abcdef0 #mov," 10 s" mov" developer-decode-check
    s" r8 123 #lea," 7 s" lea" developer-decode-check
    s" r9 0 [rdi] movsxd," 4 s" movsxd" developer-decode-check
    s" r9 0 [rdi] movzxw," 5 s" movzx" developer-decode-check
    s" rax rdi add," 3 s" add" developer-decode-check
    s" 0 [rbp] rax add," 4 s" add" developer-decode-check
    s" rax rdi sub," 3 s" sub" developer-decode-check
    s" rax rdi and," 3 s" and" developer-decode-check
    s" rax rdi or," 3 s" or" developer-decode-check
    s" rax rdi xor," 3 s" xor" developer-decode-check
    s" rax rdi test," 3 s" test" developer-decode-check
    s" rax rdi cmp," 3 s" cmp" developer-decode-check
    s" rax rdi xchg," 3 s" xchg" developer-decode-check
    s" rax 127 #add," 4 s" add" developer-decode-check
    s" rax 128 #sub," 7 s" sub" developer-decode-check
    s" rax -257 #and," 7 s" and" developer-decode-check
    s" rax 3 #sar," 4 s" sar" developer-decode-check
    s" rax shl," 3 s" shl" developer-decode-check
    s" rax shr," 3 s" shr" developer-decode-check
    s" r8 inc," 3 s" inc" developer-decode-check
    s" r9 dec," 3 s" dec" developer-decode-check
    s" r10 not," 3 s" not" developer-decode-check
    s" r11 neg," 3 s" neg" developer-decode-check
    s" rcx imul," 3 s" imul" developer-decode-check
    s" rcx idiv," 3 s" idiv" developer-decode-check
    s" r8 push," 2 s" push" developer-decode-check
    s" r9 pop," 2 s" pop" developer-decode-check
    s" r11 call," 3 s" call" developer-decode-check
    s" r10 jmp," 3 s" jmp" developer-decode-check
    s" 0 #call," 5 s" call" developer-decode-check
    s" 0 #jmp," 5 s" jmp" developer-decode-check
    s" 127 #jz," 6 s" j" developer-decode-check
    s" 128 #jnz," 6 s" j" developer-decode-check
    s" sete," 3 s" set" developer-decode-check
    s" movzxb," 4 s" movzx" developer-decode-check
    s" cqo," 2 s" cqo" developer-decode-check
    s" syscall," 2 s" syscall" developer-decode-check
    s" cld," 1 s" cld" developer-decode-check
    s" repe, movsb," 2 s" rep movsb" developer-decode-check
    s" repe, cmpsb," 2 s" repe cmpsb" developer-decode-check
    s" repe, stosb," 2 s" rep stosb" developer-decode-check
    s" xmm1 0 [r12] movsd," 7 s" movsd" developer-decode-check
    s" 8 [r12] xmm2 movss," 7 s" movss" developer-decode-check
    s" 0 [r12] fld-d," 5 s" fld" developer-decode-check
    s" 8 [r12] fstp-s," 5 s" fstp" developer-decode-check
    s" 0 [rsp] fild-d," 4 s" fild" developer-decode-check
    s" 0 [rsp] fistp-d," 4 s" fistp" developer-decode-check
    s" 16 [rsp] fnsave," 4 s" fnsave" developer-decode-check
    s" 16 [rsp] frstor," 4 s" frstor" developer-decode-check
    s" 16 [rsp] fnstenv," 4 s" fnstenv" developer-decode-check
    s" 16 [rsp] fldenv," 4 s" fldenv" developer-decode-check
    s" 16 [rsp] fldcw," 4 s" fldcw" developer-decode-check
    s" 16 [rsp] fstcw," 4 s" fnstcw" developer-decode-check
    s" 2 fld-st," 2 s" fld" developer-decode-check
    s" 3 fxch," 2 s" fxch" developer-decode-check
    s" 4 fstp-st," 2 s" fstp" developer-decode-check
    s" faddp," 2 s" faddp st(1), st(0)" developer-decode-check
    s" fmulp," 2 s" fmulp st(1), st(0)" developer-decode-check
    s" fsubp," 2 s" fsubp st(1), st(0)" developer-decode-check
    s" fdivp," 2 s" fdivp st(1), st(0)" developer-decode-check
    s" fsqrt," 2 s" fsqrt" developer-decode-check
    s" fld1," 2 s" fld1" developer-decode-check
    s" fldpi," 2 s" fldpi" developer-decode-check
    s" fxam," 2 s" fxam" developer-decode-check
    s" ftst," 2 s" ftst" developer-decode-check
    s" fstsw-ax," 2 s" fnstsw ax" developer-decode-check
    s" frndint," 2 s" frndint" developer-decode-check
    s" fninit," 2 s" fninit" developer-decode-check
    s" $de ,c $e1 ,c" 2 s" fsubrp st(1), st(0)" developer-decode-check
    s" fdivrp," 2 s" fdivrp st(1), st(0)" developer-decode-check
    s" fabs," 2 s" fabs" developer-decode-check
    s" fchs," 2 s" fchs" developer-decode-check
    s" fldz," 2 s" fldz" developer-decode-check
    s" fldl2t," 2 s" fldl2t" developer-decode-check
    s" fldl2e," 2 s" fldl2e" developer-decode-check
    s" fldlg2," 2 s" fldlg2" developer-decode-check
    s" fldln2," 2 s" fldln2" developer-decode-check
    s" fcompp," 2 s" fcompp" developer-decode-check
    s" faddst," 2 s" fadd st(0)," developer-decode-check
    s" nop," 1 s" nop" developer-decode-check
    s" ret," 1 s" ret" developer-decode-check
    s" $cc ,c" 1 s" int3" developer-decode-check
    s" 42 r9 #test," 7 s" test" developer-decode-check
    s" 8 [r12] xmm2 movsd," 7 s" movsd" developer-decode-check
    s" xmm1 0 [r12] movss," 7 s" movss" developer-decode-check ;

\ Test source inspection, bounded decoding, stopped-context recovery, and native stepping.
: developer-tests
    developer-decoder-tests
    s" 11 22 .s depth . . ." s" 2 11 22 2 22 11 "
    s" stack inspection preserves the data stack" extension-text-check
    s" locate dup" 0 cli-run
    s" line " developer-contains s" : dup" developer-contains
    s" Duplicate the top data-stack cell." developer-contains
    s" locate shows internal source lines and preceding documentation" cli-pass
    s" where cli-reset" 0 cli-run
    s" line " developer-contains s" : dev-error" developer-contains
    s" where finds references using internal source line numbers" cli-pass
    s" see bye" 0 cli-run s" call" developer-contains s" <sys_exit,>" developer-contains
    s" see annotates decoded call targets with dictionary names" cli-pass
    s" def paged nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, ret, [ see paged more dis.cursor @ dis.limit @ = ."
    0 cli-run s" ret" developer-contains s" -1 " developer-contains
    s" more continues the bounded instruction page" cli-pass
    s\" s\" Abc\" dump 0 0 dump" 0 cli-run s" 41 62 63" developer-contains s" Abc" developer-contains
    s" dump displays exact bytes and ASCII, including an empty range" cli-pass
    s" 0 8192 3 34 -1 0 sys_mmap, constant p p 4096 + 4096 0 sys_mprotect, drop 72 p 4095 + c! p 4095 + 1 dasm-range p 8192 sys_munmap, drop"
    0 cli-run s" db 0x0000000000000048" developer-contains
    s" truncated decoding stays inside the requested guarded page" cli-pass
    s" 0 -1 dump" 0 cli-run
    s\" negative dump length\n" cli-error-name contents= s" negative dump length returns to the CLI" cli-pass
    s" cont" 0 cli-run s\" no suspended trap\n" cli-error-name contents=
    s" cont requires an active stopped context" cli-pass
    s" 0 break-at" 0 cli-run s\" breakpoint is outside compiled code\n" cli-error-name contents=
    s" breakpoint addresses must belong to emitted code" cli-pass
    s\" regs\nnonsense\ncont\n" cli-input-name fixture
    s" 99.0 41 trap 1+ . f. cr bye" 0 cli-run
    1 developer-stops
    s" rip " developer-contains s" 42 99 " developer-contains
    s\" unknown word: nonsense\n" cli-error-name contents=
    s" explicit traps preserve native and floating stacks across debugger errors" cli-pass
    s\" cont\n" cli-input-name fixture
    s" : answer 1+ ; [ break answer 41 answer . 41 answer . cr bye" 0 cli-run
    1 developer-stops
    s" <answer>" developer-contains s" 42 42 " developer-contains
    s" one-shot breakpoint restores its instruction before continuing" cli-pass
    s\" step\ncont\n" cli-input-name fixture
    s" : answer 1+ ; [ break answer 41 answer . cr bye" 0 cli-run
    2 developer-stops s" " cli-error-name contents=
    s" 42 " developer-contains s" native single-step returns to the stopped CLI" cli-pass
    s\" cont\ncont\n" cli-input-name fixture
    s" : first 1+ ; [ : second 2 + ; [ break first break second 39 first second . cr bye" 0 cli-run
    2 developer-stops
    s" <first>" developer-contains s" <second>" developer-contains s" 42 " developer-contains
    s" continuing rearms other breakpoints after inspection" cli-pass
    s\" abort-trap\n44 . cr\n" cli-input-name fixture
    s" 99 trap 123 . cr" 0 cli-run s" 44 " developer-contains
    s" abort-trap abandons the interrupted fragment and resumes main input" cli-pass
    s\" trap.s\ncont\n" cli-input-name fixture
    s" 11 22 41 trap 1+ . . . bye" 0 cli-run
    s" 3 11 22 41 " developer-contains s" 42 22 11 " developer-contains
    s" trap.s inspects the interrupted stack independently of debugger input" cli-pass
    s\" trap\ncont\n" cli-input-name fixture
    s" 41 trap 1+ . bye" 0 cli-run 1 developer-stops
    s\" already stopped in a trap\n" cli-error-name contents=
    s" a nested explicit trap diagnoses and preserves the original stop" cli-pass
    s\" cont\n" cli-input-name fixture
    s" break dup 41 dup . . bye" 0 cli-run 1 developer-stops
    s" 41 41 " developer-contains s" " cli-error-name contents=
    s" a breakpoint in an immediate emitter resumes scratch compilation" cli-pass
    empty-stdin
    s" : answer 42 ; [ break answer see answer unbreak answer" 0 cli-run
    s" int3" developer-contains s" see reads the live patched breakpoint byte" cli-pass
    s" : answer 42 ; [ break answer unbreak answer answer . traps-off bye" s" 42 "
    s" removing a breakpoint restores its original opcode" extension-text-check
    s" : answer 42 ; [ break answer unbreak-all answer . traps-off bye" s" 42 "
    s" clearing all breakpoints restores the previous signal disposition" extension-text-check
    s\" unbreak-all 42 . bye\n" cli-input-name fixture
    s" def slots nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, nop, ret, [ : fill 17 0 do ['] slots >code i + break-at loop ; [ fill" 0 cli-run
    s" 42 " cli-output-name contents= s\" breakpoint table is full\n" cli-error-name contents=
    s" the seventeenth breakpoint fails without corrupting the table" cli-pass
    s\" $ echo firth-shell-marker\n" cli-input-name fixture s" " 0 cli-run
    s\" firth-shell-marker\n" cli-output-name contents=
    s" $ runs the rest of the line as a shell command" cli-pass
    s\" 41\n$ true\n. . cr\n" cli-input-name fixture s" " 0 cli-run
    s\" 0 41 \n" cli-output-name contents=
    s" $ leaves the system status above the existing data stack" cli-pass
    s" $ true not-a-word" 0 cli-run
    s" " cli-error-name contents=
    s" $ consumes the line so later tokens are shell text" cli-pass empty-stdin ;
