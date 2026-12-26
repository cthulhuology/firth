\ Native package staging. need consumes user/repo/path in a build recipe.
\ Module text must be Firth source; a rebuild makes staged definitions visible.

\ Select the shared library for the following bindings.
library package-lib libc.dll libc.so.6

\ Read HOME only in the running process.
function: getenv ( name -- address )

\ Create cache parents without a shell command.
function: mkdir ( path mode -- i )

\ Distinguish an existing cache directory from an actual mkdir failure.
function: __errno_location ( -- address )

\ Local Firth package tree; initialized lazily from HOME unless overridden.
create pkg-root 256 allot

\ Parsed owner, repository, and relative source path.
create pkg-user 128 allot

\ Repository component from the GitHub reference.
create pkg-repo 128 allot

\ Relative filename inside the repository.
create pkg-path 256 allot

\ Resolved local or cached source filename.
create pkg-buf 256 allot

\ Raw GitHub URL for a cache miss.
create pkg-url 1024 allot

\ Staged filenames prevent duplicate need calls within one recipe process.
create pkg-staged 64 256 * allot

\ Number of filenames retained by this recipe process.
variable pkg-count

\ A saved compiler starts a fresh staging session.
pkg-staged 64 256 * volatile

\ Stage counts must agree with the reset filename table.
pkg-count cell volatile

\ Return HOME without retaining a process-owned environment pointer.
: pkg-home ( -- a n )
    z" HOME" getenv dup 0= s" HOME is unset" ?err zcount ;

\ Set the root containing native package directories such as curl and gguf.
: pkg-root! ( a n -- )
    dup 255 > s" package root too long" ?err pkg-root zplace ;

\ Append text to a NUL-terminated buffer after proving its full capacity.
: pkg-append ( a n destination capacity -- )
    {: a n dest limit | used :}
    dest zcount nip to used
    used n + limit >= s" package path too long" ?err
    a dest used + n move
    0 dest used + n + c! ;

\ Initialize the local search root on first use.
: pkg-default-root ( -- )
    pkg-root c@ if exit then
    pkg-home pkg-root!
    s" /forth/firth" pkg-root 256 pkg-append ;

\ Reject shell punctuation, empty components, and parent-directory traversal.
: pkg-component ( a n -- )
    dup 0= s" empty package path component" ?err
    2dup s" ." compare 0= s" invalid package path component" ?err
    2dup s" .." compare 0= s" invalid package path component" ?err
    bounds ?do
        i c@ dup [char] a [char] z 1+ within
        over [char] A [char] Z 1+ within or
        over [char] 0 [char] 9 1+ within or
        over [char] _ = or over [char] - = or swap [char] . = or
        0= s" invalid character in package reference" ?err
    loop ;

\ Split at the first slash, leaving the tail after it.
: pkg-split ( a n -- head-a head-n tail-a tail-n )
    {: a n | split :}
    0 to split
    begin split n < while
        a split + c@ [char] / = if
            a split a split 1+ + n split - 1- exit
        then
        split 1+ to split
    repeat
    a n 0 0 ;

\ Copy one validated component to a bounded buffer.
: pkg-component! ( a n destination capacity -- )
    {: a n dest limit :}
    a n pkg-component
    n limit >= s" package component too long" ?err a n dest zplace ;

\ Parse a GitHub owner/repository/path reference without executing source.
: pkg-parse ( a n -- )
    pkg-split swap >r >r pkg-user 128 pkg-component! r> r> swap
    pkg-split swap >r >r pkg-repo 128 pkg-component! r> r> swap
    dup 255 > s" package source path too long" ?err
    dup 0= s" missing package source path" ?err
    2dup + 1- c@ [char] / = s" empty package path component" ?err
    2dup pkg-path zplace
    begin dup while
        pkg-split swap >r >r pkg-component r> r> swap
    repeat 2drop ;

\ Build a local filename, dropping a legacy .f repository suffix.
: pkg-local ( -- )
    pkg-default-root
    pkg-root zcount pkg-buf zplace
    s" /" pkg-buf 256 pkg-append
    pkg-repo zcount
    dup 2 > if 2dup + 2 - 2 s" .f" compare 0= if 2 - then then
    pkg-buf 256 pkg-append
    s" /" pkg-buf 256 pkg-append
    pkg-path zcount pkg-buf 256 pkg-append ;

\ True when a source file can be opened for reading.
: pkg-file? ( -- flag )
    pkg-buf zcount r/o open-file if drop false else close-file drop true then ;

\ Build an owner-specific native-source cache filename.
: pkg-cache ( -- )
    pkg-home dup 255 > s" HOME path too long" ?err pkg-buf zplace
    s" /.forth-pkg/firth/" pkg-buf 256 pkg-append
    pkg-user zcount pkg-buf 256 pkg-append
    s" /" pkg-buf 256 pkg-append
    pkg-repo zcount pkg-buf 256 pkg-append
    s" /" pkg-buf 256 pkg-append
    pkg-path zcount pkg-buf 256 pkg-append ;

\ Build the original package manager's master-branch raw source URL.
: pkg-raw-url ( -- )
    s" https://raw.githubusercontent.com/" pkg-url zplace
    pkg-user zcount pkg-url 1024 pkg-append
    s" /" pkg-url 1024 pkg-append
    pkg-repo zcount pkg-url 1024 pkg-append
    s" /master/" pkg-url 1024 pkg-append
    pkg-path zcount pkg-url 1024 pkg-append ;

\ Create each cache parent directory, accepting only EEXIST as a benign error.
: pkg-parents ( -- )
    pkg-buf zcount nip 1 ?do
        pkg-buf i + c@ [char] / = if
            0 pkg-buf i + c!
            pkg-buf 448 mkdir if
                __errno_location l@ 17 <> s" cannot create package cache directory" ?err
            then
            [char] / pkg-buf i + c!
        then
    loop ;

\ Download a NUL-terminated URL to a NUL-terminated filename.
: pkg-fetch ( zurl zpath -- )
    {: url path :} url zcount path zcount curl-download ;

\ Stage the resolved source once; use rebuild to compile the resulting package.
: pkg-load ( -- )
    pkg-count @ 0 ?do
        pkg-buf zcount pkg-staged i 256 * + zcount compare 0= if unloop exit then
    loop
    pkg-count @ 64 >= s" too many staged packages" ?err
    pkg-buf zcount extend
    pkg-buf zcount pkg-staged pkg-count @ 256 * + zplace
    1 pkg-count +! ;

\ Prefer local Firth source, then cached source, then fetch on a cache miss.
: pkg-need ( a n -- )
    pkg-parse pkg-local
    pkg-file? if pkg-load exit then
    pkg-cache
    pkg-file? 0= if
        pkg-raw-url pkg-parents
        pkg-url pkg-buf ['] pkg-fetch catch ?dup if
            >r 2drop pkg-buf sys_unlink, drop r> throw
        then
    then
    pkg-load ;

\ Parse and stage one dependency from a build recipe.
: need ( "owner/repository/path" -- )
    token pkg-need ; immediate

