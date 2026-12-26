
\ Native extension integration tests; included by the SwiftForth image oracle.
\ Track the basic compiler that must not contain optional extensions.
create extension-base 512 allot

\ Track the native extended compiler output.
create extension-image 512 allot

\ Track an independently rebuilt extended compiler.
create extension-next 512 allot

\ Track the dynamically bound extended image.
create extension-bound 512 allot

\ Track the persisted bindings source used by the native compiler.
create extension-bindings 512 allot

\ Keep the expected floating result on the SwiftForth oracle side.
fvariable oracle-float

\ Preserve expected text across native process execution.
0 value extension-text

\ Preserve the expected text length across native process execution.
0 value extension-length

\ Keep generated boundary-test source separate from the shell command buffer.
create extension-case 4096 allot

\ Track the length of generated native source.
0 value extension-case-length

\ Append native source without changing the oracle's command buffer.
: extension-case+ ( a n -- )
    dup extension-case-length + 4096 <= 0= abort" extension case too long"
    dup >r extension-case extension-case-length + swap move
    r> extension-case-length + to extension-case-length ;

\ Append an unsigned decimal value to generated native source.
: extension-number+ ( n -- ) 0 <# #s #> extension-case+ ;

\ Write a decimal value into the generated C or Firth fixture.
: extension-driver-number ( n -- ) 0 <# #s #> driver-file write-file throw ;

\ Check native text output with SwiftForth's independent string comparison.
: extension-text-check ( code-a code-n text-a text-n label-a label-n -- )
    to label-length to label-address to extension-length to extension-text
    0 cli-run extension-text extension-length cli-output-name contents= report ;

\ Compare a native floating result with SwiftForth at double precision.
: extension-float-check ( code-a code-n label-a label-n -- ) ( F: expected -- )
    to label-length to label-address oracle-float f!
    0 cli-run
    cli-output-name zcount slurp over >r 1- >float 0= abort" invalid floating output"
    fdup oracle-float f@ f= if fdrop else
        oracle-float f@ -1e-14 f~ 0= abort" floating result differs from SwiftForth"
    then
    r> free throw report ;

\ Check malformed FFI declarations terminate with the expected diagnostic status.
: extension-error-check ( code-a code-n status label-a label-n -- )
    to label-length to label-address cli-run report ;

\ Generate the independent C fixture used by native Firth bindings.
: extension-library
    s" /extension.so" library-name private-path
    s" /extension.c" fixture-name private-path
    fixture-name zcount w/o create-file throw to driver-file
    s" #include <stdint.h>" driver-line
    s" #include <stdlib.h>" driver-line
    s" #include <stdarg.h>" driver-line
    s" #define AGG(N) struct A##N {unsigned char b[N];}; struct A##N bytes##N(void){struct A##N p;for(int i=0;i<N;i++)p.b[i]=i+1;return p;} long sum##N(struct A##N p){long s=0;for(int i=0;i<N;i++)s+=(i+1)*p.b[i];return s;}" driver-line
    18 1 do
        s" AGG(" driver-file write-file throw i extension-driver-number s" )" driver-line
    loop
    s" long add(long a,long b){return a+b;}" driver-line
    s" long eight(long a,long b,long c,long d,long e,long f,long g,long h){return a+2*b+3*c+4*d+5*e+6*f+7*g+8*h;}" driver-line
    s" float fpadd(float a,float b){return a+b;}" driver-line
    s" double dpadd(double a,double b){return a+b;}" driver-line
    s" double mixed(long a,double b,long c,float d){return a+b+c+d;}" driver-line
    s\" double wipe(double x){__asm__ volatile(\"fninit\");return x+1;}" driver-line
    s" int negative(void){return -7;}" driver-line
    s" unsigned int high(void){return 0xfedcba98U;}" driver-line
    s" __int128 wide(void){return ((__int128)42<<64)+7;}" driver-line
    s" struct I2 {long a,b;};" driver-line
    s" struct I2 pair(long a,long b){return (struct I2){a,b};}" driver-line
    s" long pair_sum(struct I2 p){return p.a+p.b;}" driver-line
    s" struct F2 {float a,b;};" driver-line
    s" struct F2 vector(float a,float b){return (struct F2){a,b};}" driver-line
    s" float vector_sum(struct F2 p){return p.a+p.b;}" driver-line
    s" struct F3 {float a,b,c;};" driver-line
    s" struct F3 vector3(float a,float b,float c){return(struct F3){a,b,c};}" driver-line
    s" float vector3_sum(struct F3 p){return p.a+p.b+p.c;}" driver-line
    s" struct D2 {double a,b;};" driver-line
    s" struct D2 doubles(double a,double b){return(struct D2){a,b};}" driver-line
    s" double doubles_sum(struct D2 p){return p.a+p.b;}" driver-line
    s" double doubles_stack(struct D2 a,struct D2 b,struct D2 c,struct D2 d,struct D2 e){return a.a+a.b+b.a+b.b+c.a+c.b+d.a+d.b+e.a+e.b;}" driver-line
    s" double rollback(double a,double b,double c,double d,double e,double f,double g,struct D2 p,double h){return a+2*b+3*c+4*d+5*e+6*f+7*g+8*p.a+9*p.b+10*h;}" driver-line
    s" double variadic(long n,...){va_list a;va_start(a,n);double s=0;for(long i=0;i<n;i++)s+=va_arg(a,double);va_end(a);return s;}" driver-line
    s" struct Big {long a,b,c;};" driver-line
    s" struct Big big(long a,long b,long c){return(struct Big){a,b,c};}" driver-line
    s" long big_sum(struct Big p){return p.a+p.b+p.c;}" driver-line
    s" struct Odd {unsigned char b[7];};" driver-line
    s" struct Odd odd(void){return(struct Odd){{1,2,3,4,5,6,7}};}" driver-line
    s" long odd_sum(struct Odd p){long n=0;for(int i=0;i<7;i++)n+=p.b[i];return n;}" driver-line
    s" long pair_stack(long a,long b,long c,long d,long e,struct I2 p,long f){return a+b+c+d+e+p.a+p.b+f;}" driver-line
    s" void put(long *a,long b){*a=b;}" driver-line
    s" void noargs(void){}" driver-line
    s" void *identity(void *p){return p;}" driver-line
    s\" __asm__(\".text\\n.globl aligned\\n.type aligned,@function\\naligned:\\nmov %rsp,%rax\\nand $15,%rax\\nret\\n.size aligned,.-aligned\");" driver-line
    s" long maximum(" driver-file write-file throw
    33 1 do
        i 1 > if s" ," driver-file write-file throw then
        s" long a" driver-file write-file throw i extension-driver-number
    loop
    s" ){return " driver-file write-file throw
    33 1 do
        i 1 > if s" +" driver-file write-file throw then
        i extension-driver-number s" *a" driver-file write-file throw i extension-driver-number
    loop s" ;}" driver-line
    s\" long wipe_raw(void){__asm__ volatile(\"fninit\");return 42;}" driver-line
    driver-file close-file throw
    0 to command-length s" cc -shared -fPIC -o " command+
    library-name zcount command+ bl command-char fixture-name zcount command+
    command command-length >shell 0<> abort" cannot compile extension fixture" ;

\ Generate declarations that must survive image writing without resolved pointers.
: extension-binding-source
    s" /bindings.f" extension-bindings private-path
    extension-bindings zcount w/o create-file throw to driver-file
    s" " driver-line s" \ Select a source-relative library path." driver-line
    s" library fixture fixture.dll " driver-file write-file throw
    library-name zcount driver-file write-file throw s" " driver-line
    s" " driver-line
    s\" \\ Add two integer cells." driver-line
    s" function: add ( n n -- n )" driver-line
    s" " driver-line
    s\" \\ Consume integer stack overflow arguments." driver-line
    s" function: eight ( n n n n n n n n -- n )" driver-line
    s" " driver-line
    s\" \\ Add single-precision floating values." driver-line
    s" function: fpadd ( %f %f -- %f )" driver-line
    s" " driver-line
    s\" \\ Add double-precision floating values." driver-line
    s" function: dpadd ( %%d %%d -- %%d )" driver-line
    s" " driver-line
    s\" \\ Mix both register classes and floating precisions." driver-line
    s" function: mixed ( n %%d n %f -- %%d )" driver-line
    s" " driver-line
    s\" \\ Test a C callee that resets x87 state." driver-line
    s" function: wipe ( %%d -- %%d )" driver-line
    s" " driver-line
    s\" \\ Return a narrow signed integer." driver-line
    s" function: negative ( -- i )" driver-line
    s" " driver-line
    s\" \\ Return a narrow unsigned integer." driver-line
    s" function: high ( -- u )" driver-line
    s" " driver-line
    s\" \\ Return two integer cells." driver-line
    s" function: wide ( -- d )" driver-line
    s" " driver-line
    s\" \\ Return an integer aggregate through registers." driver-line
    s" function: pair ( n n -- {16} )" driver-line
    s" " driver-line
    s\" \\ Pass an integer aggregate through registers." driver-line
    s" function: pair_sum ( {16} -- n )" driver-line
    s" " driver-line
    s\" \\ Return packed floats through an SSE register." driver-line
    s" function: vector ( %f %f -- {%8} )" driver-line
    s" " driver-line
    s\" \\ Pass packed floats through an SSE register." driver-line
    s" function: vector_sum ( {%8} -- %f )" driver-line
    s" " driver-line
    s\" \\ Return two SSE eightbytes." driver-line
    s" function: vector3 ( %f %f %f -- {%12} )" driver-line
    s" " driver-line
    s\" \\ Consume two SSE eightbytes." driver-line
    s" function: vector3_sum ( {%12} -- %f )" driver-line
    s" " driver-line
    s\" \\ Return a pair of doubles." driver-line
    s" function: doubles ( %%d %%d -- {%%16} )" driver-line
    s" " driver-line
    s\" \\ Consume a pair of doubles." driver-line
    s" function: doubles_sum ( {%%16} -- %%d )" driver-line
    s" " driver-line s" \ Spill complete SSE aggregates after register exhaustion." driver-line
    s" function: doubles_stack ( {%%16} {%%16} {%%16} {%%16} {%%16} -- %%d )" driver-line
    s" " driver-line s" \ Declare all promoted variadic arguments explicitly." driver-line
    s" function: variadic ( n %%d %%d -- %%d )" driver-line
    s" " driver-line
    s\" \\ Return a memory-class aggregate through a hidden destination pointer." driver-line
    s" function: big ( n n n -- {24} )" driver-line
    s" " driver-line
    s\" \\ Pass a memory-class aggregate on the C stack." driver-line
    s" function: big_sum ( {24} -- n )" driver-line
    s" " driver-line
    s\" \\ Return an odd-sized aggregate without overwriting adjacent bytes." driver-line
    s" function: odd ( -- {7} )" driver-line
    s" " driver-line
    s\" \\ Consume an odd-sized aggregate without reading beyond its bytes." driver-line
    s" function: odd_sum ( {7} -- n )" driver-line
    s" " driver-line
    s\" \\ Spill a whole aggregate when insufficient integer registers remain." driver-line
    s" function: pair_stack ( n n n n n {16} n -- n )" driver-line
    s" " driver-line
    s\" \\ Pass a pointer to a void C function." driver-line
    s" function: put ( a n -- )" driver-line
    s" " driver-line s" \ Preserve both stacks across a zero-argument void call." driver-line
    s" function: noargs ( -- )" driver-line
    s" " driver-line s" \ Return an unchanged pointer." driver-line
    s" function: identity ( a -- a )" driver-line
    s" " driver-line s" \ Inspect native stack alignment at C function entry." driver-line
    s" function: aligned ( -- n )" driver-line
    s" " driver-line s" \ Roll back an SSE aggregate spill before the last scalar." driver-line
    s" function: rollback ( %%d %%d %%d %%d %%d %%d %%d {%%16} %%d -- %%d )" driver-line
    s" " driver-line s" \ Exercise all supported argument records and stack slots." driver-line
    s" function: maximum (" driver-file write-file throw
    32 0 do s"  n" driver-file write-file throw loop s"  -- n )" driver-line
    18 1 do
        s" " driver-line s" \ Return an exact byte-sized C aggregate." driver-line
        s" function: bytes" driver-file write-file throw i extension-driver-number
        s"  ( -- {" driver-file write-file throw i extension-driver-number s" } )" driver-line
        s" " driver-line s" \ Check each aggregate byte against the C oracle." driver-line
        s" function: sum" driver-file write-file throw i extension-driver-number
        s"  ( {" driver-file write-file throw i extension-driver-number s" } -- n )" driver-line
    loop
    s" " driver-line
    s\" \\ Reserve test storage." driver-line
    s" create box 64 allot" driver-line
    s" " driver-line
    s" \ Persist floating constants by compiling literal bits." driver-line
    s" 42.5 fconstant baked-answer" driver-line s" " driver-line
    driver-file close-file throw ;

\ Write the recipe interpreted by the basic native executable, never by the host.
: extension-recipe ( include-bindings? -- )
    s" /extend.f" driver-name private-path
    s" /extension-build-stdin" loader-input-name private-path
    driver-name zcount w/o create-file throw to driver-file
    s" " driver-line s" \ Check staging retains the live input dictionary." driver-line
    s" : transient-probe 42 ;" driver-line s" " driver-line
    s\" s\" fmath.f\" extend" driver-line
    s\" s\" ffi.f\" extend" driver-line
    s\" s\" devel.f\" extend" driver-line
    s" transient-probe 42 = require" driver-line
    if
        s" s" driver-file write-file throw 34 pad c! pad 1 driver-file write-file throw
        bl pad c! pad 1 driver-file write-file throw
        extension-bindings zcount driver-file write-file throw
        34 pad c! pad 1 driver-file write-file throw s"  extend" driver-line
    then driver-file close-file throw ;

\ Compare floating arithmetic, memory, conversion, literals, and environment state.
: extension-floating-tests
    s" 1.5 20.5 f2dup f+ f+ f+ f." s" duplicate a floating pair" 44e extension-float-check
    s" 1.0 2.0 fover f+ f+ f." s" copy the second floating value" 4e extension-float-check
    s" 2.0 4.0 fswap f/ f." s" floating exchange" 2e extension-float-check
    s" 1.0 42.0 fnip f." s" floating nip" 42e extension-float-check
    s" 21.0 f2* f." s" floating doubling" 42e extension-float-check
    s" 1.0 2.0 f2drop fdepth ." s" 0 " s" discard a floating pair" extension-text-check
    s" 1.0 2.0 fdrop f." s" floating drop" 1e extension-float-check
    s" #0.0e #1.0e f+ #-1.0e f+ f." s" floating literal constants" 0e extension-float-check
    s" pi f." s" pi constant" 3.141592653589793e extension-float-check
    s" ln2 f." s" natural logarithm constant" 0.6931471805599453e extension-float-check
    s" log2(e) f." s" log2(e) constant" 1.4426950408889634e extension-float-check
    s" log2(10) f." s" log2(10) constant" 3.3219280948873623e extension-float-check
    s" log10(2) f." s" log10(2) constant" 0.3010299956639812e extension-float-check
    s" fvariable x 42.5 x df! x df@ f." s" explicit double memory words" 42.5e extension-float-check
    s" fvariable x x f@ f." s" floating variables start at zero" 0e extension-float-check
    s" 1 allot fvariable x x 7 and . 3 floats . x float+ x - ." s" 0 24 8 " s" floating storage alignment and element sizes" extension-text-check
    s" : literal [ 42.5 ] fliteral ; [ literal f." s" compile a floating stack literal" 42.5e extension-float-check
    s" 42e 1d0 f- f." s" Forth exponent spelling and implicit zero exponent" 41e extension-float-check
    s\" s\" \" >float . f. s\"   \" >float . f." s" -1 0 -1 0 " s" empty floating conversion yields zero" extension-text-check
    s" 2.0 2.0 f= . 2.0 3.0 f<> . 2.0 2.0 f>= . 2.0 2.0 f<= . 2.0 f0> ." s" -1 -1 -1 -1 -1 " s" floating equality and inclusive comparisons" extension-text-check
    s" #0.0e ?zero . ?zerop . fnegate ?zerom . ?neg . fdrop" s" -1 -1 -1 -1 " s" classify signed floating zero" extension-text-check
    s" #1.0e #0.0e f/ ?infp . fnegate ?infm . fdrop" s" -1 -1 " s" classify signed floating infinities" extension-text-check
    s" 20.5 21.5 f+ f." s" floating addition" 20.5e 21.5e f+ extension-float-check
    s" 50.5 8.5 f- f." s" floating subtraction" 50.5e 8.5e f- extension-float-check
    s" 6.0 7.0 f* f." s" floating multiplication" 6e 7e f* extension-float-check
    s" 126.0 3.0 f/ f." s" floating division" 126e 3e f/ extension-float-check
    s" 0.25 1/f f." s" floating reciprocal" 1e 0.25e f/ extension-float-check
    s" 1764.0 fsqrt f." s" floating square root" 1764e fsqrt extension-float-check
    s" -42.5 fabs f." s" floating absolute value" -42.5e fabs extension-float-check
    s" 42.5 fnegate f." s" floating negation" -42.5e extension-float-check
    s" 42.9 f>s . -42.9 f>s ." s" 42 -42 " s" float-to-cell truncates toward zero" extension-text-check
    s" -42 s>f f." s" signed cell-to-float" -42e extension-float-check
    s" 1e2 58.0 f- f." s" exponent literals" 42e extension-float-check
    s" 42.5 fconstant answer answer f." s" native floating constant" 42.5e extension-float-check
    s" fvariable x 42.5 x f! x f@ f." s" native floating variable" 42.5e extension-float-check
    s" fvariable x 42.5 x sf! x sf@ f." s" single-precision memory" 42.5e extension-float-check
    s" 2.75 floor f." s" floor" 2.75e floor extension-float-check
    s" -2.75 ftrunc f." s" truncate" -2e extension-float-check
    s" 2.25 froundup f." s" round upward" 3e extension-float-check
    s" 2.75 fround f." s" round nearest" 3e extension-float-check
    s" 99.0 42.5 fdup f. f. f." s" 42.5 42.5 99 " s" floating output preserves lower values" extension-text-check
    s" fclear 1.0 2.0 3.0 fdepth . frot f>s . f>s . f>s . fdepth ." s" 3 1 3 2 0 " s" floating rotation and depth" extension-text-check
    s" 1.0 2.0 f< . 2.0 1.0 f> . -1.0 f0< . 0.0 f0= ." s" -1 -1 -1 -1 " s" ordered floating comparisons" extension-text-check
    s\" 99.0 s\" malformed\" >float . fdepth . f>s ." s" 0 1 99 " s" failed conversion preserves the floating stack" extension-text-check
    s" 0.0 0.0 f/ ?nan . fdrop 1.0 0.0 f/ ?inf . fdrop" s" -1 -1 " s" NaN and infinity classification" extension-text-check ;

\ Check all aggregate widths around both register and memory-class boundaries.
: extension-aggregate-tests
    18 1 do
        0 to extension-case-length
        s" 0 8192 3 34 -1 0 sys_mmap, constant pages pages 4096 + 4096 0 sys_mprotect, drop pages " extension-case+
        4095 i - extension-number+ s"  + 123 swap c! pages " extension-case+
        4096 i - extension-number+ s"  + bytes" extension-case+ i extension-number+
        s"  drop pages " extension-case+ 4096 i - extension-number+
        s"  + sum" extension-case+ i extension-number+ s"  . pages " extension-case+
        4095 i - extension-number+ s"  + c@ . pages 8192 sys_munmap, drop" extension-case+
        extension-case extension-case-length 0 cli-run
        0 to extension-case-length
        i i 1+ * i 2 * 1+ * 6 / extension-number+ s"  123 " extension-case+
        extension-case extension-case-length cli-output-name contents=
        0 to extension-case-length s" guarded aggregate width " extension-case+ i extension-number+
        extension-case extension-case-length cli-pass
    loop ;

\ Exercise real C ABI calls through the image's generated lazy-binding wrappers.
: extension-binding-tests
    extension-aggregate-tests
    s" 20 22 add . 1 2 3 4 5 6 7 8 eight ." s" 42 204 " s" integer registers and stack overflow arguments" extension-text-check
    s" 20.5 21.5 fpadd f." s" single-precision C arguments and result" 20.5e 21.5e f+ extension-float-check
    s" 20.5 21.5 dpadd f." s" double-precision C arguments and result" 20.5e 21.5e f+ extension-float-check
    s" 10 20.5 5 6.5 mixed f." s" mixed integer and floating registers" 42e extension-float-check
    s" 99.0 41.0 wipe f. f." s" 42 99 " s" C clobbers x87 without losing lower Firth values" extension-text-check
    s\" 0 0 add drop 99.0 0 0 0 0 0 0 0 s\" wipe_raw\" find-symbol c6 . f." s" 42 99 " s" raw C calls preserve x87 values" extension-text-check
    s" negative . high . wide . ." s" -7 4275878552 42 7 " s" narrow and 128-bit C returns" extension-text-check
    s" box 20 22 pair drop box pair_sum ." s" 42 " s" integer aggregate arguments and returns" extension-text-check
    s" box 20.5 21.5 vector drop box vector_sum f." s" packed float aggregate" 42e extension-float-check
    s" box 10.0 20.0 12.0 vector3 drop box vector3_sum f." s" two-eightbyte float aggregate" 42e extension-float-check
    s" box 20.5 21.5 doubles drop box doubles_sum f." s" two-eightbyte double aggregate" 42e extension-float-check
    s" box 20.5 21.5 doubles drop box box box box box doubles_stack f." s" SSE aggregate register exhaustion" 210e extension-float-check
    s" 2 20.5 21.5 variadic f." s" explicitly promoted variadic doubles" 42e extension-float-check
    s" box 10 20 12 big drop box big_sum ." s" 42 " s" memory-class aggregate arguments and hidden return" extension-text-check
    s" box 7 + 123 swap c! box odd drop box odd_sum . box 7 + c@ ." s" 28 123 " s" odd-sized aggregates preserve adjacent bytes" extension-text-check
    s" 0 8192 3 34 -1 0 sys_mmap, constant pages pages 4096 + 4096 0 sys_mprotect, drop pages 4089 + odd drop pages 4089 + odd_sum . pages 8192 sys_munmap, drop" s" 28 " s" odd aggregate access stays inside a guarded page" extension-text-check
    s" box 20 22 pair drop 1 2 3 4 5 box 6 pair_stack ." s" 63 " s" aggregate register exhaustion spills the whole value" extension-text-check
    s" 11 22 box 42 put . . box @ ." s" 22 11 42 " s" pointer arguments and void return preserve lower cells" extension-text-check
    s" 11 22 99.0 noargs . . f." s" 22 11 99 " s" zero-argument void call preserves both stacks" extension-text-check
    s" box identity box = . -1 identity ." s" -1 -1 " s" pointer return preserves every cell bit" extension-text-check
    s" aligned . : nested aligned ; [ nested . : deeper 1 2 + drop nested ; [ deeper ." s" 8 8 8 " s" ABI stack alignment through nested generated wrappers" extension-text-check
    s" box 8.0 9.0 doubles drop 1.0 2.0 3.0 4.0 5.0 6.0 7.0 box 10.0 rollback f." s" SSE spill leaves the final XMM register available" 385e extension-float-check
    s" : repeated 0 100 0 do i add loop ; [ repeated ." s" 4950 " s" repeated lazy binding calls retain valid cached targets" extension-text-check
    0 to extension-case-length
    33 1 do i extension-number+ s"  " extension-case+ loop
    s" maximum ." extension-case+
    extension-case extension-case-length s" 11440 " s" maximum 32 arguments preserve register and stack order" extension-text-check
    s" baked-answer f." s" baked floating constant" 42.5e extension-float-check ;

include tests/developer.f

include tests/snapshot.f

include tests/renderers.f

include tests/libraries.f

\ Build and verify the extended image entirely through an existing native compiler.
: extended-tests
    s" /extension-base" extension-base private-path
    s" /extended" extension-image private-path s" /extended-next" extension-next private-path
    s" /bound" extension-bound private-path
    s" /stdin" cli-input-name private-path s" /stdout" cli-output-name private-path
    s" /stderr" cli-error-name private-path
    compiler-input write-image target-name extension-base image-command
    0<> abort" cannot create native extension base"
    extension-base zcount image-b zplace empty-stdin
    s" f+" 0 cli-run s\" unknown word: f+\n" cli-error-name contents=
    s" bootstrap image excludes floating extensions" cli-pass
    extension-library extension-binding-source
    0 extension-recipe extension-base extension-image loader-rebuild
    0<> abort" native compiler failed to build floating/FFI image"
    extension-image zcount 10 -1 elf-layout
    s" native compiler builds the extended image from source" cli-pass
    extension-image zcount image-b zplace
    s" transient-probe" 0 cli-run s\" unknown word: transient-probe\n" cli-error-name contents=
    s" transient input definitions are not baked into the image" cli-pass
    extension-floating-tests
    s\" 1.0 2.0\nnonsense 123 .\nfdepth . 42.0 f.\n" cli-input-name fixture s" " 0 cli-run
    s" 0 42 " cli-output-name contents=
    s\" unknown word: nonsense\n" cli-error-name contents=
    s" unknown words reset the floating stack before resuming input" cli-pass empty-stdin
    extension-image extension-next image-command 0<> abort" extended rebuild failed"
    extension-image extension-next identical-images
    s" extended compiler rebuild is byte-identical" cli-pass
    -1 extension-recipe extension-base extension-bound loader-rebuild
    0<> abort" native compiler failed to bake lazy bindings"
    extension-bound zcount image-b zplace extension-binding-tests developer-tests snapshot-tests
    extension-bound extension-next image-command 0<> abort" bound rebuild failed"
    extension-bound extension-next identical-images
    extension-next zcount image-b zplace extension-binding-tests developer-tests snapshot-tests
    s" bindings survive a fresh process and byte-identical rebuild" cli-pass
    s" /extended-moved" image-moved private-path
    moved-image image-moved zcount 10 -1 elf-layout
    image-moved zcount image-b zplace extension-binding-tests developer-tests snapshot-tests
    image-moved extension-next image-command 0<> abort" moved extended rebuild failed"
    extension-bound extension-next identical-images
    s" extended bindings survive moved ELF mappings" cli-pass
    s" function: broken ( -- {0} )" 70 s" reject empty aggregate declarations" extension-error-check
    s" function: broken ( %f %f %f %f %f %f %f %f %f -- )" 70 s" reject more than eight scalar floating arguments" extension-error-check
    s" function: broken ( -- {bad} )" 70 s" reject malformed aggregate sizes" extension-error-check
    s" function: broken ( -- {4097} )" 70 s" reject oversized aggregates" extension-error-check
    s\" s\" /firth-no-such-source.f\" extend" 1 s" diagnose a missing extension source" extension-error-check
    s" function: broken ( -- {%3} )" 70 s" reject invalid float aggregate size" extension-error-check
    s" function: broken ( -- {%%12} )" 70 s" reject invalid double aggregate size" extension-error-check
    s" function: broken ( -- {-1} )" 70 s" reject negative aggregate sizes" extension-error-check
    s" function: broken ( -- {7 )" 70 s" reject an unclosed aggregate token" extension-error-check
    s" function: broken n -- n )" 70 s" require an opening signature delimiter" extension-error-check
    0 to extension-case-length s" function: broken (" extension-case+
    33 0 do s"  n" extension-case+ loop s"  -- n )" extension-case+
    extension-case extension-case-length 70 s" reject argument 33 before writing its record" extension-error-check
    s" function: broken ( -- n n )" 70 s" reject multiple incompatible C returns" extension-error-check
    s" function: broken ( n" 70 s" reject incomplete C signatures" extension-error-check
    s" library missing missing.dll /firth-no-such-library.so function: missing ( -- n ) missing"
    1 s" diagnose a missing library on first wrapper call" extension-error-check
    s" library libc libc.dll libc.so.6 function: firth_no_such_function ( -- n ) firth_no_such_function"
    1 s" diagnose a missing symbol on first wrapper call" extension-error-check
    renderer-tests
    library-tests
    extension-base unlink drop extension-image unlink drop extension-bound unlink drop
    extension-next unlink drop image-moved unlink drop extension-bindings unlink drop
    cli-input-name unlink drop cli-output-name unlink drop cli-error-name unlink drop
    0 to build-source-size ;

