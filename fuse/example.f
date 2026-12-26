\ Small live configuration tree, independent of RDNA and all model policies.

\ enabled.
variable enabled true enabled !

\ opens.
variable opens 0 opens !

\ number text.
create number-text 32 allot

\ path id.
: path-id ( zpath -- id )
   zcount
   2dup s" /" compare 0= if 2drop 0 exit then
   2dup s" /constants" compare 0= if 2drop 1 exit then
   2dup s" /parameters" compare 0= if 2drop 2 exit then
   2dup s" /stats" compare 0= if 2drop 3 exit then
   2dup s" /constants/name" compare 0= if 2drop 4 exit then
   2dup s" /parameters/enabled" compare 0= if 2drop 5 exit then
   s" /stats/opens" compare 0= if 6 else -1 then ;

\ contents.
: contents ( id fi -- address bytes )
   {: id fi :} id case
      4 of s" forth-fuse3" endof
      5 of enabled @ if s" on" else s" off" then endof
      6 of fi fuse-file-handle@ 0 <# #s #> endof
      0 0 rot
   endcase ;

\ attributes.
: attributes ( path stat fi -- result )
   {: path stat fi | id a n :} path path-id to id
   id 0< if fuse-enoent exit then
   id 4 < if $41c0 0 stat fuse-stat! else
      id 6 = if $8124 20 stat fuse-stat! else
         id fi contents to n to a
         id 5 = if $8180 else $8124 then n stat fuse-stat! then then 0 ;

\ open file.
: example-open-file ( path fi -- result )
   {: path fi | id :} path path-id to id
   id 0< if fuse-enoent exit then id 4 < if -21 exit then
   fi fuse-file-flags@ dup $400 and if drop fuse-einval exit then
   3 and 0<> id 5 <> and if fuse-erofs exit then
   1 opens +! opens @ fi fuse-file-handle! fi fuse-direct-io! 0 ;

\ read file.
: example-read-file ( path buffer bytes offset fi -- result )
   {: path buffer bytes offset fi | id :} path path-id to id
   id 0< if fuse-enoent exit then id 4 < if -21 exit then
   id fi contents buffer bytes offset fuse-read-slice ;

\ write file.
: example-write-file ( path buffer bytes offset fi -- result )
   {: path buffer bytes offset fi | id :} path path-id to id
   id 0< if fuse-enoent exit then id 5 <> if fuse-erofs exit then
   offset 0<> if fuse-einval exit then
   \ Accept on/off, with one optional trailing LF, as one atomic parameter write.
   buffer bytes dup if 2dup + 1- c@ 10 = if 1- then then
   2dup s" on" compare 0= if 2drop true enabled ! bytes exit then
   s" off" compare 0= if false enabled ! bytes else fuse-einval then ;

\ truncate file.
: example-truncate-file ( path bytes fi -- result )
   {: path bytes fi | id :} path path-id to id
   id 0< if fuse-enoent exit then id 5 <> if fuse-erofs exit then
   bytes 0= if 0 else fuse-einval then ;

\ directory.
: directory ( path buffer filler offset fi flags -- result )
   {: path buffer filler offset fi flags | id count name :} path path-id to id
   id 0< if fuse-enoent exit then id 4 >= if -20 exit then
   offset 0< if fuse-einval exit then
   id 0= if 5 else 3 then to count
   offset count >= if 0 exit then
   count offset ?do
      i 0= if z" ." else i 1 = if z" .." else
         id 0= if i case 2 of z" constants" endof 3 of z" parameters" endof
            z" stats" swap endcase else
            id case 1 of z" name" endof 2 of z" enabled" endof z" opens" swap endcase
         then then then to name
      buffer name 0 i 1+ 0 filler fuse-fill if 0 unloop exit then
   loop 0 ;

\ example install.
: example-install ( operations -- )
   ['] attributes is fuse-getattr ['] example-open-file is fuse-open
   ['] example-read-file is fuse-read ['] example-write-file is fuse-write
   ['] example-truncate-file is fuse-truncate ['] directory is fuse-readdir fuse-callbacks! ;

