\ Display a compiled haiku with raylib.
\ haiku runs one file, salon runs a directory, samples writes PNGs,
\ haiku-url fetches a page, and play chooses from the string.

512 constant WIN

800 constant SHOW

8e fvalue dwell

0 value haiku-frames

create shd 64 allot

create haiku-path 512 allot

variable haiku-len

variable last-mod

variable watching

variable frame-n

65536 constant srcmax

create src srcmax allot

variable srcp

variable srclen

create u-time 4 allot
create u-dt 4 allot
create u-mx 4 allot
create u-my 4 allot
create u-btn 4 allot
create u-res 8 allot
create u-mem 64 allot

variable t-loc
variable dt-loc
variable mx-loc
variable my-loc
variable btn-loc
variable res-loc
variable mem-loc

create tv 16 allot

variable tm-p

\ libc for the salon clock. Wrappers already bound keep their library.

library libc libc.dll libc.so.6

function: gettimeofday ( a a -- i )

library raylib raylib.dll libraylib.so

\ Local seconds since midnight, with a fractional second.

: seconds-today ( F: -- r )
    tv 0 gettimeofday drop1
    tv localtime tm-p cell!
    tm-p @ 8 + l@ s>f 3600e f*
    tm-p @ 4 + l@ s>f 60e f* f+
    tm-p @ l@ s>f f+
    tv 8 + @ s>f 1000000e f/ f+ ;

\ Copy a counted string and append NUL. Returns the address, or 0 on failure.

create zpad 1024 allot

variable zlen

: zplace ( a n -- a )
    dup 1023 > if
        drop2
        s" path too long" haiku-error
        0 exit
    then
    zpad swap dup zlen cell! move
    0 zpad zlen @ + cstore
    zpad ;

\ Remember the file to reload.

: set-path ( a n -- )
    dup 511 > if drop2 s" path too long" haiku-error exit then
    dup haiku-len cell!
    haiku-path swap move
    0 haiku-path haiku-len @ + cstore ;

\ Read the current path into src.

: slurp ( -- a n )
    haiku-path LoadFileText
    dup 0= if
        drop1
        s" cannot read haiku" haiku-error
        0 0 exit
    then
    dup srcp cell!
    zcount
    dup srcmax >= if
        drop2
        srcp @ UnloadFileText
        s" haiku too long" haiku-error
        0 0 exit
    then
    dup srclen cell!
    src swap move
    srcp @ UnloadFileText
    src srclen @ ;

: locate-uniforms ( -- )
    shd z" time_val" GetShaderLocation t-loc cell!
    shd z" time_delta_val" GetShaderLocation dt-loc cell!
    shd z" mouse_x" GetShaderLocation mx-loc cell!
    shd z" mouse_y" GetShaderLocation my-loc cell!
    shd z" button_val" GetShaderLocation btn-loc cell!
    shd z" resolution" GetShaderLocation res-loc cell!
    shd z" memory_val" GetShaderLocation mem-loc cell! ;

\ Compile the current path and upload the shader.

: reload ( -- )
    shd IsShaderValid if shd UnloadShader then
    slurp
    haiku-bad if
        drop2
        shd 64 0 byte-fill
        s" haiku compile failed" type cr
        exit
    then
    compile-haiku
    haiku-bad if
        shd 64 0 byte-fill
        s" haiku compile failed" type cr
        exit
    then
    shd 0 shaderz LoadShaderFromMemory drop1
    locate-uniforms
    s" haiku loaded: " type
    haiku-path haiku-len @ type cr ;

: set-uniforms ( -- )
    seconds-today u-time sf!
    GetFrameTime u-dt sf!
    GetMouseX s>f GetScreenWidth s>f f/ u-mx sf!
    GetMouseY s>f GetScreenHeight s>f f/ 1e fswap f- u-my sf!
    MOUSE_BUTTON_LEFT IsMouseButtonDown s>f u-btn sf!
    GetScreenWidth s>f u-res sf!
    GetScreenHeight s>f u-res 4 + sf!
    shd IsShaderValid 0= if exit then
    shd t-loc @ u-time SHADER_UNIFORM_FLOAT SetShaderValue
    shd dt-loc @ u-dt SHADER_UNIFORM_FLOAT SetShaderValue
    shd mx-loc @ u-mx SHADER_UNIFORM_FLOAT SetShaderValue
    shd my-loc @ u-my SHADER_UNIFORM_FLOAT SetShaderValue
    shd btn-loc @ u-btn SHADER_UNIFORM_FLOAT SetShaderValue
    shd res-loc @ u-res SHADER_UNIFORM_VEC2 SetShaderValue
    shd mem-loc @ u-mem SHADER_UNIFORM_FLOAT 16 SetShaderValueV ;

: scene ( -- )
    BeginDrawing
    BLACK ClearBackground
    shd IsShaderValid if
        shd BeginShaderMode
        0 0 GetScreenWidth GetScreenHeight WHITE DrawRectangle
        EndShaderMode
    then
    EndDrawing ;

: changed? ( -- flag )
    haiku-path GetFileModTime last-mod @ <> ;

: note-mod ( -- )
    haiku-path GetFileModTime last-mod cell! ;

: quit? ( -- flag )
    WindowShouldClose
    KEY_ESCAPE IsKeyPressed or
    KEY_Q IsKeyPressed or ;

: frames-done? ( -- flag )
    haiku-frames 0= if 0 exit then
    frame-n @ haiku-frames >= ;

: show-loop ( -- )
    0 frame-n cell!
    begin
        watching @ if changed? if reload note-mod then then
        set-uniforms
        scene
        1 frame-n +cell
        frames-done? quit? or
    until
    shd IsShaderValid if shd UnloadShader then
    CloseWindow ;

\ Compile a file and leave the shader in the buffer. No window.

: haiku-compile ( a n -- )
    0 to haiku-bad
    set-path
    haiku-bad if exit then
    slurp
    haiku-bad if drop2 exit then
    compile-haiku ;

\ Show one haiku file until quit, or for haiku-frames frames.

: haiku ( a n -- )
    0 to haiku-bad
    0 SetConfigFlags
    set-path
    haiku-bad if exit then
    shd 64 0 byte-fill
    u-mem 64 0 byte-fill
    WIN WIN z" forth haiku" InitWindow
    60 SetTargetFPS
    1 watching cell!
    reload
    note-mod
    show-loop ;

\ Compile source already in memory and show it. No hot reload.

: show-mem ( a n -- )
    0 watching cell!
    0 haiku-len cell!
    shd 64 0 byte-fill
    u-mem 64 0 byte-fill
    WIN WIN z" forth haiku" InitWindow
    60 SetTargetFPS
    shd IsShaderValid if shd UnloadShader then
    compile-haiku
    haiku-bad if
        shd 64 0 byte-fill
        s" haiku compile failed" type cr
    else
        shd 0 shaderz LoadShaderFromMemory drop1
        locate-uniforms
        s" haiku loaded from url" type cr
    then
    show-loop ;

\ ---- url ----

variable ft-a
variable ft-n
variable ft-p
variable ft-p2

\ Remainder from the first match of pat, including the match.

: find-text ( a n pat n2 -- a3 n3 flag )
    ft-p2 cell!
    ft-p cell!
    ft-n cell!
    ft-a cell!
    ft-n @ ft-p2 @ < if 0 0 0 exit then
    ft-n @ ft-p2 @ - 1+ 0 ?do
        ft-a @ i + ft-p2 @
        ft-p @ ft-p2 @
        compare 0= if
            ft-a @ i +
            ft-n @ i -
            -1
            unloop exit
        then
    loop
    0 0 0 ;

create src2 srcmax allot

variable s2len

: s2+ ( c -- )
    s2len @ srcmax >= if drop1 exit then
    src2 s2len @ + cstore
    1 s2len +cell ;

variable k-a
variable k-n
variable k-p
variable k-n2

: starts? ( a n pat n2 -- flag )
    k-n2 cell!
    k-p cell!
    k-n cell!
    k-a cell!
    k-n @ k-n2 @ < if 0 exit then
    k-a @ k-n2 @ k-p @ k-n2 @ compare 0= ;

\ True when the text ends with the pattern.

: ends-with? ( a n pat n2 -- flag )
    k-n2 cell!
    k-p cell!
    k-n cell!
    k-a cell!
    k-n @ k-n2 @ < if 0 exit then
    k-a @ k-n @ k-n2 @ - +
    k-n2 @
    k-p @ k-n2 @
    compare 0= ;

variable dc-a
variable dc-n
variable dc-i

: decode ( a n -- )
    0 s2len cell!
    dc-n cell!
    dc-a cell!
    0 dc-i cell!
    begin
        dc-i @ dc-n @ >= if exit then
        dc-a @ dc-i @ + c@ [char] & <> if
            dc-a @ dc-i @ + c@ s2+
            1 dc-i +cell
        else
            dc-a @ dc-i @ +
            dc-n @ dc-i @ -
            2dup s" &gt;" starts? if drop2 [char] > s2+ 4 dc-i +cell else
            2dup s" &lt;" starts? if drop2 [char] < s2+ 4 dc-i +cell else
            2dup s" &amp;" starts? if drop2 [char] & s2+ 5 dc-i +cell else
            2dup s" &quot;" starts? if drop2 [char] " s2+ 6 dc-i +cell else
            2dup s" &#39;" starts? if drop2 [char] ' s2+ 5 dc-i +cell else
            drop2 [char] & s2+ 1 dc-i +cell
            then then then then then
        then
    again ;

\ Pull the hidden textarea out of a Forth Salon page. Raw text passes through.

: extract ( a n -- a2 n2 )
    2dup s" <textarea" find-text 0= if drop2 exit then
    2swap drop2
    2dup s" >" find-text 0= if drop2 exit then
    2swap drop2
    1 /string
    2dup s" </textarea>" find-text 0= if drop2 exit then
    drop
    swap drop
    over -
    decode
    src2 s2len @ ;

create cmd 1024 allot

variable cmdlen

: cmd-set ( a n -- )
    dup 1023 > if drop2 s" command too long" haiku-error exit then
    dup cmdlen cell!
    cmd swap move ;

: cmd-add ( a n -- )
    dup cmdlen @ + 1023 > if drop2 s" command too long" haiku-error exit then
    cmd cmdlen @ + swap dup cmdlen +cell move ;

: cmd-z ( -- a )
    0 cmd cmdlen @ + cstore
    cmd ;

: haiku-url ( a n -- )
    0 to haiku-bad
    2dup s" '" find-text nip nip if
        drop2
        s" url contains a quote" haiku-error
        exit
    then
    s" curl -fsSL --max-time 30 -o /tmp/firth-haiku-body '" cmd-set
    cmd-add
    s" '" cmd-add
    haiku-bad if exit then
    cmd-z system drop1
    z" /tmp/firth-haiku-body" LoadFileText
    dup 0= if
        drop1
        s" cannot fetch haiku" haiku-error
        exit
    then
    dup srcp cell!
    zcount
    dup srcmax >= if
        drop2
        srcp @ UnloadFileText
        s" haiku too long" haiku-error
        exit
    then
    src swap dup srclen cell!
    move
    srcp @ UnloadFileText
    src srclen @ extract
    0 SetConfigFlags
    show-mem ;

\ ---- salon ----

2500 constant show-max

create show-a show-max cells allot

create show-u show-max cells allot

variable show-n
variable show-i

create namepool 262144 allot

variable np

create show-dir 512 allot

variable show-dir-n

variable ba
variable bn

: basename ( a n -- a2 n2 )
    bn cell!
    ba cell!
    bn @ 1-
    begin
        dup 0< if drop1 ba @ bn @ exit then
        ba @ over + c@ [char] / = if
            1+
            ba @ over +
            bn @ rot -
            exit
        then
        1-
    again ;

variable sh-a
variable sh-n

: show-has? ( a n -- flag )
    basename
    sh-n cell!
    sh-a cell!
    show-n @ 0 ?do
        sh-a @ sh-n @
        i cells show-a + @
        i cells show-u + @
        basename
        compare 0= if
            unloop -1 exit
        then
    loop
    0 ;

create pbuf 1024 allot

variable plen

: p-set ( a n -- )
    dup 1023 > if drop2 s" path too long" haiku-error exit then
    dup plen cell!
    pbuf swap move ;

: p-add ( a n -- )
    dup plen @ + 1023 > if drop2 s" path too long" haiku-error exit then
    pbuf plen @ + swap dup plen +cell move ;

: p-slash ( -- )
    plen @ 0= if exit then
    pbuf plen @ 1- + c@ [char] / = if exit then
    s" /" p-add ;

: path-z ( -- a )
    0 pbuf plen @ + cstore
    pbuf ;

variable nk
variable nk-d

: np-keep ( a n -- a2 n2 )
    dup np @ + 262144 > if drop2 s" playlist overflow" haiku-error 0 0 exit then
    dup nk cell!
    namepool np @ + nk-d cell!
    nk-d @ swap move
    nk-d @ nk @
    nk @ np +cell ;

: keep-path ( a n -- )
    show-n @ show-max >= if drop2 s" playlist full" type cr exit then
    np-keep
    haiku-bad if drop2 exit then
    show-n @ cells show-u + cell!
    show-n @ cells show-a + cell!
    1 show-n +cell ;

: consider ( a n -- )
    dup 0= if drop2 exit then
    show-dir show-dir-n @ p-set
    haiku-bad if drop2 exit then
    p-slash
    p-add
    haiku-bad if exit then
    path-z FileExists 0= if exit then
    pbuf plen @ show-has? if exit then
    pbuf plen @ keep-path ;

: field-end ( a -- a2 )
    begin
        dup c@
        dup 9 = over 10 = or over 13 = or over 0= or if drop exit then
        drop
        1+
    again ;

: take-field ( a -- a n next )
    dup field-end
    2dup swap -
    swap
    dup c@ 9 = if 1+ then ;

: next-line ( a -- a2 )
    begin
        dup c@ 0= if exit then
        dup c@ 10 = if 1+ exit then
        1+
    again ;

variable cat-text

: load-catalog ( -- )
    show-dir show-dir-n @ p-set
    p-slash
    s" catalog.tsv" p-add
    path-z FileExists 0= if exit then
    path-z LoadFileText
    dup 0= if drop1 exit then
    dup cat-text cell!
    next-line
    begin
        dup c@
    while
        dup c@ 10 = over c@ 13 = or if
            1+
        else
            take-field nip nip
            take-field
            >r
            consider
            r>
            next-line
        then
    repeat
    drop1
    cat-text @ UnloadFileText
    0 cat-text cell! ;

create dlist 32 allot

: add-extras ( -- )
    show-dir show-dir-n @ p-set
    path-z
    dlist swap LoadDirectoryFiles drop1
    dlist filePathList_count l@ 0 ?do
        i cells dlist filePathList_paths @ + @
        dup zcount s" .forth" ends-with? if
            dup zcount show-has? 0= if
                dup zcount keep-path
            then
        then
        drop1
    loop
    dlist UnloadDirectoryFiles ;

: fill-playlist ( a n -- )
    dup show-dir-n cell!
    show-dir swap move
    0 show-dir show-dir-n @ + cstore
    0 show-n cell!
    0 np cell!
    load-catalog
    add-extras ;

create mark 4 allot

variable paused

: reset-mark ( -- )
    GetTime mark sf! ;

: elapsed ( F: -- r )
    GetTime mark sf@ f- ;

: skip? ( -- flag )
    paused @ if 0 exit then
    elapsed dwell f> ;

: load-current ( -- )
    show-i @ cells show-a + @
    show-i @ cells show-u + @
    set-path
    u-mem 64 0 byte-fill
    reload
    note-mod
    haiku-path GetFileName SetWindowTitle
    show-i @ 1+ .
    s" / " type
    show-n @ . cr
    reset-mark ;

: bump ( n -- )
    show-i @ +
    show-n @ mod
    dup 0< if show-n @ + then
    show-i cell!
    load-current ;

: show-keys ( -- )
    KEY_RIGHT IsKeyPressed KEY_N IsKeyPressed or if 1 bump then
    KEY_LEFT IsKeyPressed KEY_P IsKeyPressed or if -1 bump then
    KEY_SPACE IsKeyPressed if paused @ 0= paused cell! reset-mark then
    KEY_F11 IsKeyPressed if ToggleFullscreen then ;

: salon-loop ( -- )
    0 frame-n cell!
    begin
        show-keys
        watching @ if changed? if reload note-mod then then
        skip? if 1 bump then
        set-uniforms
        scene
        1 frame-n +cell
        frames-done? quit? or
    until
    shd IsShaderValid if shd UnloadShader then
    CloseWindow ;

: salon ( a n -- )
    0 to haiku-bad
    0 SetConfigFlags
    fill-playlist
    show-n @ 0= if s" no haikus" type cr exit then
    s" salon: " type
    show-n @ .
    dwell f. cr
    shd 64 0 byte-fill
    u-mem 64 0 byte-fill
    SHOW SHOW z" forth salon" InitWindow
    60 SetTargetFPS
    0 paused cell!
    0 show-i cell!
    1 watching cell!
    load-current
    salon-loop ;

\ ---- samples ----

create pngbuf 1024 allot
create basebuf 256 allot
create shot 32 allot
variable baselen
variable made
variable missed
variable failed

: sample-png ( -- flag )
    haiku-path GetDirectoryPath zcount p-set
    haiku-path GetFileNameWithoutExt zcount
    dup 255 > if drop2 0 exit then
    dup baselen cell!
    basebuf swap move
    p-slash
    s" samples" p-add
    path-z MakeDirectory drop1
    p-slash
    basebuf baselen @ p-add
    s" .png" p-add
    path-z
    pngbuf plen @ 1+ move
    pngbuf FileExists 0= ;

: sample-one ( -- )
    sample-png 0= if 1 missed +cell exit then
    u-mem 64 0 byte-fill
    reload
    shd IsShaderValid if
        2 0 ?do
            set-uniforms
            scene
        loop
        shot LoadImageFromScreen drop1
        shot pngbuf ExportImage drop1
        shot UnloadImage
        1 made +cell
    else
        1 failed +cell
        s" skip " type
        haiku-path haiku-len @ type cr
    then ;

: samples ( a n -- )
    0 to haiku-bad
    fill-playlist
    show-n @ 0= if s" no haikus" type cr exit then
    0 made cell!
    0 missed cell!
    0 failed cell!
    shd 64 0 byte-fill
    u-mem 64 0 byte-fill
    FLAG_WINDOW_HIDDEN SetConfigFlags
    WIN WIN z" haiku samples" InitWindow
    0 SetTargetFPS
    show-n @ 0 ?do
        i show-i cell!
        i cells show-a + @
        i cells show-u + @
        set-path
        sample-one
    loop
    shd IsShaderValid if shd UnloadShader then
    CloseWindow
    made @ .
    missed @ .
    failed @ . cr ;

\ A file, a directory, or a URL.

: play ( a n -- )
    2dup s" ://" find-text nip nip if
        haiku-url exit
    then
    2dup zplace
    dup 0= if drop1 drop2 exit then
    DirectoryExists if salon else haiku then ;

