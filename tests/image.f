
\ Run from the repository root: sf tests/image.f
\ Default to the full oracle instead of only the ELF smoke checks.
[undefined] elf-smokes-only [if] 0 value elf-smokes-only [then]

\ Initialize the abc-only state.
[undefined] abc-only [if] 0 value abc-only [then]

\ Select the extension-only entry point when requested.
[undefined] extended-only [if] 0 value extended-only [then]
\ SwiftForth is the oracle. All generated executables live in a private /tmp dir.
include elf.f

\ Additional target readers and diagnostics; these use the real kernel dispatch.
def test-next
    rdx 'SOURCE [r13] mov, rcx 384 [r13] mov, rdx rcx add,
    'TIB [r13] rdx mov,
    rax 392 [r13] mov, #TIB [r13] rax mov,
    rcx rcx xor, >IN [r13] rcx mov, #IN [r13] rcx mov, IN> [r13] rcx mov,
    rdx 400 [r13] mov, >ACCEPT [r13] rdx mov,
    ret,

\ Exit the generated test executable with the top stack value.
def test-done
    rdi rax mov, rax 60 #mov, syscall,

\ Print an unhandled token and exit the generated test with status 125.
def test-error
    rax rax test, offset6 error #jle,
    rdi 2 #mov, rsi 'TIB [r13] mov, rcx IN> [r13] mov, rsi rcx add,
    rdx #IN [r13] mov, rax 1 #mov, syscall,
    rdi 125 #mov, rax 60 #mov, syscall,
snapshot-kernel

\ Initialize the checks state.
0 value checks

\ Initialize the expected state.
0 value expected

\ Initialize the label-address state.
0 value label-address

\ Initialize the label-length state.
0 value label-length

\ Print the passed check label and increment the check count.
: report
    s" PASS " type label-address label-length type cr checks 1+ to checks ;

\ Write and run an image, checking its exit status against the oracle.
: check ( expected label-a label-u -- )
    to label-length to label-address to expected
    write-image run-image
    expected 8 lshift <> if
        cr s" FAIL " type label-address label-length type cr
        -1 throw
    then report ;

\ Initialize the text-address state.
0 value text-address

\ Initialize the text-length state.
0 value text-length

\ Run the same source against both assembler and rebuilt-kernel images.
: controls ( text-a text-u expected label-a label-u -- )
    to label-length to label-address to expected to text-length to text-address
    text-address text-length assembled
    expected label-address label-length check
    text-address text-length rebuilt target-done
    expected label-address label-length check ;

\ Run the base tests.
: base-tests
    s\" s\" 16\" number? drop" plain 16 s" decimal conversion returns its value" check
    s\" s\" -42\" number? drop" plain 214 s" decimal conversion handles signs" check
    s\" s\" invalid\" number? or" plain 0 s" failed decimal conversion clears both results" check
    s\" s\" -\" number? or" plain 0 s" lone sign is not a decimal number" check
    s\" s\" 18446744073709551616\" number? or" plain 0 s" decimal conversion rejects cell overflow" check
    s" 20 22 +" plain 42 s" end-of-buffer executes scratch" check
    s" -10 $34 +   " plain newline finish-input 42 s" signed and hex literals" check
    s" : answer 20 22 + ; [ answer" plain 42 s" colon compilation and call" check
    s" 42 constant answer answer" plain 42 s" constant relative dispatch" check
    s" 20 value n 42 to n n" plain 42 s" value getter and setter" check
    fresh s" \ ignored 999" source+ newline s" ( ignored 888 ) 42" source+ finish-input
    42 s" source comments" check
    s" : choose if 42 else 7 then ; [ 1 choose" plain 42 s" bootstrap control words" check
    s" : answer 42 ; [ : choose if answer else answer then ; [ 0 choose" plain
    42 s" branch to definition end returns" check
    s" : recursive dup if 1- recursive else drop 42 then ; [ 3 recursive" plain
    42 s" recursive definition visibility" check
    s" nonsense" plain 125 s" unknown token reaches error hook" check
    s" $123456789abcdef0 56 rshift" plain 18 s" full-width literal" check
    s" 42" assembled 42 s" target compiles asm.f" check ;

\ Run the control tests.
: control-tests
    s\" : answer 20 ( \n\n ) 22 + ;\n\nanswer" 42 s" parenthesized comments keep permanent emission" controls
    s\" \n\\ Return the answer.\n: answer 42 ;\n\nanswer" 42 s" blank line selects scratch after a definition" controls
    s\" : answer 42 ;\n \t \nanswer" 42 s" whitespace-only line selects scratch" controls
    s\" : answer 42 ;\n\n\n\n1 2 answer + +" 45 s" repeated blank lines preserve the data stack" controls
    s\" : first 1+\n\n\\ Fall through to the second label.\n: second 1+ ;\n\n40 first" 42 s" blank separators preserve definition fallthrough" controls
    s\" : choose\n if 42 ;\n \\ Continue the same body.\n then 7 ;\n\n0 choose" 7 s" comment-only lines keep the current context" controls
    s\" : answer\n 20\n 22 + ;\n\nanswer" 42 s" ordinary newlines keep permanent emission" controls
    s\" : answer s\" a\n\nb\" nip ;\n\nanswer" 4 s" blank lines inside strings remain literal data" controls
    s\" : answer 42 ;\n\n( \n\n ) answer" 42 s" blank lines inside comments remain comment text" controls
    s" : choose if 42 ; then 7 ; [ 1 choose" 42 s" semicolon returns inside a branch" controls
    s" : choose if 42 ; then 7 ; [ 0 choose" 7 s" code after an early return remains in the body" controls
    s" : choose if 42 ; else 7 ; then [ 1 choose" 42 s" separate returns in both conditional branches" controls
    s" : choose if 42 ; else 7 ; then [ 0 choose" 7 s" false branch has its own return" controls
    s" : first 1+ : second 1+ ; [ 40 first" 42 s" colon labels fall through without an implicit return" controls
    s" : first 1+ : second 1+ ; [ 41 second" 42 s" fallthrough target is independently callable" controls
    s" : first : second 42 ; [ ['] first ['] second =" 255 s" adjacent labels can share an execution token" controls
    s" : choose dup if drop 42 ; then drop : fallback 7 ; [ 1 choose"
    42 s" early return before a fallthrough definition" controls
    s" : choose dup if drop 42 ; then drop : fallback 7 ; [ 0 choose"
    7 s" false path falls through into the next definition" controls
    s" : choose if 42 else 7 then ; [ 1 choose" 42 s" if true branch" controls
    s" : choose if 42 else 7 then ; [ 0 choose" 7 s" if false branch" controls
    s" : choose if if 42 else 7 then else 9 then ; [ 1 1 choose" 42 s" nested conditionals" controls
    s" : count 0 begin 1+ dup 6 = until 7 * ; [ count" 42 s" begin/until" controls
    s" : count 0 begin dup 6 < while 1+ repeat 7 * ; [ count" 42 s" begin/while/repeat" controls
    s" : count 0 begin 1+ dup 6 = if 7 * exit then again ; [ count" 42 s" begin/again with exit" controls
    s" : sum 0 7 0 do i + loop 2 * ; [ sum" 42 s" do/loop and index" controls
    s" : sum 0 10 0 do i + 2 +loop ; [ sum" 20 s" positive +loop" controls
    s" : sum 0 0 10 do i + -2 +loop ; [ sum" 30 s" negative +loop" controls
    s" : sum 0 10 3 do i + 4 +loop ; [ sum" 10 s" +loop crosses positive limit" controls
    s" : sum 0 0 10 do i + -3 +loop ; [ sum" 22 s" +loop crosses negative limit" controls
    s" : sum 0 2 0 do 3 0 do i j + + loop loop ; [ sum" 9 s" nested indices" controls
    s" : sum 0 2 0 do 3 0 do i' j' + + loop loop ; [ sum" 30 s" nested limits" controls
    s" : early 5 0 do i 2 = if 42 unloop exit then loop 7 ; [ early" 42 s" unloop and exit" controls
    s" : choose case 1 of 42 endof 2 of 9 endof 7 swap endcase ; [ 1 choose" 42 s" case first match" controls
    s" : choose case 1 of 42 endof 2 of 9 endof 7 swap endcase ; [ 2 choose" 9 s" case second match" controls
    s" : choose case 1 of 42 endof 2 of 9 endof 7 swap endcase ; [ 3 choose" 7 s" case default" controls
    s" : choose case 1 of case 2 of 42 endof 7 swap endcase endof 9 swap endcase ; [ 2 1 choose"
    42 s" nested cases" controls
    s" def answer patch rax 7 #mov, resolve rax 42 #mov, ret, def fence answer"
    42 s" patch/resolve" controls
    s" def answer patch patch rax 7 #mov, resolve rax 9 #mov, resolve rax 42 #mov, ret, def fence answer"
    42 s" nested patch/resolve" controls ;

\ Run the instruction tests.
: instruction-tests
    s" def answer rax 42 #mov, ret, def fence answer" assembled
    42 s" assembler emits executable primitive" check
    fresh assembler+ constants$ source+ newline s" |PAGE| 4096 / 41 +" source+ finish-input
    42 s" target compiles const.f" check
    s" def probe rax 0 [rdi] movzxw, ret, def fence ['] probe 'code + 3 + c@" assembled
    71 s" zero-extending memory move" check
    s" def probe rax 0 [rdi] movsxd, ret, def fence ['] probe 'code + 2 + c@" assembled
    71 s" sign-extending memory move" check
    s" def probe xmm0 0 [rdi] movsd, ret, def fence ['] probe 'code + 3 + c@" assembled
    71 s" scalar SSE memory move" check
    s" 127 short?" assembled 255 s" signed imm8 upper bound" check
    s" 128 short?" assembled 0 s" signed imm8 overflow" check
    s" -128 short?" assembled 255 s" signed imm8 lower bound" check
    s" def probe rcx r13 mov, rcx rax add, rcx 72 #add, 0 [rcx] rdx mov, ret, def fence ['] probe 'code + 10 + c@"
    assembled 72 s" REX.W encoding" check ;

\ Run the generation tests.
: generation-tests
    s" 42 test-done" rebuilt 42 s" target recompiles core.f" check
    fresh kernel+ s" ['] test-next 320 !d" source+ finish-input
    s" 20 22 + test-done" source+ next-buffer
    42 s" rebuilt dispatch executes next buffer" check
    fresh kernel+ arithmetic$ source+ newline s" 20 22 + test-done" source+ finish-input
    42 s" rebuilt arithmetic emitters" check
    fresh kernel+ s" ['] test-next 320 !d" source+ finish-input
    kernel+ s" 20 22 + test-done" source+ next-buffer
    42 s" rebuilt dispatch recompiles assembler constants and kernel" check ;

\ Initialize the snapshot-address state.
0 value snapshot-address

\ Initialize the snapshot-length state.
0 value snapshot-length

\ Compare generated machine code and dictionary bytes with host output.
: exact-image-test
    s" 42" plain write-image
    target-name zcount slurp to snapshot-length to snapshot-address
    write-image
    target-name zcount slurp over >r
    snapshot-address snapshot-length 2swap compare
    0<> abort" image serialization differs"
    r> free throw snapshot-address free throw
    s" byte-identical image serialization" to label-length to label-address report ;

\ Inspect the saved ELF itself, independently of the header-writing helpers.
0 value elf-buffer

\ Initialize the elf-length state.
0 value elf-length

\ Initialize the elf-phnum state.
0 value elf-phnum

\ Initialize the elf-entry state.
0 value elf-entry

\ Initialize the elf-ph state.
0 value elf-ph

\ Initialize the elf-dynamic state.
0 value elf-dynamic

\ Initialize the entry-mapped state.
0 value entry-mapped

\ Initialize the has-interpreter state.
0 value has-interpreter

\ Initialize the has-dynamic state.
0 value has-dynamic

\ Read an unsigned little-endian 16-bit field.
: u16@ ( a -- n ) dup c@ swap 1+ c@ 8 lshift or ;

\ Read an unsigned little-endian 32-bit field.
: u32@ ( a -- n ) dup u16@ swap 2 + u16@ 16 lshift or ;

\ Track the file-backed dynamic table independently of the ELF writer.
0 value dynamic-table

\ Translate a mapped virtual address through the saved ELF's load segments.
: elf-file ( va -- a )
    elf-phnum 0 do
        elf-buffer 64 + i 56 * + >r
        r@ u32@ 1 = if
            dup r@ 16 + @ >= over r@ 16 + @ r@ 32 + @ + < and if
                r@ 16 + @ - r> 8 + @ + elf-buffer + unloop exit
            then
        then r> drop
    loop drop -1 abort" ELF address is not file-backed" ;

\ Find a required dynamic tag without relying on the writer's fixed offsets.
: dynamic@ ( tag -- value )
    10 0 do
        dynamic-table i 16 * + dup @ 2 pick = if
            cell+ @ nip unloop exit
        then drop
    loop drop -1 abort" missing ELF dynamic tag" ;

\ Verify undefined symbols, relocation targets, strings, and clean saved imports.
: loader-layout
    1 dynamic@ 5 dynamic@ + elf-file 9 s" libc.so.6" compare
    0<> abort" missing libc dependency"
    10 dynamic@ 58 <> abort" wrong dynamic string-table length"
    11 dynamic@ 24 <> abort" wrong dynamic symbol size"
    8 dynamic@ 120 <> abort" wrong import relocation count"
    9 dynamic@ 24 <> abort" wrong relocation size"
    4 dynamic@ elf-file dup u32@ 1 <> abort" wrong hash bucket count"
    4 + u32@ 6 <> abort" wrong hash symbol count"
    6 dynamic@ elf-file 24 0 do dup i + c@ 0<> abort" nonzero null symbol" loop drop
    5 0 do
        6 dynamic@ elf-file i 1+ 24 * +
        dup 4 + c@ $12 <> abort" import is not an undefined global function"
        dup 6 + u16@ 0<> abort" import has a defined section"
        dup 8 + @ 0<> abort" serialized symbol address"
        dup 16 + @ 0<> abort" unexpected import size" drop
        7 dynamic@ elf-file i 24 * +
        dup 8 + @ i 1+ 32 lshift 6 or <> abort" wrong import relocation"
        dup 16 + @ 0<> abort" unexpected import relocation addend"
        @ dup 7 dynamic@ elf-file @ i 8 * + <> abort" discontiguous import slots"
        elf-file @ 0<> abort" serialized resolved import address"
    loop
    7 dynamic@ elf-file @ ELF-IMPORTS - elf-file @
    0<> abort" serialized process LIBDL pointer" ;

\ Validate ELF headers, load segments, and executable layout.
: elf-layout ( path-a path-u phnum dynamic? -- )
    to elf-dynamic to elf-phnum
    slurp to elf-length to elf-buffer
    elf-length 64 < abort" truncated ELF header"
    elf-buffer u32@ $464c457f <> abort" bad ELF magic"
    elf-buffer 4 + c@ 2 <> abort" not ELF64"
    elf-buffer 5 + c@ 1 <> abort" not little endian"
    elf-buffer 16 + u16@ 2 <> abort" not ET_EXEC"
    elf-buffer 18 + u16@ 62 <> abort" not x86-64"
    elf-buffer 20 + u32@ 1 <> abort" bad ELF version"
    elf-buffer 24 + @ to elf-entry
    elf-buffer 32 + @ 64 <> abort" wrong program-header offset"
    elf-buffer 52 + u16@ 64 <> abort" wrong ELF header size"
    elf-buffer 54 + u16@ 56 <> abort" wrong program-header size"
    elf-buffer 56 + u16@ elf-phnum <> abort" wrong program-header count"
    elf-phnum 56 * 64 + elf-length > abort" truncated program headers"
    0 to entry-mapped 0 to has-interpreter 0 to has-dynamic 0 to dynamic-table
    elf-phnum 0 do
        elf-buffer 64 + i 56 * + to elf-ph
        elf-ph 32 + @ elf-ph 40 + @ > abort" file segment larger than memory segment"
        elf-ph 8 + @ elf-ph 32 + @ + elf-length > abort" segment extends past EOF"
        elf-ph 48 + @ 1 > if
            elf-ph 8 + @ elf-ph 16 + @ xor
            elf-ph 48 + @ 1- and 0<> abort" misaligned ELF segment"
        then
        elf-ph u32@ 1 = elf-ph 4 + u32@ 1 and 0<> and if
            elf-entry elf-ph 16 + @ >=
            elf-entry elf-ph 16 + @ elf-ph 32 + @ + < and if
                -1 to entry-mapped
            then
        then
        elf-ph u32@ 3 = if -1 to has-interpreter then
        elf-ph u32@ 2 = if
            -1 to has-dynamic elf-buffer elf-ph 8 + @ + to dynamic-table
        then
    loop
    entry-mapped 0= abort" entry is not in file-backed executable memory"
    has-interpreter elf-dynamic <> abort" unexpected interpreter segment"
    has-dynamic elf-dynamic <> abort" unexpected dynamic segment"
    elf-dynamic if loader-layout then
    elf-buffer free throw ;

\ Reserve storage for driver-name.
create driver-name 512 allot

\ Reserve storage for smoke-name.
create smoke-name 512 allot

\ Reserve storage for log-name.
create log-name 512 allot

\ Initialize the driver-file state.
0 value driver-file

\ Initialize the production-build state.
0 value production-build

\ Construct a NUL-terminated path in the oracle's private directory.
: private-path ( suffix-a suffix-u buffer -- )
    >r temp-name zcount r@ zplace
    r@ zcount nip r@ + zplace r> drop ;

\ Write a source line and its newline to the host build driver.
: driver-line ( a u -- ) driver-file write-line throw ;

\ Build and execute a standalone host-generated ELF smoke image.
: host-build ( entry-a entry-u -- )
    2dup s" build.f" compare 0= to production-build
    s" /driver.f" driver-name private-path
    s" /smoke" smoke-name private-path
    s" /build.log" log-name private-path
    driver-name zcount w/o create-file throw to driver-file
    s" include ansi.f" driver-line
    s" : bootstrap-output s" driver-file write-file throw
    34 pad c! pad 1 driver-file write-file throw
    bl pad c! pad 1 driver-file write-file throw
    smoke-name zcount driver-file write-file throw
    34 pad c! pad 1 driver-file write-file throw
    s"  ;" driver-line
    s" include " driver-file write-file throw driver-line
    driver-file close-file throw
    0 to command-length s" /usr/local/bin/sf " command+
    driver-name zcount command+ s"  >" command+ log-name zcount command+
    s"  2>&1" command+
    command command-length >shell 0<> if
        log-name zcount slurp 2dup type drop free throw
        -1 throw
    then
    smoke-name zcount production-build if 10 -1 else 7 0 then elf-layout
    s" production or bootstrap ELF layout" to label-length to label-address report
    smoke-name 448 chmod 0<> abort" cannot make smoke image executable"
    0 to command-length s" timeout 3 " command+ smoke-name zcount command+
    production-build if s"  selftest bye" command+ then
    command command-length >shell production-build if 0 else 42 8 lshift then
    <> abort" ELF startup smoke failed"
    driver-name unlink drop smoke-name unlink drop log-name unlink drop ;

\ Run the host tests.
: host-tests
    s" bootstrap.f" host-build
    s" standalone bootstrap ELF" to label-length to label-address report
    s" build.f" host-build
    s" build.f produces a self-compiling executable" to label-length to label-address report ;

\ Reserve storage for library-name.
create library-name 512 allot library-name 512 erase

\ Reserve storage for fixture-name.
create fixture-name 512 allot fixture-name 512 erase

\ Reserve a separate stdin file for rebuilding after loader calls have executed.
create loader-input-name 512 allot loader-input-name 512 erase

\ Build a library that checks arguments, constructors, TLS, and stack alignment.
: loader-library
    s" /libtest.so" library-name private-path
    s" /fixture.c" fixture-name private-path
    fixture-name zcount w/o create-file throw to driver-file
    s" static long ready; static __thread long tls = 37;" driver-line
    s" __attribute__((constructor)) static void init(void) { ready = 42; }" driver-line
    s" long firth_add(long a, long b) { return a + b; }" driver-line
    s" long firth_six(long a,long b,long c,long d,long e,long f) { return a+2*b+3*c+4*d+5*e+6*f; }" driver-line
    s" long firth_ready(void) { return ready + tls; }" driver-line
    s" __attribute__((naked)) long firth_align(void) { __asm__(" driver-file write-file throw
    34 pad c! pad 1 driver-file write-file throw
    s" mov %rsp,%rax; and $15,%rax; ret" driver-file write-file throw
    pad 1 driver-file write-file throw s" ); }" driver-line
    s" long firth_clobber(void) { __asm__ volatile(" driver-file write-file throw
    pad 1 driver-file write-file throw s" xor %%r11,%%r11" driver-file write-file throw
    pad 1 driver-file write-file throw s" :::" driver-file write-file throw
    pad 1 driver-file write-file throw s" r11" driver-file write-file throw
    pad 1 driver-file write-file throw s" ); return 42; }" driver-line
    driver-file close-file throw
    0 to command-length s" cc -shared -fPIC -o " command+
    library-name zcount command+ bl command-char fixture-name zcount command+
    command command-length >shell 0<> abort" cannot build shared-library fixture" ;

\ Write executable Firth assertions that run unchanged in A, B, C, and moved B.
: loader-script
    s" /loader.f" driver-name private-path
    s" /loader-stdin" loader-input-name private-path
    driver-name zcount w/o create-file throw to driver-file
    s" 11 22 s" driver-file write-file throw 34 pad c! pad 1 driver-file write-file throw
    bl pad c! pad 1 driver-file write-file throw
    library-name zcount driver-file write-file throw
    34 pad c! pad 1 driver-file write-file throw
    s"  open-library constant test-library" driver-line
    s" test-library 0= 0= require" driver-line
    s" 2 3 0 0 0 0 test-library s" driver-file write-file throw
    34 pad c! pad 1 driver-file write-file throw s"  firth_add" driver-file write-file throw
    pad 1 driver-file write-file throw s"  find-symbol c6 5 = require" driver-line
    s\" 1 2 3 4 5 6 test-library s\" firth_six\" find-symbol c6 91 = require" driver-line
    s\" 0 0 0 0 0 0 test-library s\" firth_ready\" find-symbol c6 79 = require" driver-line
    s" " driver-line
    s" \ Call through an extra Firth frame to exercise return-stack restoration." driver-line
    s\" : nested 0 0 0 0 0 0 test-library s\" firth_align\" find-symbol c6 ;" driver-line
    s" " driver-line
    s" nested 8 = require" driver-line
    s\" 0 0 0 0 0 0 test-library s\" firth_clobber\" find-symbol c6 42 = require" driver-line
    s\" 0 0 0 0 0 0 0 s\" getpid\" find-symbol c6 sys_getpid, = require" driver-line
    s" test-library dlclose 0= require 22 = require 11 = require" driver-line
    s\" s\" /firth-no-such-library.so\" open-library 0= require" driver-line
    s" dlerror 0= 0= require dlerror 0= require" driver-line
    s\" 0 s\" firth_no_such_symbol\" find-symbol 0= require" driver-line
    s" dlerror 0= 0= require dlerror 0= require" driver-line
    s\" s\" libm.so.6\" open-library dup 0= 0= require" driver-line
    s\" dup s\" cos\" find-symbol 0= 0= require dlclose 0= require" driver-line
    driver-file close-file throw ;

\ Begin a command that runs the loader assertions in a generated compiler.
: loader-command ( executable-z -- )
    0 to command-length s" timeout 5 " command+ zcount command+
    s"  's" command+ 34 command-char bl command-char driver-name zcount command+
    34 command-char s"  run'" command+ ;

\ Exercise dynamic loading without rebuilding and require a successful exit.
: loader-run ( executable-z -- )
    loader-command s"  </dev/null" command+
    command command-length >shell 0<> abort" production libdl assertions failed" ;

\ Exercise dynamic loading, then rebuild in that same process through stdin.
: loader-rebuild ( executable-z output-z -- status )
    >r loader-command
    loader-input-name zcount w/o create-file throw to driver-file
    s" s" driver-file write-file throw 34 pad c! pad 1 driver-file write-file throw
    bl pad c! pad 1 driver-file write-file throw r> zcount driver-file write-file throw
    34 pad c! pad 1 driver-file write-file throw s"  rebuild" driver-line
    driver-file close-file throw
    s"  <" command+ loader-input-name zcount command+
    command command-length >shell ;

\ Verify the real seed executable's loader metadata and external function calls.
: dynamic-smoke
    loader-library loader-script compiler-input write-image
    target-name zcount 10 -1 elf-layout
    s" shared production ELF loader layout" to label-length to label-address report
    target-name loader-run
    s" seed dlopen/dlsym/c6, constructors, TLS, alignment, dlclose, and errors"
    to label-length to label-address report
    0 to build-source-size ;

\ Remove files created by the standalone ELF smoke checks.
: elf-cleanup
    driver-name c@ if driver-name unlink drop then
    smoke-name c@ if smoke-name unlink drop then
    log-name c@ if log-name unlink drop then
    library-name c@ if library-name unlink drop then
    fixture-name c@ if fixture-name unlink drop then
    loader-input-name c@ if loader-input-name unlink drop then ;

\ Run the elf tests.
: elf-tests host-tests dynamic-smoke ;

\ Reserve storage for image-a.
create image-a 512 allot

\ Reserve storage for image-b.
create image-b 512 allot

\ Reserve storage for image-c.
create image-c 512 allot

\ Reserve storage for image-moved.
create image-moved 512 allot

\ Reserve storage for image-d.
create image-d 512 allot

\ Run a generated compiler with selftest or rebuild source.
: image-command ( executable-z output-z -- status )
    >r 0 to command-length s" timeout 15 " command+
    zcount command+ r> dup c@ if rebuild-arguments else drop s"  selftest bye" command+ then
    command command-length >shell ;

\ Reserve storage for no-argument.
create no-argument 1 allot 0 no-argument c!

\ Change only ELF mapping metadata and address fields in the saved data header.
\ All instruction, dictionary, and source bytes remain as written by Firth.
$10000000 constant load-shift

\ Reserve storage for header-addresses.
create header-addresses 'CODE , 'DATA , 'DICT , 'SOURCE , >LAST , 'SCRATCH , DS0 , RS0 ,

\ Initialize the moved-buffer state.
0 value moved-buffer

\ Initialize the moved-length state.
0 value moved-length

\ Initialize the moved-header state.
0 value moved-header

\ Shift an image's ELF load addresses and saved runtime pointers.
: moved-image
    image-b zcount slurp to moved-length to moved-buffer
    0 to moved-header
    load-shift moved-buffer 24 + +!
    10 0 do
        moved-buffer 64 + i 56 * + to elf-ph
        elf-ph 16 + @ hdr-va = if
            moved-buffer elf-ph 8 + @ + to moved-header
        then
        load-shift elf-ph 16 + +! load-shift elf-ph 24 + +!
    loop
    10 0 do
        moved-buffer 1408 + i 16 * + dup @ 4 8 within if
            cell+ load-shift swap +!
        else drop then
    loop
    5 0 do load-shift moved-buffer 1280 + i 24 * + +! loop
    moved-header 0= abort" missing saved data header"
    8 0 do load-shift moved-header header-addresses i cells + @ + +! loop
    image-moved zcount w/o bin create-file throw to output-file
    moved-buffer moved-length output-file write-file throw
    output-file close-file throw moved-buffer free throw
    image-moved 448 chmod 0<> abort" cannot make moved image executable" ;

\ Require two executable files to contain identical bytes.
: identical-images ( first-z second-z -- )
    >r zcount slurp to snapshot-length to snapshot-address
    r> zcount slurp over >r
    snapshot-address snapshot-length 2swap compare 0<> abort" self-built images differ"
    r> free throw snapshot-address free throw ;

\ Reserve storage for cli-input-name.
create cli-input-name 512 allot

\ Reserve storage for cli-output-name.
create cli-output-name 512 allot

\ Reserve storage for cli-error-name.
create cli-error-name 512 allot

\ Reserve storage for cli-script-name.
create cli-script-name 512 allot

\ Reserve storage for cli-code.
create cli-code 1024 allot

\ Write supplied bytes to a fixture file.
: fixture ( a n path-z -- )
    zcount w/o bin create-file throw >r r@ write-file throw r> close-file throw ;

\ Quote source as a single shell argument, escaping embedded quotes.
: shell-argument ( a n -- )
    39 command-char bounds ?do
        i c@ dup 39 = if drop
            39 command-char 92 command-char 39 command-char 39 command-char
        else command-char then
    loop 39 command-char ;

\ Run image B with CLI source and redirected oracle streams.
: cli-run ( code-a code-n status -- )
    >r 0 to command-length s" timeout 3 " command+ image-b zcount command+
    bl command-char shell-argument
    s"  <" command+ cli-input-name zcount command+
    s"  >" command+ cli-output-name zcount command+
    s"  2>" command+ cli-error-name zcount command+
    command command-length >shell r> 8 lshift <> if
        cli-error-name zcount slurp 2dup type drop free throw
        -1 abort" CLI exit status differs"
    then ;

\ Require a file's contents to match the supplied string.
: contents= ( expected-a expected-n path-z -- )
    zcount slurp over >r compare 0<> abort" CLI output differs" r> free throw ;

\ Report a passed CLI behavior check.
: cli-pass ( label-a label-n -- ) to label-length to label-address report ;

\ Create an empty stdin fixture.
: empty-stdin s" " cli-input-name fixture ;

\ Run the cli tests.
: cli-tests
    s" /stdin" cli-input-name private-path s" /stdout" cli-output-name private-path
    s" /stderr" cli-error-name private-path s" /example.f" cli-script-name private-path
    empty-stdin s" 20 22 + . cr" 0 cli-run
    s\" 42 \n" cli-output-name contents= s" CLI evaluates source words" cli-pass
    s\" 22 + . cr\n" cli-input-name fixture s" 20" 0 cli-run
    s\" 42 \n" cli-output-name contents= s" stdin continues after CLI words" cli-pass
    s\" 1 2\n\n. . cr\n" cli-input-name fixture s" " 0 cli-run
    s\" 2 1 \n" cli-output-name contents= s" input preserves the complete data stack" cli-pass
    s\" : recursive\n dup if\n  1- recursive\n else\n  drop 42\n then\n;\n\n3 recursive . cr\n" cli-input-name fixture s" " 0 cli-run
    s\" 42 \n" cli-output-name contents= s" recursive definitions span input lines" cli-pass
    s\" : choose\n if\n  42 ;\n else\n  7 ;\n then\n\n1 choose . 0 choose . cr\n" cli-input-name fixture s" " 0 cli-run
    s\" 42 7 \n" cli-output-name contents= s" multiple returns survive input refills" cli-pass
    s\" : first\n 1+\n\n\\ Fall through to the second label.\n: second\n 1+ ;\n\n40 first . 41 second . cr\n" cli-input-name fixture s" " 0 cli-run
    s\" 42 42 \n" cli-output-name contents= s" fallthrough definitions span input lines" cli-pass
    s\" : answer 42 ;\n \t \nanswer . cr\n" cli-input-name fixture s" " 0 cli-run
    s\" 42 \n" cli-output-name contents= s" CLI whitespace-only lines select scratch" cli-pass
    cli-input-name zcount w/o create-file throw to driver-file
    s" s" driver-file write-file throw 34 pad c! pad 1 driver-file write-file throw
    s"  hello" driver-file write-file throw pad 1 driver-file write-file throw s" " driver-line
    s" 7 drop" driver-line s" type cr" driver-line driver-file close-file throw
    s" " 0 cli-run s\" hello\n" cli-output-name contents= s" string literals survive later input lines" cli-pass
    empty-stdin s" -9223372036854775808 . cr 9223372036854775807 . cr" 0 cli-run
    s\" -9223372036854775808 \n9223372036854775807 \n" cli-output-name contents= s" signed full-width decimal output" cli-pass
    s\" : loaded 42 ;\n\nloaded . cr\n" cli-script-name fixture
    s\" loaded 1+ . cr\n" cli-input-name fixture
    0 to command-length s" s" command+ 34 command-char bl command-char
    cli-script-name zcount command+ 34 command-char s"  run" command+
    command command-length cli-code swap move cli-code command-length 0 cli-run
    s\" 42 \n43 \n" cli-output-name contents= s" file input then stdin retains definitions" cli-pass
    empty-stdin s" nonsense" 0 cli-run
    s\" unknown word: nonsense\n" cli-error-name contents= s" unknown words report an error and resume input" cli-pass
    s\" 20 22 + . cr\n" cli-input-name fixture s" 99 nonsense 123 ." 0 cli-run
    s\" 42 \n" cli-output-name contents=
    s\" unknown word: nonsense\n" cli-error-name contents= s" unknown CLI word discards the failing line and continues on stdin" cli-pass
    s\" def depth 0 [rbp] rax mov, rbp 8 #add, rax rbp mov, rcx DS0 [r13] mov, rax rcx sub, rax 8 #sub, rax 3 #shr, ret,\n\n11 22\nnonsense 123 .\ndepth . 44 . cr\n55 . cr\n" cli-input-name fixture s" " 0 cli-run
    s\" 0 44 \n55 \n" cli-output-name contents=
    s\" unknown word: nonsense\n" cli-error-name contents= s" unknown stdin word resets the data stack and resumes repeatedly" cli-pass
    s\" : partial 1+ nonsense\n\n: answer 42 ;\n\nanswer . cr\n" cli-input-name fixture s" " 0 cli-run
    s\" 42 \n" cli-output-name contents=
    s\" unknown word: nonsense\n" cli-error-name contents= s" unknown word in a definition permits later definitions" cli-pass
    s\" : before 40 ;\n\nbefore nonsense 123 .\n2 before + . cr\n" cli-script-name fixture
    s\" 43 . cr\n" cli-input-name fixture
    0 to command-length s" s" command+ 34 command-char bl command-char
    cli-script-name zcount command+ 34 command-char s"  run" command+
    command command-length cli-code swap move cli-code command-length 0 cli-run
    s\" 42 \n43 \n" cli-output-name contents= s" file input recovers from unknown words and then resumes stdin" cli-pass
    s\" : unfinished\n42\n" cli-input-name fixture s" " 0 cli-run
    s" " cli-output-name contents= s" EOF does not infer definition completion" cli-pass
    pad 257 bl fill pad 257 cli-input-name fixture s" " 1 cli-run
    s\" input line exceeds 256 bytes\n" cli-error-name contents= s" oversized lines fail without truncation" cli-pass
    empty-stdin s" words" 0 cli-run
    cli-output-name zcount slurp 2dup s" rebuild" search 0= abort" words omits rebuild"
    2drop drop free throw s" words lists the runtime dictionary" cli-pass
    s" help" 0 cli-run
    cli-output-name zcount slurp 2dup s" Usage: firth" search 0= abort" missing help"
    2drop drop free throw s" help is an ordinary Firth word" cli-pass
    cli-input-name unlink drop cli-output-name unlink drop cli-error-name unlink drop
    cli-script-name unlink drop ;

\ Run the abc tests.
: abc-tests
    s" /A" image-a private-path s" /B" image-b private-path s" /C" image-c private-path
    s" /moved-B" image-moved private-path s" /D" image-d private-path
    loader-library loader-script compiler-input
    image-a zcount target-name zplace target-name zcount nip to target-length write-image
    image-a zcount 10 -1 elf-layout
    image-a image-b loader-rebuild 0<> abort" A failed to build B"
    s" A compiles B" to label-length to label-address report
    image-b zcount 10 -1 elf-layout
    image-b image-c loader-rebuild 0<> abort" B failed to build C"
    s" B compiles C" to label-length to label-address report
    image-c zcount 10 -1 elf-layout
    image-b image-c identical-images
    s" B and C are byte-identical" to label-length to label-address report
    image-c loader-run
    s" C loads libraries and calls external functions" to label-length to label-address report
    image-b no-argument image-command 0<> abort" B runtime check failed"
    image-c no-argument image-command 0<> abort" C runtime check failed"
    s" B and C execute arithmetic and control words" to label-length to label-address report
    moved-image image-moved zcount 10 -1 elf-layout
    image-moved no-argument image-command 0<> abort" moved B runtime check failed"
    s" B executes at a different ELF load address" to label-length to label-address report
    image-moved image-d loader-rebuild 0<> abort" moved B failed to rebuild"
    image-d zcount 10 -1 elf-layout image-c image-d identical-images
    s" moved B produces the same compiler image" to label-length to label-address report
    cli-tests
    image-a unlink drop image-b unlink drop image-c unlink drop
    image-moved unlink drop image-d unlink drop
    0 to build-source-size ;

include tests/extensions.f

\ Run the selected oracle suite and print its check count.
: oracle-main
    setup-directory
    extended-only if extended-tests else abc-only if abc-tests else elf-smokes-only if elf-tests else
        base-tests control-tests instruction-tests generation-tests exact-image-test elf-tests abc-tests extended-tests
    then then then
    cr checks . s" image checks passed" type cr ;
' oracle-main catch elf-cleanup cleanup throw
bye
