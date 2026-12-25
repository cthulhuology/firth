\ Forth-haiku to GLSL. Haiku names live in a private table so they do not
\ replace Forth words. Colon bodies are bytecode. Latest user word wins,
\ and a body binds the previous word because the new name is unpublished
\ until semicolon. An unknown token is the literal 0.0.

\ ---- bytecode and the private dictionary ----

\ Opcode, then payload. 0 return, 1 primitive xt, 2 literal, 3 user ip.

8192 constant hcode-max

create hcode hcode-max cells allot

variable hhere

32 constant hname-max

512 constant hwords-max

create hnames hwords-max hname-max * allot

create hlens hwords-max cells allot

create hkinds hwords-max cells allot

create hdata hwords-max cells allot

variable hcount

variable hprims

variable hcompiling

variable hf-a
variable hf-n
variable hf-k
variable hf-d
variable hxt
variable hop
variable hstop
variable hsteps
variable hip
variable hrsp

128 constant hret-max

create hret hret-max cells allot

\ Append one bytecode cell.

: h, ( n -- )
    haiku-bad if drop1 exit then
    hhere @ hcode-max >= if
        drop1
        s" haiku program too long" haiku-error
        exit
    then
    hhere @ cells hcode + cell!
    1 hhere +cell ;

\ Publish one haiku name. kind 0 stores an xt and kind 1 stores an ip.

: hadd ( kind data a n -- )
    haiku-bad if drop2 drop2 exit then
    dup hname-max >= if drop2 drop2 s" haiku name too long" haiku-error exit then
    hcount @ hwords-max >= if drop2 drop2 s" too many haiku words" haiku-error exit then
    dup hcount @ cells hlens + cell!
    hcount @ hname-max * hnames +
    swap move
    hcount @ cells hdata + cell!
    hcount @ cells hkinds + cell!
    1 hcount +cell ;

\ Search from the newest name. Failure leaves ( 0 0 0 ).

: hfind ( a n -- kind data flag )
    swap hf-a cell!
    dup hf-n cell!
    drop1
    hcount @
    begin
        1-
        dup 0< if drop1 0 0 0 exit then
        dup cells hlens + @ hf-n @ = if
            dup hname-max * hnames +
            hf-a @ hf-n @ rot hf-n @
            compare 0= if
                dup cells hkinds + @
                swap cells hdata + @
                -1 exit
            then
        then
    again ;

\ ---- source cleanup ----

65536 constant cleanmax

create clean cleanmax allot

variable clen
variable pstate
variable st-a
variable st-n
variable st-i
variable hpos
variable tok0
variable tok-done

\ Append one cleaned character.

: c>clean ( c -- )
    clen @ cleanmax >= if drop1 s" haiku too long" haiku-error exit then
    clean clen @ + cstore
    1 clen +cell ;

\ Fold comments and newlines to spaces so a colon may span lines.

: take-ch ( c -- )
    haiku-bad if drop1 exit then
    pstate @ 0= if
        dup [char] \ = if drop1 1 pstate cell! exit then
        dup [char] ( = if drop1 2 pstate cell! exit then
        dup 10 = over 13 = or if drop1 bl c>clean exit then
        c>clean exit
    then
    pstate @ 1 = if
        10 = if 0 pstate cell! bl c>clean then
        exit
    then
    [char] ) = if 0 pstate cell! bl c>clean then ;

: strip ( a n -- a2 n2 )
    0 clen cell!
    0 pstate cell!
    dup st-n cell!
    drop1
    st-a cell!
    0 st-i cell!
    begin
        haiku-bad if 0 0 exit then
        st-i @ st-n @ >= if clean clen @ exit then
        st-a @ st-i @ + c@ take-ch
        1 st-i +cell
    again ;

\ ---- literals ----

create litbuf 64 allot

variable litn
variable hd-a
variable hd-n

\ True when the token already contains a decimal point or an exponent.

: has-dot? ( a n -- flag )
    hd-n cell!
    hd-a cell!
    hd-n @ 0 ?do
        hd-a @ i + c@
        dup [char] . =
        over [char] e = or
        swap [char] E = or
        if unloop -1 exit then
    loop
    0 ;

\ Copy a numeric token and force a GLSL float. -2 becomes -2.0.

: norm-lit ( a n -- a' n' )
    2dup has-dot? if
        litbuf swap dup litn cell! move
        litbuf litn @
        exit
    then
    litbuf swap dup litn cell! move
    litbuf litn @ +
    dup [char] . swap cstore
    1+ dup [char] 0 swap cstore
    drop1
    litbuf litn @ 2 + ;

\ True when the whole token is a number. The float is discarded.

: numeric? ( a n -- flag )
    >float dup if fdrop then ;

\ Compile a literal push. The text is interned now so the pool reset cannot move it.

: compile-lit ( a n -- )
    intern
    haiku-bad if drop2 exit then
    2 h,
    swap h,
    h, ;

\ Compile a call. Kind 0 is a primitive and kind 1 is a user word.

: compile-call ( kind data -- )
    swap 0= if
        1 h,
        h,
    else
        3 h,
        h,
    then ;

\ ---- prologue and colour ----

: prefix ( -- )
    s" #version 330" g, nl
    s" in vec2 fragTexCoord;" g, nl
    s" out vec4 finalColor;" g, nl
    s" uniform float time_val, time_delta_val, button_val, mouse_x, mouse_y;" g, nl
    s" uniform vec2 resolution;" g, nl
    s" uniform float memory_val[16];" g, nl
    s" float memory[16];" g, nl
    s" float gsin(float v){return sin(mod(v,6.283185307));}" g, nl
    s" float gcos(float v){return cos(mod(v,6.283185307));}" g, nl
    s" float gtan(float v){return tan(mod(v,6.283185307));}" g, nl
    s" float hasbit(float v,float b){b=floor(b);return mod(v,pow(2.0,b+1.0))>=pow(2.0,b)?1.0:0.0;}" g, nl
    s" float load(float a){int ai=int(mod(floor(a),16.0));for(int i=0;i<16;++i){if(i==ai)return memory[i];}return 0.0;}" g, nl
    s" void store(float v,float a){int ai=int(mod(floor(a),16.0));for(int i=0;i<16;++i){if(i==ai)memory[i]=v;}}" g, nl
    s" void main(){" g, nl
    s" float seed=0.0;" g, nl
    s" for(int i=0;i<16;++i){memory[i]=memory_val[i];}" g, nl ;

\ First four model values become finalColor. Missing alpha is 1.

: emit-rgba ( -- )
    s" finalColor = clamp(vec4(" g,
    4 0 ?do
        i 0<> if s" , " g, then
        i vdepth < if
            vstk i 2* cells + pair@ g,
        else
            i 3 = if s" 1.0" g, else s" 0.0" g, then
        then
    loop
    s" ),0.0,1.0);" g, nl
    s" finalColor.rgb *= finalColor.a;" g, nl
    s" }" g, nl ;

\ ---- if / else / then ----

16 constant cmax

64 constant snapcells

create c-haselse cmax cells allot

create c-ifoff cmax cells allot

create c-elseoff cmax cells allot

create c-vd cmax cells allot

create c-vd2 cmax cells allot

create c-vsnap cmax snapcells * cells allot

create c-vsnap2 cmax snapcells * cells allot

variable cdepth
variable fi
variable finaloff
variable ob

create declbuf 2048 allot
variable decllen
create fxAbuf 2048 allot
variable fxAlen
create fxBbuf 2048 allot
variable fxBlen

variable ins-a
variable ins-n
variable ins-off

variable cp-s
variable cp-n
variable cp-d

: c-haselse-at ( i -- a ) cells c-haselse + ;

: c-ifoff-at ( i -- a ) cells c-ifoff + ;

: c-elseoff-at ( i -- a ) cells c-elseoff + ;

: c-vd-at ( i -- a ) cells c-vd + ;

: c-vd2-at ( i -- a ) cells c-vd2 + ;

: snapbase ( i -- a ) snapcells * cells c-vsnap + ;

: snap2base ( i -- a ) snapcells * cells c-vsnap2 + ;

: ?snap ( n -- n )
    dup snapcells > if
        drop snapcells
        s" branch stack too deep" haiku-error
    then ;

: cpcells ( src n dst -- )
    cp-d cell!
    cp-n cell!
    cp-s cell!
    cp-n @ 0 ?do
        cp-s @ i cells + @
        cp-d @ i cells +
        cell!
    loop ;

: decl+ ( a n -- )
    haiku-bad if drop2 exit then
    dup decllen @ + 2048 > if drop2 s" branch too complex" haiku-error exit then
    declbuf decllen @ + swap dup decllen +cell move ;

: fxA+ ( a n -- )
    haiku-bad if drop2 exit then
    dup fxAlen @ + 2048 > if drop2 s" branch too complex" haiku-error exit then
    fxAbuf fxAlen @ + swap dup fxAlen +cell move ;

: fxB+ ( a n -- )
    haiku-bad if drop2 exit then
    dup fxBlen @ + 2048 > if drop2 s" branch too complex" haiku-error exit then
    fxBbuf fxBlen @ + swap dup fxBlen +cell move ;

\ True when two model values are the same text.

: pair= ( a1 n1 a2 n2 -- flag )
    compare 0= ;

\ Insert text at a shader offset. The tail moves up so earlier bytes stay put.

: insert-at ( a n off -- )
    haiku-bad if drop3 exit then
    over 0= if drop3 exit then
    dup shlen @ > if drop3 s" bad insert" haiku-error exit then
    over shlen @ + shmax >= if drop3 s" shader overflow" haiku-error exit then
    dup ins-off cell!
    drop1
    dup ins-n cell!
    drop1
    ins-a cell!
    shader ins-off @ +
    dup ins-n @ +
    shlen @ ins-off @ -
    move>
    ins-a @ shader ins-off @ + ins-n @ move
    ins-n @ shlen +cell ;

\ Where the two branches disagree, declare a temp before the if.

: reconcile ( otherbase ovsp -- )
    vsp @ <> if
        drop2
        s" branch stack depth mismatch" haiku-error
        exit
    then
    ob cell!
    vsp @ 0 ?do
        vstk i cells + pair@
        ob @ i cells + pair@
        pair= 0= if
            newtmp vt pair!
            s" float " decl+
            vt pair@ decl+
            s" ;" decl+
            vt pair@ fxA+
            s" =" fxA+
            vstk i cells + pair@ fxA+
            s" ;" fxA+
            vt pair@ fxB+
            s" =" fxB+
            ob @ i cells + pair@ fxB+
            s" ;" fxB+
            vt pair@ vstk i cells + pair!
        then
    2 +loop ;

: do-if ( -- )
    haiku-bad if exit then
    cdepth @ cmax >= if s" if nesting too deep" haiku-error exit then
    vpop sa pair!
    shlen @ cdepth @ c-ifoff-at cell!
    s" if ((" g,
    sa pair@ g,
    s" )!=0.0) {" g, nl
    0 cdepth @ c-haselse-at cell!
    vstk vsp @ ?snap cdepth @ snapbase cpcells
    vsp @ cdepth @ c-vd-at cell!
    1 cdepth +cell ;

: do-else ( -- )
    haiku-bad if exit then
    cdepth @ 0= if s" else without if" haiku-error exit then
    cdepth @ 1- fi cell!
    shlen @ fi @ c-elseoff-at cell!
    s" } else {" g, nl
    1 fi @ c-haselse-at cell!
    vstk vsp @ ?snap fi @ snap2base cpcells
    vsp @ fi @ c-vd2-at cell!
    fi @ c-vd-at @ vsp cell!
    fi @ snapbase vsp @ vstk cpcells ;

: do-then ( -- )
    haiku-bad if exit then
    cdepth @ 0= if s" then without if" haiku-error exit then
    cdepth @ 1- fi cell!
    0 decllen cell!
    0 fxAlen cell!
    0 fxBlen cell!
    fi @ c-haselse-at @ if
        fi @ snap2base fi @ c-vd2-at @ reconcile
        shlen@ finaloff cell!
        s" }" g, nl
        fxAbuf fxAlen @ finaloff @ insert-at
        fxBbuf fxBlen @ fi @ c-elseoff-at @ insert-at
        declbuf decllen @ fi @ c-ifoff-at @ insert-at
    else
        fi @ snapbase fi @ c-vd-at @ reconcile
        fxAbuf fxAlen @ g,
        s" } else {" g, nl
        fxBbuf fxBlen @ g,
        s" }" g, nl
        declbuf decllen @ fi @ c-ifoff-at @ insert-at
    then
    cdepth @ 1- cdepth cell! ;

\ ---- bytecode runner ----
\ One loop owns the ip. A user call pushes a return ip; it does not reenter.

: hrun ( ip -- )
    hip cell!
    0 hrsp cell!
    0 hsteps cell!
    0 hstop cell!
    begin
        hstop @ haiku-bad or if exit then
        hsteps @ 1000000 > if s" haiku ran too long" haiku-error exit then
        1 hsteps +cell
        hip @ cells hcode + @ hop cell!
        hop @ 0= if
            hrsp @ 0= if 1 hstop cell! else
                -1 hrsp +cell
                hrsp @ cells hret + @ hip cell!
            then
        else hop @ 1 = if
            hip @ 1+ cells hcode + @ hxt cell!
            hip @ 2 + hip cell!
            hxt @ call-xt
        else hop @ 2 = if
            hip @ 1+ cells hcode + @
            hip @ 2 + cells hcode + @
            vpush-raw
            hip @ 3 + hip cell!
        else hop @ 3 = if
            hrsp @ hret-max >= if s" haiku recursion" haiku-error exit then
            hip @ 2 + hrsp @ cells hret + cell!
            1 hrsp +cell
            hip @ 1+ cells hcode + @ hip cell!
        else
            s" bad haiku opcode" haiku-error
        then then then then
    again ;

\ Run a found word now. Kind 0 calls the primitive and returns here.

: exec-found ( kind data -- )
    swap 0= if call-xt else hrun then ;

\ ---- tokens ----

: ws? ( c -- flag )
    dup bl =
    over 9 = or
    over 10 = or
    swap 13 = or ;

: skip-ws ( -- )
    begin
        hpos @ clen @ >= if exit then
        clean hpos @ + c@ ws? 0= if exit then
        1 hpos +cell
    again ;

\ Next cleaned token. Failure is ( 0 0 0 ).

: next-tok ( -- a n flag )
    skip-ws
    hpos @ clen @ >= if 0 0 0 exit then
    hpos @ tok0 cell!
    0 tok-done cell!
    begin
        hpos @ clen @ >= if 1 tok-done cell! else
            clean hpos @ + c@ ws? if
                1 tok-done cell!
            else
                1 hpos +cell
            then
        then
        tok-done @
    until
    clean tok0 @ +
    hpos @ tok0 @ -
    -1 ;

create defname hname-max allot

variable deflen
variable def-ip
variable pa
variable pn

: remember-name ( a n -- )
    dup deflen cell!
    defname swap move ;

: haiku-colon ( -- )
    hcompiling @ if s" nested colon" haiku-error exit then
    next-tok 0= if drop2 s" colon needs a name" haiku-error exit then
    dup hname-max >= if drop2 s" haiku name too long" haiku-error exit then
    remember-name
    hhere @ def-ip cell!
    1 hcompiling cell! ;

: haiku-semi ( -- )
    hcompiling @ 0= if s" ; without :" haiku-error exit then
    0 h,
    1 def-ip @ defname deflen @ hadd
    0 hcompiling cell! ;

: one-token ( a n -- )
    2dup s" :" compare 0= if drop2 haiku-colon exit then
    2dup s" ;" compare 0= if drop2 haiku-semi exit then
    2dup hfind if
        hf-d cell!
        hf-k cell!
        drop2
        hcompiling @ if
            hf-k @ hf-d @ compile-call
        else
            hf-k @ hf-d @ exec-found
        then
        exit
    then
    drop2
    2dup numeric? if
        norm-lit
        hcompiling @ if compile-lit else vpush then
        exit
    then
    drop2
    s" 0.0"
    hcompiling @ if compile-lit else vpush then ;

: interpret-clean ( -- )
    0 hpos cell!
    begin
        next-tok 0= if drop2 exit then
        one-token
        haiku-bad if exit then
    again ;

\ ---- haiku primitives ----
\ These are ordinary Forth words. The table publishes them under haiku names.

: haiku-dup ( -- )
    vpop sa pair!
    sa pair@ vpush
    sa pair@ vpush ;

: haiku-over ( -- )
    vpop sb pair!
    vpop sa pair!
    sa pair@ vpush
    sb pair@ vpush
    sa pair@ vpush ;

: haiku-swap ( -- )
    vpop sb pair!
    vpop sa pair!
    sb pair@ vpush
    sa pair@ vpush ;

: haiku-drop ( -- )
    vpop drop2 ;

: haiku-rot ( -- )
    vpop sc pair!
    vpop sb pair!
    vpop sa pair!
    sb pair@ vpush
    sc pair@ vpush
    sa pair@ vpush ;

: haiku-nrot ( -- )
    vpop sc pair!
    vpop sb pair!
    vpop sa pair!
    sc pair@ vpush
    sa pair@ vpush
    sb pair@ vpush ;

: haiku-2dup ( -- )
    haiku-over haiku-over ;

: haiku-x ( -- ) s" (gl_FragCoord.x/resolution.x)" vpush ;

: haiku-y ( -- ) s" (gl_FragCoord.y/resolution.y)" vpush ;

: haiku-mx ( -- ) s" mouse_x" vpush ;

: haiku-my ( -- ) s" mouse_y" vpush ;

: haiku-t ( -- ) s" time_val" vpush ;

: haiku-dt ( -- ) s" time_delta_val" vpush ;

: haiku-buttons ( -- ) s" button_val" vpush ;

: haiku-pi ( -- ) s" 3.141592653589793" vpush ;

: haiku-random ( -- )
    newtmp vt pair!
    head
    s" (seed=fract(gsin(104053.0*seed+mod(time_val,100003.0)+101869.0*(gl_FragCoord.x/resolution.x)+102533.0*(gl_FragCoord.y/resolution.y))*103723.0))" g,
    tail ;

: haiku-button ( -- )
    vpop sa pair!
    newtmp vt pair!
    head
    s" hasbit(button_val, " g,
    sa pair@ g,
    s" )" g,
    tail ;

: unsupported ( a n -- )
    cr
    s" haiku: '" type
    type
    s" ' is not supported yet (stubbed)" type
    cr ;

: haiku-audio ( -- )
    s" audio" unsupported
    vpop drop2 ;

: haiku-sample ( -- )
    s" sample" unsupported
    vpop drop2
    vpop drop2
    s" 0.0" vpush
    s" 0.9" vpush
    s" 0.7" vpush ;

: haiku-bwsample ( -- )
    s" bwsample" unsupported
    vpop drop2
    vpop drop2
    s" 0.608" vpush ;

: haiku-add ( -- ) s" +" 2op ;

: haiku-mul ( -- ) s" *" 2op ;

: haiku-sub ( -- ) s" -" 2op ;

: haiku-div ( -- ) s" /" 2op ;

: haiku-eq ( -- ) s" ==" 2cmp ;

: haiku-ne ( -- ) s" !=" 2cmp ;

: haiku-lt ( -- ) s" <" 2cmp ;

: haiku-gt ( -- ) s" >" 2cmp ;

: haiku-le ( -- ) s" <=" 2cmp ;

: haiku-ge ( -- ) s" >=" 2cmp ;

: haiku-and ( -- ) s" &&" 2logic ;

: haiku-or ( -- ) s" ||" 2logic ;

: haiku-not ( -- )
    vpop sa pair!
    newtmp vt pair!
    head
    s" ((" g,
    sa pair@ g,
    s" ==0.0)?1.0:0.0)" g,
    tail ;

: haiku-if ( -- ) do-if ;

: haiku-else ( -- ) do-else ;

: haiku-then ( -- ) do-then ;

: haiku-min ( -- ) s" min" 2fn ;

: haiku-max ( -- ) s" max" 2fn ;

: haiku-neg ( -- )
    vpop sa pair!
    newtmp vt pair!
    head
    s" (-(" g,
    sa pair@ g,
    s" ))" g,
    tail ;

: haiku-sin ( -- ) s" gsin" 1fn ;

: haiku-cos ( -- ) s" gcos" 1fn ;

: haiku-tan ( -- ) s" gtan" 1fn ;

: haiku-exp ( -- ) s" exp" 1fn ;

: haiku-floor ( -- ) s" floor" 1fn ;

: haiku-ceil ( -- ) s" ceil" 1fn ;

: haiku-abs ( -- ) s" abs" 1fn ;

: haiku-log ( -- ) s" log" 1fnabs ;

: haiku-sqrt ( -- ) s" sqrt" 1fnabs ;

: haiku-mod ( -- ) s" mod" 2fn ;

: haiku-atan2 ( -- ) s" atan" 2fn ;

: haiku-pow ( -- )
    vpop sb pair!
    vpop sa pair!
    newtmp vt pair!
    head
    s" pow(abs(" g,
    sa pair@ g,
    s" ), " g,
    sb pair@ g,
    s" )" g,
    tail ;

: haiku-fetch ( -- ) s" load" 1fn ;

: haiku-store ( -- )
    vpop sb pair!
    vpop sa pair!
    s" store(" g,
    sa pair@ g,
    s" , " g,
    sb pair@ g,
    s" );" g, nl ;

: haiku-tor ( -- ) vpop mpush ;

: haiku-rfrom ( -- ) mpop vpush ;

: haiku-rat ( -- )
    mpop sa pair!
    sa pair@ mpush
    sa pair@ vpush ;

: haiku-push ( -- ) vpop mpush ;

: haiku-pop ( -- ) mpop vpush ;

create zw1 16 allot
create zw2 16 allot
create zw3 16 allot
create zw4 16 allot

: haiku-zadd ( -- )
    vpop zw1 pair!
    vpop zw2 pair!
    vpop zw3 pair!
    vpop zw4 pair!
    newtmp vt pair!
    head s" (" g, zw2 pair@ g, s"  + " g, zw4 pair@ g, s" )" g, tail
    newtmp vt pair!
    head s" (" g, zw1 pair@ g, s"  + " g, zw3 pair@ g, s" )" g, tail ;

: haiku-zmul ( -- )
    vpop zw1 pair!
    vpop zw2 pair!
    vpop zw3 pair!
    vpop zw4 pair!
    newtmp vt pair!
    head s" (" g, zw4 pair@ g, s"  * " g, zw2 pair@ g, s"  - " g, zw3 pair@ g, s"  * " g, zw1 pair@ g, s" )" g, tail
    newtmp vt pair!
    head s" (" g, zw4 pair@ g, s"  * " g, zw1 pair@ g, s"  + " g, zw3 pair@ g, s"  * " g, zw2 pair@ g, s" )" g, tail ;

\ Register one primitive under a haiku name.

: prim ( xt a n -- )
    pn cell!
    pa cell!
    0 swap
    pa @ pn @
    hadd ;

\ Fill the primitive table once, in the running image. ['] stays valid there.

: install-prims ( -- )
    0 hcount cell!
    ['] haiku-dup s" dup" prim
    ['] haiku-over s" over" prim
    ['] haiku-swap s" swap" prim
    ['] haiku-drop s" drop" prim
    ['] haiku-rot s" rot" prim
    ['] haiku-nrot s" -rot" prim
    ['] haiku-2dup s" 2dup" prim
    ['] haiku-x s" x" prim
    ['] haiku-y s" y" prim
    ['] haiku-mx s" mx" prim
    ['] haiku-my s" my" prim
    ['] haiku-t s" t" prim
    ['] haiku-dt s" dt" prim
    ['] haiku-buttons s" buttons" prim
    ['] haiku-pi s" pi" prim
    ['] haiku-random s" random" prim
    ['] haiku-button s" button" prim
    ['] haiku-audio s" audio" prim
    ['] haiku-sample s" sample" prim
    ['] haiku-bwsample s" bwsample" prim
    ['] haiku-add s" +" prim
    ['] haiku-mul s" *" prim
    ['] haiku-sub s" -" prim
    ['] haiku-div s" /" prim
    ['] haiku-eq s" =" prim
    ['] haiku-ne s" <>" prim
    ['] haiku-lt s" <" prim
    ['] haiku-gt s" >" prim
    ['] haiku-le s" <=" prim
    ['] haiku-ge s" >=" prim
    ['] haiku-and s" and" prim
    ['] haiku-or s" or" prim
    ['] haiku-not s" not" prim
    ['] haiku-if s" if" prim
    ['] haiku-else s" else" prim
    ['] haiku-then s" then" prim
    ['] haiku-min s" min" prim
    ['] haiku-max s" max" prim
    ['] haiku-neg s" negate" prim
    ['] haiku-sin s" sin" prim
    ['] haiku-cos s" cos" prim
    ['] haiku-tan s" tan" prim
    ['] haiku-exp s" exp" prim
    ['] haiku-floor s" floor" prim
    ['] haiku-ceil s" ceil" prim
    ['] haiku-abs s" abs" prim
    ['] haiku-log s" log" prim
    ['] haiku-sqrt s" sqrt" prim
    ['] haiku-mod s" mod" prim
    ['] haiku-atan2 s" atan2" prim
    ['] haiku-pow s" pow" prim
    ['] haiku-pow s" **" prim
    ['] haiku-fetch s" @" prim
    ['] haiku-store s" !" prim
    ['] haiku-tor s" >r" prim
    ['] haiku-rfrom s" r>" prim
    ['] haiku-rat s" r@" prim
    ['] haiku-push s" push" prim
    ['] haiku-pop s" pop" prim
    ['] haiku-zadd s" z+" prim
    ['] haiku-zmul s" z*" prim
    haiku-bad if exit then
    hcount @ hprims cell! ;

\ Forget user words and start a shader. Primitives stay.

: prepare ( -- )
    hprims @ 0= if install-prims then
    haiku-bad if exit then
    hprims @ hcount cell!
    0 hhere cell!
    0 hcompiling cell!
    0 cdepth cell!
    glsl-reset ;

\ Compile one haiku. The shader is left in shader@ and haiku-bad is set on failure.

: compile-haiku ( a n -- )
    0 to haiku-bad
    strip
    drop2
    haiku-bad if exit then
    prepare
    haiku-bad if exit then
    prefix
    interpret-clean
    haiku-bad if exit then
    hcompiling @ if s" unclosed :" haiku-error exit then
    cdepth @ if s" unclosed if" haiku-error exit then
    emit-rgba ;

\ Print the current shader.

: .shader ( -- )
    shader@ type ;

