\ Playlist and catalog handling reused from ../haiku/build.f.
\ Catalog rank comes first; uncatalogued .forth files follow raylib directory order.
4096 constant show-max
create show-a show-max cells allot
create show-u show-max cells allot
variable show-n
variable show-i
create namepool 524288 allot
variable np
2variable show-dir

create pbuf 1024 allot
variable plen
: p-set ( a u -- )
   dup 1023 u> abort" path too long"
   dup plen !  pbuf swap move ;
: p-add ( a u -- )
   dup plen @ + 1023 u> abort" path too long"
   pbuf plen @ +  swap  dup plen +!  move ;
: p-slash ( -- )
   plen @ 0= if exit then
   pbuf plen @ 1- + c@ [char] / = if exit then
   s" /" p-add ;
: path-z ( -- a )  0 pbuf plen @ + c!  pbuf ;

\ Last path component.  Scans from the end so the rightmost slash wins.
: basename ( a u -- a2 u2 )
   dup 0 ?do
      2dup i - 1- + c@ [char] / = if
         2dup i - +  i               ( a u addr len )
         rot drop rot drop        \ nip drops the wrong cell
         unloop exit
      then
   loop ;

: show-has? ( a u -- flag )
   basename
   show-n @ 0 ?do
      2dup
      i cells show-a + @  i cells show-u + @ basename
      compare 0= if 2drop unloop true exit then
   loop  2drop false ;

: np-copy ( a u -- a2 u2 )
   dup np @ + 524288 u> abort" playlist overflow"
   namepool np @ +  swap          ( src dest u )
   >r  2dup r@ move  r>           ( src dest u )
   nip nip                        ( u )
   namepool np @ +  swap          ( addr u )
   dup np +! ;

: keep-path ( a u -- )
   show-n @ show-max >= if 2drop ." playlist full" cr exit then
   np-copy
   show-n @ cells show-u + !
   show-n @ cells show-a + !
   1 show-n +! ;

: consider ( na nu -- )
   dup 0= if 2drop exit then
   show-dir 2@ p-set p-slash
   p-add
   path-z FileExists 1 and 0= if exit then
   pbuf plen @ show-has? if exit then
   pbuf plen @ keep-path ;

: field-end ( a -- a2 )
   begin dup c@ dup 9 <> over 10 <> and over 13 <> and over 0<> and
   while drop 1+ repeat drop ;
: take-field ( a -- addr len next )
   dup field-end               ( a end )
   2dup swap -  swap           ( a len end )
   dup c@ 9 = if 1+ then ;
: next-line ( a -- a2 )
   begin dup c@ dup 0= if drop exit then
      10 = if 1+ exit then  1+
   again ;

0 value cat-text
: load-catalog ( -- )
   show-dir 2@ p-set p-slash s" catalog.tsv" p-add
   path-z FileExists 1 and 0= if exit then
   path-z LoadFileText to cat-text
   cat-text 0= if exit then
   cat-text next-line                 \ header
   begin dup c@ while
      dup c@ 10 = over c@ 13 = or if 1+ else
         take-field nip nip           \ drop the rank; keep the next field
         take-field >r                ( name-a name-u )
         consider
         r> next-line
      then
   repeat drop
   cat-text UnloadFileText  0 to cat-text ;

create dlist 32 allot
: add-extras ( -- )
   show-dir 2@ p-set path-z
   dlist swap LoadDirectoryFiles drop
   dlist filePathList_count l@ 0 ?do
      i cells dlist filePathList_paths @ + @ >r
      r@ z" .forth" IsFileExtension 1 and if
         r@ zcount show-has? 0= if r@ zcount keep-path then
      then
      r> drop
   loop
   dlist UnloadDirectoryFiles ;

: fill-playlist ( a u -- )
   show-dir 2!  0 show-n !  0 np !
   load-catalog          \ rank order
   add-extras ;          \ files saved after the catalog was written

create show-mark 4 allot
create dwell 4 allot
variable paused
: reset-mark ( -- ) GetTime show-mark sf! ;
: elapsed ( F: -- r ) GetTime show-mark sf@ f- ;
: skip? ( -- flag ) paused @ if false exit then  elapsed dwell sf@ f> ;


variable slideshow-mode

\ A failed source never replaces the last loaded kernel. Try at most one full
\ playlist per transition so an entirely unsupported directory cannot spin.
: load-current ( -- )
   show-n @ 0 do
      show-i @ cells show-a + @ show-i @ cells show-u + @ set-source
      ['] load-native catch ?dup if
         ." skipping " source-path zcount type ." : "
         dup -2 = if drop @errmsg type else . then cr
         show-i @ 1+ show-n @ mod show-i !
      else
         source-path GetFileModTime native-mtime !
         source-path GetFileName SetWindowTitle
         show-i @ 1+ . ." / " show-n @ . space
         source-path GetFileName zcount type cr
         reset-mark unloop exit
      then
   loop
   true s" no playable native haikus in directory" ?err ;

\ Wrap in either direction. A failed candidate is skipped moving forward.
: bump ( n -- )
   show-i @ + show-n @ mod dup 0< if show-n @ + then
   show-i ! load-current ;

\ Pause stops automatic advance; shaders keep animating, just like Haiku.
: show-keys ( -- )
   KEY_RIGHT IsKeyPressed 1 and KEY_N IsKeyPressed 1 and or if 1 bump then
   KEY_LEFT IsKeyPressed 1 and KEY_P IsKeyPressed 1 and or if -1 bump then
   KEY_SPACE IsKeyPressed 1 and if paused @ 0= paused ! reset-mark then
   KEY_F11 IsKeyPressed 1 and if ToggleFullscreen then ;

: set-dwell ( a u -- )
   >float 0= s" invalid slideshow seconds" ?err
   fdup 0e f> 0= s" slideshow seconds must be positive" ?err dwell sf! ;

create draw-source 16 allot
create draw-dest 16 allot
create draw-origin 8 allot draw-origin 8 erase
\ Present the current compute canvas at window size (normally one texel/pixel).
: draw-native ( -- )
   draw-source 16 erase canvas-width @ s>f draw-source 8 + sf! canvas-height @ s>f draw-source 12 + sf!
   draw-dest 16 erase GetScreenWidth s>f draw-dest 8 + sf!
   GetScreenHeight s>f draw-dest 12 + sf!
   texture draw-source draw-dest draw-origin 0e WHITE DrawTexturePro ;
