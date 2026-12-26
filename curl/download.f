\ URL-to-file transfers. Call from one Forth thread; handles remain local.

\ Write one libcurl chunk completely, returning zero on an I/O failure.
: curl-write-body ( -- bytes )
    _param_1 _param_2 * {: bytes :}
    _param_0 bytes _param_3 write-file if 0 else bytes then ;

\ Contain every Forth exception before returning through libcurl's C ABI.
: curl-write-entry ( -- bytes )
    ['] curl-write-body catch if 0 then ;

\ Native C entry point passed to CURLOPT_WRITEFUNCTION.
callback: curl-write-entry curl-write-cb

\ Throw a readable error for a failing curl operation.
: curl-check ( status -- )
    ?dup if curl_easy_strerror zcount errmsg! -2 throw then ;

\ Perform a transfer through an existing easy handle and file descriptor.
: curl-transfer ( zurl fd handle -- )
    {: url fd handle :}
    handle CURLOPT_URL url curl_easy_setopt curl-check
    handle CURLOPT_NOPROGRESS 1 curl_easy_setopt curl-check
    handle CURLOPT_FOLLOWLOCATION 1 curl_easy_setopt curl-check
    handle CURLOPT_FAILONERROR 1 curl_easy_setopt curl-check
    handle CURLOPT_WRITEFUNCTION curl-write-cb curl_easy_setopt curl-check
    handle CURLOPT_WRITEDATA fd curl_easy_setopt curl-check
    handle curl_easy_perform curl-check ;

\ Download a counted URL to a counted path, closing resources after failure.
: curl-download ( url-a url-n path-a path-n -- )
    {: url n path size | handle fd error :}
    CURL_GLOBAL_ALL curl_global_init curl-check
    curl_easy_init to handle
    handle 0= if curl_global_cleanup true s" curl handle allocation failed" ?err then
    path size w/o create-file to error to fd
    error 0= if
        url n >path fd handle ['] curl-transfer catch to error
        error if 3drop then
        fd close-file drop
    then
    handle curl_easy_cleanup
    curl_global_cleanup
    error throw ;

