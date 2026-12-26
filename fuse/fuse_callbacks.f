\ Optional high-level operation dispatcher. One active policy, one Forth thread.
\ Applications may install their own callback pointers in independent tables.

\ Dispatch the fuse readlink policy.
defer fuse-readlink ( path buffer bytes -- result )

\ Dispatch the fuse getattr policy.
defer fuse-getattr ( path stat fi -- result )

\ Dispatch the fuse open policy.
defer fuse-open ( path fi -- result )

\ Dispatch the fuse read policy.
defer fuse-read ( path buffer bytes offset fi -- result )

\ Dispatch the fuse write policy.
defer fuse-write ( path buffer bytes offset fi -- result )

\ Dispatch the fuse truncate policy.
defer fuse-truncate ( path bytes fi -- result )

\ Dispatch the fuse release policy.
defer fuse-release ( path fi -- result )

\ Dispatch the fuse readdir policy.
defer fuse-readdir ( path buffer filler offset fi flags -- result )

\ Dispatch the fuse poll policy.
defer fuse-poll ( path fi pollhandle revents -- result )

\ Default policy for fuse-readlink.
: fuse-default-1
    2drop drop fuse-enosys ;

['] fuse-default-1 is fuse-readlink

\ Default policy for fuse-getattr.
: fuse-default-2
    2drop drop fuse-enosys ;

['] fuse-default-2 is fuse-getattr

\ Default policy for fuse-open.
: fuse-default-3
    2drop fuse-enosys ;

['] fuse-default-3 is fuse-open

\ Default policy for fuse-read.
: fuse-default-4
    2drop 2drop drop fuse-enosys ;

['] fuse-default-4 is fuse-read

\ Default policy for fuse-write.
: fuse-default-5
    2drop 2drop drop fuse-enosys ;

['] fuse-default-5 is fuse-write

\ Default policy for fuse-truncate.
: fuse-default-6
    2drop drop fuse-enosys ;

['] fuse-default-6 is fuse-truncate

\ Default policy for fuse-release.
: fuse-default-7
    2drop 0 ;

['] fuse-default-7 is fuse-release

\ Default policy for fuse-readdir.
: fuse-default-8
    2drop 2drop 2drop fuse-enosys ;

['] fuse-default-8 is fuse-readdir

\ Default policy for fuse-poll.
: fuse-default-9
    {: path fi ph events :} ph if ph fuse_pollhandle_destroy then fuse-enosys ;

['] fuse-default-9 is fuse-poll

\ readlink body.
: readlink-body _param_0 _param_1 _param_2 fuse-readlink ;

\ getattr body.
: getattr-body _param_0 _param_1 _param_2 fuse-getattr ;

\ open body.
: open-body _param_0 _param_1 fuse-open ;

\ read body.
: read-body _param_0 _param_1 _param_2 _param_3 _param_4 fuse-read ;

\ write body.
: write-body _param_0 _param_1 _param_2 _param_3 _param_4 fuse-write ;

\ truncate body.
: truncate-body _param_0 _param_1 _param_2 fuse-truncate ;

\ release body.
: release-body _param_0 _param_1 fuse-release ;

\ readdir body.
: readdir-body _param_0 _param_1 _param_2 _param_3 _param_4 _param_5 fuse-readdir ;

\ poll body.
: poll-body _param_0 _param_1 _param_2 _param_3 fuse-poll ;

\ readlink entry.
: readlink-entry ['] readlink-body fuse-callback ;

\ getattr entry.
: getattr-entry ['] getattr-body fuse-callback ;

\ open entry.
: open-entry ['] open-body fuse-callback ;

\ read entry.
: read-entry ['] read-body fuse-callback ;

\ write entry.
: write-entry ['] write-body fuse-callback ;

\ truncate entry.
: truncate-entry ['] truncate-body fuse-callback ;

\ release entry.
: release-entry ['] release-body fuse-callback ;

\ readdir entry.
: readdir-entry ['] readdir-body fuse-callback ;

\ poll entry.
: poll-entry ['] poll-body fuse-callback ;

callback: readlink-entry readlink-cb

callback: getattr-entry getattr-cb

callback: open-entry open-cb

callback: read-entry read-cb

callback: write-entry write-cb

callback: truncate-entry truncate-cb

callback: release-entry release-cb

callback: readdir-entry readdir-cb

callback: poll-entry poll-cb

\ fuse callbacks!.
: fuse-callbacks! ( operations -- )
   {: ops :} ops fuse-ops-clear
   readlink-cb fuse-op-readlink ops fuse-op!
   getattr-cb fuse-op-getattr ops fuse-op!
   open-cb fuse-op-open ops fuse-op!
   read-cb fuse-op-read ops fuse-op!
   write-cb fuse-op-write ops fuse-op!
   truncate-cb fuse-op-truncate ops fuse-op!
   release-cb fuse-op-release ops fuse-op!
   readdir-cb fuse-op-readdir ops fuse-op!
   poll-cb fuse-op-poll ops fuse-op! ;

